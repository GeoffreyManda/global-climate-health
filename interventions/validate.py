from pathlib import Path
import math,csv,hashlib,json,gzip,statistics,collections
from datetime import date,timedelta,datetime
def rows(name):return list(csv.DictReader(open('results/'+name+'.csv')))
def close(x,y):assert math.isclose(float(x),float(y),rel_tol=1e-8,abs_tol=1e-8),(x,y)
for r in rows('source_receipts'):assert hashlib.sha256((Path('data')/r['file']).read_bytes()).hexdigest()==r['sha256']
assert sum(int(x['assigned']) for x in rows('B2_status'))==801
assert sum(int(x['recorded_relapse'])for x in rows('B2_status'))==9
assert sum(int(x['observed_to_180'])for x in rows('B2_windows'))==57
for r in rows('B2_status'):close((int(r['recovered'])-int(r['recorded_relapse']))*100/int(r['assigned']),r['recovery_without_recorded_relapse_pct'])
r=rows('D2_rounds');assert len(r)==28
for j in rows('D2_rates'):
 group=[x for x in r if x['early']==j['early'] and x['months_after']=='6']
 assert len(group)==int(j['catchment_rounds'])
 close(1000*sum(int(x['cases_after'])for x in group)/sum(float(x['py_after'])for x in group),j['rate'])
v={r['test']:float(r['estimate']) for r in rows('D2_timing')}
close(v['post']-v['baseline'],v['main'])
close(sum(float(r['contribution_pct']) for r in rows('E2_attribution')),100)
assert sum(int(r['rooms'])for r in rows('E3_wards'))==58
assert len(rows('E3_months'))==12
for r in rows('E3_hours'):close(100*int(r['above'])/int(r['hours']),r['pct'])
assert len(rows('E4_comparisons'))==12
for r in rows('E4_comparisons'):
 assert float(r['t_low'])<=float(r['step_rr'])<=float(r['t_high'])
for r in rows('F3_tradeoffs'):
 close(float(r['dalys'])*float(r['threshold'])-float(r['incremental_cost']),r['net_monetary_benefit'])
v=rows('F2_local_variation')
assert sum(int(x['units'])for x in v)==24378 and sum(x['mixed']=='TRUE' for x in v)==93
assert len(rows('F2_flags'))==82
print('Verified trial denominators, campaign contrasts, ward-hours, claims intervals, costs and region counts.')
maps=rows('E1_decisions')
assert len(maps)==828
time=collections.defaultdict(dict)
colors={}
for r in maps:
 dt=r['date'].replace('-','')
 raw=gzip.decompress(Path('data/maps/'+dt+r['issue']+'.gz').read_bytes())
 assert hashlib.sha256(raw).hexdigest()==r['sha256']
 for period in json.loads(raw)['product']['periods']:
  for unit in period['timelaps']['domain_ids']:
   if len(unit['domain_id'])>2:continue
   heat=[int(i['phenomenon_max_color_id']) for i in unit['phenomenon_items'] if str(i['phenomenon_id'])=='6']
   if len(heat)==1:colors[r['date'],r['clock'],unit['domain_id'].zfill(2),period['echeance']]=heat[0]
 time[r['date']][r['clock']]=datetime.fromisoformat(r['updated'])
assert len(time)==276 and all(v['04']<=v['prior']<v['14'] for v in time.values())
fc=rows('E1_forecasts')
assert len(fc)==24
for x in fc:
 raw=gzip.decompress(Path('data/gfs'+x['year']+'_'+x['block']+'.gz').read_bytes())
 assert hashlib.sha256(raw).hexdigest()==x['sha256']
centres=rows('E1_centres')
assert len(centres)==96
for j in range(0,96,12):
 assert hashlib.sha256(Path('data/weather'+str(j)+'.json').read_bytes()).hexdigest()==centres[j]['sha256']
cols=['fmax','fmin','mx','mn']
forecasts=collections.defaultdict(dict)
for i in csv.DictReader(open('data/forecast.csv')):
 if i['hours']=='24':forecasts[i['date'],i['dep']][int(i['lead'])]=[float(i['maximum']),float(i['minimum'])]
def features(day,dep):
 h=forecasts[day,dep]
 assert len(h)==3
 return h[1]+[sum(v[k] for v in h.values())/3 for k in (0,1)]

d={(i['dep'],date.fromisoformat(i['date'])):int(float(i['n'])) for i in csv.DictReader(open('data/outcomes.csv'))}
eligible={(i['dep'],i['date']):i for i in csv.DictReader(open('data/eligible.csv'))}
pairs=rows('E1_pairs')
assert len(pairs)==len({(r['dep_a'],r['date']) for r in pairs})
diffs=[]
for r in pairs:
 assert float(r['gap'])<=2 and r['dep_a']!=r['dep_b']
 v=[]
 close(max(abs(a-b)for a,b in zip(features(r['date'],r['dep_a']),features(r['date'],r['dep_b']))),r['gap'])
 for k in ('a','b'):
  dep=r['dep_'+k];day=date.fromisoformat(r['date']);i=eligible[dep,r['date']]
  for clock in ('prior','14'):
   for period in ('J','J1'):assert colors[r['date'],clock,dep,period]==int(i[clock+'_'+period])
  assert i['prior_J1']=='2' and i['prior_J'] in ['1','2'] and i['caution']==r['caution']
  assert (int(i['14_J1'])>=3)==(k=='a')
  events=sum(d[dep,day+timedelta(days=j)]for j in range(1,8))
  close(events,r['deaths_'+k])
  v.append(100000*events/int(r['population_'+k]))
 diffs.append(v[0]-v[1]);close(diffs[-1],r['outcome'])
main=rows('E1_contrasts')[0]
close(statistics.mean(diffs),main['delta'])
assert len(rows('M1_support'))==3
print('Verified all decision times, source hashes and seven-day mortality differences in',len(diffs),'pairs.')
front=rows('F4_priority')
assert len(front)==144
for yr in range(2015,2019):
 villages={x['village']:int(x['target_spray']) for x in csv.DictReader(open(f'data/{yr}_IRS_Illovo.csv'))}
 for r in front:
  if int(r['round'])==yr:
   assert sum(villages[v] for v in r['villages'].split('|') if v)==int(r['used'])<=int(r['capacity'])
   assert all(0<=float(r[k])<=1 for k in ['case_share','mean_reach'])
print('Recounted all 144 village allocations against annual campaign targets.')
# Independent 0/1 dynamic programme, using only the two source files per round.
lookup={v:k for k,values in {
'Factory':['Mess','Mess (Riverside)','Bonksville','Bonks Ville','B Compound'],
'Mangulenje':['Mlambe','Mlambe Seniors','Mangulenje Senior','Paxman'],
'Lengwe':['Sande Ranch'],'Mwanza':['Old School','Old School (Mechanical Pool)'],
'Alumenda':['Alumenda Seniors'],'Nkombedzi':['Post Office','D Compound']}.items() for v in values}
for yr in range(2015,2019):
 villages=list(csv.DictReader(open(f'data/{yr}_IRS_Illovo.csv')))
 start=min(date.fromisoformat(v['date_start']) for v in villages)
 sizes=collections.Counter()
 for v in villages:
  v['site']=lookup.get(v['village'],v['village'])
  sizes[v['site']]+=int(v['target_spray'])
 assert len(sizes)==7
 for h in (6,12):
  burden=collections.Counter()
  for row in csv.DictReader(open('data/Malaria_reformatted_14-18.csv')):
   day=datetime.strptime(row['date'],'%d/%m/%Y')
   if 0<(start.year-day.year)*12+start.month-day.month<=h:
    burden[row['village']]+=int(row['cases_on'])
  assert set(burden)==set(sizes)
  for r in front:
   if int(r['round'])!=yr or int(r['months'])!=h:continue
   key='date_end' if r['window']=='end30' else 'date_start'
   early=[v for v in villages if (date.fromisoformat(v[key])-start).days<int(r['window'][-2:])]
   cap=sum(int(v['target_spray']) for v in early)
   assert cap==int(r['capacity'])
   if not r['weight']:
    assert {v['village'] for v in early}==set(filter(None,r['villages'].split('|')))
    continue
   w=float(r['weight'])
   dp=[0.]*(cap+1)
   for v in villages:
    k=v['site'];n=int(v['target_spray'])
    gain=n/sizes[k]*((1-w)*burden[k]/sum(burden.values())+w/7)
    for i in range(cap,n-1,-1):dp[i]=max(dp[i],dp[i-n]+gain)
   close(dp[-1],w*float(r['mean_reach'])+(1-w)*float(r['case_share']))
print('Independent dynamic programming reproduced all 120 allocation optima.')
def records(key):
 return list(csv.DictReader(open('results/'+key+'.csv')))
sp=records('A3_cams')
assert len(sp)==98 and len(set(x['date'] for x in sp))==49
for r in records('A3_validation'):
 a=[float(x['cams'])-float(x['mean']) for x in sp if x['offset_hours']==r['offset_hours'] and r['table']==x['table']]
 close(statistics.mean(a),r['bias']);close(statistics.mean(map(abs,a)),r['mae'])
for r in records('A3_sources'):
 assert hashlib.sha256((Path('data')/r['url'].split('/')[-1]).read_bytes()).hexdigest()==r['sha256']
assert sum(int(r['days']) for r in records('A3_sources'))==len(records('A3_monitor'))
for q in ['0.85','0.9','0.95']:
 a=[r for r in records('C1_C4_france') if r['q']==q and r['common']=='TRUE']
 assert len(a)==3 and len(set((x['areas'],x['events'],x['rows']) for x in a))==1
assert min(int(x['days']) for x in records('C2_overlap') if x['percentile']=='0.9')==13
assert sum(int(x['pairs']) for x in records('../..'+'/cohorts/results/B4_missing_strata'))==2140
assert all(float(x['lower'])<=float(x['upper'])<=1 for x in records('B1_bounds'))
assert sum(int(x['scheduled']) for x in records('E1_accuracy'))==3*len(list(csv.DictReader(open('data/eligible.csv'))))
print('Checked pollution archives, daily errors, common spell samples, monitor support, cohort denominators and forecast coverage.')
assert sum(int(x['days']) for x in records('A3_rank'))==869
assert sum(int(x['valid']) for x in records('E1_all_forecasts'))==4152
assert all(int(x['concentrations'])==0 for x in records('A3_sources'))

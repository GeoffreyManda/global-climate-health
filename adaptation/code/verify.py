"""Re-derive public-data counts without using the R implementation."""
import csv, json, hashlib, collections as co, datetime as dt, math
from pathlib import Path
assert __debug__, 'Run with assertions enabled'
def rows(f):
 with open(f,encoding='utf-8-sig',newline='') as h:yield from csv.DictReader(h)
def out(stub):return list(rows('results/'+stub+'.csv'))
def wb(code):return json.load(open('data/'+code+'.json'))[1]
for n,v in json.load(open('data/sources.json')).items():
 assert hashlib.sha256(Path('data',n).read_bytes()).hexdigest()==v['sha256']
events=co.defaultdict(list)
for f in Path('data').glob('iem*.csv'):
 for r in rows(f):
  events[tuple(r[k] for k in ('vtec_year','wfo','phenomena','significance','eventid'))].append((r['utc_prodissue'],r['utc_issue']))
for r in out('E1_lead_times'):
 pairs=[min(v) for k,v in events.items() if k[0]==r['vtec_year'] and k[2]==r['phenomena']]
 assert len(pairs)==int(r['events'])
 assert sum((dt.datetime.fromisoformat(b)-dt.datetime.fromisoformat(a)).total_seconds()<3600*int(r['hours']) for a,b in pairs)==int(r['below'])
p=list(rows('data/action_plans.csv'))
assert co.Counter(r['country'] for r in p)=={r['country']:int(r['records']) for r in out('E2_registry')}
assert sum('occupational' in r['landscapes'].lower() for r in p)==sum(int(r['occupational_tag']) for r in out('E2_metadata_tags'))
assert sum(int(r['inventory_rows']) for r in out('E3_inventory'))==98745
assert all(int(r['all_records'])==sum(int(r[k]) for k in ['invalid_or_missing','shared_coordinate_rows','unique_coordinate_rows']) for r in out('E3_geolocation_audit'))
sl=co.defaultdict(list)
for r in rows('data/injuries.csv'):
 if r['sex']=='SEX_T' and r['classif1']=='MIG_STATUS_TOTAL' and r['obs_value']:sl[r['ref_area'],r['time']].append(r)
valid=[]
for (loc,y),a in sl.items():
 b=sl.get((loc,'2023'),[])
 if y=='2019' and len(a)==len(b)==1 and all(a[0][n]==b[0][n] for n in ('source','note_indicator','note_source')):valid.append(loc)
assert set(valid)=={r['ref_area'] for r in out('E4_same_source_nonfatal')}
exp=co.defaultdict(set)
for r in rows('data/cmip6.csv'):
 if r['table_id']=='day' and r['variable_id']=='tas':exp[r['source_id'],r['grid_label']].add(r['experiment_id'])
for f,ex in [('f1',{'historical','hist-nat'}),('f2',{'historical','ssp245','ssp370'})]:
 assert {k for k,v in exp.items() if ex<=v}=={(r['source_id'],r['grid_label']) for r in out('F1_F2_CMIP6_models') if r[f]=='TRUE' and r['table_id']=='day'}
economies={r['id'] for r in wb('economies') if r['region']['value']!='Aggregates'}
assert economies=={r['iso'] for r in out('F2_F3_economies_2023')}
for r in out('F2_required_decline_2023_2030'):
 for var,k,target in [('SH.DYN.NMRT','annual_neonatal_reduction',12),('SH.DYN.MORT','annual_under5_reduction',25)]:
  assert math.isclose(float(r[var])*(1-float(r[k]))**7,min(target,float(r[var])))
cost={r['countryiso3code']:r['value'] for r in wb('SH.XPD.GHED.PC.CD')}
for r in out('F3_financing_scenarios'):assert math.isclose(float(r['per_person_usd']),float(r['share'])*cost[r['iso']])
assert sum(int(r['economies']) for r in out('F4_public_finance_2023'))==sum(cost.get(k)!=None for k in economies)
print('Passed cross-language consistency checks for E1–E4 and F1–F4 public source summaries.')

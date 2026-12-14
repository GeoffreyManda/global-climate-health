"""Public-source reconstruction checks. Does not read synthetic test outputs."""
from pathlib import Path
import csv, hashlib, json, statistics, math, collections, itertools
assert __debug__
def rows(f,sep=','):
 with open(f,encoding='utf-8-sig',newline='')as h:return list(csv.DictReader(h,delimiter=sep))
def out(name):return rows('results/empirical/'+name+'.csv')
for k,v in json.loads(Path('data/empirical_sources.json').read_text()).items():
 assert hashlib.sha256(Path('data',k).read_bytes()).hexdigest()==v['sha256']
c=rows('data/eu_countries.csv',';')
a,b=[{r['country']:r for r in rows('data/af_table_countries_hws'+str(i)+'.csv') if r['year']=='period2'}for i in [0,1]]
assert set(a)==set(b)=={r['countryname'].replace('United Kingdom','UK')for r in c}
def mean(z,k):return statistics.mean(float(t[k]) for t in z.values())
for r in out('E2_reconciliation'):
 assert math.isclose(mean(a,'AN')-mean(b,'AN'),float(r['mean_avoided']))
 assert math.isclose(100*(1-mean(b,'AF')/mean(a,'AF')),float(r['HAF_reduction_pct']))
 assert math.isclose(-statistics.mean(float(t['ANdiff']) for t in c),float(r['metadata_avoided']))
for r in out('F3_normalised_ceiling'):
 k=r['country']
 assert math.isclose(float(a[k]['AN'])-float(b[k]['AN']),float(r['break_even_per_person_per_100k_value']))
def gini(d):
 x=sorted(float(r['AN'])for r in d.values());n=len(x)
 return sum((2*i-n-1)*v for i,v in enumerate(x,1))/(n*sum(x))
r=next(r for r in out('F4_country_dispersion') if r['metric']=='gini' and r['weights']=='equal_country')
assert math.isclose(float(r['difference']),gini(b)-gini(a))
for r in out('F1_F2_area_days'):
 raw=rows('../results/climate_'+r['frequency']+'_'+r['experiment']+'.csv')
 lo,hi=map(int,r['period'].split('-'))
 v=[float(y['fraction_globe_above_30C'])for y in raw if lo<=int(y['year'])<=hi]
 wt=([1]*365 if r['frequency']=='day' else [31,28,31,30,31,30,31,31,30,31,30,31])*(hi-lo+1)
 assert len(v)==len(wt)
 assert math.isclose(sum(t*w for t,w in zip(v,wt))/(hi-lo+1),float(r['eq_days']))
for tag in ['HT','EH']:
 records=rows('data/iem_2023_'+tag+'.csv')
 grouped=collections.defaultdict(list)
 for r in records:grouped[(r['wfo'],r['eventid'],r['ugc'][:2])].append(r['utc_issue'][:10])
 starts={(k[-1],min(v))for k,v in grouped.items()}
 assert all(int(r['starts'])==len(starts) for r in out('E1_station_dates') if r['phenomena']==tag)
geo=out('E3_facility_station')
for x in [r for r in geo if r['radius_km']=='25']:
 st=[y for y in out('E3_station_clusters')if y['Country']==x['Country']]
 assert sum(int(y['sites'])for y in st)==int(x['matched'])
 assert sum(int(y['sites'])for y in st if int(y['days35'])>=30)==int(x['at_least_30_days35'])
for r in out('E4_ecological_sensitivity'):
 st=[y for y in out('E4_area_overlap')if int(y['stations'])>=int(r['minimum_stations'])]
 assert len(st)==int(r['areas'])
 assert math.isclose(statistics.median(float(y['obs_value'])for y in st),float(r['median_nonfatal_rate']))
print('Verified source hashes, E1–E4 linkages and aggregate F1–F4 contrasts.')

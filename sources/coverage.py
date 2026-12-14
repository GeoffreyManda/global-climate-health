"""Global screening frame. Country-year estimates support calibration only."""
import csv,json,collections,itertools
from pathlib import Path
src=Path('sources')
out=Path('results')
def write(name,rows):
 with (out/name).open('w',newline='') as f:
  w=csv.DictWriter(f,fieldnames=rows[0]);w.writeheader();w.writerows(rows)
countries={};codes={}
for i in csv.DictReader(open(src/'countries.csv')):
 k=i['ISO3166-1-Alpha-3']
 countries[k]=[i['CLDR display name'] or i['official_name_en'],i['Region Name'],i['Sub-region Name']]
 for z in i['FIPS'].split(','):
  if len(z)==2:codes[z]=k
codes.update(dict(RI='SRB',KV='XKX',JN='SJM',SV='SJM',JQ='UMI',LQ='UMI',MQ='UMI',WQ='UMI',EU='ATF',JU='ATF',TE='ATF'))
countries['XKX']=['Kosovo','Europe','Southern Europe']
assert len(countries)==250
def wb(name):
 header,rows=json.load(open(src/(name+'.json')))
 assert int(header['pages'])==1 and len(rows)==int(header['total'])
 return rows
wbids={r['id']for r in wb('wb') if r['region']['id']!='NA'}
panel=collections.defaultdict(dict)
for var in ['neo','birth','population']:
 for r in wb(var):
  a=r['countryiso3code'];yr=int(r['date'])
  if a in countries and a in wbids and yr>=1990:
   panel[a,yr][var]=r['value']
def record(a,yr,r):
 rate=r.get('birth');pop=r.get('population')
 return dict(iso3=a,year=yr,neonatal_rate_per_1000=r.get('neo'),crude_birth_rate_per_1000=rate,population=pop,approx_births=round(rate*pop/1000) if rate!=None and pop!=None else None)
write('benchmark_country_year.csv',[record(a,yr,r) for (a,yr),r in sorted(panel.items())])
stats=collections.Counter()
for r in csv.DictReader(open(out/'station_coverage.csv')):
 key=codes.get(r['cc'])
 if not key:print('Unmatched',r);continue
 stats[key,r['field']]+=int(r['locations'])
rows=[]
for a,(name,region,subregion) in sorted(countries.items()):
 yrs=[y for (i,y),r in panel.items() if i==a and r.get('neo')!=None]
 rows.append(dict(iso3=a,name=name,region=region,subregion=subregion,wb_economy=int(a in wbids),neo_years=len(yrs),neo_last=max(yrs,default=None),tmax_stations_2023=stats[a,'TMAX'],tmin_stations_2023=stats[a,'TMIN']))
write('screening_frame.csv',rows)
print('Units, with neonatal estimates, with Tmax locations, with Tmin locations:',len(rows),*[sum(bool(r[k])for r in rows)for k in ['neo_years','tmax_stations_2023','tmin_stations_2023']])

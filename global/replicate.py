"""Re-estimate slopes using alternating projection, without fixest."""
import csv,collections,math
from pathlib import Path
def read(n):
 with open('results/'+n+'.csv') as f:return list(csv.DictReader(f))
panel=read('nutrition_panel')
stat={(r['iso3'],r['yr']):r['t'] for r in read('D3_annual')}
def calc(data):
 vals=[[float(r[k]) for k in ('anom','share')] for r in data]
 groups=[]
 for key in ('iso3','yr'):
  g=collections.defaultdict(list)
  for j,r in enumerate(data):g[r[key]].append(j)
  groups.append(g)
 for _ in range(500):
  err=0
  for g in groups:
   for idx in g.values():
    for k in (0,1):
     v=sum(vals[j][k] for j in idx)/len(idx);err=max(err,abs(v))
     for j in idx:vals[j][k]-=v
  if err<1e-10:break
 assert err<1e-10
 return sum(a*b for a,b in vals)/sum(a*a for a,b in vals)
y=[r for r in panel if r['share'] not in ('','NA','NaN')]
cnt=collections.Counter(r["iso3"] for r in y)
y=[r for r in y if cnt[r["iso3"]]>1]
out=[]
for k in ('grid_all','grid_common','grid_no_station'):
 data=[r for r in y if k=='grid_all' or bool(stat[r['iso3'],r['yr']])==(k=='grid_common')]
 first=calc(data)
 target=next(r for r in read('D3_checks') if r['outcome']=='share' and r['test']==k)
 assert abs(first-float(target['estimate']))<1e-8
 for key in ('region','yr','iso3'):
  for value in sorted({r[key] for r in data}):
   u=[r for r in data if r[key]!=value]
   out.append([k,key,value,len(u),calc(u)])
with open('results/D3_omissions.csv','w') as f:
 w=csv.writer(f);w.writerow(['sample','omitted_unit','omitted','n','estimate']);w.writerows(out)
countries=collections.defaultdict(set)
for r in y:countries[r['region'],int(bool(stat[r['iso3'],r['yr']]))].add(r['iso3'])
with open('results/D3_coverage.csv','w') as f:
 w=csv.writer(f);w.writerow(['region','balanced','excluded'])
 for reg in sorted({i['region'] for i in y}):w.writerow([reg,len(countries[reg,1]),len(countries[reg,0])])
print('Replicated three gridded coefficients and',len(out),'omission analyses.')

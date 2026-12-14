import csv,collections
from pathlib import Path
src=collections.defaultdict(dict)
for r in csv.DictReader(open('results/F2_age.csv')):
 if r['scope']=='tot' and r['sc']=='clim':src[int(r['yr']),int(r['ssp']),r['adapt']][r['agegroup']]=r
out=[]
for k,v in sorted(src.items()):
 base=src[k[0],k[1],'0%']
 assert len(v)==6 and abs(sum(float(x['n']) for a,x in v.items() if a!='all')-float(v['all']['n']))<1e-5
 for band in sorted(v):
  x=v[band];n=float(x['n']);rate=float(x['rate'])
  out.append([*k,band,n,rate,rate-float(v['20-44']['rate']),float(base[band]['rate'])-rate,float(base[band]['n'])-n])
assert len(out)==288
with open('results/F4_age.csv','w') as f:
 w=csv.writer(f);w.writerow(['year','ssp','adapt','age','annual_net','rate_per_100k','rate_minus_age20_44','rate_reduction_vs_zero','count_reduction_vs_zero']);w.writerows(out)

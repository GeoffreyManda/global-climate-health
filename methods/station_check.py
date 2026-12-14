"""Recount raw NOAA observations independently and quantify month completeness sensitivity."""
import gzip,collections,csv,statistics
from pathlib import Path
C=collections.defaultdict(lambda:[0]*12)
S=collections.defaultdict(lambda:[0]*12)
with gzip.open('sources/2023.csv.gz','rb') as f:
 for line in f:
  if line[21:25] not in [b'TMAX',b'TMIN']:continue
  a,b,c,d,e,q,*rest=line.split(b',')
  if q or d==b'-9999':continue
  i=int(b[4:6])-1
  C[a,c][i]+=1
  S[a,c][i]+=int(d)
out=Path('results')
expected={(x['id'].encode(),x['field'].encode()):float(x['t']) for x in csv.DictReader(open(out/'stations_2023.csv'))}
eligible={k for k,t in C.items() if min(t)>=25}
assert eligible==set(expected), (len(eligible),len(expected),list(eligible-set(expected))[:3])
for k in eligible:
 assert abs(expected[k]-statistics.mean(a/b/10 for a,b in zip(S[k],C[k])))<1e-6
with open(out/'station_completeness.csv','w')as f:
 w=csv.writer(f);w.writerow(['field','min_days_per_month','min_months','stations','network_prefixes'])
 for var in [b'TMIN',b'TMAX']:
  for days,months in [(1,1),(15,9),(20,12),(25,12),(28,12)]:
   keys=[a for (a,b),t in C.items() if var==b and sum(i>=days for i in t)>=months]
   w.writerow([var.decode(),days,months,len(keys),len(set(k[:2]for k in keys))])
print('Checked',len(eligible),'station series against daily records')

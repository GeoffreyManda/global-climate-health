import json,csv,subprocess,hashlib,time,collections
from urllib.parse import urlencode
from pathlib import Path
depts=[str(i).zfill(2) for i in range(1,96) if i!=20]+['2A','2B']
people=collections.defaultdict(list)
for r in json.load(open('data/communes.json')):
 if r.get('codeDepartement') in depts and r.get('population',0)>0:
  people[r['codeDepartement']].append((r['population'],*r['centre']['coordinates']))
pop={}
for d in depts:
 p=people[d];n=sum(i[0] for i in p)
 pop[d]=[n,round(sum(i[0]*i[2] for i in p)/n,3),round(sum(i[0]*i[1] for i in p)/n,3)]
print(sum(v[0] for v in pop.values()),pop['75'],flush=True)
with open('data/temperature.csv','w') as f,open('results/E1_centres.csv','w') as g:
 w=csv.writer(f);w.writerow(['dep','date','high','low'])
 m=csv.writer(g);m.writerow(['dep','population','latitude','longitude','grid_lat','grid_lon','url','sha256'])
 for j in range(0,len(depts),12):
  ds=depts[j:j+12]
  url='https://archive-api.open-meteo.com/v1/archive?'+urlencode(dict(latitude=','.join(str(pop[i][1]) for i in ds),longitude=','.join(str(pop[i][2]) for i in ds),start_date='2023-05-01',end_date='2025-09-30',daily='temperature_2m_max,temperature_2m_min',models='era5',timezone='Europe/Paris',elevation=','.join(['nan']*len(ds))))
  p=Path('data')/f'weather{j}.json'
  if not p.exists():
   for _ in range(6):
    r=subprocess.run(['curl','-LsS','--max-time','90',url],capture_output=True)
    if r.stdout.startswith(b'['):
     p.write_bytes(r.stdout);break
    print(r.stdout[:100],flush=True);time.sleep(62)
  a=json.load(open(p));assert len(a)==len(ds)
  for d,t in zip(ds,a):
   m.writerow([d,*pop[d],t['latitude'],t['longitude'],url,hashlib.sha256(p.read_bytes()).hexdigest()])
   v=t['daily']
   for row in zip(v['time'],v['temperature_2m_max'],v['temperature_2m_min']):
    assert None not in row
    w.writerow([d,*row])
  g.flush()

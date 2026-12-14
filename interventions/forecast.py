from pathlib import Path
import csv,json,hashlib,time,subprocess,gzip
from urllib.parse import urlencode
from datetime import datetime,timedelta
from collections import defaultdict
centres=list(csv.DictReader(open('results/E1_centres.csv')))
assert len(centres)==96
with open('data/forecast.csv','w') as f,open('results/E1_forecasts.csv','w') as g:
 w=csv.writer(f);w.writerow(['dep','date','lead','hours','maximum','minimum'])
 m=csv.writer(g);m.writerow(['year','block','url','sha256','missing_hours'])
 for year in (2023,2024,2025):
  for j in range(0,96,12):
   c=centres[j:j+12]
   u='https://previous-runs-api.open-meteo.com/v1/forecast?'+urlencode(dict(latitude=','.join(i['latitude'] for i in c),longitude=','.join(i['longitude'] for i in c),start_date=f'{year}-06-01',end_date=f'{year}-09-03',hourly=','.join('temperature_2m_previous_day'+str(k) for k in (2,3,4)),models='gfs_global',timezone='GMT'))
   p=Path(f'data/gfs{year}_{j}.gz')
   if not p.exists():
    for _ in range(10):
     r=subprocess.run(['curl','-LsS','--max-time','90',u],capture_output=True)
     if r.stdout.startswith(b'['):
      p.write_bytes(gzip.compress(r.stdout));break
     print(year,j,r.stdout[:120],flush=True);time.sleep(62)
   raw=gzip.decompress(p.read_bytes());a=json.loads(raw);assert len(a)==len(c)
   gaps=0
   for centre,t in zip(c,a):
    h=t['hourly']
    for k in (2,3,4):
     group=defaultdict(list)
     for dt,temp in zip(h['time'],h['temperature_2m_previous_day'+str(k)]):
      date=(datetime.fromisoformat(dt)+timedelta(hours=2)-timedelta(days=k-1)).date()
      if date.month not in (6,7,8):continue
      if temp is None:gaps+=1;continue
      group[str(date)].append(temp)
     for day,v in group.items():w.writerow([centre['dep'],day,k-1,len(v),max(v),min(v)])
   m.writerow([year,j,u,hashlib.sha256(raw).hexdigest(),gaps]);g.flush();f.flush()

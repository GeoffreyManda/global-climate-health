"""Recompute exposure timestamps and pilot eligibility independently from the raw weather."""
from zoneinfo import ZoneInfo
from datetime import datetime,timedelta,timezone,date
from collections import defaultdict
import csv,json,math
from pathlib import Path
w=json.loads(Path('data/weather.json').read_text())['hourly']
blocks=defaultdict(list)
tz=ZoneInfo('America/Chicago')
for stamp,v in zip(w['time'],w['temperature_2m'],strict=True):
 t=datetime.fromisoformat(stamp).replace(tzinfo=timezone.utc).astimezone(tz)
 blocks[(t-timedelta(hours=6)).date()].append((t.hour,v))
pairs={}
for r in csv.DictReader(open('results/C_hourly_pairs.csv')):
 d=date.fromisoformat(r['start']);b=blocks[d]
 dd=max(v for h,v in b if 6<=h<18);nn=min(v for h,v in b if h<6 or h>=18)
 assert dd==float(r['day']) and nn==float(r['night'])
 pairs[d]=dd
v=sorted(t for d,t in pairs.items() if 1991<=d.year<=2020)
cut=v[math.ceil(.95*len(v))-1]
days=list(csv.DictReader(open('results/C_daily.csv')))
assert sum(int(r['death']) for r in days)==590252
dates=[date.fromisoformat(r['date']) for r in days]
assert len(dates)==5114
hot=sum(pairs[d]>cut for d in dates[:-9])
assert hot==int(next(csv.DictReader(open('results/C1_pilot.csv')))['events'])
spells=sum(pairs[d-timedelta(days=1)]<=cut and all(pairs[d+timedelta(days=k)]>cut for k in range(3)) for d in dates[:-90])
assert spells==int(next(csv.DictReader(open('results/C4_pilot.csv')))['events'])
print('C1 and C4 verified',len(pairs),hot,spells)
r=list(csv.DictReader(open('results/D3_screen.csv')))
assert len(r)==len(set(a['package'] for a in r)) and all(a['status']=='screened' for a in r)
print('D3 releases',len(r))
for k in ['rows','candidate_rows','markets','market_currency_months','at_least_four_categories']:
 print(k,sum(int(z[k]) for z in r))

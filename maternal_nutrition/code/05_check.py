"""Reconstruct calendar linkage independently of the R script."""
import datetime as dt, json, csv, zoneinfo, math
from collections import defaultdict, Counter
tz=zoneinfo.ZoneInfo("America/Sao_Paulo")
raw=json.load(open('data/sp_utc.json'))['hourly']
nights=defaultdict(list)
for t,temp in zip(raw['time'],raw['temperature_2m'],strict=True):
 z=dt.datetime.fromisoformat(t).replace(tzinfo=dt.timezone.utc).astimezone(tz)
 if z.hour>=18 or z.hour<6:
  k=z.date()-dt.timedelta(days=int(z.hour<6))
  nights[k].append(temp)
ref=sorted(min(v) for k,v in nights.items() if 1991<=k.year<=2020)
cut=ref[math.ceil(.95*len(ref))-1]
check={dt.date.fromisoformat(r['origin']):int(r['count42']) for r in csv.DictReader(open('results/A2_sp_nights.csv')) if r['count42']}
count=Counter();days=set()
for r in csv.DictReader(open('data/sinasc_sp.csv')):
 if r['GRAVIDEZ']!='1' or not r['SEMAGESTAC'] or not r['IDADEMAE']:continue
 g=int(r['SEMAGESTAC'])
 if not 28<=g<=45 or not 10<=int(r['IDADEMAE'])<=55:continue
 b=dt.datetime.strptime(r['DTNASC'],'%d%m%Y').date()
 o=b-dt.timedelta(days=g*7+3)
 if (o+dt.timedelta(days=189)).year!=2022 or (o+dt.timedelta(days=328)).year!=2022:continue
 days.add(o)
 count[g<37]+=1
for d in days:assert check[d]==sum(min(nights[d+dt.timedelta(days=j)])>cut for j in range(154,196))
a=next(csv.DictReader(open('results/A2_conditional_livebirth_pilot.csv')))
assert a['dating']=='midweek' and int(a['singletons'])==sum(count.values()) and int(a['preterm'])==count[True] and int(a['origin_days'])==len(days)
print('Independent linkage verified',sum(count.values()),count[True],len(days),cut)

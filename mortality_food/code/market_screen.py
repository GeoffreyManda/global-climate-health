"""Global screen. Retain release identifiers, file hashes and aggregate eligibility only."""
import csv, subprocess, hashlib, json, concurrent.futures, io, collections, pathlib, sys, math
from urllib.parse import urlparse
P=pathlib.Path
url='https://data.humdata.org/api/3/action/package_search?q=organization%3Awfp%20AND%20name%3Awfp-food-prices-for-*&rows=500'
def fetch(link):
 assert urlparse(link).hostname=='data.humdata.org'
 return subprocess.check_output(['curl','-fsSL','--max-time','90','--retry','1',link])
idx=P('data/WFP_manifest.csv')
if not idx.exists():
 x=json.loads(fetch(url))['result']
 assert len(x['results'])==x['count']
 with idx.open('w') as f:
  w=csv.writer(f);w.writerow(['slug','release','url','bytes'])
  for item in sorted(x['results'],key=lambda x:x['name']):
   candidates=[r for r in item['resources'] if r['format'].upper()=='CSV' and 'food_prices' in r['url']]
   r=candidates[0] if len(candidates)==1 else {}
   w.writerow([item['name'],r.get('last_modified'),r.get('url'),r.get('size')])
def measure(m):
 key=m['slug']
 if not m['url']:return [key,'ambiguous or missing file']
 try:
  b=fetch(m['url'])
  if m['bytes'] and len(b)!=int(m['bytes']):return [key,'release size changed']
  r=csv.DictReader(io.StringIO(b.decode('utf-8-sig')))
  need=set('date market market_id latitude longitude category commodity_id unit priceflag pricetype currency price'.split())
  if not need.issubset(r.fieldnames):return [key,'schema mismatch']
  total=good=0;cells=collections.defaultdict(set);dates=set();markets=set()
  for a in r:
   if a['date'].startswith('#'):continue
   total+=1
   if a['priceflag'].lower()!='actual' or a['pricetype']!='Retail' or a['category'].lower() in ['non-food','miscellaneous food',''] or not all(a[x] for x in need):continue
   if a['market'].lower()=='national average':continue
   if not (math.isfinite(float(a['price'])) and float(a['price'])>0 and abs(float(a['latitude']))<=90 and abs(float(a['longitude']))<=180):continue
   good+=1; date=a['date'][:7]; dates.add(date);markets.add(a['market_id'])
   cells[a['market_id'],date,a['currency']].add(a['category'])
  return [key,'screened',hashlib.sha256(b).hexdigest(),total,good,len(markets),min(dates,default=''),max(dates,default=''),len(cells),sum(len(z)>=4 for z in cells.values())]
 except Exception as e:return [key,str(e)[:150]]
dest=P('results/D3_screen.csv')
prev={}
if dest.exists():
 for r in list(csv.reader(dest.open()))[1:]:
  if r[1]=='screened':prev[r[0]]=r
with concurrent.futures.ThreadPoolExecutor(5) as pool, dest.open('w') as f:
 w=csv.writer(f);w.writerow(['package','status','sha256','rows','candidate_rows','markets','from','through','market_currency_months','at_least_four_categories'])
 for r in pool.map(lambda m:prev.get(m['slug']) or measure(m),csv.DictReader(idx.open())):
  w.writerow(r+['']*(10-len(r)));f.flush()

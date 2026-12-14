"""Small public panel of locally observed staple prices. Linked by release hash to the 100-package screen."""
import csv, subprocess, hashlib, concurrent.futures, io, pathlib, gzip, math, re, collections
from urllib.parse import urlparse
P=pathlib.Path
manifest=list(csv.DictReader(open('data/WFP_manifest.csv')))
sha={r['package']:r['sha256'] for r in csv.DictReader(open('results/D3_screen.csv'))}
def one(m):
 key=m['slug']
 out=P('data/WFP')/(key+'.csv.gz')
 if out.exists():return [key,'ok']
 try:
  assert urlparse(m['url']).hostname=='data.humdata.org'
  b=subprocess.check_output(['curl','-fsSL','--max-time','90','--retry','1',m['url']])
  if hashlib.sha256(b).hexdigest()!=sha[key]:return [key,'release changed']
  d=csv.DictReader(io.StringIO(b.decode('utf-8-sig')))
  rows=[]
  for a in d:
   if not (a['priceflag'].lower()=='actual' and a['pricetype']=='Retail' and a['latitude'] and a['longitude'] and a['market_id'] and a['market'].lower()!='national average' and a['commodity_id'] and a['currency']):continue
   if not a['category'].lower() in ['cereals and tubers','pulses and nuts','vegetables and fruits','meat, fish and eggs','milk and dairy','vegetables','fruits']:continue
   if a['unit']!='KG' or not a['price'] or not float(a['price'])>0:continue
   if not (abs(float(a['latitude']))<=90 and abs(float(a['longitude']))<=180): continue
   rows.append([key,a['market_id'],a['date'][:7],a['latitude'],a['longitude'],a['category'],a['commodity'],a['commodity_id'],a['currency'],a['price']])
  with gzip.open(str(out)+'.part','wt') as f:
   w=csv.writer(f);w.writerow(['package','market','month','lat','lon','category','commodity','item','currency','price']);w.writerows(rows)
  P(str(out)+'.part').rename(out)
  return [key,'ok']
 except Exception as e:return[key,str(e)]
P('data/WFP').mkdir(exist_ok=True)
with concurrent.futures.ThreadPoolExecutor(5) as pool, open('results/D3_panel_fetch.csv','w') as f:
 w=csv.writer(f);w.writerow(['package','status'])
 for r in pool.map(one,manifest):w.writerow(r);f.flush()

if any(x['status']!='ok' for x in csv.DictReader(open('results/D3_panel_fetch.csv'))):raise RuntimeError('Incomplete frozen WFP screen')

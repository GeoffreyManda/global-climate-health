import json,csv,gzip,subprocess,datetime,hashlib,time,concurrent.futures
from pathlib import Path
root='https://files.data.gouv.fr/meteofrance/data/vigilance/metropole/'
tree=json.load(open('data/tree.json'))
maps=Path('data/maps');maps.mkdir(exist_ok=True)
tasks=[]
for y in ('2023','2024','2025'):
 for mo in ('06','07','08'):
  for day,files in sorted(tree[y][mo].items()):
   for clock in ('04','14'):
    available=sorted(k for k,v in files.items() if 'CDP_CARTE_EXTERNE.json' in v)
    low,high=('035000','043000') if clock=='04' else ('135000','143000')
    slots=[k for k in available if low<=k<high]
    if slots:tasks.append((y,mo,day,slots[0],clock))
    if clock=='14':
     updates=[k for k in available if '035000'<=k<'135000']
     if updates:tasks.append((y,mo,day,updates[-1],'prior'))
def get(t):
 y,mo,day,issue,clock=t;url=root+'/'.join(t[:4])+'/CDP_CARTE_EXTERNE.json'
 p=maps/(''.join(t[:4])+'.gz')
 if not p.exists():
  time.sleep(.15)
  r=subprocess.run(['curl','-fsSL','--max-time','35','--retry','2',url],capture_output=True)
  if r.returncode:return (t,None,[])
  json.loads(r.stdout);p.write_bytes(gzip.compress(r.stdout))
 raw=gzip.decompress(p.read_bytes());a=json.loads(raw)['product']
 date=f'{y}-{mo}-{day}'
 rows=[]
 for period in a['periods']:
  for unit in period['timelaps']['domain_ids']:
   dep=str(unit['domain_id']).zfill(2)
   if len(dep)!=2:continue
   v=[int(h['phenomenon_max_color_id']) for h in unit['phenomenon_items'] if str(h['phenomenon_id'])=='6']
   if len(v)==1:rows.append([date,clock,dep,period['echeance'],v[0]])
 return t,[date,clock,issue,a['update_time'],len(rows),url,hashlib.sha256(raw).hexdigest()],rows
with concurrent.futures.ThreadPoolExecutor(4) as ex,open('results/E1_decisions.csv','w') as f,open('data/decisions.csv','w') as g:
 w=csv.writer(f);w.writerow(['date','clock','issue','updated','rows','source','sha256']);v=csv.writer(g);v.writerow(['date','clock','dep','period','color'])
 for t,meta,rows in ex.map(get,tasks):
  if meta:w.writerow(meta);v.writerows(rows);f.flush()
  else:print('Missing',t,flush=True)
print(len(tasks))

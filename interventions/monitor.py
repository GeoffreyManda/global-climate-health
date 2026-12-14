import csv,json,hashlib,subprocess,io,zipfile,statistics,collections
from pathlib import Path
src='https://dados.mma.gov.br/api/3/action/package_show?id=ar-puro-monitorar'
m=Path('data/monitor.json')
if not m.exists():subprocess.run(['curl','-fsSL',src,'-o',str(m)],check=True)
out=[];manifest=[]
for year in (2022,2023,2024):
 url,=[x['url'] for x in json.loads(m.read_text())['result']['resources'] if str(year) in x['name']]
 p=Path('data')/url.split('/')[-1]
 if not p.exists():subprocess.run(['curl','-fsSL','--retry','3',url,'-o',str(p)],check=True)
 observations=collections.defaultdict(list);counts=collections.Counter()
 with zipfile.ZipFile(p) as z:
  name,=z.namelist()
  with z.open(name) as f:
   header=next(f).decode().strip().split(',')
   assert header[2:4]==['nu_iqar','nu_concentracao']
   for row in csv.reader(line.decode() for line in f if b'"3550308"' in line and b'"MP2,5"' in line):
    assert row[16]=='3550308' and row[9]=='MP2,5'
    counts['all']+=1
    counts['concentration']+=bool(row[3])
    if row[7]=='VA' and row[2]:
     observations[row[1][:10],row[10]].append(float(row[2]))
 daily=collections.defaultdict(list)
 for (day,site),values in observations.items():daily[day].append(statistics.median(values))
 out.extend([day,len(values),statistics.median(values)] for day,values in sorted(daily.items()))
 manifest.append([year,url,hashlib.sha256(p.read_bytes()).hexdigest(),counts['all'],counts['concentration'],len(daily)])
for name,head,rows in [('A3_monitor','date sites index',out),('A3_sources','year url sha256 rows concentrations days',manifest)]:
 with open('results/'+name+'.csv','w') as f:
  w=csv.writer(f);w.writerow(head.split());w.writerows(rows)

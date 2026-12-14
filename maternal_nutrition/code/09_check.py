"""Recount all primary risk sets without the R cohort code."""
from pathlib import Path
import struct,csv,subprocess,datetime as dt,collections,tempfile
def day(s):
 if not s:return None
 return dt.datetime.strptime(s.zfill(8),'%d%m%Y').date()
def delta(i):return dt.timedelta(days=i)
def dbf(y):
 with tempfile.TemporaryDirectory(dir='data') as t:
  path=Path(t)/'mort.dbf'
  subprocess.run(['Rscript','-e',f'read.dbc::dbc2dbf("data/DOFET{y}.ftp.dbc","{path}")'.replace('read.dbc::','.libPaths(c("data/library",.libPaths()));read.dbc::')],check=True,stdout=subprocess.DEVNULL)
  with path.open('rb') as f:
   h=f.read(32)
   count,off,width=struct.unpack_from('<IHH',h,4); idx=1;meta={}
   for _ in range((off-33)//32):
    v=f.read(32);name=v[:11].rstrip(b'\x00').decode('ascii'); n=v[16]
    meta[name]=slice(idx,idx+n); idx+=n
   f.seek(off)
   for _ in range(count):
    row=f.read(width)
    if row[meta['CODMUNRES']].strip()==b'355030':
     yield {k:row[meta[k]].strip().decode('latin1') for k in ['DTOBITO','SEMAGESTAC','GRAVIDEZ','IDADEMAE']}
def read(p):
 with open(p) as f: yield from csv.DictReader(f)
births=collections.Counter()
died=collections.Counter()
checks={key:[0,0,0,0] for key in ('A2','A3','A4')}
for yr in (22,23,24):
 code='' if yr==22 else str(2000+yr)
 for row in read(f'data/sim{code}_sp.csv'):
  b=day(row['DTNASC'])
  if b and dt.date(2022,1,1)<=b<=dt.date(2024,12,4): died[(day(row['DTOBITO'])-b).days]+=1
 for fetal,rows in ((0,read(f'data/sinasc{code}_sp.csv')),(1,dbf(yr))):
  for row in rows:
   end=day(row['DTOBITO'] if fetal else row['DTNASC'])
   if not fetal: births[end]+=1
   if row['GRAVIDEZ']!='1' or not row['IDADEMAE'] or not row['SEMAGESTAC'] or not 10<=int(row['IDADEMAE'])<=55:continue
   g=int(row['SEMAGESTAC'])
   origin=end-delta(7*g+3)
   if origin+delta(328)>dt.date(2024,12,31): continue
   for k,(start,last,first) in {'A2':(22,36,dt.date(2022,1,8)),'A3':(28,36,dt.date(2022,8,14)),'A4':(28,41,dt.date(2022,1,8))}.items():
    if not start<=g<=45 or origin+delta(7*start)<first:continue
    c=checks[k];c[0]+=1;c[1]+=min(g,last)-start+1 if k=='A4' else 1
    if g<=last:c[2+int(fetal==(k!='A4'))]+=1
a1=next(read('results/A1_calendar_cohort.csv'))
den=sum(n for b,n in births.items() if b<=dt.date(2024,12,4))-sum(died[i] for i in range(3))
assert (den,sum(died[i] for i in range(3,28)))==(int(a1['denominator']),int(a1['outcomes']))
print('A1',den,a1['outcomes'])
for k,c in checks.items():
 r=next(read('results/'+k+'_competing.csv'))
 actual=[int(r[j]) for j in ('pregnancies','denominator','outcomes','competing')]
 print(k,c,actual)
 assert c==actual

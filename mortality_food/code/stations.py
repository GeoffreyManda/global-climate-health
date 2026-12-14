"""Public monthly station observations only. See NOAA GHCN-M v4 file format."""
import tarfile,csv,gzip
with tarfile.open('data/ghcn.tar.gz') as f:
 items=f.getmembers()
 obs=next(i for i in items if i.name.endswith('.dat'))
 inv=next(i for i in items if i.name.endswith('.inv'))
 stations={s[:11]:(float(s[12:20]),float(s[21:30])) for s in map(bytes.decode,f.extractfile(inv))}
 with gzip.open('data/monthly.csv.gz','wt') as out:
  w=csv.writer(out);w.writerow(['station','lat','lon','yr','mo','temp'])
  for b in f.extractfile(obs):
   s=b.decode()
   yr=int(s[11:15])
   if not 1991<=yr<=2025: continue
   assert s[15:19]=='TAVG'
   for j in range(12):
    k=19+8*j
    v=int(s[k:k+5])
    if v!=-9999 and s[k+6]==' ':w.writerow([s[:11],*stations[s[:11]],yr,j+1,v/100])

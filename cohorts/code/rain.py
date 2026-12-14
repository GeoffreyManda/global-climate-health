from weather import *
# Approximate regional seats, in NPS region code order
points=[s[2:4] for s in sites]
file=data/'rain.json'
u='https://archive-api.open-meteo.com/v1/archive?'+urlencode(dict(latitude=','.join(str(p[0]) for p in points),longitude=','.join(str(p[1]) for p in points),start_date='2008-01-01',end_date='2018-12-31',daily='precipitation_sum',models='era5',timezone=",".join(s[4] for s in sites)))
if not file.exists():
 for j in range(10):
  a=subprocess.run(['curl','-LsS','--max-time','120',u],capture_output=True)
  if a.stdout.startswith(b'['):
   file.write_bytes(a.stdout);break
  print(a.stdout[:120],flush=True);time.sleep(65)
assert len(json.loads(file.read_bytes()))==9
Path('results/rain.txt').write_text(u+'\n'+hashlib.sha256(file.read_bytes()).hexdigest()+'\n')

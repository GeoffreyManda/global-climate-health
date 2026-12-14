from weather import *
# Approximate regional seats, in NPS region code order
points=[(-6.17,35.75),(-3.37,36.69),(-3.34,37.34),(-5.07,39.10),(-6.82,37.66),(-6.77,38.92),(-6.81,39.24),(-10,39.7),(-10.29,40.16),(-10.68,35.65),(-7.77,35.69),(-8.91,33.46),(-4.82,34.75),(-5.02,32.8),(-7.97,31.62),(-4.88,29.66),(-3.67,33.42),(-1.33,31.81),(-2.53,32.91),(-1.5,33.8),(-4.22,35.75),(-9.33,34.77),(-6.35,31.07),(-2.8,33.98),(-2.87,32.23),(-9.12,32.93),(-5.88,39.28),(-6.26,39.42),(-6.16,39.21),(-5.06,39.73),(-5.25,39.77)]
file=data/'regions.json'
u='https://archive-api.open-meteo.com/v1/archive?'+urlencode(dict(latitude=','.join(str(p[0]) for p in points),longitude=','.join(str(p[1]) for p in points),start_date='2018-01-01',end_date='2021-12-31',daily='temperature_2m_max',models='era5',timezone='Africa/Dar_es_Salaam'))
if not file.exists():
 for j in range(10):
  a=subprocess.run(['curl','-LsS','--max-time','120',u],capture_output=True)
  if a.stdout.startswith(b'['):
   file.write_bytes(a.stdout);break
  print(a.stdout[:120],flush=True);time.sleep(65)
assert len(json.loads(file.read_bytes()))==31
Path('results/regions.txt').write_text(u+'\n'+hashlib.sha256(file.read_bytes()).hexdigest()+'\n')

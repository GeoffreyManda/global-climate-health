from pathlib import Path
import math,csv,hashlib,json
def rows(f):
 with open('results/'+f+'.csv')as stream:return list(csv.DictReader(stream))
for r in rows('weather_sources'):
 p=Path(r['file'])
 assert hashlib.sha256(p.read_bytes()).hexdigest()==r['sha256']
 d=json.loads(p.read_bytes())['daily']
 assert len(set(d['time']))==10958 and all(map(math.isfinite,d['temperature_2m_max']))
for s in ('regions','rain'):
 assert hashlib.sha256(Path('data/'+s+'.json').read_bytes()).hexdigest()==Path('results/'+s+'.txt').read_text().splitlines()[1]
res={r['model']:r for r in rows('allres')}
for model,r in res.items():
 assert float(r['lo'])<float(r['estimate'])<float(r['hi'])
 vals=[float(i['beta']) for i in rows('omitted') if i['model']==model]
 k=len(vals)
 assert k==int(r['groups'])
 assert math.isclose(math.sqrt((k-1)/k*sum((x-sum(vals)/k)**2 for x in vals)),float(r['se']),abs_tol=1e-8)
 assert sum(int(i['rows']) for i in rows('counts') if i['model']==model)==int(r['n'])
assert sum(int(i['measured']) for i in rows('B1_flow') if i['site']!='Pakistan')==int(res['B1']['n'])==1486
assert sum(int(i['recovered']) for i in rows('B2_months'))==433
assert sum(int(i['n']) for i in rows('M3_centres'))==801
assert sum(int(i['reduced']) for i in rows('M3_centres'))==402
p={r['measure']:float(r['estimate']) for r in rows('B4_states')}
assert abs(sum(p[i] for i in ('neither','joint','onlychild','onlymother'))-100)<1e-8
assert abs(p['joint']-p['ow']*p['st']/100-p['excess'])<1e-8
assert int(rows('B4_support')[0]['dyads'])==int(rows('B4_flow')[-1]['n'])==2140
assert int(res['D1']['n'])==46256 and int(res['B3']['n'])==8542
print('Verified weather hashes, denominators, joint states, centre splits and jackknife SEs for',len(res),'models')

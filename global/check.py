import csv,math,collections
def read(n):
 with open('results/'+n+'.csv') as f:return list(csv.DictReader(f))
a=read('B1_agreement')
assert sum(int(x['paired']) for x in a)==67099 and sum(int(x['diff_gt_point1']) for x in a)==0
assert all(float(x['lower'])<=float(x['upper'])<=1 for x in read('B1_bounds'))
assert all(int(x['n'])==1486 for x in read('B1_weighted'))
weights=collections.Counter()
for r in read('area_weights'):weights[r['iso3']]+=float(r['wt'])
assert len(weights)==237 and all(abs(x-1)<1e-8 for x in weights.values())
y=read('nutrition_panel')
assert len({(i['iso3'],i['yr']) for i in y})==len(y)
m=read('nutrition_models')
assert len(m)==25
for r in m:
 if r['model']=='base':
  u=[i for i in y if i[r['outcome']] not in ('','NA','NaN')]
  while True:
   c=collections.Counter(i['iso3'] for i in u);d=collections.Counter(i['yr'] for i in u)
   v=[i for i in u if c[i['iso3']]>1 and d[i['yr']]>1]
   if len(v)==len(u):break
   u=v
  assert len(c)==int(r['areas']) and len(u)==int(r['n'])
for k in ('price','share'):
 d={r['test']:float(r['estimate']) for r in read('D3_checks') if r['outcome']==k}
 co=[float(r['difference']) for r in read('D3_differences') if r['outcome']==k]
 assert abs(co[0]-d['grid_no_station']+d['grid_common'])<1e-7
 assert abs(co[1]-d['station_common']+d['grid_common'])<1e-7
assert sum(int(x['locations']) for x in read('F1_attribution'))==732
assert len(read('F2_audit'))==204
city=read('F2_city_check')
assert len(city)==204 and all(int(r['cities'])==854 and abs(float(r['residual']))<.001 for r in city)
keys=lambda r:(r['yr'],r['ssp'],r['adapt'])
sums=collections.Counter()
rec=read('F2_reconstruction')
assert len(rec)==6120 and all(int(r['age_bands'])==5 for r in rec)
assert sum(r['flagged'].lower()=='true' for r in rec)==5
for r in rec:sums[keys(r)]+=float(r['age_sum'])
assert all(abs(sums[keys(r)]-float(r['eu']))<.001 for r in read('F2_audit'))
assert len(read('F2_age_check'))==5
print('Five published country totals disagree with age sums. All reconstructed age sums and city sums agree with European totals.')
assert all(int(r['models'])==19 for r in read('F2_spread'))
print('Verified WHO comparisons, geography, model samples, paired slope differences, 732 locations and 204 projection totals.')
trials=read('trial_trials')
assert len(trials)==258 and len({r['NCT'] for r in trials})==257
assert not any(r['intervention_hit']=='1' and r['endpoint_hit']=='1' for r in trials)
assert len(read('D3_omissions'))==338
age=read('F4_age')
assert len(age)==288 and all(float(r['rate_reduction_vs_zero'])==0 for r in age if r['adapt']=='0%')
print('Verified 257 unique registry records, 338 omitted-sample estimates and 288 age comparisons.')

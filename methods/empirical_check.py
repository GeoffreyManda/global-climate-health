"""Reconcile aggregate evidence across branches after the statistical scripts finish."""
import csv, subprocess,sys
def read(p):
 with open(p, encoding='utf-8-sig') as f:return list(csv.DictReader(f))
subprocess.run([sys.executable,'code/check.py'],cwd='cohorts',check=True)
m=read('maternal_nutrition/results/A_series_observed.csv')
assert len(m)==7 and all(float(x['low'])<=0<=float(x['high']) for x in m)
assert {x['study']:int(x['denominator']) for x in m}==dict(A1=372213,A2=310871,A3=247914,A4=3710555)
def mort(f):return read('mortality_food/results/'+f+'.csv')
assert len(mort('C2_linked'))==720
assert int(mort('C3_older_counts')[0]['days'])==814
assert sum(int(r['pairs']) for r in mort('D2_positivity'))==90
r=next(r for r in mort('D3_local_prices') if r['km']=='100' and r['h']=='0')
assert tuple(int(r[k])for k in ('observations','markets','packages'))==(117633,761,48)
r=mort('D4_gridded')[0]
assert int(r['linked'])==1064 and float(r['leave_one_min'])<0<float(r['leave_one_max'])
def policy(f):return read('adaptation/results/empirical/'+f+'.csv')
e=policy('E2_released_contrasts')
assert len(e)==14 and sum(int(i['cities']) for i in e)==102
assert abs(sum(float(i['avoided_per100k'])for i in e)/14-2.0245)<.001
assert sum(int(i['matched']) for i in policy('E3_facility_station') if i['radius_km']=='25')==308
reg=read('results/study_by_area.csv')
assert len(set((x['study'],x['iso3']) for x in reg))==6000
assert any(x['iso3']=='FRA' and x['study']=='C3' and 'three-city' in x['evidence'] for x in reg)
assert sum('study locality' in x['evidence'] for x in reg)==24
print('Cross-checked observed study denominators, intervals, policy contrasts and area assignments.')

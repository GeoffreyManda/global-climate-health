"""Reconcile source geography. A catalogue hit never certifies eligibility."""
import csv,collections,re,hashlib,json,statistics,math
from pathlib import Path
out=Path('results')
def rows(p):
 with open(p,encoding='utf-8-sig')as f:return list(csv.DictReader(f))
def write(name,items):
 with (out/name).open('w',newline='')as f:
  w=csv.DictWriter(f,fieldnames=items[0]);w.writeheader();w.writerows(items)
def sha(p):
 with open(p,'rb')as f:return hashlib.file_digest(f,'sha256').hexdigest()
for mf in ['manifest.csv','dhs_manifest.csv','registry_manifest.csv']:
 for r in rows('sources/'+mf):assert sha(Path('sources')/r['name'])==r['sha256']
places={r['iso3']:r for r in rows(out/'screening_frame.csv')}
names={r['name'].lower():k for k,r in places.items()}
names.update({'united states of america':'USA','united kingdom':'GBR','saint lucia':'LCA','congo':'COG',"cote d'ivoire":'CIV','democratic republic of the congo':'COD','guinea bissau':'GNB','sao tome and principe':'STP','zanzibar':'TZA'})
flags=collections.defaultdict(set)
def mark(code,studies,flag):
 if code in places:
  for study in studies.split():flags[code,study].add(flag)
names.update({'antigua and barbuda':'ATG','bosnia and herzegovina':'BIH','brunei darussalam':'BRN','czech republic':'CZE','hong kong sar':'HKG','micronesia (federated states of)':'FSM','occupied palestinian territory':'PSE','republic of korea':'KOR','republic of moldova':'MDA','reunion':'REU','saint kitts and nevis':'KNA','saint vincent and grenadines':'VCT','turkey':'TUR','turks and caicos islands':'TCA','virgin islands (usa)':'VIR','the gambia':'GMB','turkey (türkiye)':'TUR','united states':'USA'})
for r in rows(out/'registry_candidates.csv'):
 for loc in r['countries'].split('|'):
  if loc:mark(names[loc.lower()],r['study'],'trial search hit only')
for r in rows(out/'C2_ICD_screen.csv'):
 if int(r['I_chapter_rows']):
  c=r['country'].split(', ')[0] if r['country'].startswith('United Kingdom,') else r['country']
  mark(names[c.lower()],'C2','annual ICD chapter records only')
for r in rows(out/'D4_survey_candidates.csv'):mark(r['idno'][:3],'D4','survey catalogue hit only')
dh=rows(out/'DHS_survey_screen.csv')
for r in dh:
 a=r['iso']
 if r['gps_file']=='1':
  if r['birth_file']=='1' and r['neonatal_per_1000']:mark(a,'A1','DHS birth file and GPS listed with neonatal benchmark')
  if r['child_file']=='1' and r['diarrhoea_pct']:mark(a,'D1','DHS child file and GPS listed with diarrhoea benchmark')
  if r['household_member_file']=='1' and r['stunting_pct']:
   mark(a,'B1','DHS member file and GPS listed with stunting benchmark')
   if r['individual_file']=='1':mark(a,'B4','DHS individual and member files listed with GPS and stunting benchmark')
for r in rows('maternal_nutrition/results/B1_B4_JME_coverage.csv'):mark(r['iso'],'B1','JME survey totals')
for r in rows('maternal_nutrition/results/B3_FIES_coverage.csv'):
 if int(r['released_years']):mark(r['iso'],'B3','aggregate food insecurity only')
for r in rows('adaptation/results/E2_registry.csv'):mark(names[r['country'].lower()],'E2','plan listed')
for r in rows('adaptation/results/E3_inventory.csv'):mark(names[r['Country'].lower()],'E3','facility locations only')
for r in rows('adaptation/results/E4_injury_data.csv'):mark(r['ref_area'],'E4','injury series')
for r in rows('adaptation/results/F2_F3_economies_2023.csv'):
 if r['SH.DYN.NMRT'] not in ['','NA']:mark(r['iso'],'F2','2023 neonatal benchmark')
 if r['SH.XPD.GHED.PC.CD'] not in ['','NA']:mark(r['iso'],'F3 F4','health expenditure benchmark')
packages={r['slug']:r['url'].split('_')[-1][:3].upper() for r in rows('mortality_food/data/WFP_manifest.csv')}
for r in rows('mortality_food/results/D3_screen.csv'):
 if r['status']=='screened' and int(r['candidate_rows']):mark(packages[r['package']],'D3','candidate prices')
mark('BRA','A1 A2 A3 A4','Sao Paulo observed registry models')
mark('USA','C1 C2 C4','Cook County linked pilot')
mark('FRA','C3','three-city older resident death counts')
mark('UGA','D2','paired programme months')
mark('NGA','D4','survey and weather overlap')
for r in rows('mortality_food/results/D3_linked.csv'):
 if int(r['records']):mark(packages[r['package']],'D3','station and market price linkage')
for r in rows('cohorts/results/counts.csv'):
 if r['model'] in ('B1','B2','B3','D1'):mark(names[r['site'].lower()],r['model'],'study locality weather comparison')
mark('TZA','B4','observed mother-child pairs with region-level weather')
for r in rows('adaptation/results/empirical/E2_released_contrasts.csv'):
 code='GBR' if r['country']=='UK' else names[r['country'].lower()]
 mark(code,'E2 F4','secondary analysis of released model contrasts')
for r in rows('adaptation/results/empirical/E3_facility_station.csv'):
 if r['radius_km']=='25' and int(r['matched']):mark(names[r['Country'].lower()],'E3','facility within 25 km of station')
for r in rows('adaptation/results/empirical/E4_area_overlap.csv'):
 if r['stations'] not in ('NA','') and int(r['stations'])>0:mark(r['ref_area'],'E4','injury series and station overlap')
mark('USA','E1','warning archive pilot')
for r in rows('global/results/nutrition_panel.csv'):
 for key,study in [('stunting','B1'),('wasting','B1'),('fies','B3'),('price','D3'),('share','D3')]:
  if r[key] not in ('NA','','NaN'):mark(r['iso3'],study,'annual gridded linkage '+key)
for r in rows('global/results/F1_attribution.csv'):mark(r['iso3'],'F1','published city-level attribution estimates')
iso2={r['ISO3166-1-Alpha-2']:r['ISO3166-1-Alpha-3'] for r in rows('sources/countries.csv')}
iso2.update(UK='GBR',EL='GRC')
for r in rows('global/results/F2_reconstruction.csv'):
 mark(iso2[r['country']],'F2 F4','published urban projections by age')
 if r['flagged']=='True':mark(iso2[r['country']],'F2','published total discrepancy')
mark('FRA','E1','timed escalation decisions, archived GFS forecasts and resident death counts')
mark('USA','E4','comparative Dallas construction claims models')
mark('MWI','D2','observed spraying order and resident case rates')
mark('MOZ','F3','Mopeia campaign resources and published lifetime model reanalysis')
mark('BFA','B2','published relapse totals reconciled with discharge times')
for r in rows('interventions/results/F2_local_variation.csv'):
 mark(r['code'],'F2 F4','Climate Impact Lab regional projection')
 if r['outside_range']=='TRUE':mark(r['code'],'F2 F4','published national value outside local range')
ids=[c+str(i) for c in 'ABCDEF' for i in range(1,5)]
matrix=[dict(iso3=a,area=r['name'],study=k,evidence=' | '.join(sorted(flags[a,k])) or 'unresolved',primary_estimand='not verified')for a,r in places.items()for k in ids]
assert len(matrix)==6000 and len(set((r['iso3'],r['study'])for r in matrix))==6000
write('study_by_area.csv',matrix)
write('screened_sources.csv',[dict(study=k,areas_with_an_input=sum(bool(flags[a,k])for a in places),areas_unresolved=sum(not flags[a,k]for a in places)) for k in ids])
for f in out.glob('climate_*.json'):
 assert sha(f.with_suffix('.csv'))==json.loads(f.read_text())['output_sha256']
cl=rows(out/'F1_F2_global_temperature.csv')
assert len(cl)==130
means={}
for r in cl:
 means.setdefault((r['experiment'],r['frequency'],int(r['year'])>=2081),[]).append(float(r['area_weighted_mean_C']))
avg={k:statistics.mean(v) for k,v in means.items()}
changes=[]
for s,f,h in sorted(avg):
 if s=='historical':continue
 t=avg['historical',f,False]
 changes.append(dict(experiment=s,period=('2010–14' if f=='day' else '1995–2014') if s=='hist-nat' else ('2081–2100' if h else '2031–50'),frequency=f,mean_C=avg[s,f,h],historical_mean_C=t,experiment_minus_historical_C=avg[s,f,h]-t))
write('climate_contrasts.csv',changes)
# Matching 5-year windows give an independently aggregated monthly vs daily comparison.
for s in ('historical','hist-nat'):
 diff=[abs(float(r['area_weighted_mean_C'])-float(t['area_weighted_mean_C'])) for r in cl for t in cl if r['experiment']==t['experiment']==s and r['year']==t['year'] and r['frequency']=='day' and t['frequency']=='Amon']
 print(s,'max annual monthly/daily discrepancy',max(diff))
 assert len(diff)==5 and max(diff)<.1
sim=[r for k in range(1,7) for r in rows(out/f'M{k}_simulation.csv')]
assert len({(r['study'],r['scenario']) for r in sim})==19
assert all(int(r['runs'])>=1000 and (r['method']=='full_population_suppressed' or r['estimated']==r['runs'])for r in sim)
assert all(float(r['mean_value'])==0 for r in sim if r['method']=='robust' and r['target']=='overspend_probability')
assert all(float(r['mean_value'])==0 for r in sim if r['method']=='joint' and r['target']=='regret')
assert all(abs(float(r['bias']))<.03 for r in sim if r['scenario']=='baseline' and r['method']in ('augmented','joint_g_computation','augmented_transport'))
print('Verified',len(matrix),'area-study rows and',len(sim),'simulation summaries')

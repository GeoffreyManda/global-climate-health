import csv,duckdb,hashlib,zipfile,shutil
with open('data/mass.zip','rb') as f:assert hashlib.file_digest(f,'md5').hexdigest()=='d23d2460ff7997aa2461983df2205046'
with zipfile.ZipFile('data/mass.zip') as z:
 for name in ['eu_period.parquet','country_period.parquet','city_period.parquet']:
  with z.open('results_parquet/'+name) as src,open('data/'+name,'wb') as dest:shutil.copyfileobj(src,dest)
db=duckdb.connect()
def q(sql):return db.execute(sql).fetchall()
def save(sql,name):
 c=db.execute(sql)
 with open('results/F2_'+name+'.csv','w') as f:
  w=csv.writer(f);w.writerow([r[0] for r in c.description]);w.writerows(c.fetchall())
q("""create view e as select period::int yr,ssp,adapt,agegroup,"range" as scope,sc,gcm,an_est n,an_low lo,an_high hi,1e5*rate_est rate from 'data/eu_period.parquet' where period>=2015""")
q("""create view c as select period::int yr,ssp,adapt,agegroup,"range" as scope,sc,country,an_est n,an_low lo,an_high hi,1e5*rate_est rate from 'data/country_period.parquet' where period>=2015""")
assert q("select count(distinct country) from c")[0][0]==30
assert q("select round(n) from e where yr=2095 and ssp=3 and agegroup='all' and adapt='0%' and sc='clim' and scope='tot' and gcm='ens'")==[(80010,)]
save("select * exclude(gcm) from e where gcm='ens' and yr in (2030,2045,2080,2095) order by all",'age')
save("select * from c where agegroup='all' and yr in (2030,2045,2080,2095) and sc='clim' order by all",'areas')
q("""create view dec as select yr,ssp,adapt,gcm,max(n) filter(sc='full') as full_n,max(n) filter(sc='demo') as demo,max(n) filter(sc='clim') as climate,max(rate) filter(sc='clim') as rate from e where agegroup='all' and scope='tot' group by all""")
print(q('select count(*),max(abs(full_n-demo-climate)) from dec'))
assert q('select max(abs(full_n-demo-climate)) from dec')[0][0]<.001
save("""select *,climate-first_value(climate) over(partition by yr,ssp,gcm order by adapt) as adaptation_difference from dec where gcm='ens' order by all""",'components')
save("""select yr,ssp,adapt,count(*) models,min(climate) minimum,median(climate) med,max(climate) maximum,count(*) filter(climate>0) positive from dec where gcm!='ens' group by all order by all""",'spread')
save("""select yr,ssp,adapt,sum(n) area_sum,max(agg) eu,max(agg)-sum(n) residual from (select c.*,d.climate agg from c join dec d using(yr,ssp,adapt) where d.gcm='ens' and c.agegroup='all' and c.scope='tot' and c.sc='clim') group by all order by all""",'audit')
save("""with z as (select period::int yr,ssp,adapt,sum(an_est) city_sum,count(*) cities from 'data/city_period.parquet' where agegroup='all' and "range"='tot' and sc='clim' and period>=2015 group by all) select yr,ssp,adapt,cities,city_sum,climate,climate-city_sum residual from z join dec using(yr,ssp,adapt) where gcm='ens' order by all""",'city_check')
save("""with a as (select yr,ssp,adapt,country,sum(n) filter(agegroup!='all') age_sum,max(n) filter(agegroup='all') total_n from c where scope='tot' and sc='clim' group by all) select *,total_n-age_sum residual from a where abs(total_n-age_sum)>.001 order by all""",'age_check')
save("""with a as (select yr,ssp,adapt,country,sum(n) filter(agegroup!='all') age_sum,max(n) filter(agegroup='all') released_total,count(*) filter(agegroup!='all') age_bands from c where scope='tot' and sc='clim' group by all) select *,abs(released_total-age_sum)>.001 flagged from a order by all""",'reconstruction')

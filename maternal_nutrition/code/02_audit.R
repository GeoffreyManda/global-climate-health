library(data.table)
library(splines)
setDTthreads(2)
j=as.data.table(readxl::read_excel('data/jme.xlsx',sheet='Primary Data'))
j=j[Stratifier=='Total' & !is.na(`ISO code`)]
jg=j[,.(records=.N,first_year=min(`Year*`),last_year=max(`Year*`),stunting_available=sum(!is.na(Stunting)),wasting_available=sum(!is.na(Wasting)),fieldwork_available=sum(!is.na(`Fieldwork period`))),by=.(iso=`ISO code`,country=`Country and areas`)]
fwrite(jg,'results/B1_B4_JME_coverage.csv')
print(jg[,.(rows=sum(records),codes=uniqueN(iso),stunting=sum(stunting_available),wasting=sum(wasting_available))])
if(file.exists('data/fies.json')){
 q=jsonlite::read_json('data/fies.json',simplifyVector=T)
 countries=jsonlite::read_json('data/econ.json',simplifyVector=T)[[2]]
 stopifnot(q[[1]]$pages==1,nrow(q[[2]])==q[[1]]$total)
 q=as.data.table(q[[2]])[countryiso3code %in% countries$id[countries$region$value!='Aggregates']]
 g=q[,.(released_years=sum(!is.na(value)),missing_years=sum(is.na(value))),by=.(iso=countryiso3code)]
 fwrite(g,'results/B3_FIES_coverage.csv')
 print(g[,.(codes=.N,available=sum(released_years>0))])
}
z=jsonlite::read_json('data/sp_utc.json',simplifyVector=T)
stopifnot(z$utc_offset_seconds==0, z$hourly_units$temperature_2m=='°C')
ts=as.POSIXct(z$hourly$time,format='%Y-%m-%dT%H:%M',tz='UTC')
stopifnot(all(diff(as.numeric(ts))==3600))
tz='America/Sao_Paulo'
a=data.table(d=as.IDate(format(ts,tz=tz,format='%Y-%m-%d')),h=as.integer(format(ts,tz=tz,format='%H')),temp=z$hourly$temperature_2m,dew=z$hourly$dew_point_2m)
stopifnot(all(is.finite(a$temp)),all(is.finite(a$dew)))
a[,start:=d-(h<6L)]
night=a[h>=18|h<6,.(tmin=min(temp),dew=mean(dew),n=.N),by=start][year(start)%between%c(1991,2022)]
stopifnot(all(night$n %in% 11:13),!anyDuplicated(night$start),all(diff(as.numeric(night$start))==1))
cut=night[year(start)<=2020,quantile(tmin,.95,type=1)]
night[,hot:=as.integer(tmin>cut)]
night[,count42:=frollsum(hot,42)]
night[,t42:=frollmean(tmin,42)]
night[,dw42:=frollmean(dew,42)]
# At gestational day 196, nights starting on days 154 through 195 have elapsed.
night[,origin:=start-195L]
fwrite(night,'results/A2_sp_nights.csv')
parse=function(v)as.IDate(sprintf('%08d',as.integer(v)),format='%d%m%Y')
x=fread('data/sinasc_sp.csv',colClasses='character')
x[, `:=`(birth=parse(DTNASC),lmp=parse(DTULTMENST),gw=as.integer(SEMAGESTAC),age=as.integer(IDADEMAE))]
y=fread('data/sim_sp.csv',colClasses='character')
y[, `:=`(death=parse(DTOBITO),birth=parse(DTNASC))]
y[,days:=as.integer(death-birth)]
stopifnot(all(year(x$birth)==2022),all(year(y$death)==2022))
audit=data.table(metric=c('residence_live_births','weeks_22_to_36','weeks_28_to_36','weeks_available_22_to_45','lmp_available','death_records','fetal_records_in_SIM_Geral','nonfetal_death_records_with_date_difference_0_to_27','nonfetal_deaths_without_birthdate','night_p95_C'),value=c(nrow(x),x[gw%between%c(22,36),.N],x[gw%between%c(28,36),.N],x[gw%between%c(22,45),.N],x[!is.na(lmp),.N],nrow(y),y[TIPOBITO=='1',.N],y[TIPOBITO=='2'&days%between%c(0,27),.N],y[TIPOBITO=='2'&is.na(birth),.N],cut))
fwrite(audit,'results/A1_A4_registry_check.csv')
print(audit)
# Exploratory linkage among recorded singleton live deliveries only. No causal inference.
pilot=function(method='midweek'){
 u=x[gw%between%c(28,45)&GRAVIDEZ=='1'&age%between%c(10,55)]
 u[,origin:=birth-7L*gw-3L]
 if(method=='recorded_LMP')u=u[!is.na(lmp)&abs(as.integer(lmp-origin))<=7][,origin:=lmp]
 if(method=='week_start')u[,origin:=origin+3L]
 if(method=='week_end')u[,origin:=origin-3L]
 # Complete 28-45 week delivery window in calendar 2022, plus one-week guard both sides.
 u=u[origin+196L-7L>=as.IDate('2022-01-01')&origin+321L+7L<=as.IDate('2022-12-31')]
 u=merge(u,night[,.(origin,count42,t42,dw42)],by='origin',all.x=T)
 stopifnot(all(is.finite(u$count42)),all(u$birth>=u$origin+189))
 # Recorded-LMP sensitivity requires all exposure preceding delivery.
 u=u[birth>=origin+196]
 u[, `:=`(preterm=as.integer(gw<37),t=as.numeric(origin-min(origin)))]
 m=glm(preterm~I(count42/5)+ns(age,3)+ns(t,6)+dw42,data=u,family=binomial())
 stopifnot(m$converged)
 # Moving-block multiplier on the daily aggregate scores, preserving shared exposure histories.
 U=rowsum(sandwich::estfun(m),u$t,reorder=T)
 stopifnot(nrow(U)==max(u$t)+1)
 bread=vcov(m)
 se=function(L){
  S=crossprod(U)
  for(i in seq_len(L)){
   C=crossprod(U[(i+1):nrow(U),],U[1:(nrow(U)-i),])
   S=S+(1-i/(L+1))*(C+t(C))
  }
  sqrt(diag(bread%*%S%*%bread))[2]
 }
 r=coef(m)[2]
 data.table(dating=method,singletons=nrow(u),preterm=sum(u$preterm),origin_days=nrow(U),min_hot=min(u$count42),max_hot=max(u$count42),odds_ratio_per_five_nights=exp(r),log_se_HAC42=se(42),log_se_HAC21=se(21),log_se_HAC63=se(63),rank=m$rank,parameters=length(coef(m)))
}
r=rbindlist(lapply(c('midweek','week_start','week_end','recorded_LMP'),pilot))
fwrite(r,'results/A2_conditional_livebirth_pilot.csv')
print(r)

source('code/link.R');library(survey)
zip=Sys.getenv('GHS_W4','../inputs/nigeria/NGA_2018_GHSP-W4_v03_M_CSV.zip')
stopifnot(file.exists(zip))
read=function(name,vars)fread(cmd=paste('unzip -p',shQuote(zip),paste0(name,'.csv')),select=vars,showProgress=FALSE)
hh=read('secta_harvestw4',c('hhid','zone','cluster','strata','wt_wave4','InterviewStart','ag1a','sector'))
geo=read('nga_householdgeovars_y4',c('hhid','lat_dd_mod','lon_dd_mod','h2018_tot','anntot_avg','h2018_ndvi_avg','ndvi_avg'))
a=read('sect4a_harvestw4',c('hhid','indiv','s4aq51','s4aq53b',paste0('s4aq52_',1:3),paste0('s4aq53_',1:3)))
b=read('sect1_harvestw4',c('hhid','indiv','s1q2','s1q6_month','s1q6_year'))
stopifnot(!anyDuplicated(hh$hhid),!anyDuplicated(geo$hhid),!anyDuplicated(a,by=c('hhid','indiv')),!anyDuplicated(b,by=c('hhid','indiv')))
y=merge(merge(merge(a[s4aq51==1],b,by=c('hhid','indiv')),hh,by='hhid'),geo,by='hhid',all.x=TRUE)
y[,visit:=as.Date(InterviewStart/86400000,origin='1960-01-01')]
y[,age:=(year(visit)-s1q6_year)*12+month(visit)-s1q6_month]
y[, `:=`(kg=apply(.SD,1,median,na.rm=T)),.SDcols=paste0('s4aq52_',1:3)]
y[, `:=`(cm=apply(.SD,1,median,na.rm=T)),.SDcols=paste0('s4aq53_',1:3)]
print(y[,.(age_n=sum(age%in%6:35),n=.N,start=min(visit),end=max(visit),n_wt=sum(wt_wave4>0,na.rm=TRUE)),by=ag1a])
y=y[age%in%6:35&ag1a==1 & wt_wave4>0 & s1q6_month%in%1:12]
z=anthro::anthro_zscores(sex=y$s1q2,age=y$age,is_age_in_month=TRUE,weight=y$kg,lenhei=y$cm,measure=fifelse(y$s4aq53b==1,'h','l'))
y[,waste:=fifelse(z$fwfl==0,as.numeric(z$zwfl< -2),NA_real_)]
print(y[,.(farming=.N,measured=sum(!is.na(waste)),geo=sum(!is.na(lat_dd_mod)),psu=uniqueN(cluster),fields=ncol(y))])
weather_nga=fread(cmd="gzip -dc data/monthly.csv.gz|LC_ALL=C awk -F, 'NR==1 || ($2>=1 && $2<=17 && $3>=-1 && $3<=18)'")
s=weather_nga[mo%in%4:10 & yr<=2018,.(n=.N,temp=mean(temp)),by=.(station,lat,lon,yr)][n==7]
a=s[yr<2018,.(history=.N,mean_t=mean(temp),sig=sd(temp)),by=station][history>=15]
b=merge(s[yr==2018],a,by='station')
b[,anomaly:=temp-mean_t]
stopifnot(nrow(b)>0)
y=merge(cbind(y,near(y[,.(lat=lat_dd_mod,lon=lon_dd_mod)],b)),b[,.(station,anomaly)],by='station')
y[, `:=`(rain_anomaly=(h2018_tot-anntot_avg)/100,vegetation=h2018_ndvi_avg-ndvi_avg)]
options(survey.lonely.psu='adjust')
sv=svydesign(ids=~cluster,strata=~strata,weights=~wt_wave4,data=y,nest=TRUE)
out=rbindlist(lapply(c(50,100,200),function(k){
 sub=subset(sv,km<=k&!is.na(waste))
 est=svymean(~waste,sub)
 selected=y[km<=k&!is.na(waste)]
 res=data.table(radius_km=k,eligible=nrow(y),valid=sum(!is.na(y$waste)),linked=nrow(selected),n_stations=uniqueN(selected$station),children_wasted=sum(selected$waste),weighted_prevalence=coef(est)[1],se=as.numeric(SE(est)[1]))
 if(res$n_stations>=20){
   fit=svyglm(waste~anomaly+rain_anomaly+factor(zone)+sector+age+s1q2,design=sub,family=quasibinomial())
   res[,logit_anomaly:=coef(fit)['anomaly']]
 }
 res
}))
print(out);fwrite(out,'results/D4_Nigeria.csv')
# Secondary ecological comparison restricted to interview survivors, climate grid cell analysis.
nc=ncdf4::nc_open('data/tair.nc')
stopifnot(nc$var$air$units=='degK',nc$dim$time$units=='hours since 1800-01-01 00:00:0.0')
dates=as.Date(nc$dim$time$vals/24,origin='1800-01-01')
la=nc$dim$lat$vals;lo=nc$dim$lon$vals
jj=which(la>=0&la<=18);ii=which(lo>=0&lo<=19);tt=which(year(dates)>=1991&year(dates)<=2018)
a=ncdf4::ncvar_get(nc,'air',start=c(min(ii),min(jj),min(tt)),count=c(length(ii),length(jj),length(tt)))
ncdf4::nc_close(nc)
grid=as.data.table(expand.grid(lon=lo[ii],lat=la[jj]))
grid[,station:=.I]
m=matrix(a,nrow=nrow(grid))
exposure=function(first,last){
 span=month(dates[tt])%in%first:last
 history=year(dates[tt])<2018
 rowMeans(m[,span&!history])-rowMeans(m[,span&history])
}
grid[,`:=`(apr_oct=exposure(4,10),may_sep=exposure(5,9))]
y[,cell:=near(data.table(lat=lat_dd_mod,lon=lon_dd_mod),grid)$station]
y=merge(y,grid[,.(cell=station,apr_oct,may_sep)],by='cell')
stopifnot(nrow(y)==1188)
# Fit a design-weighted association and assess leave-one-grid-cell-out stability.
out=rbindlist(lapply(c('apr_oct','may_sep'),function(span){
 u=copy(y);u[,hotter:=get(span)]
 u[,psu:=interaction(strata,cluster)]
 des=svydesign(ids=~psu,strata=~strata,weights=~wt_wave4,data=u,nest=TRUE)
 model=svyglm(waste~hotter+rain_anomaly+factor(zone)+factor(sector)+age+factor(s1q2),subset(des,!is.na(waste)),family=quasibinomial())
 use=u[complete.cases(waste,hotter,rain_anomaly,zone,sector,age,s1q2)]
 est=svymean(~waste,des,na.rm=TRUE)
 # Clustered sandwich allowing common weather cells. Compare with survey design SE.
 aux=glm(waste~hotter+rain_anomaly+factor(zone)+factor(sector)+age+factor(s1q2),use,weights=wt_wave4/mean(wt_wave4),family=quasibinomial())
 print(c(coef(aux)["hotter"],coef(model)["hotter"]));stopifnot(abs(coef(aux)['hotter']-coef(model)['hotter'])<1e-5)
 loo=sapply(unique(use$cell),function(k)coef(update(aux,data=use[cell!=k]))['hotter'])
 data.table(span=span,linked=nrow(use),cells=uniqueN(use$cell),cases=sum(use$waste),weighted_prevalence=coef(est)[1],degrees_min=min(use$hotter),degrees_max=max(use$hotter),logit_per_degC=coef(model)['hotter'],design_se=SE(model)['hotter'],grid_se=sqrt(sandwich::vcovCL(aux,cluster=use$cell)['hotter','hotter']),leave_one_min=min(loo),leave_one_max=max(loo))
}))
print(out);fwrite(out,'results/D4_gridded.csv')

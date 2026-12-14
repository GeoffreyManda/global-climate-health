library(data.table);library(fixest)
setDTthreads(3);setFixest_nthreads(1)
s=fread('../mortality_food/data/monthly.csv.gz')
s=s[yr<=2024]
stopifnot(!anyDuplicated(s,by=c('station','yr','mo')))
ref=s[yr<=2016,.(mu=mean(temp),years=.N),.(station,mo)][years>=20]
s=merge(s,ref,by=c('station','mo'))
y=s[,.(anomaly=mean(temp-mu),months=.N),.(station,yr)][months==12]
y=y[,if(sum(yr<=2016)>=18).SD,station]
y[,cc:=substr(station,1,2)]
y=merge(y,fread('data/keys.csv'),by='cc')
y[,balanced:=sum(yr>=2016)==9,station]
country=function(d){
 v=d[,.(t=mean(anomaly),stations=.N),.(iso3,yr)]
 q=v[yr<=2016,.(cut=quantile(t,.95),q1=quantile(t,.25),q3=quantile(t,.75)),iso3]
 v=merge(v,q,by='iso3')
 v[,extreme:=fifelse(t>cut,1,fifelse(between(t,q1,q3),0,NA_real_))]
 v[,yr:=yr+1]
 v}
read=function(f,k){
 a=fread(paste0('data/',f,'.csv'));setnames(a,c('name','iso3','yr',k))
 a[nchar(iso3)==3, c('iso3','yr',k),with=F]}
a=merge(read('cost-healthy-diet','cost'),read('share-healthy-diet-unaffordable','share'),by=c('iso3','yr'),all=T)
a=merge(a,fread('../results/screening_frame.csv')[,.(iso3,region)],by='iso3')
stopifnot(!anyDuplicated(a,by=c('iso3','yr')))
a[,price:=100*log(cost)]
v=merge(a,country(y[balanced==T]),by=c('iso3','yr'),all.x=T)
fwrite(v,'results/D3_annual.csv')
fits=list()
fit=function(x,k,tr,label,fe='iso3+yr'){
 x=x[is.finite(get(k))&is.finite(get(tr))]
 x=x[,if(uniqueN(get(tr))>=2).SD,iso3]
 m=feols(as.formula(paste(k,'~',tr,'|',fe)),x,vcov=~iso3,notes=F)
 ci=confint(m)
 fits[[length(fits)+1]]<<-data.table(outcome=k,contrast=tr,model=label,n=nobs(m),areas=uniqueN(x$iso3),min_year=min(x$yr),max_year=max(x$yr),beta=coef(m)[1],se=se(m)[1],low=ci[1],high=ci[2])
}
for(k in c('price','share')){
 fit(v,k,'t','balanced stations')
 fit(v[stations>=5],k,'t','five stations')
 fit(v,k,'t','region-year','iso3+region^yr')
 fit(merge(a,country(y),by=c('iso3','yr')),k,'t','varying stations')
 fit(v,k,'extreme','above p95 vs interquartile')
 for(r in unique(na.omit(v$region)))fit(v[region!=r],k,'t',paste('omit',r))
 lead=copy(v);lead[,yr:=yr-2]
 fit(merge(a,lead[,.(iso3,yr,t)],by=c('iso3','yr')),k,'t','future temperature')
}
out=rbindlist(fits)
stopifnot(all(is.finite(out$beta)))
fwrite(out,'results/D3_models.csv')
print(out[1:5])

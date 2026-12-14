library(data.table);setDTthreads(2)
raw=rbindlist(lapply(paste0('data/PM',1998:2000,'.zip'),function(f)fread(cmd=paste('unzip -p',f,'|grep -E \'^("State Code"|"17","031")\''))))
stopifnot(all(raw[['Units of Measure']]=='Micrograms/cubic meter (LC)'),all(raw[['Sample Duration']]=='24 HOUR'))
daily=raw[`Observation Percent`==100 & `Event Type`%in%c('None','Included') & `Arithmetic Mean`>=0,.(pm=mean(`Arithmetic Mean`)),by=.(date=as.IDate(`Date Local`),monitor=`Site Num`)]
pm=daily[,.(pm25=mean(pm),monitors=.N),by=date]
y=fread('results/C_daily.csv')
w=fread('results/C_hourly_pairs.csv')
y[, `:=`(future_cases=shift(frollsum(cvd,7,align='left'),type='lead'),denom=shift(frollmean(population/1e5,7,align='left'),type='lead'))]
d=merge(merge(y,w[,.(date=start,heat=day)],by='date'),pm,by='date')[!is.na(future_cases)]
stopifnot(!anyDuplicated(d$date),all(d$cvd<=d$death))
fwrite(d,'results/C2_linked.csv')
fwrite(d[,.(monitor_days=.N,cvd_index_days=sum(cvd),mean_sites=mean(monitors),temperature_p95=quantile(heat,.95),pm25_p95=quantile(pm25,.95)),by=.(year=year(date))],'results/C2_coverage.csv')
r=rbindlist(lapply(c(1,2),function(minimum){
 x=d[monitors>=minimum]
 args=expand.grid(heat=quantile(x$heat,c(.5,.95)),pm25=quantile(x$pm25,c(.5,.95)))
 rbindlist(lapply(1:4,function(i){
  near=x[abs(heat-args[i,1])<.4*sd(x$heat)&abs(pm25-args[i,2])<.4*sd(x$pm25)]
  data.table(min_monitors=minimum,temp=args[i,1],pm25=args[i,2],index_days=nrow(near),crude_7d_per100k=if(nrow(near)>=10)mean(near$future_cases/near$denom)else NA_real_)
 }))
}))
fwrite(r,'results/C2_joint_support.csv')
print(r)
if(min(r[min_monitors==1,index_days])>=10){
 d[,`:=`(dayindex=as.numeric(date-min(date)),dow=factor(weekdays(date)),block=format(date,'%Y-%m'))]
 out=rbindlist(lapply(c(15,21),function(nk){
  m=mgcv::gam(future_cases~te(heat,pm25,k=c(5,5))+s(dayindex,k=nk)+dow+holiday+offset(log(denom)),data=d,family=quasipoisson(),method='REML')
  stopifnot(m$converged)
  X=predict(m,type='lpmatrix');score=rowsum(X*(d$future_cases-fitted(m)),d$block)
  H=m$Vp/m$sig2; V=H%*%crossprod(score)%*%H
  pair=r[min_monitors==1]
  predictgrid=lapply(1:4,function(i){
   design=predict(m,transform(d,heat=pair$temp[i],pm25=pair$pm25[i],denom=1),type='lpmatrix')
   risk=drop(exp(design%*%coef(m)))
   c(mean(risk),colMeans(design*risk))
  })
  contrast=rbind(heat_only=c(-1,1,0,0),pm_only=c(-1,0,1,0),joint=c(-1,0,0,1),interaction=c(1,-1,-1,1))
  effect=contrast%*%do.call(rbind,predictgrid)
  se=sqrt(diag(effect[,-1]%*%V%*%t(effect[,-1])))
  data.table(k=nk,contrast=rownames(effect),rd=effect[,1],se=se,lower=effect[,1]-1.96*se,upper=effect[,1]+1.96*se,month_blocks=nrow(score))
 }))
 fwrite(out,'results/C2_exploratory.csv')
}

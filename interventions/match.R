library(data.table);library(fixest);setFixest_nthreads(1);setDTthreads(2)
z=fread('data/eligible.csv',colClasses=list(character='dep'))[both==T]
f=fread('data/forecast.csv',colClasses=list(character='dep'))
stopifnot(!anyDuplicated(f,by=c('dep','date','lead')))
f=f[hours==24,.(fmax=maximum[lead==1][1],fmin=minimum[lead==1][1],mx=mean(maximum),mn=mean(minimum),days=.N),.(dep,date)][days==3]
z=merge(z,f,by=c('dep','date'),all.x=T)
geo=fread('results/E1_centres.csv',colClasses=list(character='dep'))[,.(dep,lat=latitude*pi/180,lon=longitude*pi/180)]
z=merge(z,geo,by='dep')
z[,complete:=complete.cases(fmax,fmin,mx,mn)]
fwrite(z[,.(n=.N,forecasts=sum(complete),dates=uniqueN(date)),.(yr,alert)],'results/E1_forecast_support.csv')
d=z[complete==T]
d[,id:=.I]
d[,block:=as.integer(date)%/%14]
d[,change:=outcome-pre]
d[,tomorrow_error:=tomax-mx]
d[,prior_change:=pre-pre2]
d[,mixed:=uniqueN(alert)==2,.(date,caution)]
d=d[mixed==T]
fes=list()
for(k in c('outcome','pre','change','tomax','follow')){
 for(adj in c('date','forecast','realised')){
  rhs=switch(adj,date='alert',forecast='alert+lagmax+lagmin+fmax+fmin+mx+mn',realised='alert+lagmax+lagmin+fmax+fmin+mx+mn+tomax+tomin')
  m=feols(as.formula(paste(k,'~',rhs,'|dep+date^caution')),d,vcov=~block,notes=F)
  ci=confint(m)['alert',]
  fes[[length(fes)+1]]=data.table(outcome=k,model=adj,rows=nobs(m),b=coef(m)['alert'],se=se(m)['alert'],lo=as.numeric(ci[[1]]),hi=as.numeric(ci[[2]]))
 }}
fwrite(rbindlist(fes),'results/E1_regression.csv')
vars=c('fmax','fmin','mx','mn','lagmax','lagmin','pre','outcome','change','tomax','tomin','tomorrow_error','prior_change','follow')
a=d[alert==1];b=d[alert==0]
pairs=merge(a,b,by=c('date','caution'),suffixes=c('_a','_b'),allow.cartesian=T)
for(v in vars)pairs[,(v):=get(paste0(v,'_a'))-get(paste0(v,'_b'))]
pairs[,km:=2*6371*asin(sqrt(sin((lat_a-lat_b)/2)^2+cos(lat_a)*cos(lat_b)*sin((lon_a-lon_b)/2)^2))]
pairs[,gap:=pmax(abs(fmax),abs(fmin),abs(mx),abs(mn))]
pairs[,dist:=fmax^2+fmin^2+mx^2+mn^2+.25*(lagmax^2+lagmin^2)]
results=list();balance=list();excluded=list()
for(spec in c('main','tight','wide','exclude2025','no_same_day','population','no_replacement','two_week_history','distance100','distance300','pre_rate','lag_caliper')){
 cal=switch(spec,tight=1,wide=3,2)
 p=pairs[gap<=cal]
 if(spec=='exclude2025')p=p[yr_a!=2025]
 if(spec=='no_same_day')p=p[`14_J_a`<3]
 if(spec=='two_week_history')p=p[is.finite(prior_change)]
 if(spec=='distance100')p=p[km>=100]
 if(spec=='distance300')p=p[km<=300]
 if(spec=='pre_rate')p[,dist:=dist+(pre/2)^2]
 if(spec=='lag_caliper')p=p[abs(lagmax)<=2 & abs(lagmin)<=2]
 setorder(p,dist,id_a,id_b)
 if(spec=='no_replacement'){
  chosen=integer();aa=bb=integer()
  for(i in seq_len(nrow(p)))if(!p$id_a[i]%in%aa&&!p$id_b[i]%in%bb){aa=c(aa,p$id_a[i]);bb=c(bb,p$id_b[i]);chosen=c(chosen,i)}
  p=p[chosen]
 }else p=p[!duplicated(id_a)]
 p[,wt:=if(spec=='population')population_a else 1]
 p[,block:=as.integer(date)%/%14]
 estimate=function(x)weighted.mean(x$outcome,x$wt)
 jk=p[,.(omitted=unique(block)),block]$block
 omit=sapply(jk,function(b)estimate(p[block!=b]))
 g=length(jk)
 se=sqrt((g-1)/g*sum((omit-mean(omit))^2))
 ci=qt(.975,g-1)*se
 results[[spec]]=data.table(spec,n=nrow(p),controls=uniqueN(p$id_b),dates=uniqueN(p$date),blocks=g,treated=weighted.mean(p$outcome_a,p$wt),comparison=weighted.mean(p$outcome_b,p$wt),delta=estimate(p),low=estimate(p)-ci,high=estimate(p)+ci,minomit=min(omit),maxomit=max(omit))
 excluded[[spec]]=data.table(spec,block=jk,delta=omit)
 balance[[spec]]=rbindlist(lapply(vars,function(v){
  x=p[[paste0(v,'_a')]];y=p[[paste0(v,'_b')]]
  keep=is.finite(x)&is.finite(y)
  data.table(spec,variable=v,pairs=sum(keep),treated=weighted.mean(x[keep],p$wt[keep]),control=weighted.mean(y[keep],p$wt[keep]),difference=weighted.mean((x-y)[keep],p$wt[keep]),std_difference=weighted.mean((x-y)[keep],p$wt[keep])/sd(d[[v]],na.rm=T))
 }))
 if(spec=='main')fwrite(p[,.(date,caution,dep_a,dep_b,deaths_a,deaths_b,population_a,population_b,km,gap,dist,outcome,pre,change,follow,prior_change,block)],'results/E1_pairs.csv')
}
fwrite(rbindlist(results),'results/E1_contrasts.csv')
fwrite(rbindlist(balance),'results/E1_balance.csv')
fwrite(rbindlist(excluded),'results/E1_blocks.csv')
print(rbindlist(results))

source('code/03_estimators.R')
# Generated data exercise code only. Parameters deliberately exaggerated for testing.
simulate=function(id){
 set.seed(94500+match(id,c(paste0('A',1:4),paste0('B',1:4))))
 n=500L
 if(startsWith(id,'A')){
  nd=switch(id,A1=28L,A2=105L,A3=63L,A4=7L)
  u=data.table(unit=1:n,site=sample(1:4,n,T),season=runif(n)*2*pi,calendar=runif(n),
     maternal=rnorm(n),risk=rnorm(n),multiple=rbinom(n,1,.1),fire=rbinom(n,1,.1),
     deprivation=rnorm(n),base_age=if(id=='A4')sample(28:41,n,T)*7 else 0)
  u[, `:=`(season1=sin(season),season2=cos(season))]
  d=u[rep(seq_len(n),each=nd)]
  d[,day:=rep(seq_len(nd),n)]
  d[,`:=`(temp=rnorm(.N,24,3),p95=28,humidity=runif(.N),pm=runif(.N,6,20),support=1L,evt=0L)]
  d[,event_day:=sample.int(nd+6L,1L),by=unit]
  d[day==event_day,evt:=if(id=='A1')1L else sample(1:2,.N,T)]
  stopifnot(inherits(try(riskcheck(d[-1],nd),silent=T),'try-error'))
  out=get_risk(d,id)
  if(id=='A1'){
   d[,support:=0L];stopifnot(abs(get_risk(d,id)['difference'])<1e-10)
  }
 }else if(id=='B1'){
  d=data.table(child=1:n,sex=rbinom(n,1,.5),year=sample(1:3,n,T),site=sample(1:12,n,T),high=rbinom(n,1,.4),alive24=rbinom(n,1,.9),intercept=rnorm(n))
  d=d[rep(seq_len(n),each=4)]
  d[,month:=rep(c(0,6,12,24),n)]
  d[,laz:=-1-high*.3+intercept+site*.05+rnorm(.N)]
  d[alive24==0,laz:=NA_real_]
  d[,visit_weight:=1]
  out=growth(d)
 }else if(id=='B2'){
  d=data.table(id=1:n,age=sample(6:59,n,T),facility=rep(1:50,each=10),risk=rnorm(n),access=runif(n),zone=sample(1:5,n,T),
    recover_day=sample(c(60,90,125,NA),n,T),relapse_day=sample(c(150,NA,NA,NA),n,T),
    death_day=sample(c(155,rep(NA,10)),n,T),follow=sample(c(90,180,180,180),n,T),obs_weight=1)
  d[,offered:=facility%%2]
  d[follow<recover_day,recover_day:=NA_real_]
  d[is.na(recover_day)|follow<relapse_day,relapse_day:=NA_real_]
  d[follow<death_day,death_day:=NA_real_]
  out=recovery(d);stopifnot(out['adverse_missing']<=out['favourable_missing'])
 }else if(id=='B3'){
  d=CJ(hh=1:n,period=1:4); d[,area:=hh%%40]
  d[,`:=`(high=rbinom(1,1,.5),rain=rnorm(1)),by=.(area,period)]
  d[,`:=`(survey_w=runif(.N,.5,2),follow_w=1,post_days=30,insecure=rbinom(.N,1,.25+.2*high))]
  out=food(d)
 }else{
  d=data.table(child=1:n,age=sample(6:59,n,T),maternal_age=sample(20:49,n,T),bmi=rnorm(n,24,4),haz=rnorm(n,-1.7,1),urban=rbinom(n,1,.5),high=rbinom(n,1,.5),pregnant=0,coresident=1,weight=runif(n,.5,2),region=sample(1:4,n,T))
  out=double(d)
  stopifnot(inherits(try(double(rbind(d,d[1])),silent=T),'try-error'))
 }
 stopifnot(all(is.finite(out)))
 data.table(project=id,source='SYNTHETIC SOFTWARE TEST ONLY',check='finite output',passed=TRUE)
}
ids=c(paste0('A',1:4),paste0('B',1:4))
checks=parallel::mclapply(ids,simulate,mc.cores=2L,mc.preschedule=FALSE)
for(i in seq_along(ids))if(inherits(checks[[i]],'try-error'))print(checks[[i]])
stopifnot(all(vapply(checks,is.data.table,logical(1))))
fwrite(rbindlist(checks),'results/synthetic_tests.csv')
writeLines(capture.output(sessionInfo()),'results/session.txt')

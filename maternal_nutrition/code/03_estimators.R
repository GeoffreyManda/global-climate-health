library(data.table)
library(splines)
setDTthreads(1)
# A1-A4. Fixed residential weather paths independent of terminal event.
# Required columns are shown in 04_tests.R. Factual risk rows end on the event.
# The separate exogenous weather calendar supplies counterfactual paths.
riskcheck=function(d,n){
 stopifnot(!anyNA(d),all(d$evt%in%0:2),all(d$day%in%seq_len(n)),
   all(d[, .N, by=unit]$N==n),uniqueN(d,by=c("unit","day"))==nrow(d),
   all(d[,sum(evt>0),by=unit]$V1<=1),all(d$pm>=0),all(d$support%in%0:1))
}
get_risk=function(d,project){
 x=copy(d); setorder(x,unit,day)
 nd=switch(project,A1=28L,A2=105L,A3=63L,A4=7L)
 riskcheck(x,nd)
 if(project=='A1')stopifnot(all(x$evt!=2))
 x[,use:=shift(cumsum(evt>0),fill=0L)==0L,by=unit]
 x[,age_index:=day+base_age]
 # Baseline/exogenous covariate paths assumed fixed. Do not include treatment-affected histories.
 rhs='ns(age_index,4)+ns(temp,3)+humidity+maternal+multiple+risk+factor(site)+season1+season2+calendar'
 if(project=='A3')rhs=paste(rhs,'+pm+pm:temp+fire+deprivation')
 model_data=x[use==TRUE]
 model_data[,status:=factor(evt)]
 if(project=='A1'){
  fit=glm(as.formula(paste('evt~',rhs)),family=binomial(),data=model_data)
  stopifnot(fit$converged)
 }else{
  stopifnot(all(0:2 %in% model_data$evt))
  fit=nnet::multinom(as.formula(paste('status~',rhs)),data=model_data,trace=F,maxit=400)
  stopifnot(fit$convergence==0)
 }
 pred=function(heat,pmshift){
  z=copy(x)
  if(heat){
   z[support==1 & temp>p95 & (project!='A2'|day<=42),temp:=pmax(temp-1,p95)]
  }
  if(pmshift)z[support==1,pm:=pm*.90]
  if(project=='A1'){
   z[,cause:=as.numeric(predict(fit,z,type='response'))]
   z[,remain:=1-cause]
  }else{
   p=predict(fit,z,type='probs')
   stopifnot(max(abs(rowSums(p)-1))<1e-6)
   z[,cause:=p[,if(project=='A4')'2' else '1']]
   z[,remain:=p[,'0']]
  }
  z[,surv:=shift(cumprod(remain),fill=1),by=unit]
  y=z[,.(risk=sum(cause*surv)),by=unit]$risk
  stopifnot(all(y>=0&y<=1))
  mean(y)
 }
 r00=pred(FALSE,FALSE);r10=pred(TRUE,FALSE)
 effects=c(risk_observed=r00,risk_heat=r10,difference=r10-r00)
 if(project=='A3'){
  r01=pred(FALSE,TRUE);r11=pred(TRUE,TRUE)
  effects=c(effects,risk_pm=r01,risk_both=r11,interaction=r11-r10-r01+r00)
 }
 effects
}
# B1. Repeated z scores in months 0–25. Any visit in 23–25 counts if closest to 24.
# Death ascertainment through month 24 is a separate complete field.
growth=function(d){
 v=copy(d)
 stopifnot(all(v$alive24%in%0:1),all(v$visit_weight>0),!anyDuplicated(v,by=c('child','month')))
 w=v[!is.na(laz)&month%between%c(0,25)]
 base=unique(v[,.(child,site,year,sex,high,alive24)])
 stopifnot(uniqueN(base$child)==nrow(base))
 endpoint=w[month%between%c(23,25)&alive24==1]
 endpoint=endpoint[order(abs(month-24),month),.SD[1],by=child]
 base=merge(base,endpoint[,.(child,laz,visit_weight)],by='child',all.x=T)
 base[,welldefined:=fifelse(alive24==0,0,as.numeric(laz>=-2))]
 base[alive24==0,visit_weight:=1]
 fit=lme4::lmer(laz~ns(month,3)*high+sex+factor(year)+(1|site)+(1|child),data=w[alive24==1],weights=visit_weight)
 mu=function(a)mean(predict(fit,transform(base[alive24==1],month=24,high=a),re.form=NA))
 cond=function(field){
  m=glm(as.formula(paste(field,'~ high+sex+factor(year)+factor(site)')),data=base,
     weights=if(field=='alive24')rep(1,nrow(base)) else base$visit_weight,family=quasibinomial())
  stopifnot(m$converged)
  mean(predict(m,transform(base,high=1),type='response')-predict(m,transform(base,high=0),type='response'))
 }
 c(laz_survivor_difference=mu(1)-mu(0),survival_difference=cond('alive24'),alive_nonstunted_difference=cond('welldefined'))
}
# B2. Weighted standardised initiation contrast. Record follow-up or unknown outcome.
recovery=function(d){
 x=copy(d)
 stopifnot(!anyDuplicated(x$id),all(x$age%between%c(6,59)),all(x$offered%in%0:1),all(x$obs_weight>0),
   all(x[,uniqueN(offered),by=facility]$V1==1),
   !any(x$relapse_day<x$recover_day,na.rm=T),!any(x$recover_day>x$death_day,na.rm=T))
 x[,success:=fcase(!is.na(death_day)&death_day<=180,0,
  !is.na(relapse_day)&relapse_day<=180,0,
  follow>=120 & (is.na(recover_day)|recover_day>120),0,
  follow>=180 & !is.na(recover_day)&recover_day<=120,1,default=NA_real_)]
 estimate=function(y){
  m=glm(success~offered+age+risk+access+factor(zone),family=quasibinomial(),data=y,weights=obs_weight)
  stopifnot(m$converged)
  mean(predict(m,transform(x,offered=1),type='response')-predict(m,transform(x,offered=0),type='response'))
 }
 a=copy(x);a[is.na(success),success:=1-offered]
 b=copy(x);b[is.na(success),success:=offered]
 c(difference=estimate(x),adverse_missing=estimate(a),favourable_missing=estimate(b),unknown=sum(is.na(x$success)))
}
# B3. Linear probability contrast, two-way fixed effects, exposure-area clustered SE.
food=function(d){
 stopifnot(all(d$high%in%0:1),all(d$insecure%in%0:1),all(d$survey_w*d$follow_w>0),all(d$post_days%between%c(1,90)),!anyDuplicated(d,by=c('hh','period')))
 m=fixest::feols(insecure~high+rain|hh+period,weights=~survey_w*follow_w,cluster=~area,data=d,nthreads=1)
 c(difference=unname(coef(m)['high']),cluster_se=unname(fixest::se(m)['high']))
}
# B4. Multinomial point estimates, externally resample survey PSUs within stratum.
double=function(d){
 x=copy(d)
 stopifnot(!anyDuplicated(x$child),!anyNA(x),all(x$weight>0))
 x=x[pregnant==0 & maternal_age%between%c(20,49)&age%between%c(6,59)&coresident==1]
 x[,joint:=factor((bmi>=25)*2+(haz<(-2)),levels=0:3)]
 stopifnot(all(table(x$joint)>0))
 m=nnet::multinom(joint~high+ns(age,3)+maternal_age+urban+factor(region),data=x,
                   weights=weight/mean(weight),trace=FALSE,maxit=400)
 stopifnot(m$convergence==0)
 std=function(a){
  p=colSums(predict(m,transform(x,high=a),type='probs')*x$weight)/sum(x$weight)
  stopifnot(abs(sum(p)-1)<1e-7)
  unname(c(p[4],p[4]-(p[4]+p[3])*(p[4]+p[2])))
 }
 c(joint_difference=std(1)[1]-std(0)[1],excess_high=std(1)[2],excess_typical=std(0)[2])
}

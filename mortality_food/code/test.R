source('code/estimators.R')
set.seed(20261214)
i=1:4000
x=data.table(date=as.Date('2007-01-01')+i,cvd=rpois(4000,20),all_death=100,population=4e6,heat=rnorm(4000),pm25=exp(rnorm(4000,.5,.5)),holiday=rbinom(4000,1,.04))
stopifnot(all(is.finite(C2(x))),inherits(try(C2(x[,pm25:=NA_real_]),silent=T),'try-error'))
cat('C2 pass\n')
x=data.table(id=i,date=as.Date('2001-01-01')+i,age=sample(65:91,4000,T),site=sample(1:4,4000,T),conditions=sample(0:4,4000,T),heat=rbinom(4000,1,.3),prior_days=365,observed=1,admission_day=sample(c(5,31,31),4000,T),death_day=sample(c(8,31,31,31,31),4000,T),frailty=rnorm(4000))
stopifnot(nrow(C3(x))==3)
cat('C3 pass\n')
x=data.table(id=i,stratum=rep(1:10,each=400),psu=rep(1:200,each=20),weight=runif(4000,.4,2),age=sample(0:59,4000,T),interview=as.Date('2012-01-01')+i,heat=rbinom(4000,1,.4),water=rbinom(4000,1,.3),sanitation=rbinom(4000,1,.65),rain=runif(4000),wealth=rnorm(4000),locality=sample(1:5,4000,T),diarrhoea=rbinom(4000,1,.15))
x[,`:=`(start=interview-28,end=interview-15)]
stopifnot(nrow(D1(x))==4,inherits(try(D1(x[,end:=interview-3]),silent=T),'try-error'))
cat('D1 pass\n')
x=CJ(district=1:150,trial=1:2,day=0:179)
x[,scheduled:=sample(17:45,1),by=.(district,trial)]
x[,spray:=as.integer(day==sample(c(0:44,rep(unique(scheduled),12)),1)),by=.(district,trial)]
x[,`:=`(cases=rpois(.N,3),tests=50,py=10000/365,forecast=rnorm(.N),resistance=runif(.N),nets=runif(.N),staff=runif(.N),stock=runif(.N),history=runif(.N),coverage=runif(.N))]
stopifnot(nrow(D2(x))==2)
cat('D2 pass\n')
stopifnot(abs(basket(c(1,2),c(1000,1000),c(1,1),1,diag(2),c(1,1),c(2,2),c(3,3))-3)<1e-8)
x=CJ(market=1:80,month_index=1:60);x[,origin:=ceiling(market/2)];x[,`:=`(heat=rbinom(.N,1,.2),rain=rnorm(.N),conflict=rbinom(.N,1,.1),cost=exp(rnorm(.N)))]
stopifnot(nrow(D3(x))==9)
cat('D3 pass\n')
x=data.table(id=i,age=sample(6:35,4000,T),weight=runif(4000,.4,2),enrol=0,plant=1,harvest=100,dietdate=155,visit=280,heat=rbinom(4000,1,.2),wealth=rnorm(4000),rain=runif(4000),income=rnorm(4000),ill=rbinom(4000,1,.2),diet=rnorm(4000),death=rbinom(4000,1,.04),wasted=rbinom(4000,1,.2))
x[,dead_before_diet:=death*rbinom(.N,1,.25)]
x[dead_before_diet==1,diet:=NA_real_];x[death==1,wasted:=NA_real_]
stopifnot(all(is.finite(D4(x))))
cat('D4 pass\n')
z=fread('results/C4_pilot.csv');stopifnot(all(abs(z$estimate-z$positive-z$negative)<1e-8),all(abs(z$se^2-z$se_pos^2-z$se_neg^2-2*z$covariance)<1e-8))
z=fread('results/C1_pilot.csv');stopifnot(nrow(z)==8,all(z$support>=10),all(is.finite(z$se)))
cat('C1 C4 checks pass\n')

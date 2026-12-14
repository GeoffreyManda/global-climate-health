library(data.table); library(splines)
setDTthreads(2)
q=function(v,p)as.numeric(quantile(v,p,type=1))
cb=function(z,B,delay){
 n=nrow(z)
 do.call(cbind,lapply(seq_len(ncol(z)),function(i){
  lags=sapply(delay+seq_len(nrow(B))-1L,function(k)shift(z[,i],k))
  lags %*% B
 }))
}
prepare=function(pairs,ref,y,L,df,night,omit=FALSE,summer=FALSE){
 stopifnot(all(diff(pairs$start)==1),all(diff(y$date)==1),all(!is.na(y$death)),all(y$population>0))
 day=q(ref$day,c(.5,.9,.95,.975))
 nn=q(ref$night,c(.5,.9,.95,.975))
 bd=ns(pairs$day,knots=day[1:2]);bn=ns(pairs$night,knots=nn[1:2])
 dc=day[1];nc=nn[1]
 e=function(d,n)if(night)cbind(predict(bd,d),predict(bn,n),(d-dc)*(n-nc)/100) else predict(bd,d)
 B=ns(0:L,knots=exp(seq(0,log(1+L),length.out=if(L>28) 7 else 4)[-c(1,if(L>28)7 else 4)])-1,intercept=T)
 index=match(y$date,pairs$start)
 E=e(pairs$day,pairs$night)
 exposure=cb(E,B,if(night)2 else 0)[index,,drop=F]
 X=cbind(exposure,model.matrix(~factor(dow)+holiday+ns(year_day,df=df*uniqueN(year)),data=y))
 ok=rep(TRUE,nrow(y))
 if(omit)ok[format(y$date,'%Y-%m')=='1995-07']=FALSE
 fit=glm.fit(X[ok,],y$death[ok],offset=log(y$population[ok]/1e5),family=quasipoisson())
 stopifnot(fit$converged,fit$rank==ncol(X))
 b=fit$coefficients
 mu=exp(drop(X%*%b))
 residual=(y$death-mu*y$population/1e5)*ok
 scores=X*residual
 inv=chol2inv(chol(crossprod(X[ok,]*sqrt(fit$fitted.values))))
 T=inv%*%t(scores)
 h=max(14,L)
 V=tcrossprod(T)
 for(k in 1:h){
  a=tcrossprod(T[,-seq_len(k)],T[,seq_len(ncol(T)-k)])
  V=V+(1-k/(h+1))*(a+t(a))
 }
 se=function(gr)sqrt(pmax(0,drop(gr%*%V%*%gr)))
 diag=data.table(lag_max=L,df=df,omit=omit,phi=sum(fit$residuals^2*fit$weights)/fit$df.residual,resid_ac1=as.numeric(acf(residual,plot=F)$acf[2]),temp_cor=cor(pairs$day[index],pairs$night[index]))
 # Each modified design changes one completed exposure pair or an entire spell.
 contrast=function(j,treat,control){
  a=X[j,,drop=F]; c=a
  cols=seq_len(ncol(exposure))
  a[,cols]=a[,cols]+treat;c[,cols]=c[,cols]+control
  ra=exp(drop(a%*%b));rc=exp(drop(c%*%b))
  list(rd=ra-rc,grad=ra*a-rc*c)
 }
 report=function(rd,gr,label,H,n){
  delta=sum(rd)/n; g=colSums(gr)/n;s=se(g)
  cbind(diag,data.table(label=label,horizon=H,events=n,estimate=delta,se=s,lower=delta-1.96*s,upper=delta+1.96*s))
 }
 if(night){
 if(summer){
  day[1]=median(ref[month(start)%in%6:8,day]);nn[1]=median(ref[month(start)%in%6:8,night])
 }
  end=nrow(y)-L-2L
  base=which(pairs$day[index]>day[3] & seq_len(nrow(y))<=end)
  base=base[vapply(base,function(i)all(ok[i+2+(0:L)]),logical(1))]
  out=list()
  for(v in c(2,4)){
   support=function(d,n)sum(abs(pairs$day[index]-d)<=2 & abs(pairs$night[index]-n)<=2 & ok)
   sup=min(support(day[4],nn[v]),support(day[1],nn[1]))
   if(sup<10)next
   label=if(v==2)'hot_day_p90_night' else 'hot_day_p975_night'
   events=lapply(base,function(i){
    z=E[index[i],]
    contrast(i+2+(0:L), kronecker(e(day[4],nn[v])-z,B),kronecker(e(day[1],nn[1])-z,B))
   })
   out[[label]]=cbind(report(unlist(lapply(events,'[[','rd')),do.call(rbind,lapply(events,'[[','grad')),label,L+1,length(base)),data.table(support=sup,day=day[4],night=nn[v],reference_day=day[1],reference_night=nn[1]))
  }
  return(rbindlist(out))
 }
 hot=pairs$day>day[3]
 ids=split(seq_along(hot), rleid(hot))
 spells=Filter(function(z)hot[z[1]]&&length(z)>=3 && z[1]>=min(index) && max(z[1]+L,tail(z,1))<=max(index),ids)
 if(omit)spells=Filter(function(z)all(ok[match(z[1],index)+0:(L-1)]),spells)
 mid=ref[,.(m=median(day)),by=.(mo=month(start))]
 events=lapply(spells,function(z){
  j=match(z[1],index)+(0:(L-1))
  target=mid$m[match(month(pairs$start[z]),mid$mo)]
  delta=e(target,0)-E[z,,drop=F]
  d=matrix(0,L,ncol(exposure))
  for(i in 1:min(length(z),L)){
   k=i:L;d[k,]=d[k,]+kronecker(delta[i,,drop=F],B[seq_along(k),,drop=F])
  }
  contrast(j,0,d)
 })
 rbindlist(lapply(intersect(c(7,28,60,90,120),1:L),function(H){
  rd=unlist(lapply(events,function(a)a$rd[1:H]))
  gr=do.call(rbind,lapply(events,function(a)a$grad[1:H,,drop=F]))
  n=length(events)
  gp=colSums(gr[rd>=0,,drop=F])/n;gn=colSums(gr[rd<0,,drop=F])/n
  cbind(report(rd,gr,'mean_per_spell',H,n),data.table(positive=sum(pmax(0,rd))/n,negative=sum(pmin(0,rd))/n,covariance=drop(gp%*%V%*%gn),se_pos=se(gp),se_neg=se(gn)))
 }))
}
if(sys.nframe()==0){
 source('code/weather.R')
 c1=rbindlist(lapply(list(c(7,0),c(5,0),c(9,0),c(7,1)),function(x)prepare(pairs,ref,y,7,x[1],TRUE,as.logical(x[2]))))
 fwrite(c1,'results/C1_pilot.csv')
 c4=rbindlist(lapply(list(c(90,7),c(60,7),c(120,7),c(90,5),c(90,9)),function(x)prepare(pairs,ref,y,x[1],x[2],FALSE)))
 fwrite(c4,'results/C4_pilot.csv')
}

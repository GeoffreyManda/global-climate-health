# Synthetic known-truth benchmarks only. Run at programme root.
library(data.table)
setDTthreads(1)
B=as.integer(Sys.getenv('REPS','1000'))
stopifnot(B>=1)
N=600
row=function(method,est,truth,se=NA_real_,target='effect'){
 data.frame(method=method,target=target,estimate=est,truth=truth,se=se)
}
score=function(method,x,truth,target='effect')row(method,mean(x),truth,sd(x)/sqrt(length(x)),target)
lin=function(X,y)lm.fit(as.matrix(X),y)$coefficients
slope=function(name,x,y,b){
 fit=lm.fit(cbind(1,x),y)
 row(name,fit$coefficients[2],b,sqrt(sum(fit$residuals^2)/(length(y)-2)/sum((x-mean(x))^2)))
}
m1=function(s){
 # decision at t, preceding heat and warning at t-1; no overlapping outcome periods
 n=N;old=rnorm(n);past=rbinom(n,1,plogis(old));x=.6*old+rnorm(n); spill=rnorm(n)
 p=plogis(-.4+x+.5*past+.7*spill*(s=='spillover'))
 a=if(s=='deterministic')as.numeric(x>0) else rbinom(n,1,p)
 b=-1.2-.3*x
 mu=2+x+.7*past+.5*old+spill*(s=='spillover')
 y=mu+a*b+rnorm(n)
 base=row('unadjusted',mean(y[a==1])-mean(y[a==0]),mean(b))
 if(s=='deterministic'){
  i=abs(x)<.5
  return(rbind(base,row('full_population_suppressed',NA,mean(b)),row('local_linear_at_cutoff',lin(cbind(1,x,a,x*a)[i,],y[i])[3],-1.2,target='local_effect')))
 }
 # Analyst cannot observe spillover. Post-decision proxy induces leakage.
 z=cbind(1,x,past,old)
 if(s=='leakage')z=cbind(z,y+.5*a+rnorm(n))
 ph=glm.fit(z,a,family=binomial())$fitted.values
 yh=function(k)drop(z%*%lin(z[a==k,,drop=F],y[a==k]))
 u=yh(1);v=yh(0)
 dr=u-v+a*(y-u)/ph-(1-a)*(y-v)/(1-ph)
 rbind(base,score('inverse_weight',y*(a/ph-(1-a)/(1-ph)),mean(b)),score('augmented',dr,mean(b)),score('threshold_vs_never',dr*(x>0),mean(b*(x>0)),'policy_value'))
}
m2=function(s){
 # Analytic moments E[max(X,0)] for X normal, fixed effect per warning.
 h=rnorm(N);nat=h-.5;uptake=switch(s,full=1,partial=.35,adverse=.8)
 eff=if(s=='adverse').4 else -1.5
 k=eff*uptake
 y=function(x,a) pmax(x,0)+k*a
 fixed=function(x)y(x,x>1)
 Epos=function(m)dnorm(m)+m*pnorm(m)
 rbind(score('warning',y(h,1)-y(h,0),k,'warning'),
 score('cap_heat',y(pmin(h,1),h>1)-fixed(h),-Epos(-1),'shift'),
 score('climate',fixed(h)-fixed(nat),Epos(0)-Epos(-.5)+k*(pnorm(1.5)-pnorm(1)),'attribution'))
}
m3=function(s){
 # Source cluster intercepts have known variance 0.25. Held-out recipient intercept cancels.
 shift=if(s=='poor_overlap')3 else .65
 x=rnorm(N);v=rnorm(N);xt=rnorm(N,shift);vt=rnorm(N,.6);a=rbinom(N,1,.5)
 group=rep(1:20,each=N/20)
 y=x+v+a*(1+.7*x+.6*v)+rnorm(20,sd=.5)[group]+rnorm(N)
 truth=mean(1+.7*xt+.6*vt)
 z=cbind(1,x,v);t=cbind(1,xt,vt)
 if(s=='hidden_modifier'){z=z[,1:2];t=t[,1:2]}
 D=cbind(z,z*a)
 # GLS inverse for I + 0.25 J within each cluster.
 inv=function(X)X-rowsum(X,group)[group,,drop=FALSE]/(4+N/20)
 beta=solve(crossprod(D,inv(D)),crossprod(D,inv(matrix(y))))
 pred=mean(t%*%tail(beta,ncol(t)))
 e=glm.fit(rbind(z,t),rep(0:1,each=N),family=binomial())$fitted.values[1:N]
 odds=e/(1-e);w=odds/mean(odds)
 wa=function(q)weighted.mean(q[a==1],w[a==1])-weighted.mean(q[a==0],w[a==0])
 rbind(row('random_intercept',pred,truth),row('selection_odds',wa(y),truth),row('augmented_transport',pred+wa(y-drop(D%*%beta)),truth),row('source_only',mean(y[a==1])-mean(y[a==0]),truth),row('effective_fraction',1/mean(w^2),NA,target='overlap_diagnostic'))
}
m4=function(s){
 x=rnorm(N,25,3);b=.65;y=b*x+rnorm(N,sd=2)
 sigma=switch(s,low=1,terrain=3,migration=2)
 common=if(s=='migration')rnorm(N,sd=3) else rep(0,N)
 proxies=matrix(rnorm(10*N,sd=sigma),N)+x+common
 v=proxies[,1];avg=rowMeans(proxies);i=1:150;j=151:N
 k=lin(cbind(1,v[i]),x[i])[2]
 rbind(slope('single_point',v,y,b),slope('four_point_mean',rowMeans(proxies[,1:4]),y,b),slope('ten_draw_mean',avg,y,b),row('validation_calibration',lin(cbind(1,v[j]),y[j])[2]/k,b))
}
m5=function(s){
 r=if(s=='correlated').97 else .3
 x=rnorm(N);u=rnorm(N);z=r*x+sqrt(1-r^2)*u
 l=.8*x+rnorm(N);p=z+.5*l
 delta=.5
 yfun=function(h,m,q)h+.6*m+q+.7*h*q
 y=yfun(x,l,p)+rnorm(N)
 truth=mean(yfun(x-delta,l-.8*delta,p-(r+.4)*delta-delta)-yfun(x,l,p))
 if(s=='error'){x=x+rnorm(N);p=p+rnorm(N)}
 h=x-delta;m=l-lin(cbind(1,x),l)[2]*delta
 shift=function(m){
  k=lin(cbind(1,x,l),p)
  p+k[2]*(h-x)+k[3]*(m-l)-delta
 }
 est=function(m,interaction=T){
  q=shift(m)
  D=cbind(1,x,l,p);F=cbind(1,h,m,q)
  if(interaction){D=cbind(D,x*p);F=cbind(F,h*q)}
  mean((F-D)%*%lin(D,y))
 }
 rbind(row('joint_g_computation',est(m),truth),row('additive',est(m,F),truth),row('fixed_mediator',est(l),truth),
 row('lag_interaction_only',mean(cbind(h-x,shift(m)-p,h*shift(m)-x*p)%*%lin(cbind(1,x,p,x*p),y)[-1]),truth))
}
strategies=as.matrix(expand.grid(rep(list(0:1),5)))
m6=function(s){
 # Four equally likely budget states. Independent comparison enumerates all permutations of common cost and demand shocks.
 x=c(-1,-.5,.5,1);rho=switch(s,linked=.5,volatile=.85,equity=.55)
 C=outer(1+rho*x,runif(5,15,45))
 v=runif(5,28,75);eq=if(s=='equity')c(2,2,1,1,1) else rep(1,5)
 H=outer(1+.4*x,v*eq)
 cost=C%*%t(strategies);ben=H%*%t(strategies);bud=100
 payoff=function(b,c)b-c-2*pmax(c-bud,0)
 joint=payoff(ben,cost);ii=rep(1:4,each=4);jj=rep(1:4,4)
 ind=payoff(ben[ii,],cost[jj,])
 best=function(value,allowed)which.max(ifelse(allowed,value,-Inf))
 ok=colMeans(cost)<=bud
 opt=best(colMeans(joint),ok)
 dec=c(joint=opt,independent=best(colMeans(ind),ok),robust=best(apply(joint,2,min),apply(cost,2,max)<=bud))
 do.call(rbind,lapply(names(dec),function(n){
  k=dec[[n]];reg=mean(joint[,opt]-joint[,k])
  stopifnot(reg> -1e-8, n!='robust'||all(cost[,k]<=bud))
  rbind(row(n,reg,0,target='regret'),row(n,mean(cost[,k]>bud),NA,target='overspend_probability'),row(n,mean((H[,1:2,drop=F]%*%strategies[k,1:2])/eq[1]),NA,target='priority_group_gain'))
 }))
}
scenarios=list(c('baseline','deterministic','leakage','spillover'),c('full','partial','adverse'),c('baseline','hidden_modifier','poor_overlap'),c('low','terrain','migration'),c('baseline','correlated','error'),c('linked','volatile','equity'))
run=function(i){
 set.seed(20261214+i)
 fun=get(paste0('m',i))
 r=rbindlist(lapply(scenarios[[i]],function(s){
  tm=system.time({v=rbindlist(lapply(seq_len(B),function(j)fun(s)),idcol='replicate')})
  v[, `:=`(scenario=s,seconds=tm[['elapsed']],study=paste0('M',i))]
 }))
 r[,error:=estimate-truth]
 q=r[,.(runs=.N,estimated=sum(is.finite(estimate)),mean_value=mean(estimate,na.rm=T),mean_reference=mean(truth),bias=mean(error,na.rm=T),mcse_bias=sd(error,na.rm=T)/sqrt(sum(is.finite(error))),rmse=sqrt(mean(error^2,na.rm=T)),coverage=mean(abs(error)<=qnorm(.975)*se,na.rm=T),elapsed_s=seconds[1]),by=.(study,scenario,target,method)]
 fwrite(q,paste0('results/M',i,'_simulation.csv'),na='NA')
 q
}
answers=parallel::mclapply(1:6,run,mc.cores=min(3,as.integer(Sys.getenv('CORES','3'))),mc.set.seed=FALSE)
stopifnot(all(vapply(answers,is.data.frame,logical(1))))
print(rbindlist(answers)[,.(scenarios=uniqueN(scenario),runs=unique(runs)),by=study])

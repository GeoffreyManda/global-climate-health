# Exploratory M6 extension. Unlike the additive comparison, quantity delivered
# depends on the ratio between the available budget and the contracted cost.
set.seed(20261230)
options(warn=2)
S=as.matrix(expand.grid(rep(list(0:1),5)))
B=100
states=c(-1,-.5,.5,1)
grid=expand.grid(1:4,1:4)
one=function(volatility){
 C=outer(1+volatility*states,runif(5,15,45))%*%t(S)
 H=outer(1+.4*states,runif(5,28,75))%*%t(S)
 payoff=function(c,h)h*pmin(1,B/pmax(c,.001))-pmin(c,B)
 J=payoff(C,H)
 I=payoff(C[grid[,1],],H[grid[,2],])
 pick=function(m)which.max(ifelse(colMeans(C)<=B,colMeans(m),-Inf))
 k=pick(J);a=pick(I)
 r=which.max(ifelse(apply(C,2,max)<=B,apply(J,2,min),-Inf))
 stopifnot(all(C[,r]<=B),mean(J[,k]-J[,a])>=-1e-10)
 c(disagree=a!=k,regret_independent=mean(J[,k]-J[,a]),regret_robust=mean(J[,k]-J[,r]),delivery_shortfall=mean(C[,k]>B))
}
t=do.call(rbind,lapply(c(.0,.5,.85),function(v){
 z=replicate(1000,one(v))
 data.frame(volatility=v,outcome=rownames(z),mean=rowMeans(z),mcse=apply(z,1,sd)/sqrt(ncol(z)),iterations=ncol(z))
}))
stopifnot(abs(t$mean[t$volatility==0 & t$outcome=='regret_independent'])<1e-8)
write.csv(t,'results/M6_partial_delivery.csv',row.names=FALSE)

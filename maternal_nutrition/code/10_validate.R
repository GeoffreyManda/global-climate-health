# Derivative and null-contrast checks evaluated on observed registry rows.
source('code/07_observed.R')
a=neonatal()
q=pregnancy('A3')
stopifnot(abs(q[scenario=='interaction',rd]-q[scenario=='both',rd]+q[scenario=='cool',rd]+q[scenario=='pm',rd])<1e-10)
same=copy(wx)
wx[,talt:=tmin];wx[,talt7:=tmin7]
stopifnot(abs(neonatal()[scenario=='cool',rd])<1e-12,
 abs(pregnancy('A2')[scenario=='cool',rd])<1e-12,abs(pregnancy('A4')[scenario=='cool',rd])<1e-12)
# Each unit retains all its event-free calendar intervals in calc.
wx=same
x=copy(events[gw%between%c(28,45)&singleton==TRUE&maternal%between%c(10,55)])
x=x[,.(startn=.N),by=.(yr,maternal)]
x=x[rep(seq_len(nrow(x)),each=2L)]
x[,t:=rep(c(1L,2L),.N/2)]
x[,at:=startn]
X=model.matrix(~t+I(maternal/40)+I(yr-2022),x)
one=list(beta=c(-3,.5,-.4,.02));two=list(beta=c(-4,-.2,.3,.04))
for(kind in c('live','fetal'))for(single in c(T,F)){
 fn=function(theta)calc(x,X,X,list(beta=theta[1:4]),list(beta=theta[5:8]),kind,single)
 b0=c(one$beta,two$beta)
 g=fn(b0)$grad
 num=sapply(1:8,function(i){h=rep(0,8);h[i]=1e-5;(fn(b0+h)$risk-fn(b0-h)$risk)/2e-5})
 stopifnot(max(abs(g-num))<1e-8)
}
cat('Passed null heat-shift checks for A1, A2 and A4, four A3 scenario identity, and analytic-gradient checks.\n')

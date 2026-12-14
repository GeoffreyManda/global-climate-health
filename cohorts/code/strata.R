stopifnot(nrow(x)==2140)
fwrite(x[,.(pairs=.N,clusters=uniqueN(psu),joint_events=sum(joint),weighted_joint=weighted.mean(joint,wt)),.(missing=is.na(strata))],'results/B4_missing_strata.csv')
sensitivity=function(a,rule){
 d=svydesign(~psu,strata=~strata,weights=~wt,nest=T,data=a)
 p=svymean(~joint,d)
 cbind(data.table(rule,n=nrow(a),joint_pct=100*coef(p)[1],se=100*SE(p)[1]),model(rule,d,'temp'))
}
a=copy(x)
a[,strata:=interaction(reg,rural,drop=T)]
fwrite(rbind(sensitivity(x[!is.na(strata)],'recorded complete only'),sensitivity(a,'region by rural proxy')),'results/B4_strata.csv')

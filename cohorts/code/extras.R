# Household wash data preceding the first day of the exposure window
prior=a[!is.na(wash)][order(index),.(hdate=index[1],score0=as.numeric(wash[1])),hh]
dw=merge(d[n==14],merge(p[,.(unit=id,hh)],prior,by="hh"),by="unit")
dw=dw[hdate<index-28]
dw[,full:=as.integer(score0==8)]
run("D1_WASH",dw,"y~heat+heat:full+prec|unit+season+yr+block","heat:full")
run("D1_rain",d[n==14],"y~heat+prec+heat:prec|unit+season+yr+block","heat:prec")
# Prediction in an entire unseen health centre under both randomised arms.
bv=b[,.(y,red,centre=as.integer(hc),age=as.numeric(age_adm),muac=as.numeric(muac_adm),whz=as.numeric(whz_adm),female=as.numeric(sex))]
cv=rbindlist(lapply(unique(bv$centre),function(k){
 train=bv[centre!=k];test=bv[centre==k]
 stopifnot(uniqueN(test$red)==2)
 mod=lm(y~red*(age+muac+whz+female),train)
 a0=predict(mod,transform(test,red=0));a1=predict(mod,transform(test,red=1))
 data.table(centre=k,n=nrow(test),reduced=sum(test$red),observed=test[red==1,mean(y)]-test[red==0,mean(y)],predicted=mean(a1-a0),pooled=train[red==1,mean(y)]-train[red==0,mean(y)],outside=sum(a0<0|a0>100|a1<0|a1>100))
}))
fwrite(cv[order(centre)],"results/M3_centres.csv")

source("code/read.R")
setDTthreads(2)
stopifnot(nrow(p)==2145,!anyDuplicated(p$id),nrow(m)==1848829)
w=rbindlist(lapply(fread("results/weather_sources.csv")$file,function(f){
 x=jsonlite::fromJSON(f)$daily
 data.table(day=as.IDate(x$time),site=gsub('_',' ',tools::file_path_sans_ext(basename(f))),temp=x$temperature_2m_max)
}))
stopifnot(nrow(w)==9*10958,all(complete.cases(w)))
w[,mo:=month(day)]
w[,':='(hot=as.numeric(temp>quantile(temp,.95)),warm=as.numeric(temp>quantile(temp,.90))),.(site,mo)]
rain=jsonlite::fromJSON("data/rain.json",simplifyVector=FALSE)
rr=rbindlist(lapply(seq_along(rain),function(j){v=rain[[j]]$daily; data.table(site=fread("results/weather_sources.csv")$country[j],day=as.IDate(unlist(v$time)),rain=unlist(v$precipitation_sum))}))
w=merge(w,rr,by=c("site","day"));stopifnot(nrow(w)==9*4018,all(complete.cases(w)),length(w$rain)==9*4018,min(w$rain)>=0)
fwrite(m[,.(rows=.N,dated=sum(!is.na(day)),exact=sum(day==dob+age,na.rm=T),median_offset=median(as.numeric(day-dob)-age,na.rm=T),within7=mean(abs(as.numeric(day-dob)-age)<=7,na.rm=T)),site],"results/date_check.csv")
link=function(x,k,den=1){
 wx=w[,.(end=day,heat=frollsum(hot,k)/den,h90=frollsum(warm,k)/den,prec=frollsum(rain,k)/100),site]
 x=merge(x,wx,by=c("site","end"),all.x=T)
 stopifnot(!anyNA(x$heat))
 x[,':='(season=paste(site,month(index)),yr=year(index))]
 x}
allres=list(); counts=list(); omitted=list()
run=function(name,x,form,term="heat",g="site"){
 x=copy(x);x[,group:=as.character(get(g))]
 fit=function(x)feols(as.formula(form),x,notes=F,warn=F,fixef.rm="none")
 fit0=fit(x);b=coef(fit0)[term]
 gr=unique(x$group);k=length(gr)
 jk=sapply(gr,function(s)coef(fit(x[group!=s]))[term])
 se=sqrt((k-1)/k*sum((jk-mean(jk))^2));ci=qt(.975,k-1)*se
 stopifnot(is.finite(b),is.finite(se))
 allres[[name]]<<-data.table(model=name,n=nobs(fit0),groups=k,estimate=b,se=se,lo=b-ci,hi=b+ci,formula=form,term=term)
 omitted[[name]]<<-data.table(model=name,omitted=gr,beta=jk)
 counts[[name]]<<-x[,.(rows=.N,units=uniqueN(unit),outcome_mean=mean(y),heat_min=min(heat),heat_mean=mean(heat),heat_max=max(heat)),site][,model:=name]
}
z=m[between(age,700,760)&between(z,-6,6)]
z[,dist:=abs(age-730)]
z=z[order(dist,age),.SD[1],id]
z[,':='(end=dob+364,index=dob,unit=id,y=z,weight=as.numeric(bw))]
z=link(z,365,10)
fwrite(merge(p[,.(enrolled=.N),site],z[,.(measured=.N,stunted=sum(y< -2)),site],by="site",all.x=T),"results/B1_flow.csv")
f="y~heat+prec+sex+age|season+yr"
run("B1",z[site!="Pakistan"],f)
run("B1_all_available",z,f)
run("B1_p90",z[site!="Pakistan"],sub("heat","h90",f),"h90")
run("B1_weight",z[site!="Pakistan"&!is.na(weight)],sub("age","age+weight",f))
a=a[!is.na(level)&!is.na(day)]
a[,':='(index=as.IDate(day),unit=hh,y=100*as.numeric(level%chin%c("Moderately food insecure","Severely food insecure")),age=as.numeric(age))]
a[,end:=index-31]
a=link(a,90,1)
a=a[,if(.N>1).SD,unit]
f="y~heat+prec+age|unit+season+yr"
run("B3",a[target=="In target window"],f)
run("B3_all",a,f)
run("B3_p90",a[target=="In target window"],sub("heat","h90",f),"h90")
d=m[between(age,0,727)&age%%28>=14&!is.na(care)&!is.na(day)]
d[,block:=age%/%28]
d=d[,.(n=uniqueN(age),y=100*any(care=="Yes"),study=100*any(diar=="Yes"),index=min(day-age)+28*(block[1]+1),birth=dob[1],nd=uniqueN(day-age)),.(unit=id,site,block)]
d=d[n>=12&nd==1]
d[,end:=index-15]
d=link(d,14)
f="y~heat+prec|unit+season+yr+block"
run("D1",d[n==14],f)
run("D1_p90",d[n==14],sub("heat","h90",f),"h90")
run("D1_12days",d,f)
run("D1_study",d[n==14],sub("y~","study~",f))
ds=d[n==14,.(unit,site,block,index=birth+28*(block+1),y)]
ds[,end:=index-15]
run("D1_birth_clock",link(ds,14),f)
b[,':='(site="Burkina Faso",unit=id,idx=as.integer(month_adm),y=100*(haven::as_factor(exit_rsn)=="Recovered"),red=as.numeric(haven::as_factor(dosage)=="Reduced"))]
b[,index:=as.IDate(seq(as.Date("2016-10-01"),by="month",length.out=22)[idx])]
b[,end:=index-1]
b=link(b,30,1);b[,mo:=month(index)]
f="y~heat+prec+red+age_adm+sex+muac_adm+whz_adm|mo+yr+hc"
run("B2",b,f,g="idx")
run("B2_no20",b[idx!=20],f,g="idx")
run("B2_dose",b,"y~red|idx+hc","red","idx")
run("B2_interaction",b,"y~red+red:heat|idx+hc","red:heat","idx")
fwrite(b[,.(children=.N,recovered=sum(y==100),heat_days=heat[1]),idx][order(idx)],"results/B2_months.csv")
source("code/extras.R")
for(nm in c("allres","counts","omitted"))fwrite(rbindlist(get(nm)),paste0("results/",nm,".csv"))

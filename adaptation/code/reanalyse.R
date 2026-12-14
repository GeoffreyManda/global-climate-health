library(data.table)
setDTthreads(2)
dir.create("results/empirical",showWarnings=FALSE)
write=function(d,x)fwrite(d,paste0("results/empirical/",x,".csv"),na="NA")
# Reproduce the released country-level contrasts without assigning them causal meaning.
cov=fread("data/eu_countries.csv")
cities=fread("data/eu_cities.csv")
co=fread("data/af_table_countries_hws0.csv")[year=="period2"]
tr=fread("data/af_table_countries_hws1.csv")[year=="period2"]
stopifnot(identical(co$country,tr$country),all(co$country==sub("United Kingdom","UK",cov$countryname)),all(co$region==cov$Region),all(co$hwsclass==cov$HWSclass),all(complete.cases(co)),all(complete.cases(tr)))
# Read partner uncertainty draws. These are released estimates, not synthetic fixtures.
m=function(k,a){
 d=fread(paste0("data/",k,"simlist_1_hws",a,".csv"))
 stopifnot(all(d$region==co$region),all(d$class==co$hwsclass),identical(names(d)[1:1000],as.character(1:1000)))
 as.matrix(d[,1:1000,with=FALSE])
}
an0=m("an",0);an1=m("an",1);af0=m("af",0);af1=m("af",1)
stopifnot(max(abs(rowMeans(an0)-co$AN))<.5,max(abs(rowMeans(an1)-tr$AN))<.5)
r=data.table(country=co$country,region=co$region,start=cov$HWSstart,without=co$AN,with_plan=tr$AN,
 avoided_per100k=co$AN-tr$AN,relative_HAF=100*(1-tr$AF/co$AF),metadata_avoided_per100k=-cov$ANdiff,
 metadata_relative_HAF=-cov$Afdiff,low=apply(an0-an1,1,quantile,.025),high=apply(an0-an1,1,quantile,.975))
r=merge(r,cities[,.(cities=.N,study_pop=sum(pop)),by=countryname],by.x="country",by.y="countryname",sort=F)
stopifnot(identical(r$country,co$country))
registry=fread("results/E2_registry.csv")
r=merge(r,registry[,.(country=sub("United Kingdom","UK",country),first_listed)],by="country",all.x=T,sort=F)
stopifnot(identical(r$country,co$country))
r[,registry_minus_study:=first_listed-start]
write(r,"E2_released_contrasts")
sumr=rbindlist(lapply(c(100,1000),function(N){
 idx=1:N
 diff=colMeans(an0[,idx]-an1[,idx])
 rel=100*(1-colMeans(af1[,idx])/colMeans(af0[,idx]))
 data.table(draws=N,n=nrow(r),cities=sum(r$cities),mean_avoided=mean(r$avoided_per100k),low=quantile(diff,.025),high=quantile(diff,.975),
 HAF_reduction_pct=100*(1-mean(tr$AF)/mean(co$AF)),rel_low=quantile(rel,.025),rel_high=quantile(rel,.975),
 metadata_avoided=mean(r$metadata_avoided_per100k),published_avoided=1.8,published_relative_pct=25.2)
}))
write(sumr,"E2_reconciliation")
write(rbindlist(lapply(seq_len(nrow(r)),function(j)data.table(omitted=r$country[j],mean_avoided=mean(r$avoided_per100k[-j]),HAF_reduction_pct=100*(1-mean(tr$AF[-j])/mean(co$AF[-j]))))),"E2_leave_one_out")
# F3: annual per-resident break-even cost per 100,000 units of local value per avoided death.
# No valuation assumed. Scale the columns by local value/death divided by 100,000.
write(r[,.(country,break_even_per_person_per_100k_value=avoided_per100k,low,high,alternate_metadata=metadata_avoided_per100k)],"F3_normalised_ceiling")
# F4 differences in modelled attributable death rate distribution only. Country-level dispersion.
disp=function(x,w){mu=weighted.mean(x,w); c(mean=mu,sd=sqrt(weighted.mean((x-mu)^2,w)),mad=weighted.mean(abs(x-mu),w),
                           range=diff(range(x)),gini=sum(outer(w,w)*abs(outer(x,x,"-")))/(2*mu*sum(w)^2))}
dist=rbindlist(lapply(c("equal_country","study_city_population"),function(k){
 w=if(k=="equal_country")rep(1,nrow(r))else r$study_pop
 d0=disp(r$without,w);d1=disp(r$with_plan,w)
 delta=vapply(1:ncol(an0),function(j)disp(an1[,j],w)-disp(an0[,j],w),numeric(5))
 data.table(weights=k,metric=names(d0),without=d0,with_plan=d1,difference=d1-d0,low=apply(delta,1,quantile,.025),high=apply(delta,1,quantile,.975))
}))
write(dist,"F4_country_dispersion")
# F1/F2 equivalent area-days = global area-time fraction times 365.
# Monthly means and daily means have different threshold interpretations.
x=fread("../results/F1_F2_global_temperature.csv")
x[,period:=fcase(frequency=="day","2010-2014",year<2015,"1995-2014",year<2051,"2031-2050",default="2081-2100")]
tmp=x[,.(years=.N,eq_days=365*mean(area_time_fraction_above_30C),min=365*min(area_time_fraction_above_30C),max=365*max(area_time_fraction_above_30C)),by=.(experiment,frequency,period)]
stopifnot(all(tmp[frequency=="day",years]==5),all(tmp[frequency=="Amon",years]==20))
tmp[,historical_eq_days:=eq_days[experiment=="historical"],by=frequency]
tmp[, `:=`(ratio=eq_days/historical_eq_days,difference=eq_days-historical_eq_days)]
write(tmp,"F1_F2_area_days")
print(sumr);print(dist);print(tmp)
# Check robustness to the alternative absolute reduction in eu_countries.csv.
# No country population is extrapolated to a national cost or death total.
alt=copy(r)
alt[,alternative_with:=without-metadata_avoided_per100k]
stopifnot(all(alt$alternative_with>0))
write(rbindlist(lapply(c("equal_country","study_city_population"),function(k){
 w=if(k=="equal_country")rep(1,nrow(alt))else alt$study_pop
 b0=disp(alt$without,w); b1=disp(alt$with_plan,w); b2=disp(alt$alternative_with,w)
 data.table(weights=k,metric=names(b0),without=b0,released_table=b1,substituted_metadata_effect=b2)
})),"F4_metadata_sensitivity")

# All summaries in this script use real public records. No effectiveness estimation.
library(data.table)
setDTthreads(2)
dir.create("results", showWarnings=FALSE)
save_csv=function(x, file) fwrite(x,file.path("results",paste0(file,".csv")),na="NA")
wdir=function(id) jsonlite::read_json(paste0("data/",id,".json"),simplifyVector=TRUE)[[2]]
wb=wdir("economies")
countries=data.table(iso=wb$id,economy=wb$name,region=trimws(wb$region$value),income=wb$incomeLevel$id)[region!="Aggregates"]
stopifnot(!anyDuplicated(countries$iso))
for(id in c("SH.DYN.MORT","SH.DYN.NMRT","SH.XPD.GHED.PC.CD","SP.POP.TOTL")){
 a=wdir(id)
 stopifnot(all(a$date=="2023"),!anyDuplicated(a$countryiso3code[a$countryiso3code!=""]))
 countries[,(id):=a$value[match(iso,a$countryiso3code)]]
}
# F2 descriptive 2023 benchmark. Mortality rates per thousand live births.
countries[, `:=`(neonatal_gap=SH.DYN.NMRT-12,under5_gap=SH.DYN.MORT-25)]
stopifnot(countries[!is.na(neonatal_gap+under5_gap),all(SH.DYN.MORT>=SH.DYN.NMRT)])
save_csv(countries,"F2_F3_economies_2023")
save_csv(countries[,.(economies=.N,both_reported=sum(complete.cases(neonatal_gap,under5_gap)),neonatal_above=sum(neonatal_gap>0,na.rm=T),under5_above=sum(under5_gap>0,na.rm=T)),by=region],"F2_baseline")
# F3/F4 public financing context; neither available budget nor inequality within economies.
save_csv(countries[!is.na(SH.XPD.GHED.PC.CD)&SP.POP.TOTL>0,.(economies=.N,median_USD=median(SH.XPD.GHED.PC.CD),population_weighted_USD=weighted.mean(SH.XPD.GHED.PC.CD,SP.POP.TOTL)),by=income],"F4_public_finance_2023")
# E1 archive, UGC-level rows clustered into WFO events. UTC prodissue to valid start.
files=list.files("data",pattern="^iem_.*csv$",full.names=TRUE)
alerts=rbindlist(lapply(files,function(f){
 d=fread(f,select=c("wfo","utc_issue","utc_prodissue","phenomena","significance","eventid","status","ugc","vtec_year","product_id"))
 stopifnot(all(grepl(d$phenomena[1],f)),uniqueN(d$phenomena)==1,all(paste0(d$phenomena,d$significance)%in%c("EHW","HTY")))
 d[,file:=basename(f)]
}))
alerts[,lead_h:=as.numeric(difftime(as.POSIXct(utc_issue,tz="UTC"),as.POSIXct(utc_prodissue,tz="UTC"),units="hours"))]
events=alerts[,.(rows=.N,zones=uniqueN(ugc),valid_start=min(utc_issue),first_product=min(utc_prodissue),ever_cancel_code=any(status=="CAN"),first_zone_lead_h=min(lead_h[utc_prodissue==min(utc_prodissue)])),by=.(vtec_year,wfo,phenomena,significance,eventid)]
stopifnot(sum(events$rows)==nrow(alerts),!anyNA(events$first_zone_lead_h))
save_csv(events,"E1_warning_events")
save_csv(events[,.(events=.N,rows=sum(rows),offices=uniqueN(wfo),lead_median_h=median(first_zone_lead_h),lead_q25_h=quantile(first_zone_lead_h,.25),lead_q75_h=quantile(first_zone_lead_h,.75),nonpositive_lead=sum(first_zone_lead_h<=0),any_cancel_code=sum(ever_cancel_code)),by=.(vtec_year,phenomena,significance)],"E1_warning_summary")
# E2 published documents. Exact jurisdiction-year duplicates are for human review.
plans=fread("data/action_plans.csv",na.strings=c("","NA"))
plans[, `:=`(publication_rows=.N,review_group=.GRP),by=.(country,state,city,year)]
plans[, `:=`(title_repeated=.N>1),by=.(country,title)]
save_csv(plans[,.(review_group,country,state,city,year,title,language,organization,url,publication_rows,title_repeated)],"E2_document_review")
save_csv(plans[,.(records=.N,first_listed=min(year),last_listed=max(year),missing_source=sum(is.na(url)),same_place_year=sum(publication_rows>1),distinct_titles=uniqueN(title)),by=country][order(-records)],"E2_registry")
# E3 historical locations; no inference on current neonatal services.
stopifnot(tools::md5sum("data/facilities.xlsx")=="3bf56fc31081c8fd798789a3d70564b8")
sites=as.data.table(readxl::read_excel("data/facilities.xlsx"))
sites[,coordinates_ok:=!is.na(Lat)&!is.na(Long)&abs(Lat)<=90&abs(Long)<=180&!(Lat==0&Long==0)]
save_csv(sites[,.(inventory_rows=.N,coordinates_passing_range_check=sum(coordinates_ok),distinct_pairs=uniqueN(.SD[coordinates_ok,.(Lat,Long)]),hospital_label=sum(grepl("hospital|hôpital|hospitalier",`Facility type`,ignore.case=TRUE))),by=Country],"E3_inventory")
# E4 records for both sexes and all migration statuses. Preserve source distinctions.
ilo=fread("data/injuries.csv")[sex=="SEX_T"&classif1=="MIG_STATUS_TOTAL"&is.finite(obs_value)]
stopifnot(all(ilo$indicator=="INJ_NFTL_SEX_MIG_RT"),all(ilo$obs_value>=0))
save_csv(ilo[,.(reported_years=uniqueN(time),first_year=min(time),last_year=max(time),sources=uniqueN(source),multiple_rows_per_year=.N>uniqueN(time)),by=ref_area],"E4_injury_data")
# F1/F2 exact matches in the Pangeo catalogue only. Historical and natural runs paired by model, not random realisation.
catg=fread("data/cmip6.csv")[table_id%in%c("day","Amon") & variable_id=="tas" & experiment_id%in%c("historical","hist-nat","ssp245","ssp370")]
m=dcast(catg,source_id+grid_label+table_id~experiment_id,value.var="member_id",fun.aggregate=uniqueN,fill=0L)
m[, `:=`(f1=historical>0&`hist-nat`>0,f2=historical>0&ssp245>0&ssp370>0)]
save_csv(m,"F1_F2_CMIP6_models")
save_csv(catg[m[f1|f2],on=.(source_id,grid_label,table_id),nomatch=0L][,.(source_id,grid_label,table_id,experiment_id,member_id,version,zstore)],"F1_F2_CMIP6_sources")
print(m[,.(F1_unique_models=uniqueN(source_id[f1]),F2_unique_models=uniqueN(source_id[f2])),by=table_id])
print(countries[,.(n=.N,outcomes=sum(!is.na(neonatal_gap+under5_gap)),expenditure=sum(!is.na(SH.XPD.GHED.PC.CD)),u5=sum(under5_gap>0,na.rm=T),neonatal=sum(neonatal_gap>0,na.rm=T))])
print(list(plans=nrow(plans),countries=uniqueN(plans$country),events=nrow(events),facility_countries=uniqueN(sites$Country),sites=nrow(sites),injury_areas=uniqueN(ilo$ref_area)))
# Additional empirical comparisons. Product lead is not the time at which recipients read the message.
set.seed(20261214)
L=events[,.(total=.N,under6=sum(first_zone_lead_h<6),under12=sum(first_zone_lead_h<12),under24=sum(first_zone_lead_h<24)),by=.(vtec_year,phenomena,wfo)]
B=rbindlist(lapply(c(6,12,24),function(hours)L[,{
 val=get(paste0("under",hours))
 sim=replicate(2000,{idx=sample.int(.N,.N,replace=TRUE);sum(val[idx])/sum(total[idx])})
 .(hours=hours,offices=.N,events=sum(total),below=sum(val),fraction=sum(val)/sum(total),office_lower=quantile(sim,.025),office_upper=quantile(sim,.975))
},by=.(vtec_year,phenomena)]))
save_csv(B,"E1_lead_times")
# Labels can be absent, and one publication may carry several. Do not equate tags with delivered services.
plans[, `:=`(worker=grepl("Occupational",landscapes,ignore.case=T),institution=grepl("Institutional",landscapes,ignore.case=T),missing=is.na(landscapes))]
save_csv(plans[,.(total=.N,tagged=sum(!missing),occupational_tag=sum(worker),institutional_tag=sum(institution),both=sum(worker&institution)),by=country],"E2_metadata_tags")
sites[,coordinate_rows:=.N,by=.(Country,Lat,Long)]
save_csv(sites[,.(all_records=.N,invalid_or_missing=sum(!coordinates_ok),shared_coordinate_rows=sum(coordinates_ok&coordinate_rows>1),unique_coordinate_rows=sum(coordinates_ok&coordinate_rows==1)),by=Country],"E3_geolocation_audit")
# E4 comparability screen. Require a single rate per area/period with unchanged source and note codes.
inj=ilo[time%in%c(2019,2023)]
inj=inj[,if(.N==1).SD,by=.(ref_area,time)]
paired=merge(inj[time==2019],inj[time==2023],by=c("ref_area","source","note_indicator","note_source"),suffixes=c("_2019","_2023"))
paired[,change_per_100k:=obs_value_2023-obs_value_2019]
save_csv(paired,"E4_same_source_nonfatal")
# Deterministic target arithmetic, no climate attribution and no projection of future deaths.
r=countries[complete.cases(neonatal_gap,under5_gap),.(iso,economy,SH.DYN.NMRT,SH.DYN.MORT)]
r[, `:=`(annual_neonatal_reduction=pmax(0,1-(12/SH.DYN.NMRT)^(1/7)),annual_under5_reduction=pmax(0,1-(25/SH.DYN.MORT)^(1/7)))]
save_csv(r,"F2_required_decline_2023_2030")
# Fiscal scale, not a proposed funding rule. Current US dollars, 2023.
s=countries[complete.cases(SH.XPD.GHED.PC.CD,SP.POP.TOTL),.(iso,economy,income,SP.POP.TOTL,SH.XPD.GHED.PC.CD)]
save_csv(rbindlist(lapply(c(.001,.005,.01),function(f)s[,.(iso,economy,income,share=f,per_person_usd=SH.XPD.GHED.PC.CD*f,total_usd=SH.XPD.GHED.PC.CD*SP.POP.TOTL*f)])),"F3_financing_scenarios")
print(B[hours==12]);print(paired[,.N]);print(plans[,.(tagged=sum(!missing),worker=sum(worker),institution=sum(institution))])

source('code/07_observed.R')
a=rbindlist(lapply(c('A2','A3','A4'),function(id){
 r=rbindlist(list(middle=pregnancy(id),early=pregnancy(id,offset=0L),late=pregnancy(id,offset=6L),
 unknown_age_plurality_included=pregnancy(id,unknown=TRUE),omit_intrapartum=pregnancy(id,exclude_intra=TRUE)),idcol='assumption')
 fwrite(r,paste0('results/',id,'_sensitivity.csv'))
 print(r[scenario%in%c('cool','both'),.(study,assumption,scenario,denominator,outcomes,rd)])
 r
}))

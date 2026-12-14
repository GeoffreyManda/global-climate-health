library(haven);library(data.table)
b=as.data.table(read_dta(Sys.glob('../inputs/mango/*main-outcomes*.dta')))
b[,arm:=as.character(as_factor(dosage))]
b[,recovered:=as_factor(exit_rsn)=='Recovered' & los<=120]
stopifnot(nrow(b)==801,all(b$los<=120),!anyNA(b$recovered))
fwrite(b[,.(assigned=.N,recovered=sum(recovered),observed_to_180=sum(recovered&los>=96),extends_beyond_180=sum(recovered&los>96),mean_recovery_day=mean(los[recovered])),arm],'results/B2_windows.csv')

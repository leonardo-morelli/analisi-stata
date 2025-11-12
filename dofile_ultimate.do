/*------------------------------------------------------------------------------
ECONOMIA APPLICATA (QUANTITATIVA)

Capitolo 10 - Regressioni con dati panel
Stock and Watson, Introduzione all'econometrica, quarta edizione

Esercizio empirico 10.2, pagina 294

GRUPPO 9
Simone Porfiri       (0323203)
Valentino Sannino    (0323570)
Andrea Mattei        (0323697)
Leonardo Morelli     (0286348)
Daniele Proietti     (0307300)
------------------------------------------------------------------------------*/

clear

version 18
set more off

*Importare dati excel
import excel using income_democracy, sheet("Data") firstrow
save income_democracy1, replace

label var country "Country"
label var year "Year"
label var code "Country Code"
label var dem_ind "Democracy Index"
label var log_gdppc "Log of GDP per capita"
label var log_pop "Log of Population"
label var age_1 "Population Ages 0-14"
label var age_2 "Population Ages 15-29"
label var age_3 "Population Ages 30-44"
label var age_4 "Population Ages 45-59"
label var age_5 "Population Ages over 60"
label var educ "Average Years of Schooling of Adults"
label var age_median "Age Median"


*Analisi decsrittiva preliminare
describe 
summarize 


*risposta punto a
xtset code year


*risposte punto b
*b.i 
preserve
collapse (min) Min = dem_ind (max) Max = dem_ind (mean) Mean = dem_ind  (sd) StDev = dem_ind (p10) p10th = dem_ind (p25) p25th = dem_ind (p50) p50th = dem_ind (p75) p75th = dem_ind (p90) p90th = dem_ind
asdoc list, title(Tabella punto B i.) replace
restore

*b.ii
list dem_ind if country=="United States" & year==2000
mean dem_ind if country=="United States"

*b.iii
list dem_ind if country=="Libya" & year==2000
mean dem_ind if country=="Libya"

*b.iv
*5 paesi con valore medio dem_ind maggiore di 0.95
preserve
collapse (mean) dem_ind, by(country) 
keep if dem_ind > 0.95  
set seed 19483
gen random = runiform()  
sort random  
list country dem_ind in 1/5 
restore

*5 paesi con valore medio dem_ind minore di 0.10
preserve
collapse (mean) dem_ind, by(country) 
keep if dem_ind < 0.10  
set seed 17583
gen random = runiform()  
sort random  
list country dem_ind in 1/5 
restore

*5 paesi con valore medio dem_ind compreso tra 0.3 e 0.7
preserve
collapse (mean) dem_ind, by(country) 
keep if dem_ind >= 0.3 & dem_ind <= 0.7
set seed 94837
gen random = runiform()  
sort random  
list country dem_ind in 1/5 
restore


*risposte punto c
reg dem_ind log_gdppc, vce(cluster code)
outreg2 using "Tabelle Reg.doc", replace title(Tabella riassuntiva delle regressioni effettuate) ctitle(Model 1) addtext(Country FE, NO, Year FE, NO) addnote("Nelle regressioni stimate con effetti fissi, il termine costante non viene mostrato poiché non è d'interesse primario nella nostra analisi.") dec(3) label


*risposte pundo d
*d.ii
xtset code year 
xtreg dem_ind log_gdppc, fe vce (cluster code)
outreg2 using "Tabelle Reg.doc", append ctitle(Model 2) addtext(Fixed effect, YES, Time Effects, NO) nocons dec(3) label 

*d.iii
xtset code year
xtreg dem_ind log_gdppc if country!="Azerbaijan", fe vce(cluster code)

*d.v 
*Variabili temporali
gen y1960 =(year==1960) 
gen y1965 =(year==1965) 
gen y1970 =(year==1970) 
gen y1975 =(year==1975) 
gen y1980 =(year==1980) 
gen y1985 =(year==1985) 
gen y1990 =(year==1990) 
gen y1995 =(year==1995) 
gen y2000 =(year==2000)

global yeardum "y1965 y1970 y1975 y1980 y1985 y1990 y1995 y2000"
xtset code year

xtreg dem_ind log_gdppc $yeardum, fe vce(cluster code)
test $yeardum
outreg2 using "Tabelle Reg.doc", append ctitle(Model 3) keep (dem_ind log_gdppc) addtext(Fixed effect, YES, Time Effects, YES) nocons dec(3) label 

*d.vi 
xtreg dem_ind log_gdppc log_pop educ age_2 age_3 age_4 age_5 $yeardum, fe vce(cluster code)
outreg2 using "Tabelle Reg.doc", append ctitle(Model 4) keep (dem_ind log_gdppc log_pop educ age_2 age_3 age_4 age_5) addtext(Fixed effect, YES, Time Effects, YES) nocons dec(3) label 

test $yeardum
test age_2 age_3 age_4 age_5
test age_2 age_3 age_4 age_5 educ log_pop


xtreg dem_ind log_gdppc log_pop educ age_median $yeardum, fe vce(cluster code)
outreg2 using "Tabelle Reg.doc", append ctitle(Model 5) keep (dem_ind log_gdppc log_pop educ age_median) addtext(Fixed effect, YES, Time Effects, YES) nocons dec(3) label 

test $yeardum
test age_median educ log_pop

clear
exit














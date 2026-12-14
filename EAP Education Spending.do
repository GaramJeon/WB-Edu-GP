

*******************************************************
* EAP Education Spending (Gemma dataset)
* Input: 3. spendingbylevel_1.dta
* Output: PNG figures + Excel summary table
* Author: Garam Jeon
* Date: 02/12/2026
*******************************************************

clear all
set more off
version 19

*------------------------------------------------------*
* 0) Paths
*------------------------------------------------------*
global root "C:\Users\wb645268\OneDrive - WBG\Desktop\EAP"
global data "$root"
global out  "$root"

*------------------------------------------------------*
* 1) Load data
*------------------------------------------------------*
use "$data\3. spendingbylevel_1.dta", clear

*------------------------------------------------------*
* 2) Define EAP sample (based on wregion2 categories in this dataset)
*   EAP = Eastern Asia + South-eastern Asia + Melanesia + Polynesia + Australia & New Zealand
*------------------------------------------------------*
keep if inlist(wregion2, ///
    "Eastern Asia", ///
    "South-eastern Asia", ///
    "Melanesia", ///
    "Polynesia", ///
    "Australia and New Zealand")


*------------------------------------------------------*
* 3) Regional average: total education spending (% of GDP)
*    Variable: educshare_final (with estimates/imputation; per dataset notes)
*------------------------------------------------------*
preserve
keep if inrange(year, 2010, 2022)
collapse (mean) educshare_final, by(year)
rename educshare_final eap_avg_total
tempfile eap_avg_total
save `eap_avg_total'
restore

merge m:1 year using `eap_avg_total', nogen

*------------------------------------------------------*
* 4) Figure 1: Spaghetti (all EAP countries) + EAP average
*    Add ISO3 labels at the top (optional)
*------------------------------------------------------*
local wbblue "0 51 160"

bys iso3 (year): gen byte lastyear = (year==year[_N])

summ educshare_final if inrange(year, 2010, 2022), meanonly
local ymax = r(max)

gen label_y = `ymax' + 0.2 if lastyear==1 & inrange(year, 2010, 2022)

twoway ///
    (line educshare_final year if inrange(year, 2010, 2022), ///
        sort lcolor(gs12) lwidth(vthin)) ///
    (line eap_avg_total year if inrange(year, 2010, 2022), ///
        sort lcolor("`wbblue'") lwidth(medthick)) ///
    (scatter label_y year if lastyear==1 & inrange(year, 2010, 2022), ///
        mlabel(iso3) msymbol(none) mlabsize(tiny) mlabcolor(gs8)), ///
    title("EAP: Government Education Spending (% of GDP), 2010–2022") ///
    ytitle("% of GDP") xtitle("Year") ///
    yscale(range(0 `=`ymax'+0.6')) ///
    legend(order(2 "EAP average")) ///
    graphregion(color(white)) plotregion(color(white))

graph export "$out\EAP_total_spending_pctGDP_spaghetti_avg.png", replace width(2400)

*------------------------------------------------------*
* 5) Figure 2: Selected countries (KOR/CHN/SGP) total spending (% of GDP)
*------------------------------------------------------*
twoway ///
    (line educshare_final year if iso3=="KOR" & inrange(year, 2010, 2022), sort lwidth(medthin)) ///
    (line educshare_final year if iso3=="CHN" & inrange(year, 2010, 2022), sort lwidth(medthin)) ///
    (line educshare_final year if iso3=="SGP" & inrange(year, 2010, 2022), sort lwidth(medthin)), ///
    title("Selected EAP Countries: Education Spending (% of GDP), 2010–2022") ///
    ytitle("% of GDP") xtitle("Year") ///
    legend(order(1 "Korea" 2 "China" 3 "Singapore")) ///
    graphregion(color(white)) plotregion(color(white))

graph export "$out\EAP_total_spending_pctGDP_KOR_CHN_SGP.png", replace width(2400)

*------------------------------------------------------*
* 6) Figure 3: EAP average spending by level (% of GDP)
*    Variables: edushare_pri edushare_sec edushare_ter
*    (Common coverage: 2012–2022, adjust if needed)
*------------------------------------------------------*
preserve
keep if inrange(year, 2012, 2022)
collapse (mean) edushare_pri edushare_sec edushare_ter, by(year)

twoway ///
    (line edushare_pri year, sort lwidth(medthin)) ///
    (line edushare_sec year, sort lwidth(medthin)) ///
    (line edushare_ter year, sort lwidth(medthin)), ///
    title("EAP: Education Spending by Level (% of GDP), 2012–2022") ///
    ytitle("% of GDP") xtitle("Year") ///
    legend(order(1 "Primary" 2 "Secondary" 3 "Tertiary")) ///
    graphregion(color(white)) plotregion(color(white))

graph export "$out\EAP_spending_by_level_pctGDP_avg.png", replace width(2400)
restore

*------------------------------------------------------*
* 7) Country-level summary table (mean 2010–2022 + 2022 value)
*------------------------------------------------------*
preserve
keep if inrange(year, 2010, 2022)

bys iso3: egen mean_educshare_2010_2022 = mean(educshare_final)
bys iso3: egen val2022 = max(cond(year==2022, educshare_final, .))

keep iso3 countryname mean_educshare_2010_2022 val2022
duplicates drop
sort mean_educshare_2010_2022

export excel using "$out\EAP_edu_spending_summary.xlsx", firstrow(variables) replace
restore

*------------------------------------------------------*
* 8) Notes (for email / documentation)
*------------------------------------------------------*
di "Done. Outputs saved to: $out"








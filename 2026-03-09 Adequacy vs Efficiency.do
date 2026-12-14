

*************************************************************
*  Adequacy vs Efficiency   
*************************************************************

clear all

* WB Laptop
if c(username)=="wb627960" {
	global Comp = "C:\Users\wb627960\OneDrive - WBG\Documents\EF"
	}

global Output "$Comp\Analysis with 3 Indexes\Output"
	
pwd


*=======================================================================
* Merge Indexes with HCI 2020 Data   
*=======================================================================

use "hci_plus_index_panel", clear

keep if year == 2020

rename iso3c iso3
save "hci_2020", replace

use "3 Indexes.dta", clear
merge 1:1 iso3 using "hci_2020"
/*
    Result                      Number of obs
    -----------------------------------------
    Not matched                            55
        from master                        55  (_merge==1)
        from using                          0  (_merge==2)

    Matched                               218  (_merge==3)
    -----------------------------------------
*/
drop _merge
rename year hci_year

save "3_Indexes_HCI_2020.dta", replace


*=======================================================================
* Merge Indexes with HCI 2025 Data   
*=======================================================================

use "hci_plus_index_panel", clear

keep if year == 2025

rename iso3c iso3
save "hci_2025", replace

use "3 Indexes.dta", clear
merge 1:1 iso3 using "hci_2025"
/*
    Result                      Number of obs
    -----------------------------------------
    Not matched                            55
        from master                        55  (_merge==1)
        from using                          0  (_merge==2)

    Matched                               218  (_merge==3)
    -----------------------------------------
*/
drop _merge
rename year hci_year

save "3_Indexes_HCI_2025.dta", replace


*=======================================================================
* Scatter Plot with 4 Quadrants: LAYS 2020  
*=======================================================================

use "3_Indexes_HCI_2020.dta", clear

sum mep_pctadeq effic_lays eq_all 

br iso3 Country mep_pctadeq effic_lays eq_all
// GAB has Equity Index, but we dropped it in the Adequacy data 

br iso3 Country mep_pctadeq effic_lays eq_all ///
	if !missing(mep_pctadeq) | !missing(effic_lays) | !missing(eq_all)

br iso3 Country mep_pctadeq effic_lays ///
	if !missing(mep_pctadeq) | !missing(effic_lays) 

drop if iso3 == "LUX" 	
	
graph twoway ///
    scatter effic_lays mep_pctadeq if WBincgrp == "Low income", ///
        msize(vsmall) ms(solid) mcolor(red) ///
    || scatter effic_lays mep_pctadeq if WBincgrp == "Lower middle income", ///
        msize(medium) ms(oh) mcolor(orange) ///	
    || scatter effic_lays mep_pctadeq if WBincgrp == "Upper middle income", ///
        msize(vsmall) ms(triangle) mcolor(green) ///				
    || scatter effic_lays mep_pctadeq if WBincgrp == "High income", ///
        msize(vsmall) ms(square) mcolor(navy) ///		
    || scatter effic_lays mep_pctadeq, ///
        msym(none) mlab(iso3) mlabp(12) mlabcolor(navy) mlabsize(tiny) ///
    legend(on order(1 "LICs" 2 "LMICs" 3 "UMICs" 4 "HICs") ///
           cols(1) size(small) region(lstyle(none)) pos(11) ring(0)) ///
    plotregion(style(none) margin(r=5 l=1 t=1 b=1)) ///
    ytitle("Cost-Adjusted Efficiency Index", size(small)) ///
    xtitle("Adequacy Index", size(small)) ///
    xlab(0(0.4)2, labsize(small) nogrid) ylab(0(0.2)1, labsize(small) nogrid) ///
    xscale(range(0 2)) yscale(range(0 1)) ///
    yline(0.5, lpattern(dash) lcolor(gray) lwidth(vthin)) ///
    xline(1.0, lpattern(dash) lcolor(gray) lwidth(vthin)) ///
    title("{bf:Adequacy vs Efficiency}", size(small)) name(e1, replace) ///
    graphregion(color(white)) /// Remove the grid
    xsize(7) ysize(6) // Adjust dimensions to make the plot area square 
	
list iso3 Country mep_pctadeq if mep_pctadeq > 2 & mep_pctadeq != . 
	
sum lays_mf	// Mean = 7.4 for 172 countries

br iso3 lays_mf effic_lays mep_pctadeq if inrange(effic_lays,0.5,1) & inrange(mep_pctadeq,0,1)
sum lays_mf	if inrange(effic_lays,0.5,1) & inrange(mep_pctadeq,0,1) // Mean = 8.8 for 23 countries

br iso3 lays_mf effic_lays mep_pctadeq if inrange(effic_lays,0.5,1) & inrange(mep_pctadeq,1,2)
sum lays_mf	if inrange(effic_lays,0.5,1) & inrange(mep_pctadeq,1,2) // Mean = 10.4 for 19 countries

br iso3 lays_mf effic_lays mep_pctadeq if inrange(effic_lays,0,0.5) & inrange(mep_pctadeq,1,2)
sum lays_mf	if inrange(effic_lays,0,0.5) & inrange(mep_pctadeq,1,2) // Mean = 7.8 for 14 countries

br iso3 lays_mf effic_lays mep_pctadeq if inrange(effic_lays,0,0.5) & inrange(mep_pctadeq,0,1)
sum lays_mf	if inrange(effic_lays,0,0.5) & inrange(mep_pctadeq,0,1) // Mean = 6.1 for 52 countries

graph twoway ///
    scatter effic_lays mep_pctadeq ///
		if WBincgrp == "Low income" & mep_pctadeq < 2, ///
        msize(vsmall) ms(solid) mcolor(red) ///
    || scatter effic_lays mep_pctadeq ///
		if WBincgrp == "Lower middle income" & mep_pctadeq < 2, ///
        msize(vsmall) ms(solid) mcolor(orange) ///	
    || scatter effic_lays mep_pctadeq ///
		if WBincgrp == "Upper middle income" & mep_pctadeq < 2, ///
        msize(vsmall) ms(solid) mcolor(green) ///				
    || scatter effic_lays mep_pctadeq ///
		if WBincgrp == "High income" & mep_pctadeq < 2, ///
        msize(vsmall) ms(solid) mcolor(navy) ///		
    || scatter effic_lays mep_pctadeq if mep_pctadeq < 2, ///
        msym(none) mlab(iso3) mlabp(12) mlabcolor(navy) mlabsize(tiny) ///
    legend(on order(1 "LICs" 2 "LMICs" 3 "UMICs" 4 "HICs") ///
           cols(1) size(vsmall) region(lstyle(none)) pos(1) ring(0)) ///
    plotregion(style(none) margin(r=5 l=1 t=1 b=1)) ///
    ytitle("Cost-Adjusted Efficiency Index", size(small)) ///
    xtitle("Adequacy Index", size(small)) ///
    xlab(0(0.4)2, labsize(small) nogrid) ylab(0(0.2)1, labsize(small) nogrid) ///
    xscale(range(0 2)) yscale(range(0 1)) ///
    yline(0.5, lpattern(dash) lcolor(gray) lwidth(vthin)) ///
    xline(1.0, lpattern(dash) lcolor(gray) lwidth(vthin)) ///
    title("{bf:Adequacy vs Efficiency}", size(small)) name(e1, replace) ///
    graphregion(color(white)) /// Remove the grid
    xsize(7) ysize(6) /// Adjust dimensions to make the plot area square 	
    text(0.62 0.5 "Average LAYS 2020 = 8.8", place(n) size(vsmall) color(red)) ///
    text(0.62 1.6 "Average LAYS 2020 = 10.4", place(n) size(vsmall) color(red)) ///
    text(0 1.6 "Average LAYS 2020 = 7.8", place(n) size(vsmall) color(red)) ///
    text(0 0.5 "Average LAYS 2020 = 6.1", place(n) size(vsmall) color(red)) 
	
graph export "Adequacy_vs_Efficiency_+LAYS2020.png", replace	


*=======================================================================
* Scatter Plot with 4 Quadrants: LAYS 2025   
*=======================================================================

use "3_Indexes_HCI_2025.dta", clear

sum mep_pctadeq effic_lays eq_all 

br iso3 Country mep_pctadeq effic_lays eq_all
// GAB has Equity Index, but we dropped it in the Adequacy data 

br iso3 Country mep_pctadeq effic_lays eq_all ///
	if !missing(mep_pctadeq) | !missing(effic_lays) | !missing(eq_all)

br iso3 Country mep_pctadeq effic_lays ///
	if !missing(mep_pctadeq) | !missing(effic_lays) 

drop if iso3 == "LUX" 	
	
graph twoway ///
    scatter effic_lays mep_pctadeq if WBincgrp == "Low income", ///
        msize(vsmall) ms(solid) mcolor(red) ///
    || scatter effic_lays mep_pctadeq if WBincgrp == "Lower middle income", ///
        msize(medium) ms(oh) mcolor(orange) ///	
    || scatter effic_lays mep_pctadeq if WBincgrp == "Upper middle income", ///
        msize(vsmall) ms(triangle) mcolor(green) ///				
    || scatter effic_lays mep_pctadeq if WBincgrp == "High income", ///
        msize(vsmall) ms(square) mcolor(navy) ///		
    || scatter effic_lays mep_pctadeq, ///
        msym(none) mlab(iso3) mlabp(12) mlabcolor(navy) mlabsize(tiny) ///
    legend(on order(1 "LICs" 2 "LMICs" 3 "UMICs" 4 "HICs") ///
           cols(1) size(small) region(lstyle(none)) pos(11) ring(0)) ///
    plotregion(style(none) margin(r=5 l=1 t=1 b=1)) ///
    ytitle("Cost-Adjusted Efficiency Index", size(small)) ///
    xtitle("Adequacy Index", size(small)) ///
    xlab(0(0.4)2, labsize(small) nogrid) ylab(0(0.2)1, labsize(small) nogrid) ///
    xscale(range(0 2)) yscale(range(0 1)) ///
    yline(0.5, lpattern(dash) lcolor(gray) lwidth(vthin)) ///
    xline(1.0, lpattern(dash) lcolor(gray) lwidth(vthin)) ///
    title("{bf:Adequacy vs Efficiency}", size(small)) name(e1, replace) ///
    graphregion(color(white)) /// Remove the grid
    xsize(7) ysize(6) // Adjust dimensions to make the plot area square 
	
list iso3 Country mep_pctadeq if mep_pctadeq > 2 & mep_pctadeq != . 
	
sum lays_mf	// Mean = 7.4 for 171 countries

br iso3 lays_mf effic_lays mep_pctadeq if inrange(effic_lays,0.5,1) & inrange(mep_pctadeq,0,1)
sum lays_mf	if inrange(effic_lays,0.5,1) & inrange(mep_pctadeq,0,1) // Mean = 8.8 for 23 countries

br iso3 lays_mf effic_lays mep_pctadeq if inrange(effic_lays,0.5,1) & inrange(mep_pctadeq,1,2)
sum lays_mf	if inrange(effic_lays,0.5,1) & inrange(mep_pctadeq,1,2) // Mean = 10.3 for 19 countries

br lays_mf effic_lays mep_pctadeq if inrange(effic_lays,0,0.5) & inrange(mep_pctadeq,1,2)
sum lays_mf	if inrange(effic_lays,0,0.5) & inrange(mep_pctadeq,1,2) // Mean = 7.8 for 14 countries

br lays_mf effic_lays mep_pctadeq if inrange(effic_lays,0,0.5) & inrange(mep_pctadeq,0,1)
sum lays_mf	if inrange(effic_lays,0,0.5) & inrange(mep_pctadeq,0,1) // Mean = 6.2 for 50 countries

graph twoway ///
    scatter effic_lays mep_pctadeq ///
		if WBincgrp == "Low income" & mep_pctadeq < 2, ///
        msize(vsmall) ms(solid) mcolor(red) ///
    || scatter effic_lays mep_pctadeq ///
		if WBincgrp == "Lower middle income" & mep_pctadeq < 2, ///
        msize(vsmall) ms(solid) mcolor(orange) ///	
    || scatter effic_lays mep_pctadeq ///
		if WBincgrp == "Upper middle income" & mep_pctadeq < 2, ///
        msize(vsmall) ms(solid) mcolor(green) ///				
    || scatter effic_lays mep_pctadeq ///
		if WBincgrp == "High income" & mep_pctadeq < 2, ///
        msize(vsmall) ms(solid) mcolor(navy) ///		
    || scatter effic_lays mep_pctadeq if mep_pctadeq < 2, ///
        msym(none) mlab(iso3) mlabp(12) mlabcolor(navy) mlabsize(tiny) ///
    legend(on order(1 "LICs" 2 "LMICs" 3 "UMICs" 4 "HICs") ///
           cols(1) size(vsmall) region(lstyle(none)) pos(1) ring(0)) ///
    plotregion(style(none) margin(r=5 l=1 t=1 b=1)) ///
    ytitle("Cost-Adjusted Efficiency Index", size(small)) ///
    xtitle("Adequacy Index", size(small)) ///
    xlab(0(0.4)2, labsize(small) nogrid) ylab(0(0.2)1, labsize(small) nogrid) ///
    xscale(range(0 2)) yscale(range(0 1)) ///
    yline(0.5, lpattern(dash) lcolor(gray) lwidth(vthin)) ///
    xline(1.0, lpattern(dash) lcolor(gray) lwidth(vthin)) ///
    title("{bf:Adequacy vs Efficiency}", size(small)) name(e1, replace) ///
    graphregion(color(white)) /// Remove the grid
    xsize(7) ysize(6) /// Adjust dimensions to make the plot area square 	
    text(0.62 0.5 "Average LAYS 2025 = 8.8", place(n) size(vsmall) color(red)) ///
    text(0.62 1.6 "Average LAYS 2025 = 10.3", place(n) size(vsmall) color(red)) ///
    text(0 1.6 "Average LAYS 2025 = 7.8", place(n) size(vsmall) color(red)) ///
    text(0 0.5 "Average LAYS 2025 = 6.2", place(n) size(vsmall) color(red)) 
	
graph export "Adequacy_vs_Efficiency_+LAYS2025.png", replace	

	
*=======================================================================
* Scatter Plot with 4 Quadrants: LAYS 2025 (LICs and LMICs)   
*=======================================================================

use "3_Indexes_HCI_2025.dta", clear

sum mep_pctadeq effic_lays eq_all 

br iso3 Country mep_pctadeq effic_lays eq_all
// GAB has Equity Index, but we dropped it in the Adequacy data 

br iso3 Country mep_pctadeq effic_lays eq_all ///
	if !missing(mep_pctadeq) | !missing(effic_lays) | !missing(eq_all)

br iso3 Country mep_pctadeq effic_lays ///
	if !missing(mep_pctadeq) | !missing(effic_lays) 

drop if iso3 == "LUX" 	
keep if WBincgrp == "Low income" | WBincgrp == "Lower middle income"
	
list iso3 Country mep_pctadeq if mep_pctadeq > 2 & mep_pctadeq != . 
	
sum lays_mf	// Mean = 5.3 for 67 countries

br iso3 lays_mf effic_lays mep_pctadeq if inrange(effic_lays,0.5,1) & inrange(mep_pctadeq,0,1)
sum lays_mf	if inrange(effic_lays,0.5,1) & inrange(mep_pctadeq,0,1) // Mean = 5.4 for 6 countries

br iso3 Country lays_mf effic_lays mep_pctadeq if inrange(effic_lays,0.5,1) & inrange(mep_pctadeq,1,2)
sum lays_mf	if inrange(effic_lays,0.5,1) & inrange(mep_pctadeq,1,2) // Mean = 8.0 for 1 country (Kenya)

br iso3 lays_mf effic_lays mep_pctadeq if inrange(effic_lays,0,0.5) & inrange(mep_pctadeq,1,2)
sum lays_mf	if inrange(effic_lays,0,0.5) & inrange(mep_pctadeq,1,2) // Mean = 6.1 for 2 countries

br iso3 lays_mf effic_lays mep_pctadeq if inrange(effic_lays,0,0.5) & inrange(mep_pctadeq,0,1)
sum lays_mf	if inrange(effic_lays,0,0.5) & inrange(mep_pctadeq,0,1) // Mean = 5.0 for 30 countries

graph twoway ///
    scatter effic_lays mep_pctadeq ///
		if WBincgrp == "Low income" & mep_pctadeq < 2, ///
        msize(vsmall) ms(solid) mcolor(navy) ///
    || scatter effic_lays mep_pctadeq ///
		if WBincgrp == "Lower middle income" & mep_pctadeq < 2, ///
        msize(vsmall) ms(solid) mcolor(green) ///	
    || scatter effic_lays mep_pctadeq if mep_pctadeq < 2, ///
        msym(none) mlab(iso3) mlabp(12) mlabcolor(navy) mlabsize(tiny) ///
    legend(on order(1 "LICs" 2 "LMICs") ///
           cols(1) size(vsmall) region(lstyle(none)) pos(3) ring(0)) ///
    plotregion(style(none) margin(r=5 l=1 t=1 b=1)) ///
    ytitle("Cost-Adjusted Efficiency Index", size(small)) ///
    xtitle("Ratio of Current Expenditure to MEP Expenditure", size(small)) ///
    xlab(0(0.4)2, labsize(small) nogrid) ylab(0(0.2)1, labsize(small) nogrid) ///
    xscale(range(0 2)) yscale(range(0 1)) ///
    yline(0.5, lpattern(dash) lcolor(gray) lwidth(vthin)) ///
    xline(1.0, lpattern(dash) lcolor(gray) lwidth(vthin)) ///
    title("{bf:Adequacy vs Efficiency}", size(small)) name(e1, replace) ///
    graphregion(color(white)) /// Remove the grid
    xsize(7) ysize(6) /// Adjust dimensions to make the plot area square 	
    text(0.8 0.7 "Average LAYS 2025 = 5.4", place(n) size(vsmall) color(red)) ///
    text(0.8 1.3 "Kenya's LAYS 2025 = 8.0", place(n) size(vsmall) color(red)) ///
    text(0 1.3 "Average LAYS 2025 = 6.1", place(n) size(vsmall) color(red)) ///
    text(0 0.7 "Average LAYS 2025 = 5.0", place(n) size(vsmall) color(red)) ///
    text(0 0.2 "Low Efficiency" "& Low Adequacy", place(n) size(vsmall) color(orange)) ///
    text(0.95 0.2 "High Efficiency" "& Low Adequacy", place(n) size(vsmall) color(navy)) ///	
    text(0.95 1.9 "High Efficiency" "& High Adequacy", place(n) size(vsmall) color(green)) ///
    text(0 1.9 "Low Efficiency" "& High Adequacy", place(n) size(vsmall) color(navy)) 	
	
graph export "Adequacy_vs_Efficiency_+LAYS2025_LICs+LMICs.png", replace	
	
	
*=======================================================================
* Scatter Plot with 4 Quadrants: LAYS 2025 (HICs and UMICs)   
*=======================================================================

use "3_Indexes_HCI_2025.dta", clear

sum mep_pctadeq effic_lays eq_all 

br iso3 Country mep_pctadeq effic_lays eq_all
// GAB has Equity Index, but we dropped it in the Adequacy data 

br iso3 Country mep_pctadeq effic_lays eq_all ///
	if !missing(mep_pctadeq) | !missing(effic_lays) | !missing(eq_all)

br iso3 Country mep_pctadeq effic_lays ///
	if !missing(mep_pctadeq) | !missing(effic_lays) 

drop if iso3 == "LUX" 	
keep if WBincgrp == "Upper middle income" | WBincgrp == "High income"
	
list iso3 Country mep_pctadeq if mep_pctadeq > 2 & mep_pctadeq != . 
	
sum lays_mf	// Mean = 8.8 for 101 countries

br iso3 lays_mf effic_lays mep_pctadeq if inrange(effic_lays,0.5,1) & inrange(mep_pctadeq,0,1)
sum lays_mf	if inrange(effic_lays,0.5,1) & inrange(mep_pctadeq,0,1) // Mean = 9.99 for 17 countries

br iso3 Country lays_mf effic_lays mep_pctadeq if inrange(effic_lays,0.5,1) & inrange(mep_pctadeq,1,2)
sum lays_mf	if inrange(effic_lays,0.5,1) & inrange(mep_pctadeq,1,2) // Mean = 10.42 for 18 countries 

br iso3 lays_mf effic_lays mep_pctadeq if inrange(effic_lays,0,0.5) & inrange(mep_pctadeq,1,2)
sum lays_mf	if inrange(effic_lays,0,0.5) & inrange(mep_pctadeq,1,2) // Mean = 8.11 for 12 countries

br iso3 lays_mf effic_lays mep_pctadeq if inrange(effic_lays,0,0.5) & inrange(mep_pctadeq,0,1)
sum lays_mf	if inrange(effic_lays,0,0.5) & inrange(mep_pctadeq,0,1) // Mean = 7.99 for 20 countries

graph twoway ///
    scatter effic_lays mep_pctadeq ///
		if WBincgrp == "High income" & mep_pctadeq < 2, ///
        msize(vsmall) ms(solid) mcolor(red) ///
    || scatter effic_lays mep_pctadeq ///
		if WBincgrp == "Upper middle income" & mep_pctadeq < 2, ///
        msize(vsmall) ms(solid) mcolor(orange) ///	
    || scatter effic_lays mep_pctadeq if mep_pctadeq < 2, ///
        msym(none) mlab(iso3) mlabp(12) mlabcolor(navy) mlabsize(tiny) ///
    legend(on order(1 "HICs" 2 "UMICs") ///
           cols(1) size(vsmall) region(lstyle(none)) pos(3) ring(0)) ///
    plotregion(style(none) margin(r=5 l=1 t=1 b=1)) ///
    ytitle("Cost-Adjusted Efficiency Index", size(small)) ///
    xtitle("Ratio of Current Expenditure to MEP Expenditure", size(small)) ///
    xlab(0(0.4)2, labsize(small) nogrid) ylab(0(0.2)1, labsize(small) nogrid) ///
    xscale(range(0 2)) yscale(range(0 1)) ///
    yline(0.5, lpattern(dash) lcolor(gray) lwidth(vthin)) ///
    xline(1.0, lpattern(dash) lcolor(gray) lwidth(vthin)) ///
    title("{bf:Adequacy vs Efficiency}", size(small)) name(e1, replace) ///
    graphregion(color(white)) /// Remove the grid
    xsize(7) ysize(6) /// Adjust dimensions to make the plot area square 	
    text(0.65 0.4 "Average LAYS 2025 = 9.99", place(n) size(vsmall) color(red)) ///
    text(0.65 1.5 "Average LAYS 2025 = 10.42", place(n) size(vsmall) color(red)) ///
    text(0.1 1.5 "Average LAYS 2025 = 8.11", place(n) size(vsmall) color(red)) ///
    text(0.1 0.4 "Average LAYS 2025 = 7.99", place(n) size(vsmall) color(red)) ///
    text(0 0.2 "Low Efficiency" "& Low Adequacy", place(n) size(vsmall) color(orange)) ///
    text(0.95 0.2 "High Efficiency" "& Low Adequacy", place(n) size(vsmall) color(navy)) ///	
    text(0.95 1.9 "High Efficiency" "& High Adequacy", place(n) size(vsmall) color(green)) ///
    text(0 1.9 "Low Efficiency" "& High Adequacy", place(n) size(vsmall) color(navy)) 	
	
graph export "Adequacy_vs_Efficiency_+LAYS2025_HICs+UMICs.png", replace	
	
		
*Mohammad Hasib Emran (13478)

clear
cd "C:\Users\User\Downloads\MohammadHasibEmran_finalassignment\Raw Datasets"

*Merging datasets with some cleaning

use "HH_SEC_1A.dta", clear //master
merge m:1 hhold using "hh_sec_a.dta", keepusing(stratum hhwgt ruc psu) keep(1 3) nogen //extracting stratum, weight, ruc, psu
keep hhold s1aq00 s1aq01 s1aq03 s1aq05 s1aq12 s1aq13 s1aq14 s1aq15 s1aq16 s1aq17 hhwgt stratum ruc psu
duplicates drop hhold s1aq00, force
bysort hhold: gen hhsize = _N

rename s1aq00 person_id
rename s1aq01 sex
rename s1aq03 age
rename s1aq05 marital_status
rename s1aq12 dis_see
rename s1aq13 dis_hear
rename s1aq14 dis_walk
rename s1aq15 dis_mem
rename s1aq16 dis_care
rename s1aq17 dis_comm

label define ruc_lbl 1 "Rural" 2 "Pourashava" 3 "City Corporation"
label values ruc ruc_lbl

recode marital_status (0 = .)
recode dis_hear (5 = .)

gen age2 = age^2
save "final.dta", replace

use "HH_SEC_1B.dta", clear //employment
keep hhold s1bq00 s1bq01 s1bq02 s1bq03 s1bq04

rename s1bq00 person_id
rename s1bq01 worked_7d
rename s1bq02 available
rename s1bq03 seeking
rename s1bq04 inact_reason

recode worked_7d (0 = .)
recode available (0 = .) (5 = .)   
recode inact_reason (0 = .) (14 = .)
recode seeking (0 = .) 

gen inactive_disabled = (inact_reason == 7) if inact_reason != .
save "sec1b_clean.dta", replace
use "final.dta", clear
merge 1:1 hhold person_id using "sec1b_clean.dta", keep(1 3) nogen
save "final.dta", replace

use "HH_SEC_2A.dta", clear //education

keep hhold id_code s2aq04 s2aq03
duplicates drop hhold id_code, force

rename id_code person_id
rename s2aq04 edu_level 

replace edu_level = 0 if s2aq03 == 2 //helped recover missing values
drop s2aq03
save "sec2a_clean.dta", replace
use "final.dta", clear
merge 1:1 hhold person_id using "sec2a_clean.dta", keep(1 3) nogen
save "final.dta", replace

use "HH_SEC_4A.dta", clear //jobs

drop if s4aq00 == . | s4aq00 == 0 | s4aq00 > 20
drop if s4aq0a == "" | s4aq0a == "0"
duplicates drop hhold s4aq00 s4aq0a, force
bysort hhold s4aq00 (s4aq0a): keep if _n == 1

recode s4aq06 (0 = .) (3 = .)
recode s4aq03 (0 = .)
recode s4aq01b (0 = .) (93/max = .)

rename s4aq00 person_id
rename s4aq01b occupation 
rename s4aq06 sector //occupation and sector helped verify merges are correct. Did not drop them later so that final dataset looks valid
rename s4aq03 days_month

keep hhold person_id occupation sector days_month

label define occ_lbl /// *labeling them helped check against agriculture/nonagriculture to ensure merging was correct
    1  "Physical Scientists and Related Technician" ///
    2  "Architects and Engineers" ///
    3  "Architects, Engineers and Related Technicians" ///
    4  "Air craft and ships officers" ///
    5  "Biological Scientists and Related Technicians" ///
    6  "Doctors, Dentists and Veterinarians" ///
    7  "Nurses and other medical staff" ///
    8  "Statistician, mathematician, system analyst and related staff" ///
    9  "Economist" ///
    10 "Accountants" ///
    12 "Judge" ///
    13 "Teachers" ///
    14 "Religious workers" ///
    15 "Authors, journalists and related workers" ///
    16 "Fine and Commercial Artists, Photographers and Related Creative Artists" ///
    17 "Actor, Singer and Dancers" ///
    18 "Sportsman and Sports Related Workers" ///
    19 "Professional, Technical and Related Workers Not Elsewhere Classified" ///
    20 "Lower" ///
    21 "Manager" ///
    30 "Government Executive Officer" ///
    31 "Clerical" ///
    32 "Typist, Stenographers/Computer Operators" ///
    33 "Record Keeper, Cashier and Related Workers" ///
    34 "Computer Related Workers" ///
    35 "Transport and Communication Supervisor" ///
    36 "Driver, Conductors (Manual and Mechanical)" ///
    37 "Mail Distribution Clerks" ///
    38 "Telephone and Telegraph Operators" ///
    39 "Clerical and Related Workers Not Elsewhere Classified (N.E.C)" ///
    40 "Manager (Wholesale and Retail Trade)" ///
    42 "Sales Supervisors and Buyer" ///
    43 "Traveling staff" ///
    44 "Insurance, Real Estate, Business and Related Services Sales-man" ///
    45 "Street Vendors" ///
    46 "Salesmen Not Elsewhere Classified" ///
    50 "Residential Hotel Manager" ///
    51 "Working Proprietors (Catering and Lodging Services)" ///
    52 "Supervisor Catering and Lodging Services" ///
    53 "Cooks, Waiters and Related Workers (N.E.C)" ///
    54 "Maids and Related Housekeeping Services Workers Not Elsewhere Classified" ///
    55 "Building Caretakers, Cleaners and Related Workers" ///
    56 "Laundry, dry cleaning related workers" ///
    58 "Security Service Workers" ///
    59 "Service Workers Not Elsewhere Classified" ///
    60 "Farm Manager and Supervisors" ///
    61 "Farmers" ///
    63 "Forestry Workers" ///
    64 "Fisherman, Hunts and Related Workers" ///
    70 "Production Supervisors and General Foreman" ///
    71 "Miners, Quarrymen, Well Drillers and Related Workers" ///
    72 "Metal Processors" ///
    74 "Chemical Processors and Related Workers" ///
    75 "Spinners, Weavers, Knitters, Dyers and Related Textile Workers" ///
    76 "Tannery/Leather processors" ///
    77 "Food and Beverage Processors" ///
    78 "Tobacco Preparers and Cigarette Makers" ///
    79 "Tailors, Dressmakers, Sewers, Upholsterers and Related Workers" ///
    80 "Shoemakers and Leather Goods Makers" ///
    81 "Wood Products Makers" ///
    82 "Stone Cutter and Processors" ///
    83 "Workman, Welding Worker and Muscular Manufacturer" ///
    84 "Workers other than electric" ///
    85 "Electric Worker" ///
    86 "Broadcast and Sound Equipment Operators and Motion Picture Projectionist" ///
    87 "Water and sewer structure and metal welder" ///
    88 "Goldsmith" ///
    89 "Glass Foreman, Potters and Related Workers" ///
    90 "Rubber and Plastics Product Makers" ///
    91 "Paper and Paperboard Products Makers" ///
    92 "Printing"
label values occupation occ_lbl
save "sec4a_clean.dta", replace
use "final.dta", clear
merge 1:1 hhold person_id using "sec4a_clean.dta", keep(1 3) nogen
save "final.dta", replace


use "HH_SEC_6A.dta", clear //housing
recode s6aq02 (-2/0 = .) (21/max = .)
recode s6aq07 (7 = .)
recode s6aq08 (6 = .) (9 = .)
recode s6aq17 (3 = .)

rename s6aq02 rooms
rename s6aq07 wall_material
rename s6aq08 roof_material
rename s6aq10 toilet
rename s6aq12 water_source
rename s6aq17 electricity
rename s6aq25 slum

keep hhold rooms wall_material roof_material ///
     toilet water_source electricity slum

save "sec6a_clean.dta", replace
use "final.dta", clear
merge m:1 hhold using "sec6a_clean.dta", keep(1 3) nogen
save "final.dta", replace

cap nois erase "sec6a_clean.dta"
cap nois erase "sec4a_clean.dta"
cap nois erase "sec2a_clean.dta"
cap nois erase "sec1b_clean.dta"

*Cleaning before regression

keep if age >= 15 & age <= 64
drop if inact_reason == 1
recode electricity (2 = 0)
recode slum (2 = 0)
recode sex (2 = 0)

label define elec_lbl 0 "No" 1 "Yes", replace
label define slum_lbl 0 "Not in slum" 1 "Slum", replace
label define sex_lbl 0 "Female" 1 "Male", replace

label values electricity elec_lbl
label values slum slum_lbl
label values sex sex_lbl

gen employed = (worked_7d == 1) if worked_7d != . //outcome variable. Justification given in the paper

gen disab_severity = 0 if !missing(dis_see, dis_hear, dis_walk, dis_mem, dis_care, dis_comm) //treatment generation
replace disab_severity = 1 if (dis_see == 2 | dis_hear == 2 | dis_walk == 2 | dis_mem == 2 | dis_care == 2 | dis_comm == 2) & disab_severity != .
replace disab_severity = 2 if (dis_see >= 3 | dis_hear >= 3 | dis_walk >= 3 | dis_mem >= 3 | dis_care >= 3 | dis_comm >= 3) & disab_severity != .

label define sev_lbl 0 "No disability" ///
                     1 "Mild (some difficulty)" ///
                     2 "Severe (severe/cannot do)"
label values disab_severity sev_lbl	

drop available seeking inactive_disabled days_month //in the end they were not useful at all. Plus, days_month is post treatment

save "final.dta", replace //this is where final clean dataset gets created

*Regressions using pre treatment variables

*Table 2: Effect of Disability Severity on Employment Probability—Linear Probability Model

svyset psu [pw=hhwgt], strata(stratum) vce(linearized)


quietly svy: regress employed i.disab_severity i.sex age age2 ///
     i.marital_status i.edu_level hhsize ///
     rooms electricity slum ///
     i.wall_material i.roof_material i.toilet i.water_source ///
     i.stratum
	 
etable, keep(1.disab_severity 2.disab_severity /// *outputting regression tables for transparency
             1.sex age age2 ///
             2.marital_status 3.marital_status ///
             4.marital_status 5.marital_status ///
             hhsize rooms electricity slum) ///
        showstars showstarsnote ///
        stars(0.10 "*" 0.05 "**" 0.01 "***") ///
        cstat(_r_b) cstat(_r_se, sformat("(%s)")) ///
        title("Table 2: Effect of Disability Severity on Employment Probability (LPM)") ///
        export("Table2_Main.docx", replace)
		
*Heterogeneity analysis

*Table 3: Effect of Disability Severity on Employment—Heterogeneity by Sex

cap nois erase "Table3_BySex.xls"	 

quietly svy: regress employed i.disab_severity age age2 ///
     i.marital_status i.edu_level hhsize ///
     rooms electricity slum ///
     i.wall_material i.roof_material i.toilet i.water_source ///
     i.stratum if sex == 1 //male

outreg2 using "Table3_BySex.xls", ///
    keep(1.disab_severity 2.disab_severity ///
         age age2 ///
         2.marital_status 3.marital_status ///
         4.marital_status 5.marital_status ///
         hhsize rooms electricity slum) ///
    addtext(Education dummies, YES, ///
            Housing controls, YES, ///
            Stratum FE, YES) ///
    label nocons dec(3) append ///
    title("Table 3: Heterogeneity by Sex")

quietly svy: regress employed i.disab_severity age age2 ///
     i.marital_status i.edu_level hhsize ///
     rooms electricity slum ///
     i.wall_material i.roof_material i.toilet i.water_source ///
     i.stratum if sex == 0 //female

outreg2 using "Table3_BySex.xls", ///
    keep(1.disab_severity 2.disab_severity ///
         age age2 ///
         2.marital_status 3.marital_status ///
         4.marital_status 5.marital_status ///
         hhsize rooms electricity slum) ///
    addtext(Education dummies, YES, ///
            Housing controls, YES, ///
            Stratum FE, YES) ///
    label nocons dec(3) append
	
cap nois erase "Table3_BySex.txt"
	
*Summary Statistics

*Table 1: Sample Characteristics by Disability Severity, Working-Age Population (15–64), Bangladesh HIES 2016

preserve
gen wall_brick      = (wall_material == 5)                              if wall_material  != .
gen roof_improved   = (roof_material == 2 | roof_material == 4)         if roof_material  != .
gen toilet_improved = (toilet == 1 | toilet == 2)                       if toilet         != .
gen water_tubewell  = (water_source == 2)                               if water_source   != .
gen rural           = (ruc == 1)                                        if ruc            != .
gen married         = (marital_status == 1)                             if marital_status != .
gen never_married   = (marital_status == 2)                             if marital_status != .
gen wid_div_sep     = (marital_status >= 3)                             if marital_status != .
gen female          = (sex == 0)
gen edu_noed        = (edu_level == 0)                                  if edu_level      != .
gen edu_pri         = (edu_level >= 1  & edu_level <= 5)                if edu_level      != .
gen edu_sec         = (edu_level >= 6  & edu_level <= 10)               if edu_level      != .
gen edu_voc         = (edu_level == 12 | edu_level == 13 | edu_level == 14) if edu_level  != .
gen edu_high        = (edu_level == 11 | (edu_level >= 15 & edu_level <= 18)) if edu_level != .
gen edu_other       = (edu_level == 19)                                 if edu_level      != .

putexcel set "Table1_Balance.xlsx", replace

putexcel A1  = "Variable"
putexcel B1  = "No Disability"
putexcel C1  = "Mild Disability"
putexcel D1  = "Severe Disability"
putexcel E1  = "Full Sample"

putexcel A2  = "Employment rate (%)"
putexcel A3  = "Male (%)"
putexcel A4  = "Female (%)"
putexcel A5  = "Age (mean)"
putexcel A6  = "Currently married (%)"
putexcel A7  = "Never married (%)"
putexcel A8  = "Widowed/Divorced/Separated (%)"
putexcel A9  = "Education"
putexcel A10 = "  No education (%)"
putexcel A11 = "  Primary: Class 1-5 / PEC (%)"
putexcel A12 = "  Secondary: Class 6-10 / SSC (%)"
putexcel A13 = "  Vocational/Technical (%)"
putexcel A14 = "  Higher secondary and above (%)"
putexcel A15 = "  Other (%)"
putexcel A16 = "Household size (mean)"
putexcel A17 = "Rooms (mean)"
putexcel A18 = "Electricity (%)"
putexcel A19 = "Slum (%)"
putexcel A20 = "Rural (%)"
putexcel A21 = "Brick/cement wall (%)"
putexcel A22 = "Tin/cement roof (%)"
putexcel A23 = "Improved toilet (%)"
putexcel A24 = "Tubewell water (%)"
putexcel A25 = "N"

*Employment rate
quietly su employed if disab_severity == 0
putexcel B2 = (round(r(mean)*100, 0.1))
quietly su employed if disab_severity == 1
putexcel C2 = (round(r(mean)*100, 0.1))
quietly su employed if disab_severity == 2
putexcel D2 = (round(r(mean)*100, 0.1))
quietly su employed
putexcel E2 = (round(r(mean)*100, 0.1))

*Male
quietly su sex if disab_severity == 0
putexcel B3 = (round(r(mean)*100, 0.1))
quietly su sex if disab_severity == 1
putexcel C3 = (round(r(mean)*100, 0.1))
quietly su sex if disab_severity == 2
putexcel D3 = (round(r(mean)*100, 0.1))
quietly su sex
putexcel E3 = (round(r(mean)*100, 0.1))

*Female
quietly su female if disab_severity == 0
putexcel B4 = (round(r(mean)*100, 0.1))
quietly su female if disab_severity == 1
putexcel C4 = (round(r(mean)*100, 0.1))
quietly su female if disab_severity == 2
putexcel D4 = (round(r(mean)*100, 0.1))
quietly su female
putexcel E4 = (round(r(mean)*100, 0.1))

*Age
quietly su age if disab_severity == 0
putexcel B5 = (round(r(mean), 0.1))
quietly su age if disab_severity == 1
putexcel C5 = (round(r(mean), 0.1))
quietly su age if disab_severity == 2
putexcel D5 = (round(r(mean), 0.1))
quietly su age
putexcel E5 = (round(r(mean), 0.1))

*Currently married
quietly su married if disab_severity == 0
putexcel B6 = (round(r(mean)*100, 0.1))
quietly su married if disab_severity == 1
putexcel C6 = (round(r(mean)*100, 0.1))
quietly su married if disab_severity == 2
putexcel D6 = (round(r(mean)*100, 0.1))
quietly su married
putexcel E6 = (round(r(mean)*100, 0.1))

*Never married
quietly su never_married if disab_severity == 0
putexcel B7 = (round(r(mean)*100, 0.1))
quietly su never_married if disab_severity == 1
putexcel C7 = (round(r(mean)*100, 0.1))
quietly su never_married if disab_severity == 2
putexcel D7 = (round(r(mean)*100, 0.1))
quietly su never_married
putexcel E7 = (round(r(mean)*100, 0.1))

*Widowed/Divorced/Separated
quietly su wid_div_sep if disab_severity == 0
putexcel B8 = (round(r(mean)*100, 0.1))
quietly su wid_div_sep if disab_severity == 1
putexcel C8 = (round(r(mean)*100, 0.1))
quietly su wid_div_sep if disab_severity == 2
putexcel D8 = (round(r(mean)*100, 0.1))
quietly su wid_div_sep
putexcel E8 = (round(r(mean)*100, 0.1))

*No education
quietly su edu_noed if disab_severity == 0
putexcel B10 = (round(r(mean)*100, 0.1))
quietly su edu_noed if disab_severity == 1
putexcel C10 = (round(r(mean)*100, 0.1))
quietly su edu_noed if disab_severity == 2
putexcel D10 = (round(r(mean)*100, 0.1))
quietly su edu_noed
putexcel E10 = (round(r(mean)*100, 0.1))

*Primary
quietly su edu_pri if disab_severity == 0
putexcel B11 = (round(r(mean)*100, 0.1))
quietly su edu_pri if disab_severity == 1
putexcel C11 = (round(r(mean)*100, 0.1))
quietly su edu_pri if disab_severity == 2
putexcel D11 = (round(r(mean)*100, 0.1))
quietly su edu_pri
putexcel E11 = (round(r(mean)*100, 0.1))

*Secondary
quietly su edu_sec if disab_severity == 0
putexcel B12 = (round(r(mean)*100, 0.1))
quietly su edu_sec if disab_severity == 1
putexcel C12 = (round(r(mean)*100, 0.1))
quietly su edu_sec if disab_severity == 2
putexcel D12 = (round(r(mean)*100, 0.1))
quietly su edu_sec
putexcel E12 = (round(r(mean)*100, 0.1))

*Vocational/Technical
quietly su edu_voc if disab_severity == 0
putexcel B13 = (round(r(mean)*100, 0.1))
quietly su edu_voc if disab_severity == 1
putexcel C13 = (round(r(mean)*100, 0.1))
quietly su edu_voc if disab_severity == 2
putexcel D13 = (round(r(mean)*100, 0.1))
quietly su edu_voc
putexcel E13 = (round(r(mean)*100, 0.1))

*Higher secondary and above
quietly su edu_high if disab_severity == 0
putexcel B14 = (round(r(mean)*100, 0.1))
quietly su edu_high if disab_severity == 1
putexcel C14 = (round(r(mean)*100, 0.1))
quietly su edu_high if disab_severity == 2
putexcel D14 = (round(r(mean)*100, 0.1))
quietly su edu_high
putexcel E14 = (round(r(mean)*100, 0.1))

*Other
quietly su edu_other if disab_severity == 0
putexcel B15 = (round(r(mean)*100, 0.1))
quietly su edu_other if disab_severity == 1
putexcel C15 = (round(r(mean)*100, 0.1))
quietly su edu_other if disab_severity == 2
putexcel D15 = (round(r(mean)*100, 0.1))
quietly su edu_other
putexcel E15 = (round(r(mean)*100, 0.1))

*Household size
quietly su hhsize if disab_severity == 0
putexcel B16 = (round(r(mean), 0.1))
quietly su hhsize if disab_severity == 1
putexcel C16 = (round(r(mean), 0.1))
quietly su hhsize if disab_severity == 2
putexcel D16 = (round(r(mean), 0.1))
quietly su hhsize
putexcel E16 = (round(r(mean), 0.1))

*Rooms
quietly su rooms if disab_severity == 0
putexcel B17 = (round(r(mean), 0.1))
quietly su rooms if disab_severity == 1
putexcel C17 = (round(r(mean), 0.1))
quietly su rooms if disab_severity == 2
putexcel D17 = (round(r(mean), 0.1))
quietly su rooms
putexcel E17 = (round(r(mean), 0.1))

*Electricity
quietly su electricity if disab_severity == 0
putexcel B18 = (round(r(mean)*100, 0.1))
quietly su electricity if disab_severity == 1
putexcel C18 = (round(r(mean)*100, 0.1))
quietly su electricity if disab_severity == 2
putexcel D18 = (round(r(mean)*100, 0.1))
quietly su electricity
putexcel E18 = (round(r(mean)*100, 0.1))

*Slum
quietly su slum if disab_severity == 0
putexcel B19 = (round(r(mean)*100, 0.1))
quietly su slum if disab_severity == 1
putexcel C19 = (round(r(mean)*100, 0.1))
quietly su slum if disab_severity == 2
putexcel D19 = (round(r(mean)*100, 0.1))
quietly su slum
putexcel E19 = (round(r(mean)*100, 0.1))

*Rural
quietly su rural if disab_severity == 0
putexcel B20 = (round(r(mean)*100, 0.1))
quietly su rural if disab_severity == 1
putexcel C20 = (round(r(mean)*100, 0.1))
quietly su rural if disab_severity == 2
putexcel D20 = (round(r(mean)*100, 0.1))
quietly su rural
putexcel E20 = (round(r(mean)*100, 0.1))

*Brick/cement wall
quietly su wall_brick if disab_severity == 0
putexcel B21 = (round(r(mean)*100, 0.1))
quietly su wall_brick if disab_severity == 1
putexcel C21 = (round(r(mean)*100, 0.1))
quietly su wall_brick if disab_severity == 2
putexcel D21 = (round(r(mean)*100, 0.1))
quietly su wall_brick
putexcel E21 = (round(r(mean)*100, 0.1))

*Tin/cement roof
quietly su roof_improved if disab_severity == 0
putexcel B22 = (round(r(mean)*100, 0.1))
quietly su roof_improved if disab_severity == 1
putexcel C22 = (round(r(mean)*100, 0.1))
quietly su roof_improved if disab_severity == 2
putexcel D22 = (round(r(mean)*100, 0.1))
quietly su roof_improved
putexcel E22 = (round(r(mean)*100, 0.1))

*Improved toilet
quietly su toilet_improved if disab_severity == 0
putexcel B23 = (round(r(mean)*100, 0.1))
quietly su toilet_improved if disab_severity == 1
putexcel C23 = (round(r(mean)*100, 0.1))
quietly su toilet_improved if disab_severity == 2
putexcel D23 = (round(r(mean)*100, 0.1))
quietly su toilet_improved
putexcel E23 = (round(r(mean)*100, 0.1))

*Tubewell water
quietly su water_tubewell if disab_severity == 0
putexcel B24 = (round(r(mean)*100, 0.1))
quietly su water_tubewell if disab_severity == 1
putexcel C24 = (round(r(mean)*100, 0.1))
quietly su water_tubewell if disab_severity == 2
putexcel D24 = (round(r(mean)*100, 0.1))
quietly su water_tubewell
putexcel E24 = (round(r(mean)*100, 0.1))

*Sample sizes
quietly count if disab_severity == 0
putexcel B25 = (r(N))
quietly count if disab_severity == 1
putexcel C25 = (r(N))
quietly count if disab_severity == 2
putexcel D25 = (r(N))
quietly count if disab_severity != .
putexcel E25 = (r(N))
restore

*Graphs

*Figure 1. Employment Rate by Disability Severity and Sex, Bangladesh HIES 2016

preserve
collapse (mean) emp_rate = employed, by(disab_severity sex)
replace emp_rate = emp_rate * 100
graph bar emp_rate, ///
    over(sex, relabel(1 "Female" 2 "Male") label(labsize(medium))) ///
    over(disab_severity, relabel(1 "No Disability" 2 "Mild Disability" 3 "Severe Disability") ///
        label(labsize(medium))) ///
    asyvars ///
    bargap(15) outergap(40) ///
    bar(1, color("0 114 178") lcolor(white) lwidth(thin)) ///
    bar(2, color("230 159 0") lcolor(white) lwidth(thin)) ///
    ytitle("Employment Rate (%)", size(medium) margin(right)) ///
    ylabel(0(10)90, labsize(small) angle(0) grid glcolor(gs14) glwidth(thin)) ///
    title("Employment Rate by Disability Severity and Sex", ///
          size(medlarge) color(black) margin(bottom)) ///
    subtitle("Working-age population aged 15–64, Bangladesh HIES 2016", ///
             size(small) color(gs6) margin(bottom)) ///
    legend(order(1 "Female" 2 "Male") ///
           position(6) rows(1) ///
           size(medium) symxsize(5) keygap(2) ///
           region(lcolor(none))) ///
    blabel(bar, format(%4.1f) size(small) color(black)) ///
    plotregion(lcolor(none)) ///
    graphregion(color(white)) ///
    bgcolor(white) ///
    ysize(5) xsize(8) ///
	name(g1, replace)
graph export "Graph1_Employment_BySeverity_Sex.png", replace width(2400)
restore

*Figure 2. Age Distribution by Disability Severity, Working-Age Population (15–64), Bangladesh HIES 2016

quietly su age if disab_severity == 0
local mean0: di %4.1f r(mean)
quietly su age if disab_severity == 1
local mean1: di %4.1f r(mean)
quietly su age if disab_severity == 2
local mean2: di %4.1f r(mean)
twoway ///
    (kdensity age if disab_severity == 0, ///
        lcolor("0 114 178") lwidth(medthick) lpattern(solid) bwidth(3)) ///
    (kdensity age if disab_severity == 1, ///
        lcolor("0 158 115") lwidth(medthick) lpattern(dash) bwidth(3)) ///
    (kdensity age if disab_severity == 2, ///
        lcolor("213 94 0") lwidth(medthick) lpattern(shortdash_dot) bwidth(3)) ///
    (scatteri 0 `mean0' 0.042 `mean0', ///
        recast(line) lcolor("0 114 178") lwidth(thin) lpattern(dash)) ///
    (scatteri 0 `mean1' 0.042 `mean1', ///
        recast(line) lcolor("0 158 115") lwidth(thin) lpattern(dash)) ///
    (scatteri 0 `mean2' 0.042 `mean2', ///
        recast(line) lcolor("213 94 0") lwidth(thin) lpattern(dash)), ///
    xtitle("Age", size(medium)) ///
    ytitle("Density", size(medium)) ///
    xlabel(15(5)64, labsize(small)) ///
    ylabel(, labsize(small) angle(0) grid glcolor(gs14) glwidth(thin)) ///
    title("Age Distribution by Disability Severity", ///
          size(medlarge) color(black) margin(bottom)) ///
    subtitle("Working-age population aged 15–64, Bangladesh HIES 2016", ///
             size(small) color(gs6) margin(bottom)) ///
    legend(order(1 "No disability (mean=`mean0')" ///
                 2 "Mild disability (mean=`mean1')" ///
                 3 "Severe disability (mean=`mean2')") ///
           position(1) ring(0) ///
           size(small) symxsize(7) keygap(2) ///
           region(lcolor(gs12) lwidth(thin))) ///
    plotregion(lcolor(none)) ///
    graphregion(color(white)) ///
    bgcolor(white) ///
    ysize(5) xsize(8) ///
	name(g2, replace)
graph export "Graph2_AgeDensity_ByDisability.png", replace width(2400)
	 


								
















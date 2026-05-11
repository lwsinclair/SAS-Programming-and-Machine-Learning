/********************************************************************************
 * Adapted from Code/0_Data_Import.sas (Customers section) +
 *              Code/1_Data_Pre-Processing.sas (CUSTOMER'S AGE block) +
 *              Code/2_Customer_Profiling.sas (AGE RANGE VARIABLE block)
 *
 * Imports the customers CSV, derives Age from birth date components, and
 * categorizes customers into Age_Range buckets. Demonstrates DATA step
 * filtering, MDY()/INTCK()/DAY()/MONTH() date functions, and IF/THEN/ELSE
 * classification.
 *******************************************************************************/

/* CUSTOMER'S AGE */
data customers;
    set customers;
    /* Filter valid ages (1910 < year_of_birth < 2001) */
    where Year_Of_Birth > 1910 and Year_Of_Birth < 2001;
    /* Compose a valid birth date from day/month/year components */
    Birth_Date = mdy(Month_Of_Birth, Day_Of_Birth, Year_Of_Birth);
    /* Age as of 01JAN2019, adjusted if their birthday hadn't passed yet */
    Age = floor(intck('year', Birth_Date, '01JAN2019'd)
                - (Day(Birth_Date) > 1 or Month(Birth_Date) > 1));
run;

/* AGE RANGE VARIABLE */
data customers;
    set customers;
    format Age_Range $10.;
    if Age < 18 then Age_Range = "Under 18";
    else if Age >= 18 and Age <= 25 then Age_Range = "Very Young";
    else if Age >= 26 and Age <= 35 then Age_Range = "Young";
    else if Age >= 36 and Age <= 50 then Age_Range = "Middle Age";
    else if Age >= 51 and Age <= 65 then Age_Range = "Mature";
    else if Age >= 66 and Age <= 75 then Age_Range = "Old";
    else Age_Range = "Very Old";
run;

/* DEMOGRAPHIC CHARACTERISTICS (Age_Range + Gender + Region) */
proc freq data=customers;
    tables Age_Range Gender Region / nocum;
run;

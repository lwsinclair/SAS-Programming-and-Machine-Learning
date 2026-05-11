options obs=100;
proc import datafile="input/customers.csv" dbms=csv out=customers replace;
    getnames=yes;
    guessingrows=max;
run;
proc import datafile="input/invoice.csv" dbms=dlm out=invoice replace;
    delimiter=";";
    getnames=yes;
    guessingrows=max;
run;

/* Derive Age and Age_Range as in scripts 1 and 2 so the SQL/format block has the
   columns it expects. */
data customers;
    set customers;
    where Year_Of_Birth > 1910 and Year_Of_Birth < 2001;
    Birth_Date = mdy(Month_Of_Birth, Day_Of_Birth, Year_Of_Birth);
    Age = floor(intck('year', Birth_Date, '01JAN2019'd)
                - (Day(Birth_Date) > 1 or Month(Birth_Date) > 1));
    format Age_Range $10.;
    if Age < 18 then Age_Range = "Under 18";
    else if Age >= 18 and Age <= 25 then Age_Range = "Very Young";
    else if Age >= 26 and Age <= 35 then Age_Range = "Young";
    else if Age >= 36 and Age <= 50 then Age_Range = "Middle Age";
    else if Age >= 51 and Age <= 65 then Age_Range = "Mature";
    else if Age >= 66 and Age <= 75 then Age_Range = "Old";
    else Age_Range = "Very Old";
run;

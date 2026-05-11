options obs=100;
/* Import the sample customers CSV that ships with this bundle */
proc import datafile="input/customers.csv" dbms=csv out=customers replace;
    getnames=yes;
    guessingrows=max;
run;

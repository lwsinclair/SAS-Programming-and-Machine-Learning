options obs=200;
proc import datafile="input/basket.csv" dbms=csv out=basket replace;
    getnames=yes;
    guessingrows=max;
run;
proc import datafile="input/products.csv" dbms=csv out=products replace;
    getnames=yes;
    guessingrows=max;
run;
proc import datafile="input/suppliers.csv" dbms=csv out=suppliers replace;
    getnames=yes;
    guessingrows=max;
run;

/* Recast SKU to char so substr() works the same way the upstream Code/0_Data_Import.sas
   block does via put(SKU, best19.). */
data products;
    set products;
    length SKU_char $ 19;
    SKU_char = put(SKU, 19.);
    drop SKU;
    rename SKU_char = SKU;
run;

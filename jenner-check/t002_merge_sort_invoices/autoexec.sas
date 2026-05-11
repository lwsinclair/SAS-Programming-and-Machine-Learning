options obs=100;
/* Import both source datasets that ship with this bundle. The originals come
   from Data/Basket.xlsx and Data/Invoice.csv; the CSV forms here are small
   samples (first ~60 basket rows for invoice_ids 1-20, first 20 invoices). */
proc import datafile="input/basket.csv" dbms=csv out=basket replace;
    getnames=yes;
    guessingrows=max;
run;
proc import datafile="input/invoice.csv" dbms=dlm out=invoice replace;
    delimiter=";";
    getnames=yes;
    guessingrows=max;
run;

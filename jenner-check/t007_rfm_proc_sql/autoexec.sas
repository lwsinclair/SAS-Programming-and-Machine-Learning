options obs=500;
proc import datafile="input/customers.csv" dbms=csv out=customers replace;
    getnames=yes;
    guessingrows=max;
run;
proc import datafile="input/invoice_sales.csv" dbms=dlm out=sales replace;
    delimiter=";";
    getnames=yes;
    guessingrows=max;
run;
proc import datafile="input/basket.csv" dbms=csv out=basket replace;
    getnames=yes;
    guessingrows=max;
run;
proc import datafile="input/products.csv" dbms=csv out=products replace;
    getnames=yes;
    guessingrows=max;
run;
proc import datafile="input/promotions.csv" dbms=csv out=promotions replace;
    getnames=yes;
    guessingrows=max;
run;

/* Convert the upstream m/d/yyyy text date into a real SAS date so INTCK works.
   The original Code/0_Data_Import.sas relies on PROC IMPORT auto-detection on
   a SAS server; we do the conversion explicitly here. */
data sales;
    set sales;
    InvoiceDate_num = input(InvoiceDate, mmddyy10.);
    format InvoiceDate_num mmddyy10.;
    drop InvoiceDate;
    rename InvoiceDate_num = InvoiceDate;
run;

/* Build invoice_total_value the same way Code/1_Data_Pre-Processing.sas does:
   basket * products * promotions -> Value_After_Discount, summed per Invoice_ID. */
proc sort data=basket out=basket_s;
    by product_id;
run;
proc sort data=products out=products_s;
    by product_id;
run;
data b_p;
    merge basket_s (in=a) products_s (in=b);
    by product_id;
    if a and b;
run;
proc sort data=b_p out=b_p_s;
    by promotion_id;
run;
proc sort data=promotions out=promo_s;
    by promotion_id;
run;
data b_p_pr;
    merge b_p_s (in=a) promo_s (in=b);
    by promotion_id;
    if a;
    Value_After_Discount = (1 - Promotion) * Product_Price * Quantity;
run;
proc means data=b_p_pr noprint nway;
    class Invoice_ID;
    var Value_After_Discount;
    output out=invoice_total_value
        sum(Value_After_Discount) = Invoice_Total_Value;
run;

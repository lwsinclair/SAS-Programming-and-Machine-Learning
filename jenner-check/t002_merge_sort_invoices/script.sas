/********************************************************************************
 * Adapted from Code/1_Data_Pre-Processing.sas (INVOICE TOTAL ITEMS block)
 *
 * Sort both basket and invoice by Invoice_ID, then merge them retaining only
 * rows that have a matching invoice. Demonstrates PROC SORT, DATA MERGE with
 * IN= flags, conditional retention (if i), and the subsequent PROC SQL
 * aggregation (COUNT, GROUP BY) that builds the per-invoice item count.
 *******************************************************************************/

/* Step 1: Sort both datasets by Invoice_ID and merge */
proc sort data=basket out=basket_sorted;
    by invoice_id;
run;

proc sort data=invoice out=invoice_sorted;
    by invoice_id;
run;

data basket_invoice;
    merge basket_sorted (in=b) invoice_sorted (in=i);
    by invoice_id;
    if i;
run;

/* Step 2: Count items per invoice using PROC SQL */
proc sql;
    create table Invoice_Total_Items as
    select Invoice_ID, COUNT(Product_ID) as Invoice_Total_Items
    from basket_invoice
    group by Invoice_ID;
quit;

/* Step 3: Print the first 10 invoices and their item totals */
proc print data=Invoice_Total_Items(obs=10);
    title "Per-invoice item totals (first 10 invoices)";
run;

/********************************************************************************
 * Adapted from Code/1_Data_Pre-Processing.sas (INVOICE TOTAL VALUE block,
 * lines 36-61).
 *
 * Joins basket + products + promotions, computes a discount-adjusted line
 * value (1 - Promotion) * Product_Price * Quantity, then aggregates per invoice
 * via PROC MEANS with CLASS / VAR / OUTPUT / NWAY / NOPRINT.
 *******************************************************************************/

/* Step 1: merge basket with products on product_id */
proc sort data=basket out=basket_sorted;
    by product_id;
run;
proc sort data=products out=products_sorted;
    by product_id;
run;

data basket_products;
    merge basket_sorted (in=b) products_sorted (in=p);
    by product_id;
    if b and p;
run;

/* Step 2: merge with promotions on promotion_id, derive discounted line value */
proc sort data=basket_products out=basket_products_sorted;
    by promotion_id;
run;
proc sort data=promotions out=promotions_sorted;
    by promotion_id;
run;

data bask_prod_prom;
    merge basket_products_sorted (in=a) promotions_sorted (in=b);
    by promotion_id;
    if a;
    Value_After_Discount = (1 - Promotion) * Product_Price * Quantity;
    format Value_After_Discount COMMA8.2;
run;

/* Step 3: per-invoice totals via PROC MEANS */
proc means data=bask_prod_prom noprint nway;
    class Invoice_ID;
    var Value_After_Discount;
    output out=Invoice_Total_Value(drop=_type_ _freq_)
        sum(Value_After_Discount) = Invoice_Total_Value;
run;

proc print data=Invoice_Total_Value(obs=10);
    title "Invoice totals after discount (first 10 invoices)";
run;

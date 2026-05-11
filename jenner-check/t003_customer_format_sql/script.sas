/********************************************************************************
 * Adapted from Code/2_Customer_Profiling.sas
 *   - Custom $age_group format
 *   - Merge of Customers + Invoice on Customer_ID
 *   - PROC SQL aggregation by Age_Range (stores visits)
 *   - PROC FREQ with custom format applied
 *
 * Demonstrates PROC FORMAT (value statement), DATA MERGE on Customer_ID,
 * PROC SQL COUNT(*) GROUP BY, INPUT()/PUT() conversion using a custom format,
 * and PROC SORT by a computed numeric sort key.
 *******************************************************************************/

/* Custom format mapping Age_Range bands to a numeric sort order */
proc format;
    value $age_group
        'Under 18'   = '1'
        'Very Young' = '2'
        'Young'      = '3'
        'Middle Age' = '4'
        'Mature'     = '5'
        'Old'        = '6'
        'Very Old'   = '7';
run;

/* Merge Customers and Invoice on Customer_ID */
proc sort data=customers out=customers_sorted;
    by customer_id;
run;
proc sort data=invoice out=invoice_sorted;
    by customer_id;
run;

data customers_invoice;
    merge customers_sorted (in=a) invoice_sorted (in=b);
    by customer_id;
    if a and b;
run;

/* Count store visits per age range */
proc sql;
    create table stores_visits as
    select Age_Range, COUNT(*) as Stores_Visits
    from customers_invoice
    group by Age_Range;
quit;

/* Apply the custom character format and order by the resulting sort key */
data stores_visits;
    set stores_visits;
    Sort_Order = input(put(Age_Range, $age_group.), $3.);
run;

proc sort data=stores_visits;
    by Sort_Order;
run;

data stores_visits;
    set stores_visits;
    drop Sort_Order;
run;

proc print data=stores_visits noobs;
    title "Total store visits by age range";
run;

/********************************************************************************
 * Adapted from Code/1_Data_Pre-Processing.sas (INVOICE DIVISION block)
 *
 * Single DATA step that splits one input dataset into TWO output datasets
 * based on the Operation value, using IF/ELSE IF + OUTPUT to a named dataset.
 * This is a common technique for separating logically distinct event types
 * (sales vs returns here) in one pass.
 *******************************************************************************/

data Sales Returns;
    set invoice;
    if Operation = 'Sale' then
        output Sales;
    else if Operation = 'Return' then
        output Returns;
run;

proc print data=Sales(obs=5);
    title "First 5 sales invoices";
run;

proc print data=Returns(obs=5);
    title "First 5 return invoices";
run;

/* Quick counts so the split is visible in the output */
proc sql;
    select 'Sales'   as Operation, count(*) as Total_Rows from Sales
    union all
    select 'Returns' as Operation, count(*) as Total_Rows from Returns;
quit;

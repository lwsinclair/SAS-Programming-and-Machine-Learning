/********************************************************************************
 * Adapted from Code/6_RFM_Data_Creation.sas (lines 6-22).
 *
 * Builds a per-customer RFM (Recency / Frequency / Monetary) table from
 * customers + sales + invoice_total_value. The upstream version computes R
 * inside a single PROC SQL; here the SQL produces customer-level
 * MAX(InvoiceDate), COUNT, and SUM, and a follow-up DATA step turns the date
 * into a week-distance recency value with INTCK. The arithmetic and the
 * grouping are identical to the upstream.
 *******************************************************************************/

/* First, aggregate frequency, monetary, and most-recent-invoice date per customer */
proc sql;
    create table RFM_Pre as
    select a.Customer_ID,
           max(b.InvoiceDate)          as Last_Invoice format=mmddyy10.,
           count(b.Invoice_ID)         as F,
           sum(Invoice_Total_Value)    as M
    from customers a
        inner join sales b on a.customer_id = b.customer_id
        inner join invoice_total_value c on b.invoice_id = c.invoice_id
    group by a.Customer_ID;
quit;

/* Then derive recency in weeks from the reference cutoff date */
data RFM_Data;
    set RFM_Pre;
    R = intck('WEEK', Last_Invoice, '16dec2011'd, 'C');
    T = -1;
run;

proc print data=RFM_Data(obs=10) noobs;
    var Customer_ID R F M;
    title "Sample of 10 Customers' RFM Data";
run;

/********************************************************************************
 * Adapted from Code/5_Suppliers_Analysis.sas (PERCENTAGE OF PRODUCTS SOLD BY
 * SUPPLIER block, lines 1-48).
 *
 * Demonstrates SUBSTR() to derive a supplier code from a SKU, two PROC SORT +
 * DATA MERGE joins (products->suppliers, products->basket), and PROC FREQ with
 * a WEIGHT statement so the row count is weighted by Quantity.
 *******************************************************************************/

/* Supplier_id is the 9th character of the 19-digit SKU */
data products;
    set products;
    supplier_id = substr(SKU, 9, 1);
run;

/* Join products to suppliers */
proc sort data=products out=products_sorted;
    by supplier_id;
run;
proc sort data=suppliers out=suppliers_sorted;
    by supplier_id;
run;

data products_suppliers;
    merge products_sorted (in=a) suppliers_sorted (in=b);
    by supplier_id;
    if a and b;
run;

/* Join again, this time products_suppliers to basket on product_id */
proc sort data=products_suppliers out=products_suppliers_sorted;
    by product_id;
run;
proc sort data=basket out=basket_sorted;
    by product_id;
run;

data basket_products_suppliers;
    merge products_suppliers_sorted (in=a) basket_sorted (in=b);
    by product_id;
    if a and b;
run;

/* Quantity-weighted frequency of supplier names */
proc freq data=basket_products_suppliers;
    tables Supplier_Name / nocum;
    weight Quantity;
    title "Percentage of Products Sold by Each Supplier";
run;

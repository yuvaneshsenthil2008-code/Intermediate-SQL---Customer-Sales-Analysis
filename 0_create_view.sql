CREATE VIEW cohort_analysis AS
WITH cus_details AS (
    SELECT 
        s.customerkey,
        s.orderdate,
        SUM(s.netprice * s.quantity * s.exchangerate) AS total_net_revenue,
        COUNT(s.orderkey) AS num_orders,
        c.countryfull,
        c.age,
        CONCAT(TRIM(c.givenname), ' ', TRIM(c.surname)) AS clean_name
    FROM sales s
    LEFT JOIN customer c ON s.customerkey = c.customerkey
    GROUP BY 
        s.customerkey,
        s.orderdate,
        c.countryfull,
        c.age,
        c.givenname,
        c.surname
)
SELECT 
    cr.*,
    MIN(cr.orderdate) OVER (PARTITION BY cr.customerkey) AS first_purchase_date,
    TO_CHAR(MIN(cr.orderdate) OVER (PARTITION BY cr.customerkey), 'yyyy') AS cohort_year
FROM cus_details cr;

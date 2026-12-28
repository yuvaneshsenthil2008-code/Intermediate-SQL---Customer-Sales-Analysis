SELECT
	ca.cohort_year ,
	count(DISTINCT ca.customerkey ) AS total_customers,
	ROUND(sum(ca.total_net_revenue)::NUMERIC, 2) AS total_revenue,
	ROUND((sum(ca.total_net_revenue)/ count(DISTINCT ca.customerkey ))::NUMERIC , 2) AS customer_revenue
FROM
	cohort_analysis ca
WHERE
	orderdate = first_purchase_date
GROUP BY 
	ca.cohort_year
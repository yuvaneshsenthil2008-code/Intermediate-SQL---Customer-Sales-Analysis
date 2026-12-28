WITH customer_ltv as(
	SELECT 
		customerkey,
		clean_name,
		round(sum(total_net_revenue)::NUMERIC,2) AS total_ltv
	FROM cohort_analysis
	GROUP BY customerkey,clean_name 	 
	), 
customer_segments AS (
	SELECT 
		PERCENTILE_CONT(0.25) WITHIN GROUP (ORDER BY total_ltv )AS ltv_25th,
		PERCENTILE_CONT(0.75) WITHIN GROUP (ORDER BY total_ltv )AS ltv_75th
	FROM customer_ltv 
),
segment_values AS ( 

	SELECT 
		c.*,
		CASE 
			WHEN c.total_ltv <cs.ltv_25th THEN '1- Low value'
			WHEN c.total_ltv >=cs.ltv_75th THEN '3- High value'
			ELSE '2-Mid value'
		END AS customer_segment
		
	FROM customer_ltv c, customer_segments cs 
)
SELECT 
	customer_segment,
	sum(total_ltv ) AS total_ltv,
	count(customerkey ) AS customer_count,
	round(sum(total_ltv )/ count(customerkey )::NUMERIC,2) AS avg_ltv
FROM segment_values 
GROUP BY customer_segment 
ORDER BY customer_segment 
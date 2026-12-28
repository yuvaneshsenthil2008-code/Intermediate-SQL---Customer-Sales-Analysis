WITH customer_last_purchase AS (
	SELECT 
		ca.customerkey ,
		ca.clean_name ,
		ca.orderdate ,
		ROW_NUMBER() OVER (
			PARTITION BY ca.customerkey
		ORDER BY
			ca.orderdate DESC
		) AS rn,
		ca.first_purchase_date
	FROM
		cohort_analysis ca
)
 
SELECT 
	c.customerkey ,
	c.clean_name ,
	c.orderdate AS last_puschased_date,
	CASE 
		WHEN c.orderdate <(
			(
				SELECT
					max(orderdate)
				FROM
					sales
			) - INTERVAL '6 months'
		) THEN 'churned'
		ELSE 'active'
	END AS status
FROM
	customer_last_purchase c
WHERE
	c.rn = 1
	AND c.first_purchase_date <(
		(
			SELECT
				max(orderdate)
			FROM
				sales
		) - INTERVAL '6 months'
	) ;

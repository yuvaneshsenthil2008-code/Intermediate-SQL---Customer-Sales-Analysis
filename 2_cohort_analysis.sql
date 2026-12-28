-- ============================================================================
-- 1. Customer Revenue by Acquisition Cohort (Adjusted for Time in Market)
-- ============================================================================
SELECT
    ca.cohort_year,
    COUNT(DISTINCT ca.customerkey) AS total_customers,
    ROUND(SUM(ca.total_net_revenue)::numeric, 2) AS total_revenue,
    ROUND((SUM(ca.total_net_revenue) / COUNT(DISTINCT ca.customerkey))::numeric, 2) AS customer_revenue
FROM cohort_analysis ca
WHERE ca.orderdate = ca.first_purchase_date
GROUP BY
    ca.cohort_year
ORDER BY
    ca.cohort_year;


-- ============================================================================
-- 2. Monthly Net Revenue & Active Customer Trends (3-Month Rolling Average)
-- ============================================================================
WITH monthly_metrics AS (
    SELECT
        DATE_TRUNC('month', orderdate)::date AS year_month,
        SUM(total_net_revenue) AS monthly_revenue,
        COUNT(DISTINCT customerkey) AS total_customers
    FROM cohort_analysis
    GROUP BY
        DATE_TRUNC('month', orderdate)
)
SELECT
    year_month,
    ROUND(monthly_revenue::numeric, 2) AS monthly_revenue,
    total_customers,
    ROUND(
        AVG(monthly_revenue) OVER (
            ORDER BY year_month
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        )::numeric,
        2
    ) AS rolling_3mo_revenue,
    ROUND(
        AVG(total_customers) OVER (
            ORDER BY year_month
            ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
        )::numeric,
        2
    ) AS rolling_3mo_customers
FROM monthly_metrics
ORDER BY
    year_month;

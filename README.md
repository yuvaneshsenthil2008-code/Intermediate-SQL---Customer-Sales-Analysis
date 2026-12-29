# Intermediate SQL - Customer Sales Analysis

## Overview

An intermediate-level SQL project analyzing customer lifetime value (LTV), revenue contribution, customer acquisition cohorts, monthly revenue trends, and retention patterns using the Contoso e-commerce database.

This project demonstrates the practical application of SQL concepts, including CTEs, JOINs, window functions, aggregate functions, percentile calculations, CASE statements, and views to perform customer and revenue analysis.

The objective is to apply SQL techniques to transform raw sales data into meaningful business insights through structured queries and data analysis.

## Business Questions

1. **Customer Segmentation:** Which customers contribute the most to overall revenue?
2. **Cohort Analysis:** How does revenue vary across customer acquisition cohorts, and what are the overall monthly revenue and customer trends?
3. **Customer Retention:** Which customers have stopped purchasing, and how can potential churn be identified?

## Database Preparation

**Query:** [0_create_view.sql](0_create_view.sql)

- Joined the `sales` and `customer` tables to combine transaction and customer information.
- Calculated `total_net_revenue` using `netprice * quantity * exchangerate`.
- Aggregated sales data at the customer and order-date level.
- Identified each customer's `first_purchase_date` and `cohort_year` using window functions.
- Created the `cohort_analysis` view (with `clean_name` and `cohort_year` columns) for downstream analysis.

## Analysis

### 1. Customer Segmentation

**Query:** [1_customer_segmentation.sql](1_customer_segmentation.sql)

- Calculated customer lifetime value (LTV) based on total net revenue per customer.
- Used `PERCENTILE_CONT(0.25)` and `PERCENTILE_CONT(0.75)` to establish customer value thresholds.
- Categorized customers into **Low value**, **Mid value**, and **High value** segments using a `CASE` statement.
- Aggregated total LTV, customer count, and average LTV for each segment.

**Visualization:**

<img src="Images/1_customer_segmentation.png" alt="Total Customer Lifetime Value Distribution" width="75%">

**Key Findings:**
- Total customer lifetime value across all segments is **\$206,407,539.28**.
- **High-value customers** (top 25%) generate **\$135,429,277.02**, accounting for **65.61%** of total revenue.
- **Mid-value customers** (25th–75th percentile) generate **\$66,636,452.68**, accounting for **32.28%** of total revenue.
- **Low-value customers** (bottom 25%) generate **\$4,341,809.58**, accounting for only **2.10%** of total revenue.

**Business Insights:**
- **High-Value Customers:** Focus on loyalty programs, VIP perks, and personalized experiences to retain the segment driving nearly two-thirds of total revenue.
- **Mid-Value Customers:** Introduce targeted promotions, bundles, and cross-selling strategies to encourage higher spending and move customers into the high-value tier.
- **Low-Value Customers:** Use low-cost, automated re-engagement campaigns and entry-level offers to improve purchase frequency without overspending on acquisition.

### 2. Customer Revenue by Cohort

**Query:** [2_cohort_analysis.sql](2_cohort_analysis.sql)

- Grouped customers based on their first purchase year (`cohort_year`).
- Filtered to `orderdate = first_purchase_date` to measure initial cohort revenue adjusted for time in market.
- Calculated total customers, total net revenue, and average revenue per customer (`customer_revenue`) for each cohort.

**Visualization:**

*Customer Revenue by Cohort (First Purchase Date)*

<img src="Images/2_cohort_analysis.png" alt="Customer Revenue by Cohort (Adjusted for Time in Market)" width="75%">

*Monthly Net Revenue and Customer Trends (3-Month Rolling Average)*

<img src="Images/2_Monthly_Revenue_Trends.png" alt="Monthly Net Revenue and Customers (Rolling 3 Month Average)" width="85%">

**Key Findings:**
- Average customer revenue by cohort shows a clear **downward trend** over time, peaking in **2016 (\$2,896)** and **2017 (\$2,894)** before declining to **\$2,189 in 2023** and **\$1,972 in 2024**.
- Monthly revenue and active customer counts closely track each other, growing steadily from 2015 through early 2019 (~**\$3.4M** peak).
- A sharp dip occurred during **2020** (dropping below **\$0.5M** in rolling monthly revenue), followed by a strong rebound peaking in **2022–early 2023** (exceeding **\$4.0M** and **1,800+** customers).
- Revenue and customer volume cooled off in late 2023 and early 2024 compared to the 2022–early 2023 peak.

**Business Insights:**
- **Acquisition Strategy:** Investigate what drove higher per-customer value in the 2016–2019 cohorts to replicate those acquisition channels and product mixes.
- **Revenue Optimization:** Because newer cohorts spend less initially, strengthen onboarding, early-stage upsells, and value-driven product bundles.
- **Trend Monitoring:** Track rolling 3-month revenue alongside customer count to distinguish volume-driven dips from declining average order value.

### 3. Customer Retention Analysis

**Query:** [3_retention_analysis.sql](3_retention_analysis.sql)

- Identified each customer's most recent purchase date using `ROW_NUMBER() OVER (PARTITION BY customerkey ORDER BY orderdate DESC)`.
- Classified customers as **`active`** or **`churned`** based on a 6-month inactivity threshold relative to the latest order date in the `sales` table.
- Excluded recently acquired customers whose `first_purchase_date` fell within the last 6 months to avoid biasing churn rates.

**Visualization:**

<img src="Images/3_retention_analysis.png" alt="Total Customer Retention and Churn by Cohort Year" width="75%">

**Key Findings:**
- Across all evaluated cohorts (2015–2023), churn remains consistently high at **90%–92%**, while only **8%–10%** of customers remain active.
- Older cohorts (2015) show **92% churn** and **8% active** customers, while cohorts from 2016–2021 hold steady at **91% churn / 9% active**.
- The most recent evaluated cohorts (2022–2023) show slightly lower churn at **90% churn / 10% active**, indicating a minor improvement or shorter elapsed time to churn.

**Business Insights:**
- **Early Churn Prevention:** Because roughly 9 out of 10 customers become inactive after 6 months, prioritize automated retention outreach within the first 90–120 days after a customer's first purchase.
- **Customer Reactivation:** Launch targeted win-back campaigns with personalized incentives for lapsed customers—especially those previously in the high- or mid-value segments.
- **Retention Strategy:** Build recurring loyalty programs and post-purchase engagement workflows to shift the business from acquisition-heavy growth to sustainable repeat revenue.

## Strategic Recommendations

1. **Customer Value Optimization** *(Customer Segmentation)*
   - Prioritize retention and VIP programs for the high-value segment generating **65.61%** of total LTV.
   - Use targeted cross-selling and promotions to lift mid-value customers (**32.28%** of LTV) into the high-value tier.
   - Automate low-cost re-engagement campaigns to increase purchase frequency among low-value customers (**2.10%** of LTV).

2. **Cohort Performance Optimization** *(Customer Revenue by Cohort)*
   - Audit 2016–2019 acquisition channels and offerings to understand what drove stronger per-customer revenue (\$2,656–\$2,896).
   - Focus on reversing the downward cohort revenue trend through stronger onboarding and product bundling for newer cohorts.
   - Monitor 3-month rolling revenue and customer counts continuously to spot shifts in demand early.

3. **Customer Retention & Churn Prevention** *(Retention Analysis)*
   - Deploy proactive outreach before customers cross the 6-month inactivity threshold.
   - Run targeted win-back campaigns aimed at churned high- and mid-value customers.
   - Strengthen loyalty incentives to reduce the **90%–92%** cohort churn rate.

## Technical Details

- **Database:** PostgreSQL
- **Analysis Tools:** PostgreSQL, DBeaver
- **SQL Concepts:** CTEs, Window Functions (`ROW_NUMBER()`, `MIN() OVER`), Aggregate Functions, Percentile Functions (`PERCENTILE_CONT`), `CASE` Statements, Date/Time Intervals, Views, Joins
- **Visualization:** ChatGPT
- **Schema Diagram:** [erd_contoso.erd](Diagrams/erd_contoso.erd) | [erd_contoso.png](Diagrams/erd_contoso.png)

<img src="Diagrams/erd_contoso.png" alt="Contoso Database Entity Relationship Diagram" width="85%">

## Dataset & Credits

- **Dataset:** Contoso E-commerce Database
- **Dataset Source:** [GitHub - Intermediate SQL Data Analytics Course](https://github.com/lukebarousse/Int_SQL_Data_Analytics_Course/releases/tag/v.0.0.0)
- **Learning Resource:** [Intermediate SQL for Data Analytics - Luke Barousse](https://youtu.be/QKIGsShyEsQ)
- **Instructor:** Luke Barousse
  
## Project Structure

```text
SQL/
│
├── Diagrams/
│   ├── erd_contoso.erd
│   └── erd_contoso.png
│
├── Images/
│   ├── 1_customer_segmentation.png
│   ├── 2_cohort_analysis.png
│   ├── 2_Monthly_Revenue_Trends.png
│   └── 3_retention_analysis.png
│
├── 0_create_view.sql
├── 1_customer_segmentation.sql
├── 2_cohort_analysis.sql
├── 3_retention_analysis.sql
└── README.md
```

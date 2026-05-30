USE ecom_analytics;

-- LAYER 01: Extract core customer attributes and convert metrics to Lakhs (₹)
WITH Customer_Engagement_Metrics AS (
    SELECT 
        customer_id,
        customer_name,
        state_location,
        days_since_last_purchase,
        total_orders_placed,
        ROUND(total_spend_inr / 100000.0, 2) AS total_spend_lakhs,
        customer_support_calls_raised
    FROM raw_ecom_customer_ledger
),

-- LAYER 02: Implement behavioral risk routing thresholds
Risk_Classification_Engine AS (
    SELECT 
        customer_id,
        customer_name,
        state_location,
        days_since_last_purchase,
        total_spend_lakhs,
        customer_support_calls_raised,
        
        CASE 
            WHEN days_since_last_purchase >= 90 OR customer_support_calls_raised >= 5 THEN 'HIGH RISK'
            WHEN days_since_last_purchase BETWEEN 45 AND 89 THEN 'MEDIUM RISK'
            ELSE 'SAFE / ACTIVE'
        END AS churn_risk_status
    FROM Customer_Engagement_Metrics
)

-- LAYER 03: Build strategic executive rollout matrix grouped by region
SELECT 
    state_location,
    churn_risk_status,
    COUNT(customer_id) AS total_customer_count,
    ROUND(AVG(days_since_last_purchase), 1) AS avg_dormancy_days,
    SUM(total_spend_lakhs) AS aggregate_revenue_at_stake_lakhs
FROM Risk_Classification_Engine
GROUP BY state_location, churn_risk_status
ORDER BY aggregate_revenue_at_stake_lakhs DESC;
create database coffee_shop_sales;
use coffee_shop_sales;

SELECT COUNT(*) AS total_rows
FROM coffee_sales;


SELECT
    SUM(revenue) AS total_revenue,
    COUNT(DISTINCT transaction_id) AS total_transactions,
    SUM(transaction_qty) AS total_items_sold,
    ROUND(SUM(revenue) / COUNT(DISTINCT transaction_id), 2) AS average_transaction_value
FROM coffee_sales;

#Revenue by Product Category
SELECT
    product_category,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM coffee_sales
GROUP BY product_category
ORDER BY total_revenue DESC;

# Revenue by Store
SELECT
    store_location,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM coffee_sales
GROUP BY store_location
ORDER BY total_revenue DESC;

# Monthly Revenue Trend
SELECT
    month,
    month_name,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM coffee_sales
GROUP BY month, month_name
ORDER BY month;

# Weekday vs Weekend
SELECT
    CASE
        WHEN is_weekend = 1 THEN 'Weekend'
        ELSE 'Weekday'
    END AS day_type,
    COUNT(DISTINCT transaction_id) AS total_transactions,
    SUM(transaction_qty) AS total_items_sold,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM coffee_sales
GROUP BY is_weekend
ORDER BY total_revenue DESC;

# Sales by Time Period
SELECT
    time_period,
    COUNT(DISTINCT transaction_id) AS total_transactions,
    SUM(transaction_qty) AS total_items_sold,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM coffee_sales
GROUP BY time_period
ORDER BY total_revenue DESC;

#Top 10 Products by revenue
SELECT
    product_type,
    ROUND(SUM(revenue), 2) AS total_revenue,
    SUM(transaction_qty) AS units_sold
FROM coffee_sales
GROUP BY product_type
ORDER BY total_revenue DESC
LIMIT 10;

# Sales by Day of Week
SELECT
    day_of_week,
    COUNT(DISTINCT transaction_id) AS total_transactions,
    SUM(transaction_qty) AS total_items_sold,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM coffee_sales
GROUP BY day_of_week
ORDER BY total_revenue DESC;

# Sales by Hour
SELECT
    hour,
    COUNT(DISTINCT transaction_id) AS total_transactions,
    SUM(transaction_qty) AS total_items_sold,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM coffee_sales
GROUP BY hour
ORDER BY total_revenue DESC;

# Top 10 Products by Units Sold
SELECT
    product_type,
    SUM(transaction_qty) AS units_sold,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM coffee_sales
GROUP BY product_type
ORDER BY units_sold DESC
LIMIT 10;

# Category Performance by Units Sold
SELECT
    product_category,
    SUM(transaction_qty) AS total_items_sold,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM coffee_sales
GROUP BY product_category
ORDER BY total_items_sold DESC;

# Average Unit Price by Category
SELECT
    product_category,
    ROUND(AVG(unit_price), 2) AS average_unit_price,
    MIN(unit_price) AS minimum_price,
    MAX(unit_price) AS maximum_price
FROM coffee_sales
GROUP BY product_category
ORDER BY average_unit_price DESC;

# Store Performance
SELECT
    store_location,
    COUNT(DISTINCT transaction_id) AS total_transactions,
    SUM(transaction_qty) AS total_items_sold,
    ROUND(SUM(revenue), 2) AS total_revenue,
    ROUND(AVG(revenue), 2) AS average_revenue_per_record
FROM coffee_sales
GROUP BY store_location
ORDER BY total_revenue DESC;

# Monthly Sales Performance
SELECT
    month,
    month_name,
    COUNT(DISTINCT transaction_id) AS total_transactions,
    SUM(transaction_qty) AS total_items_sold,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM coffee_sales
GROUP BY month, month_name
ORDER BY month;

# Average Transaction Value by Time Period
SELECT
    time_period,
    COUNT(DISTINCT transaction_id) AS total_transactions,
    ROUND(SUM(revenue), 2) AS total_revenue,
    ROUND(
        SUM(revenue) / COUNT(DISTINCT transaction_id),
        2
    ) AS average_transaction_value
FROM coffee_sales
GROUP BY time_period
ORDER BY average_transaction_value DESC;

# Revenue by Store and Product Category
SELECT
    store_location,
    product_category,
    ROUND(SUM(revenue), 2) AS total_revenue,
    SUM(transaction_qty) AS total_items_sold
FROM coffee_sales
GROUP BY store_location, product_category
ORDER BY store_location, total_revenue DESC;

# Top Product in Each Category
SELECT
    product_category,
    product_type,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM coffee_sales
GROUP BY product_category, product_type
ORDER BY product_category, total_revenue DESC;

# Rank Products Within Each Category
SELECT
    product_category,
    product_type,
    ROUND(SUM(revenue), 2) AS total_revenue,
    RANK() OVER (
        PARTITION BY product_category
        ORDER BY SUM(revenue) DESC
    ) AS category_rank
FROM coffee_sales
GROUP BY product_category, product_type
ORDER BY product_category, category_rank;

#Best Product in Every Category
WITH ranked_products AS (
    SELECT
        product_category,
        product_type,
        ROUND(SUM(revenue), 2) AS total_revenue,
        RANK() OVER (
            PARTITION BY product_category
            ORDER BY SUM(revenue) DESC
        ) AS category_rank
    FROM coffee_sales
    GROUP BY product_category, product_type
)
SELECT
    product_category,
    product_type,
    total_revenue
FROM ranked_products
WHERE category_rank = 1
ORDER BY product_category;

#Weekend vs Weekday Revenue
SELECT
    CASE
        WHEN day_of_week IN ('Saturday', 'Sunday')
            THEN 'Weekend'
        ELSE 'Weekday'
    END AS day_type,
    COUNT(DISTINCT transaction_id) AS total_transactions,
    ROUND(SUM(revenue), 2) AS total_revenue
FROM coffee_sales
GROUP BY day_type
ORDER BY total_revenue DESC;

#Monthly Revenue Growth
WITH monthly_sales AS (
    SELECT
        month,
        month_name,
        ROUND(SUM(revenue), 2) AS total_revenue
    FROM coffee_sales
    GROUP BY month, month_name
)
SELECT
    month,
    month_name,
    total_revenue,
    LAG(total_revenue) OVER (
        ORDER BY month
    ) AS previous_month_revenue,
    ROUND(
        (
            total_revenue -
            LAG(total_revenue) OVER (ORDER BY month)
        )
        * 100.0 /
        LAG(total_revenue) OVER (ORDER BY month),
        2
    ) AS growth_percentage
FROM monthly_sales
ORDER BY month;

#Top 3 Products by Revenue
WITH product_sales AS (
    SELECT
        product_type,
        ROUND(SUM(revenue), 2) AS total_revenue
    FROM coffee_sales
    GROUP BY product_type
),
ranked_products AS (
    SELECT
        product_type,
        total_revenue,
        RANK() OVER (
            ORDER BY total_revenue DESC
        ) AS revenue_rank
    FROM product_sales
)
SELECT
    product_type,
    total_revenue,
    revenue_rank
FROM ranked_products
WHERE revenue_rank <= 3
ORDER BY revenue_rank;

#Final Overall Business Summary
SELECT
    COUNT(DISTINCT transaction_id) AS total_transactions,
    SUM(transaction_qty) AS total_items_sold,
    ROUND(SUM(revenue), 2) AS total_revenue,
    ROUND(
        SUM(revenue) / COUNT(DISTINCT transaction_id),
        2
    ) AS average_transaction_value
FROM coffee_sales;


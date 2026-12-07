-- Check the overall sales period and dataset size

SELECT
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date,
    COUNT(*) AS total_sales_records,
    COUNT(DISTINCT order_number) AS total_orders,
    COUNT(DISTINCT customer_key) AS total_customers
FROM sales;

-- Analyze revenue, orders and quantity sold by year

SELECT
    EXTRACT(YEAR FROM s.order_date) AS year,
    ROUND(SUM(s.quantity * p.unit_price_usd), 0) AS total_revenue,
    COUNT(DISTINCT s.order_number) AS total_orders,
    SUM(s.quantity) AS units_sold
FROM sales s
JOIN products p
    ON s.product_key = p.product_key
GROUP BY year
ORDER BY year;

-- Explore monthly revenue and identify seasonal patterns

SELECT
    EXTRACT(YEAR FROM s.order_date) AS year,
    EXTRACT(MONTH FROM s.order_date) AS month,
    ROUND(SUM(s.quantity * p.unit_price_usd), 0) AS total_revenue
FROM sales s
JOIN products p
    ON s.product_key = p.product_key
GROUP BY year, month
ORDER BY year, month;

-- Identify which weekdays generate the highest revenue

SELECT
    TO_CHAR(s.order_date, 'Day') AS weekday,
    EXTRACT(ISODOW FROM s.order_date) AS weekday_number,
    ROUND(SUM(s.quantity * p.unit_price_usd), 0) AS total_revenue,
    COUNT(DISTINCT s.order_number) AS total_orders
FROM sales s
JOIN products p
    ON s.product_key = p.product_key
GROUP BY weekday, weekday_number
ORDER BY weekday_number;

-- Compare revenue contribution across product categories

SELECT
    p.category,
    ROUND(SUM(s.quantity * p.unit_price_usd), 0) AS total_revenue,
    ROUND(
        SUM(s.quantity * p.unit_price_usd) /
        (SELECT SUM(s.quantity * p.unit_price_usd)
         FROM sales s
         JOIN products p
             ON s.product_key = p.product_key) * 100,
        1
    ) AS revenue_share_pct
FROM products p
JOIN sales s
    ON p.product_key = s.product_key
GROUP BY p.category
ORDER BY total_revenue DESC;

-- Identify the highest-performing product subcategories

SELECT
    p.subcategory,
    ROUND(SUM(s.quantity * p.unit_price_usd), 0) AS total_revenue,
    SUM(s.quantity) AS units_sold
FROM products p
JOIN sales s
    ON p.product_key = s.product_key
GROUP BY p.subcategory
ORDER BY total_revenue DESC
LIMIT 10;

-- Find the products generating the highest revenue

SELECT
    p.product_name,
    p.category,
    p.subcategory,
    SUM(s.quantity) AS units_sold,
    ROUND(SUM(s.quantity * p.unit_price_usd), 0) AS total_revenue
FROM products p
JOIN sales s
    ON p.product_key = s.product_key
GROUP BY
    p.product_key,
    p.product_name,
    p.category,
    p.subcategory
ORDER BY total_revenue DESC
LIMIT 10;

-- Compare revenue and gross profit margin across categories

SELECT
    p.category,
    ROUND(SUM(s.quantity * p.unit_price_usd), 0) AS total_revenue,
    ROUND(
        (
            SUM(s.quantity * p.unit_price_usd) -
            SUM(s.quantity * p.unit_cost_usd)
        ) / NULLIF(SUM(s.quantity * p.unit_price_usd), 0) * 100,
        1
    ) AS gross_profit_margin_pct
FROM products p
JOIN sales s
    ON p.product_key = s.product_key
GROUP BY p.category
ORDER BY total_revenue DESC;

-- Explore the geographic distribution of customer revenue

SELECT
    c.country,
    COUNT(DISTINCT s.customer_key) AS total_customers,
    ROUND(SUM(s.quantity * p.unit_price_usd), 0) AS total_revenue
FROM sales s
JOIN customers c
    ON s.customer_key = c.customer_key
JOIN products p
    ON s.product_key = p.product_key
GROUP BY c.country
ORDER BY total_revenue DESC;

-- Compare sales performance across countries with physical stores

SELECT
    st.country,
    COUNT(DISTINCT s.order_number) AS total_orders,
    ROUND(SUM(s.quantity * p.unit_price_usd), 0) AS total_revenue
FROM sales s
JOIN stores st
    ON s.store_key = st.store_key
JOIN products p
    ON s.product_key = p.product_key
WHERE s.store_key != 0
GROUP BY st.country
ORDER BY total_revenue DESC;

-- Identify the highest-performing physical stores

SELECT
    s.store_key,
    st.country,
    st.state,
    st.square_metres,
    ROUND(SUM(s.quantity * p.unit_price_usd), 0) AS total_revenue
FROM sales s
JOIN stores st
    ON s.store_key = st.store_key
JOIN products p
    ON s.product_key = p.product_key
WHERE s.store_key != 0
GROUP BY
    s.store_key,
    st.country,
    st.state,
    st.square_metres
ORDER BY total_revenue DESC
LIMIT 10;

-- Compare revenue and order volume by sales channel

SELECT
    CASE
        WHEN s.store_key = 0 THEN 'Online'
        ELSE 'Offline'
    END AS sales_channel,
    COUNT(DISTINCT s.order_number) AS total_orders,
    SUM(s.quantity) AS units_sold,
    ROUND(SUM(s.quantity * p.unit_price_usd), 0) AS total_revenue
FROM sales s
JOIN products p
    ON s.product_key = p.product_key
GROUP BY sales_channel
ORDER BY total_revenue DESC;

-- Compare customer activity and revenue by gender

SELECT
    c.gender,
    COUNT(DISTINCT s.customer_key) AS total_customers,
    COUNT(DISTINCT s.order_number) AS total_orders,
    ROUND(SUM(s.quantity * p.unit_price_usd), 0) AS total_revenue
FROM sales s
JOIN customers c
    ON s.customer_key = c.customer_key
JOIN products p
    ON s.product_key = p.product_key
GROUP BY c.gender
ORDER BY total_revenue DESC;

-- Evaluate delivery duration across countries

SELECT
    st.country,
    ROUND(AVG(s.delivery_date - s.order_date), 1) AS avg_delivery_days,
    COUNT(*) AS total_deliveries
FROM sales s
JOIN stores st
    ON s.store_key = st.store_key
WHERE s.delivery_date IS NOT NULL
GROUP BY st.country
ORDER BY avg_delivery_days;
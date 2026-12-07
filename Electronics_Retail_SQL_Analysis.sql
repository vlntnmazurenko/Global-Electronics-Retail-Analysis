-- Annual Sales Performance and Key Business Metrics

SELECT 
    EXTRACT(YEAR FROM s.order_date) AS "Year",
    ROUND(SUM(s.quantity * p.unit_price_usd) / 1000000, 2) AS "Revenue, M USD",
    ROUND(
        (SUM(s.quantity * p.unit_price_usd) - SUM(s.quantity * p.unit_cost_usd)) / 1000000, 
        2
    ) AS "Gross Profit, M USD",
    ROUND(
        (
            (SUM(s.quantity * p.unit_price_usd) - SUM(s.quantity * p.unit_cost_usd)) 
            / SUM(s.quantity * p.unit_price_usd)
        ) * 100, 
        1
    ) AS "Margin",
    COUNT(DISTINCT s.order_number) AS "Orders",
    COUNT(DISTINCT s.customer_key) AS "Customers",
    ROUND(SUM(s.quantity * p.unit_price_usd) / COUNT(DISTINCT s.order_number), 0) AS "AOV, USD"
FROM sales s
LEFT JOIN products p 
    ON s.product_key = p.product_key 
GROUP BY "Year"
ORDER BY "Year";

-- Sales Performance and Customer Value by Country

SELECT 
    c.country AS "Country",
    ROUND(SUM(s.quantity * p.unit_price_usd) / 1000000, 2) AS "Revenue, M USD",
    ROUND(
        (
            SUM(s.quantity * p.unit_price_usd) / 
            (
                SELECT SUM(s.quantity * p.unit_price_usd) 
                FROM sales s
                LEFT JOIN products p ON s.product_key = p.product_key
            )
        ) * 100, 
        1
    ) AS "Revenue Share, %",
    ROUND(
        (SUM(s.quantity * p.unit_price_usd) - SUM(s.quantity * p.unit_cost_usd)) / 1000000, 
        2
    ) AS "Gross Profit, M USD",
    COUNT(DISTINCT s.order_number) AS "Orders",
    COUNT(DISTINCT s.customer_key) AS "Customers",
    ROUND(SUM(s.quantity * p.unit_price_usd) / COUNT(DISTINCT s.order_number), 0) AS "AOV, USD",
    ROUND(SUM(s.quantity * p.unit_price_usd) / COUNT(DISTINCT s.customer_key), 0) AS "Revenue per Customer, USD"
FROM sales s
LEFT JOIN products p 
    ON s.product_key = p.product_key 
LEFT JOIN customers c 
    ON s.customer_key = c.customer_key 
GROUP BY 
    country
ORDER BY 
    "Revenue, M USD" DESC;

-- New vs. Existing Customer Contribution to Annual Revenue 

WITH first_order_year AS (
    SELECT
        customer_key,
        EXTRACT(YEAR FROM MIN(order_date)) AS first_order_date
    FROM sales
    GROUP BY customer_key
),
customer_revenue AS (
    SELECT
        EXTRACT(YEAR FROM s.order_date) AS purchase_year,
        s.customer_key AS customer_key,
        SUM(s.quantity * p.unit_price_usd) AS revenue
    FROM sales s
    JOIN products p ON s.product_key = p.product_key
    GROUP BY purchase_year, customer_key
),
segmentation AS (
    SELECT
        c.purchase_year,
        c.customer_key,
        c.revenue,
        CASE
            WHEN f.first_order_date = c.purchase_year
                THEN 'New'
            ELSE 'Existing'
        END AS customer_type
    FROM customer_revenue c
    JOIN first_order_year f ON c.customer_key = f.customer_key
),
yearly_summary AS (
    SELECT
        purchase_year AS year,
        COUNT(*) FILTER (WHERE customer_type = 'New') AS new_customers,
        COUNT(*) FILTER (WHERE customer_type = 'Existing') AS existing_customers,
        SUM(revenue) FILTER (WHERE customer_type = 'New') AS new_revenue,
        SUM(revenue) FILTER (WHERE customer_type = 'Existing') AS existing_revenue,
        SUM(revenue) AS total_revenue
    FROM segmentation
    GROUP BY "year"
)
SELECT
    year AS "Year",
    new_customers AS "New Customers",
    existing_customers AS "Existing customers",
    ROUND(new_revenue / 1000000, 2) AS "New Revenue, $M",
    ROUND(existing_revenue / 1000000, 2) AS "Existing Revenue, $M",
    ROUND(existing_revenue / NULLIF(total_revenue, 0) * 100, 1) AS "Existing Revenue Share, %"
FROM yearly_summary
ORDER BY "Year";

-- Physical Store Network Performance by Country

WITH active_store_count AS (
    SELECT DISTINCT
        store_key AS active_stores
    FROM sales
    WHERE store_key != 0
),
store_info AS (
    SELECT
        st.country AS country,
        COUNT(ac.active_stores) AS store_count,
        AVG(st.square_metres) AS avg_area,
        SUM(st.square_metres) AS total_area
    FROM stores st
    JOIN active_store_count ac
        ON st.store_key = ac.active_stores
    GROUP BY st.country
),
store_revenue AS (
    SELECT
        st.country AS country,
        SUM(s.quantity * p.unit_price_usd) AS revenue
    FROM sales s
    JOIN stores st
        ON s.store_key = st.store_key
    JOIN products p
        ON s.product_key = p.product_key
    GROUP BY st.country
)
SELECT
    si.country AS "Country",
    si.store_count AS "Store Count",
    ROUND(si.avg_area, 0) AS "Average Area, m²",
    ROUND(sr.revenue / si.store_count, 0) AS "Revenue per Store, USD",
    ROUND(sr.revenue / si.total_area, 0) AS "Revenue per m²"
FROM store_info si
JOIN store_revenue sr
    ON si.country = sr.country
ORDER BY "Store Count" DESC; 

-- Top 5 Product Subcategories by Revenue Share and Profit Margin

SELECT
    p.subcategory AS "Subcategory",
    ROUND(
        (
            SUM(s.quantity * p.unit_price_usd) /
            (
                SELECT SUM(s.quantity * p.unit_price_usd)
                FROM products p
                JOIN sales s
                    ON p.product_key = s.product_key
            ) * 100
        ), 1
    ) AS "Subcategory Revenue Share, %",
    ROUND(
        (
            (
                SUM(s.quantity * p.unit_price_usd) -
                SUM(s.quantity * p.unit_cost_usd)
            ) / SUM(s.quantity * p.unit_price_usd)
        ) * 100, 1
    ) AS "Margin, %"
FROM products p
JOIN sales s
    ON p.product_key = s.product_key
GROUP BY p.subcategory
ORDER BY "Subcategory Revenue Share, %" DESC
LIMIT 5;

-- Changes in Product Category Revenue Share Over Time

WITH category_revenue AS (
    SELECT
        p.category,
        EXTRACT(YEAR FROM s.order_date) AS year,
        SUM(s.quantity * p.unit_price_usd) AS revenue
    FROM products p
    JOIN sales s
        ON p.product_key = s.product_key
    GROUP BY
        p.category,
        EXTRACT(YEAR FROM s.order_date)
),
yearly_revenue AS (
    SELECT
        year,
        SUM(revenue) AS total_revenue
    FROM category_revenue
    GROUP BY year
),
category_share AS (
    SELECT
        cr.category,
        cr.year,
        cr.revenue / yr.total_revenue * 100 AS revenue_share
    FROM category_revenue cr
    JOIN yearly_revenue yr
        ON cr.year = yr.year
)
SELECT
    category AS "Category",
    ROUND(MAX(revenue_share) FILTER (WHERE year = 2016), 1) AS "2016",
    ROUND(MAX(revenue_share) FILTER (WHERE year = 2017), 1) AS "2017",
    ROUND(MAX(revenue_share) FILTER (WHERE year = 2018), 1) AS "2018",
    ROUND(MAX(revenue_share) FILTER (WHERE year = 2019), 1) AS "2019",
    ROUND(MAX(revenue_share) FILTER (WHERE year = 2020), 1) AS "2020",
    ROUND(MAX(revenue_share) FILTER (WHERE year = 2021), 1) AS "2021"
FROM category_share
GROUP BY category
ORDER BY category;




















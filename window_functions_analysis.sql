-- 1. ver todas las tablas importadas 
SELECT name AS table_name
FROM sqlite_master
WHERE type = 'table'
order by name;

-- 2. Validar cantidad de registros por tabla
SELECT 'ecommerce_brands' AS table_name, COUNT(*) AS rows_count FROM ecommerce_brands
UNION ALL
SELECT 'ecommerce_categories', COUNT(*) FROM ecommerce_categories
UNION ALL
SELECT 'ecommerce_customers', COUNT(*) FROM ecommerce_customers
UNION ALL
SELECT 'ecommerce_inventory', COUNT(*) FROM ecommerce_inventory
UNION ALL
SELECT 'ecommerce_order_items', COUNT(*) FROM ecommerce_order_items
UNION ALL
SELECT 'ecommerce_orders', COUNT(*) FROM ecommerce_orders
UNION ALL
SELECT 'ecommerce_products', COUNT(*) FROM ecommerce_products
UNION ALL
SELECT 'ecommerce_promotions', COUNT(*) FROM ecommerce_promotions
UNION ALL
SELECT 'ecommerce_reviews', COUNT(*) FROM ecommerce_reviews
UNION ALL
SELECT 'ecommerce_suppliers', COUNT(*) FROM ecommerce_suppliers
UNION ALL
SELECT 'ecommerce_warehouses', COUNT(*) FROM ecommerce_warehouses;

-- Ranking de productos por ventas dentro de cada categoría
WITH product_sales AS (
    SELECT
        c.category_name,
        p.product_name,
        SUM(oi.quantity) AS total_units_sold,
        SUM(oi.subtotal) AS total_revenue
    FROM ecommerce_order_items AS oi
    INNER JOIN ecommerce_products AS p
        ON oi.product_id = p.product_id
    INNER JOIN ecommerce_categories AS c
        ON p.category_id = c.category_id
    GROUP BY
        c.category_name,
        p.product_name
),

ranked_products AS (
    SELECT
        category_name,
        product_name,
        total_units_sold,
        total_revenue,

        ROW_NUMBER() OVER (
            PARTITION BY category_name
            ORDER BY total_units_sold DESC
        ) AS row_number_rank,

        RANK() OVER (
            PARTITION BY category_name
            ORDER BY total_units_sold DESC
        ) AS rank_position,

        DENSE_RANK() OVER (
            PARTITION BY category_name
            ORDER BY total_units_sold DESC
        ) AS dense_rank_position
    FROM product_sales
)

SELECT
    category_name,
    product_name,
    total_units_sold,
    ROUND(total_revenue, 2) AS total_revenue,
    row_number_rank,
    rank_position,
    dense_rank_position
FROM ranked_products
WHERE dense_rank_position <= 3
ORDER BY
    category_name,
    dense_rank_position;

-- Query 2: Ventas mensuales y comparación contra el mes anterior usando LAG()

WITH monthly_sales AS (
    SELECT
        strftime('%Y-%m', order_date) AS order_month,
        COUNT(order_id) AS total_orders,
        ROUND(SUM(total_amount), 2) AS monthly_revenue
    FROM ecommerce_orders
    GROUP BY
        strftime('%Y-%m', order_date)
),

monthly_comparison AS (
    SELECT
        order_month,
        total_orders,
        monthly_revenue,
        LAG(monthly_revenue) OVER (
            ORDER BY order_month
        ) AS previous_month_revenue
    FROM monthly_sales
)

SELECT
    order_month,
    total_orders,
    monthly_revenue,
    previous_month_revenue,
    ROUND(
        ((monthly_revenue - previous_month_revenue) / previous_month_revenue) * 100,
        2
    ) AS mom_growth_percent
FROM monthly_comparison
ORDER BY order_month;

-- Query 3: Running total de ventas mensuales usando SUM() OVER()
WITH monthly_sales AS (
    SELECT
        strftime('%Y-%m', order_date) AS order_month,
        ROUND(SUM(total_amount), 2) AS monthly_revenue
    FROM ecommerce_orders
    GROUP BY
        strftime('%Y-%m', order_date)
)

SELECT
    order_month,
    monthly_revenue,
    ROUND(
        SUM(monthly_revenue) OVER (
            ORDER BY order_month
            ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
        ),
        2
    ) AS running_total_revenue
FROM monthly_sales
ORDER BY order_month;

-- Query 4: Comparar ventas actuales contra el mes siguiente usando LEAD()
WITH monthly_sales AS (
    SELECT
        strftime('%Y-%m', order_date) AS order_month,
        ROUND(SUM(total_amount), 2) AS monthly_revenue
    FROM ecommerce_orders
    GROUP BY
        strftime('%Y-%m', order_date)
),

monthly_lead AS (
    SELECT
        order_month,
        monthly_revenue,
        LEAD(monthly_revenue) OVER (
            ORDER BY order_month
        ) AS next_month_revenue
    FROM monthly_sales
)

SELECT
    order_month,
    monthly_revenue,
    next_month_revenue,
    ROUND(
        ((next_month_revenue - monthly_revenue) / monthly_revenue) * 100,
        2
    ) AS next_month_growth_percent
FROM monthly_lead
ORDER BY order_month;

-- Query 5: Ranking de clientes por gasto dentro de cada segmento
WITH customer_sales AS (
    SELECT
        c.segment,
        c.customer_id,
        c.first_name || ' ' || c.last_name AS customer_name,
        c.country,
        COUNT(o.order_id) AS total_orders,
        ROUND(SUM(o.total_amount), 2) AS total_spent
    FROM ecommerce_orders AS o
    INNER JOIN ecommerce_customers AS c
        ON o.customer_id = c.customer_id
    GROUP BY
        c.segment,
        c.customer_id,
        c.first_name,
        c.last_name,
        c.country
),

ranked_customers AS (
    SELECT
        segment,
        customer_id,
        customer_name,
        country,
        total_orders,
        total_spent,
        RANK() OVER (
            PARTITION BY segment
            ORDER BY total_spent DESC
        ) AS customer_rank,
        ROUND(
            SUM(total_spent) OVER (
                PARTITION BY segment
            ),
            2
        ) AS segment_total_revenue
    FROM customer_sales
)

SELECT
    segment,
    customer_rank,
    customer_id,
    customer_name,
    country,
    total_orders,
    total_spent,
    segment_total_revenue,
    ROUND(
        (total_spent / segment_total_revenue) * 100,
        2
    ) AS percent_of_segment_revenue
FROM ranked_customers
WHERE customer_rank <= 5
ORDER BY
    segment,
    customer_rank;




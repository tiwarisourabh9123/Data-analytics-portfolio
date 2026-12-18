USE retail_db;

-- One row per sold item, with revenue / cost / profit already calculated.
-- Only completed sales (status = 'Delivered') count as revenue.
CREATE OR REPLACE VIEW vw_sales AS
SELECT  oi.order_item_id,
        o.order_id,
        o.customer_id,
        o.order_date,
        o.payment_method,
        p.product_id,
        p.product_name,
        p.category,
        oi.quantity,
        oi.unit_price,
        oi.discount_pct,
        ROUND(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100), 2) AS revenue,
        ROUND(oi.quantity * p.unit_cost, 2)                                 AS cost,
        ROUND(oi.quantity * oi.unit_price * (1 - oi.discount_pct / 100)
              - oi.quantity * p.unit_cost, 2)                               AS profit
FROM    order_items oi
JOIN    orders   o ON o.order_id   = oi.order_id
JOIN    products p ON p.product_id = oi.product_id
WHERE   o.status = 'Delivered';

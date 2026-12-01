-- Monthly revenue of delivered orders with month-over-month change.
-- 2016 is excluded (incomplete months); the data ends in August 2018.
WITH monthly AS (
  SELECT
    strftime('%Y-%m', o.order_purchase_timestamp) AS order_month,
    COUNT(DISTINCT o.order_id) AS num_orders,
    SUM(oi.price) AS revenue
  FROM olist_orders_dataset o
  JOIN olist_order_items_dataset oi ON oi.order_id = o.order_id
  WHERE o.order_status = 'delivered'
    AND o.order_purchase_timestamp >= '2017-01-01'
    AND o.order_purchase_timestamp < '2018-09-01'
  GROUP BY order_month
)
SELECT
  order_month,
  num_orders,
  ROUND(revenue, 2) AS revenue,
  ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY order_month))
        / LAG(revenue) OVER (ORDER BY order_month), 1) AS mom_change_pct,
  ROUND(SUM(revenue) OVER (ORDER BY order_month), 2) AS running_revenue
FROM monthly
ORDER BY order_month;

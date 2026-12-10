SELECT 
  c.customer_state,
  COUNT(o.order_id) AS num_orders,
  ROUND(AVG(julianday(date(o.order_delivered_customer_date)) - julianday(date(o.order_estimated_delivery_date))), 1) AS avg_delay_days,
  ROUND(100.0 * AVG(date(o.order_delivered_customer_date) > date(o.order_estimated_delivery_date)), 1) AS late_pct
FROM olist_orders_dataset o
JOIN olist_customers_dataset c ON o.customer_id = c.customer_id
WHERE NULLIF(o.order_delivered_customer_date, '') IS NOT NULL
GROUP BY c.customer_state
ORDER BY late_pct DESC;

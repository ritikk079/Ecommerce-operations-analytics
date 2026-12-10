# E-Commerce Operations Analytics — Olist Dataset

**[Watch the launch video](https://ritikk079.github.io/assets/video/olist.mp4)**

A SQL + Power BI analysis of a Brazilian e-commerce marketplace (Olist), focused on the kind of operational questions a Data Analyst is actually asked to answer: revenue drivers, delivery performance, customer satisfaction, and payment behavior.

![Dashboard Overview](Screenshots/dashboard_overview.png)

## Business Problem

E-commerce operations teams need to understand where revenue comes from, whether logistics performance is meeting customer expectations, and how operational issues (like late deliveries) relate to customer satisfaction. This project answers four core questions using SQL for analysis and Power BI for visualization:

1. Which product categories drive the most revenue?
2. How does delivery performance vary by region?
3. Is delivery performance related to customer satisfaction?
4. How do customers prefer to pay?

## Key Insights

**1. Health & Beauty and Watches & Gifts lead in revenue**, but with very different order profiles — Watches & Gifts generates nearly as much revenue (R$1.2M) with 36% fewer orders than Health & Beauty, suggesting a materially higher average order value.

**2. Late deliveries are concentrated in some states.** Every state arrives early on average (8.7 to 20.7 days ahead of the estimate), but the average hides the late orders. The late share runs from 2.8% (AM) to 21.4% (AL). Rio de Janeiro matters most among the large states: 12.1% of 12,353 delivered orders were late, against 4.5% in São Paulo (see `sql/02_delivery_delay_by_state.sql`).

**3. Late delivery is strongly associated with lower customer satisfaction.** Orders delivered late score an average of **2.27/5** in reviews, compared to **4.29/5** for on-time or early orders — 47% lower, with late orders making up roughly 7% of all delivered orders. An order counts as late when its delivery date is after the estimated date (calendar dates, not timestamps). This is a correlation and does not establish cause.

**4. Credit card dominates payments** (74% of all transactions) and is the only method customers commonly split into installments (avg. 3.5), while boleto, debit card, and vouchers are almost always paid in full upfront.

## Recommendations

These are next checks to run. The data does not prove that any of them will work.

- **Start with Rio de Janeiro.** It combines a high late share with many orders. Compare its delivery estimates and carrier times with São Paulo.
- **Review the delivery estimate in AL, MA and SE**, where 15% to 21% of orders were late.
- **Track late share, not only average days.** The averages look good even where many orders miss the estimated date.

## Dataset

[Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) — ~100,000 real orders placed on the Olist marketplace between 2016-2018, spanning customers, orders, order items, payments, reviews, products, and sellers across 9 linked tables.

## Tools

- **SQL (SQLite)** — data validation and exploratory analysis
- **Power BI Desktop** — dashboard and data modeling
- **DB Browser for SQLite** — database management

## Approach

1. **Data validation** — checked row counts for all 9 tables, plus duplicate keys, join integrity and missing delivery dates for the core order tables (see `sql/00_data_validation.sql`).
2. **SQL analysis** — wrote 4 business-question queries covering revenue, logistics, customer satisfaction, and payments, plus data validation checks and a monthly revenue trend using a CTE and window functions (see `/sql`).
3. **Dashboard** — rebuilt the same analysis visually in Power BI, including a relational data model with 7 core tables.

## Data Model and DAX

The model has 7 tables and 6 relationships. Orders sit in the middle: each order belongs to one customer and has many items, payments and reviews. Products link to order items, and the category translation table gives the English category names.

![Data model](Screenshots/data_model.png)

The five cards at the top use DAX measures:

```dax
Total Revenue = SUM(olist_order_items_dataset[price])
Total Orders = DISTINCTCOUNT(olist_orders_dataset[order_id])
Avg Order Value = DIVIDE([Total Revenue], DISTINCTCOUNT(olist_order_items_dataset[order_id]))
Avg Review Score = AVERAGE(olist_order_reviews_dataset[review_score])
Late Delivery % =
DIVIDE(
    CALCULATE(COUNTROWS(olist_orders_dataset), olist_orders_dataset[DelayDays] > 0),
    CALCULATE(COUNTROWS(olist_orders_dataset), NOT ISBLANK(olist_orders_dataset[order_delivered_customer_date]))
)
```

Revenue is the sum of item prices, without freight, for orders in every status. The monthly trend query counts delivered orders only, so its total is lower. Average order value divides it by the 98,666 orders that have items, which gives R$137.75. Late Delivery % counts delivered orders that arrived after the estimated date: 6,535 of 96,476, or 6.77%. All five match the same figures computed in SQL on the SQLite database.

The charts use standard aggregations (sum, count, average). The delivery analysis also uses two calculated columns on the orders table:

```dax
DelayDays = DATEDIFF(olist_orders_dataset[order_estimated_delivery_date], olist_orders_dataset[order_delivered_customer_date], DAY)
DeliveryStatus = IF(ISBLANK(olist_orders_dataset[DelayDays]), "Not delivered", IF(olist_orders_dataset[DelayDays] > 0, "Late", "On time or early"))
```

`DelayDays` is negative when an order arrived before the estimated date. `DeliveryStatus` labels orders with no delivery date (2,965 of 99,441) as "Not delivered". The review-score chart leaves them out and compares the other two groups: on-time or early orders average 4.29 and late orders 2.27, the same as the SQL query.

![DelayDays calculated column](Screenshots/dax_delay_days.png)
![DeliveryStatus calculated column](Screenshots/dax_delivery_status.png)

## Repository Structure

```
Ecommerce-operations-analytics/
├── sql/
│   ├── 00_data_validation.sql
│   ├── 01_top_categories.sql
│   ├── 02_delivery_delay_by_state.sql
│   ├── 03_review_score_vs_delivery.sql
│   ├── 04_payment_methods.sql
│   └── 05_monthly_revenue_trend.sql
├── Screenshots/
│   ├── dashboard_overview.png
│   ├── data_model.png
│   ├── dax_delay_days.png
│   └── dax_delivery_status.png
├── dashboard.pbix
└── README.md
```
The Power BI file `dashboard.pbix` (36 MB) contains the imported Olist data, so it opens without the CSVs.

## How to Reproduce

1. Download the [Olist dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) CSVs (not included in this repo)
2. Import the CSVs into a SQLite database using DB Browser for SQLite
3. Run the queries in `/sql` to reproduce the analysis
4. Open `dashboard.pbix` in Power BI Desktop to explore the dashboard.

## Author

**Ritik Kumar** — Junior Data Analyst
[LinkedIn](https://linkedin.com/in/ritik-kumar-229857364) | [GitHub](https://github.com/ritikk079)

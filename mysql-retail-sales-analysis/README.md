# Retail Sales Analysis — MySQL + Docker

An end-to-end SQL analytics project on a synthetic online-retail database (2 years, ~8,000 orders, 1,200 customers, 48 products).
The whole environment runs with **one command** using Docker, and nine analysis scripts answer real business questions with advanced MySQL 8 features (CTEs, window functions, cohort and RFM analysis, market-basket analysis).

![MySQL](https://img.shields.io/badge/MySQL-8.0-4479A1?style=for-the-badge&logo=mysql&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Compose-2496ED?style=for-the-badge&logo=docker&logoColor=white)
![Python](https://img.shields.io/badge/Python-data%20generator-3776AB?style=for-the-badge&logo=python&logoColor=white)

## Quick start

Requires [Docker Desktop](https://www.docker.com/products/docker-desktop/) only.

```bash
git clone <your-repo-url>
cd mysql-retail-sales-analysis

docker compose up -d          # starts MySQL 8 and builds the database (first start takes ~30 s)
./scripts/run_queries.sh      # runs all 9 analysis scripts and prints the results
```

Run a single analysis, or save the outputs:

```bash
./scripts/run_queries.sh queries/05_rfm_customer_segmentation.sql
./scripts/run_queries.sh --save
```

Prefer a GUI? Open **http://localhost:8080** (Adminer) — server `mysql`, user `root`, password `rootpass`, database `retail_db`.
Or connect any SQL client (DBeaver, MySQL Workbench) to `localhost:3307`.

Reset to a clean database: `docker compose down -v && docker compose up -d`

## Database design

```
customers (1) ────< orders (1) ────< order_items >──── (1) products
 customer_id         order_id          order_item_id        product_id
 city, state         order_date        quantity             category
 signup_date         status            unit_price           unit_price, unit_cost
                     payment_method    discount_pct
```

`vw_sales` is a view on top of these tables: one row per item sold (delivered orders only) with `revenue`, `cost` and `profit` already calculated, so every analysis starts from the same definition of revenue.

## Analyses

| # | Script | Business question | SQL techniques |
|---|---|---|---|
| 01 | [`kpi_overview`](queries/01_kpi_overview.sql) | How is the business doing at a glance? | aggregation, `SUM() OVER ()` |
| 02 | [`monthly_revenue_trend`](queries/02_monthly_revenue_trend.sql) | What are the growth trend and seasonality? | CTE, `LAG`, running total, moving-average frame, YoY self-join |
| 03 | [`product_pareto_abc`](queries/03_product_pareto_abc.sql) | Which products drive the revenue? | cumulative `SUM() OVER`, `RANK`, ABC classification |
| 04 | [`category_profitability`](queries/04_category_profitability.sql) | Which categories earn the most? Do discounts hurt? | ratios, `CASE` banding, `ROW_NUMBER` per group |
| 05 | [`rfm_customer_segmentation`](queries/05_rfm_customer_segmentation.sql) | Who are the best and at-risk customers? | `NTILE`, RFM scoring, rule-based segments |
| 06 | [`cohort_retention`](queries/06_cohort_retention.sql) | How many customers come back after month 1, 2, 3, 6? | cohorts, `PERIOD_DIFF`, pivot with conditional aggregation |
| 07 | [`market_basket`](queries/07_market_basket.sql) | Which products are bought together? | self-join, support and lift |
| 08 | [`city_performance`](queries/08_city_performance.sql) | Where does the revenue come from? | `DENSE_RANK` over partitions |
| 09 | [`payment_and_timing`](queries/09_payment_and_timing.sql) | Which payment mode cancels most? When do people buy? | conditional aggregation, date/time functions |

Sample outputs of every script are saved in [`results/`](results/).

## Key findings

- **Revenue ₹27.2M, profit ₹7.7M (28.3% margin)** from 7,105 delivered orders; average order value ≈ ₹3,800.
- **Strong growth and a clear festive peak:** 2024 revenue is 2.4× 2023, and Oct–Dec are the three biggest months (November 2024 is the record at ₹2.72M).
- **Pareto holds:** the top 15 of 48 products (31%) generate 69% of revenue; Air Fryer, Non-stick Cookware Set and Mixer Grinder lead.
- **Discounts cost margin:** margin drops from 33% on full-price items to 19% on items sold at 15–20% off.
- **Customers:** "Champions" are ~25% of buyers but bring ~52% of revenue; ~26% of customers are lost/hibernating — a win-back campaign target.
- **Cash on Delivery cancels 2.5× more** (12.5%) than UPI or cards (~5%).
- **Bundles:** Earbuds + Power Bank, Smart Watch + Charger and Running Shoes + Water Bottle are bought together ~15–17× more often than chance (lift) — good cross-sell candidates.
- **Geography:** Maharashtra and Delhi lead in revenue; Karnataka has the highest revenue per customer among the big states.

## Project structure

```
.
├── docker-compose.yml          # MySQL 8 + Adminer
├── db/init/
│   ├── 01_schema.sql           # tables, keys, indexes
│   ├── 02_seed_data.sql        # generated data (INSERT statements)
│   └── 03_views.sql            # vw_sales
├── queries/                    # the 9 analysis scripts
├── results/                    # saved sample output
├── scripts/
│   ├── generate_data.py        # reproducible data generator (seeded)
│   └── run_queries.sh          # run queries inside the container
└── .env.example
```

## About the data

The dataset is **synthetic**, created by [`scripts/generate_data.py`](scripts/generate_data.py) with a fixed random seed, so everyone gets identical data.
It is designed to behave like real retail data: seasonal festive peaks, year-over-year growth, a heavy-tailed customer base (a few loyal buyers, many occasional ones), higher cancellation for Cash on Delivery, deeper discounts in the festive season and products that are often bought together.
To regenerate: `python scripts/generate_data.py` (Python 3, no extra packages), then `docker compose down -v && docker compose up -d`.

## What I learned

- Designing a relational schema with keys, indexes and a reporting view.
- Writing readable multi-step SQL with CTEs and window functions.
- Turning raw tables into business metrics: growth, Pareto, RFM, retention, lift.
- Containerising a database so anyone can reproduce the project with a single command.

## License

MIT — see [LICENSE](LICENSE).

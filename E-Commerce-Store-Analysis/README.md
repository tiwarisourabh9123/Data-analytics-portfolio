# E-Commerce Store Analysis

An interactive Power BI dashboard that analyzes sales, profit and customer data of an Indian e-commerce store (2018). It can be used as a starting point for learning how to analyze data with Power BI.

## Screenshot

![dashboard preview](https://github.com/avishek09/E-Commerce-Store-Analysis-/assets/75924699/5151c585-882b-4db4-b324-a8cc63256fb4)

## Project structure

```
.
├── E-commerce-Sales-Dashboard.pbix   # Power BI dashboard
├── dataset/
│   ├── Orders.csv                    # 500 orders: date, customer, state, city
│   └── Details.csv                   # 1,500 line items: amount, profit, quantity, category, payment mode
├── analysis.py                       # optional pandas script to verify headline numbers
├── results.md                        # key insights
└── requirements.txt
```

`Orders` and `Details` are joined on `Order ID`.

## Getting started

1. Install [Microsoft Power BI Desktop](https://powerbi.microsoft.com/en-us/downloads/) (Windows only).
2. Clone the repo: `git clone <your-repo-url>`
3. Open `E-commerce-Sales-Dashboard.pbix`.
4. If Power BI asks about missing data sources, go to **Home → Transform data → Data source settings → Change Source** and point both queries to the CSV files in `dataset/`.

Optional: `pip install -r requirements.txt && python analysis.py` prints the main aggregates.

## Results

See [results.md](results.md) for the insights.

## Tools

* Microsoft Power BI
* Python / pandas (verification only)

## What I learned

* Built an interactive dashboard to track and analyze online sales data.
* Used parameters, filters and slicers to drill down into the data.
* Connected and joined tables, created calculations and user-driven parameters.
* Used bar, pie, donut, clustered bar, scatter, line, area and map visuals.

## Credits

Inspired by this video: https://youtu.be/6cV3OwFrOkk

![Power Bi](https://img.shields.io/badge/power_bi-F2C811?style=for-the-badge&logo=powerbi&logoColor=black)
![Python](https://img.shields.io/badge/python-3776AB?style=for-the-badge&logo=python&logoColor=white)

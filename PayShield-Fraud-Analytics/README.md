# 🛡️ PayShield: Digital Payments Fraud Analytics

## Project Overview
PayShield is an end-to-end fraud analytics project on digital payments. It generates synthetic transaction data with Python, analyses it with SQL (MySQL) and presents the results in an interactive Streamlit dashboard.

## Business Problem
Payment companies need to know where fraud is concentrated so they can focus their checks. This project looks at:
- When does fraud happen most?
- Which merchant categories are riskiest?
- How does fraud vary by payment channel and state?
- Which customers have the highest fraud amounts?

## Dashboard
![Overview](screenshots/dashboard.png)
![Risk](screenshots/risk.png)

Features include KPI cards, filters (month, state, channel, category), three tabs and a fraud records download.

## Key Findings
| Measure | Result |
|---|---|
| Total transactions | 50,000 |
| Fraud cases | 993 |
| Fraud rate | 1.99% |
| Fraud amount | ₹2,816,173 |

- Electronics (2.79%) and Gaming (2.78%) have the highest fraud rates.
- Fraud rates are noticeably higher between midnight and 5 AM.

## Tools Used
Python, pandas, Streamlit, Plotly, MySQL

## Dataset
2,000 customers, 100 merchants and 50,000 transactions. The data is synthetic, with higher fraud risk deliberately built in for late hours, amounts above 5,000, and gaming and electronics merchants.

## Project Structure
```
├── app.py              # Streamlit dashboard
├── generate_data.py    # Creates the data
├── data/               # CSV files
├── sql/                # Schema and analysis queries
├── screenshots/        # Dashboard images
└── requirements.txt
```

## How to Run
```bash
pip install -r requirements.txt
python generate_data.py
python -m streamlit run app.py
```
For the SQL analysis, run `mysql --local-infile=1 -u root -p`, then `source sql/01_schema.sql` and `source sql/02_analysis.sql`.

## Author
**Sourabh Tiwari** ([GitHub](https://github.com/tiwarisourabh9123))

## Credit
Project idea inspired by Saravana999's Digital-Banking-Fraud-Risk-Analytics.

# PayShield: Digital Payments Fraud Analytics

Finding fraud patterns in synthetic digital payment data with Python and MySQL.

## What's inside
- `generate_data.py`: creates 2,000 customers, 100 merchants and 50,000 transactions
- `sql/01_schema.sql`: builds the tables and loads the data
- `sql/02_analysis.sql`: fraud rate, hourly and category trends, top-risk customers

## How to run
1. `python generate_data.py`
2. `mysql --local-infile=1 -u root -p`
3. `source sql/01_schema.sql` then `source sql/02_analysis.sql`

## Note on the data
All data is synthetic. Fraud is deliberately more likely late at night, above 5,000
in amount, and at gaming or electronics merchants, so findings reflect these rules.

## Credit
Project idea inspired by Saravana999's Digital-Banking-Fraud-Risk-Analytics.

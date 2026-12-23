-- MySQL 8. Run with: mysql --local-infile=1 -u root -p  (from the project folder)
SET GLOBAL local_infile = 1;
CREATE DATABASE IF NOT EXISTS payshield;
USE payshield;

CREATE TABLE customers (
  customer_id INT PRIMARY KEY, age INT, state VARCHAR(30));
CREATE TABLE merchants (
  merchant_id INT PRIMARY KEY, merchant_name VARCHAR(50), category VARCHAR(30));
CREATE TABLE transactions (
  transaction_id INT PRIMARY KEY, customer_id INT, merchant_id INT,
  txn_time DATETIME, amount DECIMAL(12,2), channel VARCHAR(20), is_fraud TINYINT,
  FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
  FOREIGN KEY (merchant_id) REFERENCES merchants(merchant_id));

LOAD DATA LOCAL INFILE 'data/customers.csv' INTO TABLE customers
  FIELDS TERMINATED BY ',' IGNORE 1 LINES;
LOAD DATA LOCAL INFILE 'data/merchants.csv' INTO TABLE merchants
  FIELDS TERMINATED BY ',' IGNORE 1 LINES;
LOAD DATA LOCAL INFILE 'data/transactions.csv' INTO TABLE transactions
  FIELDS TERMINATED BY ',' IGNORE 1 LINES;

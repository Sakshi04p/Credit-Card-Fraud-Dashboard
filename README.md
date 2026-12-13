# Credit Card Fraud Analytics Dashboard (Power BI)

An interactive 3-page Power BI dashboard analysing **556K credit card transactions** (Jun to Dec 2020) to uncover when, where and how fraud occurs.

![Overview](screenshots/01_overview.png)

## Business Problem
Fraud is rare (about 0.39% of transactions) but expensive (about $1.13M in this sample). A fraud team needs to know *which* transactions deserve extra scrutiny without blocking legitimate customers.

## Dataset
- **Source:** [Kaggle: Fraud Detection (kartik2112)](https://www.kaggle.com/datasets/kartik2112/fraud-detection), `fraudTest.csv`
- **Size:** about 556K rows, 22 original columns (synthetic, simulated transactions)
- The raw CSV is not included in this repo. Download it from Kaggle and point Power Query to it.

Tools
MySQL 8 (MySQL Workbench), Power BI Desktop, Power Query (M), DAX

Part 1: SQL Analysis (MySQL)
Part 2: Power BI Dashboard

## Dashboard Pages
| Page | What it shows |
|---|---|
| **Overview** | KPIs (transactions, fraud count, fraud rate, fraud amount, average ticket), monthly trend, fraud rate by category, fraud by hour of day, fraud rate by amount band |
| **Fraud Patterns** | Fraud rate by state (map), age-group risk, top 10 merchants by fraud count, weekday x hour heatmap |
| **Key Insights** | Written findings and recommendations |

Slicers for Month, Category, Gender and State are synced across pages.

## Key Findings
- Fraud peaks late at night (10 PM to 3 AM); daytime fraud is near zero.
- `shopping_net`, `misc_net` and `grocery_pos` are the riskiest categories.
- Transactions of **$500+** have a fraud rate near 17%, versus under 1% for smaller amounts.
- Customers aged 50+ show the highest fraud rates.

## What I Did
1. **Power Query:** removed PII and redundant columns, fixed data types, cleaned merchant names, engineered `Hour`, `Month`, `Weekday`, `Age`, `Age Group`, `Amount Band` and `Fraud Flag`.
2. **Data model:** added a Date table (`DimDate`) with a one-to-many relationship, and sort-by-column fields for months, weekdays and age groups.
3. **DAX measures:** `Total Transactions`, `Fraud Transactions`, `Fraud Rate %`, `Total Amount`, `Fraud Amount`, `Fraud Amount %`, `Avg Fraud Ticket`.
4. **Visual design:** dark-themed layout, consistent grid, conditional-format heatmap, synced slicers, page navigator, Top N filtering.

## Core DAX
```DAX
Fraud Transactions = CALCULATE(COUNTROWS(Transactions), Transactions[is_fraud] = 1)
Fraud Rate % = DIVIDE([Fraud Transactions], [Total Transactions])
Avg Fraud Ticket = DIVIDE([Fraud Amount], [Fraud Transactions])
```

## Files
- `Fraud_Dashboard.pdf`: static export of all pages
- `screenshots`: images of each page

## Tools
Power BI Desktop, Power Query (M), DAX

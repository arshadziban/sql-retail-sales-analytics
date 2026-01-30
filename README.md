# Online Retail Sales Analytics using SQL

This project analyzes retail transaction data with SQL to address business questions such as revenue trends, customer value, and top-selling products. The repository includes the dataset, a ready-to-run SQL script, and a dataset link for reference.

## Skills Highlighted

- Data cleaning (ETL)
- `TRY_CAST` and error handling
- Window functions
- CTEs
- Business KPIs
- Customer segmentation

## Contents

- SQL analysis script: [sales.sql](sales.sql)
- Dataset source: [dataset_link.text](dataset_link.text)

## Project Goals

- Clean and prepare transaction data for analysis.
- Generate KPIs such as total revenue, average order value, and customer lifetime value.
- Identify top products, countries, and customer segments.
- Produce time-based insights (daily, monthly, and seasonal trends).

## How to Use

1. Load the dataset into your SQL environment.
2. Execute the queries in [sales.sql](sales.sql).
3. Review the outputs and adapt the queries for deeper analysis.

## Importing the CSV into a SQL Table

The raw dataset in [online_retail.csv](online_retail.csv) should be imported into a SQL table before analysis. Create a table that matches the CSV schema, then load the file using your database’s import tool or CLI. Ensure data types are defined to handle missing values and non-numeric entries appropriately.

## Dataset Overview

The dataset contains retail transactions with fields such as:

- Invoice number
- Stock code
- Description
- Quantity
- Invoice date
- Unit price
- Customer ID
- Country

Refer to [dataset_link.text](dataset_link.text) for the original data source.

## Results You Can Derive

- Total revenue and revenue by period
- Top products by sales and by quantity
- Revenue by country and region
- Customer purchase frequency and recency
- Cohort and retention indicators



This project demonstrates an end-to-end SQL analytics workflow, from importing and cleaning raw retail data to producing actionable KPIs and customer insights. The queries are designed to be modular and extensible, enabling further analysis as new business questions arise.


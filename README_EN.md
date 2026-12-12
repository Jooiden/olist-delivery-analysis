# Olist Delivery Analysis

**End-to-end e-commerce delivery and customer satisfaction analytics | PostgreSQL · SQL · Power BI**
[Русская версия](README.md)

## Project overview

This portfolio project investigates delivery reliability and its relationship with customer satisfaction using the Brazilian Olist e-commerce dataset. It combines SQL-based data preparation, exploratory analysis, KPI validation and a four-page interactive Power BI report.

The objective is to identify logistics bottlenecks, understand regional differences and translate analytical findings into actionable business recommendations.

## Business questions

- How frequently do deliveries miss their estimated delivery date?
- Which states experience the greatest delivery challenges?
- How do actual delivery durations compare with estimated durations?
- How does customer satisfaction vary with the length of a delivery delay?
- Which operational improvements should be prioritized?

## Dataset and tools

Source: [Brazilian E-Commerce Public Dataset by Olist (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce).

Nine source tables were imported into PostgreSQL: orders, customers, order reviews, order items, payments, products, sellers, geolocation and category translations. The delivery analysis primarily uses orders, customers and reviews.

| Tool | Purpose |
|---|---|
| PostgreSQL | Data storage, transformation and validation |
| DBeaver | SQL development and database management |
| SQL | CTEs, joins, window functions, conditional aggregation and date calculations |
| Power BI | Interactive dashboards and business reporting |
| DAX / Power Query | Measures, filtering and report preparation |

## Data preparation and methodology

The source dataset contains 99,441 orders. Of these, 96,478 were delivered and 96,470 were retained in the delivery analysis with usable delivery dates.

The analytical table `public.delivery_analysis` is designed at the order level. Delivered orders are joined to customers, and the latest review per order is selected using `ROW_NUMBER()` and attached with a `LEFT JOIN`, preserving orders without reviews.

| Metric | Definition |
|---|---|
| Actual delivery duration | Actual delivery date minus purchase date |
| Expected delivery duration | Estimated delivery date minus purchase date |
| Delay days | Maximum of actual date minus estimated date and zero |
| Late delivery rate | Late orders divided by eligible delivered orders |
| Average delay | Mean delay among late orders only |
| Negative review rate | Reviews scored 1–2 divided by orders with reviews |
| Positive review rate | Reviews scored 4–5 divided by orders with reviews |

Delay groups: on time or early, 1–3 days, 4–7 days, and 8+ days. Dates are evaluated at calendar-day precision. Monthly analysis and report date filters use the **estimated delivery month**, not the purchase or actual delivery month.

## Key results

Report period: **February 2017 – August 2018**, all states.

| KPI | Result |
|---|---:|
| Delivered orders | 94,205 |
| Late orders | 6,531 |
| Late delivery rate | 6.93% |
| On-time or early delivery rate | 93.07% |
| Average actual delivery duration | 12.56 days |
| Average expected delivery duration | 24.27 days |
| Average delivery lead against estimate | 11.71 days |
| Average customer rating | 4.15 / 5 |
| Orders with reviews | 93,568 |
| Negative review rate | 12.91% |
| Positive review rate | 78.80% |

### Main analytical finding

Orders delayed by eight or more days had an average rating of **1.70 / 5** and a negative review rate of **79.27%** within the report period. This indicates a strong descriptive association between long delays and poor customer satisfaction. It does not establish causation.

Regional performance also varies. For example, São Paulo (SP) recorded a 4.56% late delivery rate in the same period, compared with 6.93% overall. Regional comparisons should account for differences in order volumes.

## Power BI dashboard

### 1. Delivery Overview

Delivery KPIs, monthly order volumes, on-time versus late deliveries and delay groups.

![Delivery Overview](image/01_delivery_overview.png)

### 2. Delivery Performance Analysis

Actual and expected delivery durations, regional performance and delivery duration distribution.

![Delivery Performance Analysis](image/02_delivery_performance.png)

### 3. Customer Satisfaction Analysis

Customer ratings, review sentiment by score, and the relationship between delivery delays and satisfaction.

![Customer Satisfaction Analysis](image/03_customer_satisfaction_updated.png)

### 4. Business Insights & Recommendations

Executive summary of the key findings, operational challenges and recommended actions.

![Business Insights](image/04_business_insights.png)

The first three pages support date and state filtering. The fourth page contains static conclusions for the full report period. Dashboard labels are in Russian.

## Business recommendations

- Prioritize prevention and resolution of long delivery delays, particularly those lasting eight days or more.
- Investigate logistics performance in high-delay regions, considering both delay rates and affected order volumes.
- Review estimated delivery windows against actual performance; a large average lead does not by itself prove forecasting error.
- Monitor delivery reliability alongside customer review metrics and test whether operational changes improve both outcomes.

## Validation and limitations

Core Power BI KPIs were reconciled against PostgreSQL for the full report period, São Paulo, and January–June 2018. Cross-visual interaction was also checked on the customer satisfaction page. Individual chart points were not exhaustively reconciled.

The analysis excludes undelivered orders and orders missing required delivery dates. Missing reviews are excluded from rating and review-rate denominators. Reviews may reflect factors other than delivery, including product quality and seller service. No formal statistical hypothesis test or causal analysis has been completed.

## Repository structure

```text
olist-delivery-analysis/
├── README.md
├── README_EN.md
├── sql/
│   ├── 01_data_import.sql
│   ├── 02_data_quality_checks.sql
│   ├── 03_delivery_analysis_table.sql
│   ├── 04_exploratory_analysis.sql
│   └── 05_kpi_validation.sql
├── dashboard/
│   └── Olist_Delivery_Analysis.pbix
└── image/
    ├── 01_delivery_overview.png
    ├── 02_delivery_performance.png
    ├── 03_customer_satisfaction_updated.png
    └── 04_business_insights.png
```

## How to reproduce

1. Download the nine CSV files from the Kaggle dataset.
2. Create a new, empty PostgreSQL database and connect using DBeaver.
3. Update the CSV paths in `sql/01_data_import.sql` to locations accessible to the PostgreSQL server. Run the script once. Alternatively, create the tables using its DDL section and import CSVs through DBeaver instead of executing the COPY statements.
4. Run scripts `02` and `03` to inspect source quality and build the analytical table.
5. Run scripts `04` and `05` to explore results and validate report KPIs.
6. Open `dashboard/Olist_Delivery_Analysis.pbix` in Power BI Desktop, update the PostgreSQL connection and refresh the data if needed.
7. Select all states and February 2017 – August 2018 to reproduce the reported KPIs.

The reorganized SQL scripts have not yet been tested end-to-end in a fresh database. Raw CSV files are not required in the repository; obtain them from the original dataset source.

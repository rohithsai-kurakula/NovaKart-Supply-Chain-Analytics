# NovaKart Supply Chain & Inventory Performance Analysis (FY2024–FY2026)

End-to-end supply chain, inventory health, and vendor performance analysis built using **PostgreSQL**, **Excel**, and **PowerPoint** to identify stockout drivers, regional inventory mismatches, and margin optimization opportunities.

## Business Problem & Objectives
* **Stockout Reduction:** Pinpoint root causes of stockout events across SKUs and warehouses.
* **Regional Alignment:** Detect supply-demand imbalances between warehouse stock snapshots and regional sales orders.
* **Supplier & Lead-Time Reliability:** Quantify vendor lead-time volatility from purchase order history.
* **Margin Prioritization:** Rank products by gross margin contribution to guide replenishment priority.

## Key Findings & Recommendations
*(Update these bullets with your exact numbers from `NovaKart_Supply_Chain_Professional_Presentation.pptx`)*
* **Baseline Revenue & Margin:** [Insert total revenue / gross margin % across FY2024–FY2026][cite: 1, 2]
* **Stockout Impact:** [Insert % of stockout events or estimated lost sales value][cite: 1]
* **Regional Mismatch:** [Insert top overstocked vs. understocked warehouse/region][cite: 1]
* **Lead-Time Volatility:** [Insert supplier delay variance or worst-performing vendor tier][cite: 1]

## Repository Structure
| File / Category | Description |
| :--- | :--- |
| `01_Data_Cleaning.sql` | Data validation, null/duplicate handling, and type standardization across raw tables[cite: 1, 2] |
| `02_Baseline_Financials.sql` | Revenue, COGS, and gross margin KPIs across FY2024–FY2026[cite: 1, 2] |
| `03_Regional_Mismatch.sql` | Warehouse stock snapshot vs. regional demand gap analysis[cite: 1, 2] |
| `04_Lead_Time_Volatility.sql` | Purchase order cycle times and supplier delivery variance[cite: 1, 2] |
| `05_Margin_Prioritization.sql` | ABC / margin-tier segmentation for inventory prioritization[cite: 1, 2] |
| `06_Additional_Analysis.sql` | Deep-dive queries on stockout frequency and operational bottlenecks[cite: 1, 2] |
| `NovaKart_Analysis.xlsx` | Interactive Excel dashboard, pivot tables, and financial modeling[cite: 1] |
| `NovaKart_Supply_Chain_Professional_Presentation.pptx` | Executive presentation summarizing insights and action plan[cite: 1, 2] |
| `*.csv` (`sales_orders`, `inventory_snapshots`, `purchase_orders`, `stockout_events`, `products`, `suppliers`, `warehouses`) | Raw relational datasets used for SQL modeling[cite: 1, 2] |

## Tools Used
* **SQL (PostgreSQL):** Data cleaning, joins, CTEs, window functions, and KPI aggregation
* **Microsoft Excel:** Pivot analysis, variance modeling, and executive charts[cite: 1, 2]
* **PowerPoint:** Stakeholder storytelling and strategic recommendations[cite: 1]

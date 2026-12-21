# Retail Sales Analytics Dashboard (Excel)

**Synthetic / sample data** created for portfolio practice — not data from any employer or real business.

An advanced, fully formula-driven Excel analytics workbook covering two years of retail sales, with an interactive dashboard, year-on-year trend analysis, product rankings, a region × category matrix, and discount/returns analysis.

## Business questions
1. How much net revenue and profit did we make, and what is the average order value?
2. How fast is the business growing year on year, and which months drive it?
3. Which regions, categories, products and channels contribute the most?
4. How do discounts affect profit margin?
5. Where are returns highest, and how much revenue do they cost?

## Dataset
- File: `Retail_Sales_Performance_Dashboard.xlsx`
- **2,400 orders**, January 2024 – December 2025, across 4 regions, 16 cities, 3 channels (Online, Retail Store, Partner Store), 5 categories and 25 products.
- Columns: Order ID, Order Date, Year / Month / Month No (formulas), Region, City, Channel, Category, Product, Units, Unit Price, Discount %, Gross Revenue (formula), Returned?, Net Revenue (formula — ₹0 for returned orders), Unit Cost, Total Cost (formula), Profit (formula), Profit Margin % (formula).
- The data includes realistic patterns: Oct–Nov festival seasonality, deeper online/festival discounts, higher online and Fashion return rates, and 2025 order growth.

## Workbook structure
- **README** — purpose, dataset, methods and how to use the workbook.
- **Dashboard** — Region and Year dropdown selectors driving 8 KPI cards (net revenue, profit, orders, units, margin %, AOV, return rate %, average discount %) plus 4 native charts: monthly revenue 2024 vs 2025, revenue by category, by region and by channel.
- **Monthly_Trend** — month-by-month 2024 vs 2025 net revenue with YoY growth %, orders, profit and margin, plus a linked line chart.
- **Product_Performance** — category table (orders, units, revenue, share, profit, margin) and a Top 10 products ranking using `RANK`, with data bars and a bar chart.
- **Region_Category** — region × category revenue matrix with colour-scale conditional formatting, region share, and a channel performance table (AOV, margin, return rate).
- **Discount_Returns** — profitability by discount band (0%, 1–10%, 11–20%, 21–30%, 31%+) and return rate / revenue lost by category.
- **Pivot_Analysis** — three genuine native Excel PivotTables built from the Data sheet (with a pivot cache, so fields can be dragged/filtered and refreshed): (1) Net Revenue and Profit by Region × Category, (2) monthly Net Revenue by Year (Month No × Year), (3) order count and Net Revenue by Channel × Category. Right-click a PivotTable and choose Refresh after editing Data.
- **Insights** — key findings with the numbers behind them.
- **Data** — clean 2,400-row dataset as a filtered Excel Table with formula columns and conditional formatting (margin colour scale, negative-profit alerts).

Every number outside the Data sheet is a live formula (`SUMIFS`, `COUNTIFS`, `AVERAGEIFS`, `IFERROR`, `RANK`, `TEXT`, nested `IF` for the All/region/year selector logic) — edit any Data value and the KPIs, tables and charts update automatically.

## Excel skills demonstrated
Structured Excel Tables, formula columns, multi-criteria aggregation (`SUMIFS`/`COUNTIFS`/`AVERAGEIFS`), native PivotTables with pivot cache (region × category, month × year, channel × category), selector-driven KPIs with data validation, YoY and discount-band analysis, ranking, conditional formatting (colour scales, data bars, cell rules), native linked charts, dashboard design, print setup and number formatting.

## Key findings (from the synthetic data)
- Net revenue **₹7,728,787** from 2,400 orders; profit **₹2,930,702** (37.9% margin); AOV **₹3,220**; overall return rate **5.8%**.
- 2025 net revenue **₹4,243,542** vs 2024 **₹3,485,246** — **YoY growth 21.8%**, driven by order growth (1,350 vs 1,050 orders); margin eased slightly from 38.2% to 37.7%.
- **South** is the largest region: ₹2,534,964 (32.8% of net revenue).
- **Home & Kitchen** leads categories with ₹2,972,168 (38.5%); the top product is **Air Fryer** at ₹1,213,848.
- **Online** is the biggest channel (₹3,529,400, 45.7%) but also has the highest return rate (8.7%, vs 3.3% Retail Store).
- Seasonality is strong: October is the peak month (₹534,108 in Oct 2025) — Q4 festival demand dominates.
- Discounts erode margin sharply: **45.4%** margin at no discount vs **14.9%** at 31%+ discount.
- Returns concentrate in **Fashion (9.8%)** and **Electronics (7.1%)**, vs 3.2% for Beauty & Personal Care.

## How to use
Open the workbook and go to **Dashboard**. Change the **Region** dropdown (cell B3) and **Year** dropdown (cell E3) — all 8 KPI cards recalculate instantly (try South + 2025). Explore the analysis sheets for YoY trends, Top 10 products, the region × category matrix and discount/returns breakdowns, and open **Pivot_Analysis** to rearrange/filter the three native PivotTables (right-click → Refresh after editing Data). No macros are used in the workbook.

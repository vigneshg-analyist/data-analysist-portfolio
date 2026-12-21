# Retail Sales Performance Dashboard (Excel)

**Synthetic / sample data** created for portfolio practice — not data from any employer or real business.

## Business questions
1. How much revenue and profit did we make, and what was the average order value?
2. Which region and product category contribute the most?
3. How does revenue trend month by month?
4. Which sales channel performs best?
5. How do discounts relate to profit margin?

## Dataset
- File: `Retail_Sales_Performance_Dashboard.xlsx`
- **600 orders**, 1 January – 31 December 2025, across 4 regions, 16 cities, 3 channels and 5 categories (20 products).
- Columns: Order ID, Date, Month (formula), Region, City, Channel, Category, Product, Units, Unit Price, Discount %, Revenue (formula), Cost, Profit (formula), Profit Margin (formula).

## Workbook structure
- **README** — purpose, methods, findings, interview explanation.
- **Dashboard** — overall KPI cards, a region dropdown (data validation) with selected-region KPIs, key findings, and three native Excel charts (revenue by region, monthly trend, revenue by category).
- **Summary** — pivot-style tables by region, category, channel and month. Every value is a live formula: `SUMIFS`, `COUNTIFS`, `AVERAGEIFS`, `IFERROR`.
- **Data** — clean 600-row dataset as a filtered Excel Table with conditional formatting (margin colour scale, negative-profit alerts).

## Excel skills demonstrated
Formulas (`SUM`, `AVERAGE`, `COUNT`/`COUNTA`, `SUMIFS`, `COUNTIFS`, `AVERAGEIFS`, `IFERROR`, `TEXT`), Excel Tables and filters, conditional formatting, data validation, linked native charts, dashboard layout and number formatting.

## Key findings (from the synthetic data)
- Total synthetic revenue was ₹2,545,002 from 600 orders and 1,311 units; average order value was ₹4,242.
- Total profit was ₹904,602, a 35.5% overall profit margin.
- South was the largest region with ₹844,036 (33.2% of revenue); East was smallest at ₹356,321.
- Home & Kitchen was the top category with ₹901,613 (35.4% of revenue), followed by Electronics at ₹801,736.
- Monthly revenue peaked in 2025-10 at ₹323,280 and was lowest in 2025-02 at ₹76,592.
- Online generated the most revenue (₹1,187,136, 46.6% of total).
- The top product by revenue was Air Fryer at ₹502,048.

## How to use
Open the workbook, go to **Dashboard**, and change the region dropdown in cell **B3** — the selected-region KPIs recalculate instantly. Edit any value on the **Data** sheet and the Summary tables, KPIs and charts update automatically because they are formula-driven.

## Interview talking points
- “I structured the raw data as an Excel Table and created Month, Revenue, Profit and Margin with formulas so the logic is transparent and repeatable.”
- “Instead of hard-coding totals, I built pivot-style summaries with SUMIFS/COUNTIFS/AVERAGEIFS, so the dashboard stays correct when data changes.”
- “I added a data-validation region selector and conditional formatting so a manager can spot the best/worst margin areas quickly.”
- “The headline insight was South region and Home & Kitchen category driving revenue, with a 35.5% overall margin — and I can explain exactly which formulas produced those numbers.”

## Limitations & next steps
Synthetic data demonstrates method, not a real market. Next steps: Power Query for repeatable data cleaning, PivotTables/PivotCharts, and rebuilding the dashboard in Power BI with DAX measures.

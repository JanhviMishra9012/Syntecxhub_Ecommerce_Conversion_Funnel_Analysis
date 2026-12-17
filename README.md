# E-commerce Conversion Funnel Analysis

**Internship project:** SyntecxHub Project 1  
**Dataset period:** 1–31 October 2025  
**Tools:** Excel, SQL (SQLite-compatible), Python (Pandas/NumPy), Power BI (ready-to-build assets)

## Executive results
- 21,663 event rows, 10,000 sessions, 10,000 unique users.
- Browse: 10,000; Add to Cart: 7,059; Checkout: 3,524; Purchase: 1,080.
- Overall Browse-to-Purchase conversion: **10.80%**.
- Largest absolute drop-off: Add to Cart → Checkout = **3,535 sessions** (50.08%).
- Highest proportional drop-off: Checkout → Purchase = **69.35%** (2,444 sessions).
- Total purchase revenue: **1,176,405.78 dataset units**; source currency is unspecified.

## Important data caveats
1. The internship brief asks for Visit → Product View → Add to Cart → Purchase. The supplied dataset has Browse → Add to Cart → Checkout → Purchase. Visit and Product View are not separate source events; they are not fabricated here.
2. Device, Region, Channel and Product_Category change within many sessions. Purchase segment breakdowns therefore use the values recorded on the Purchase event only and are descriptive snapshots, not reliable session-level conversion or acquisition attribution.
3. Each User_ID has exactly one Session_ID in this extract. Returning-user analysis is not possible.
4. Bounce_Flag definition is not provided. It aligns with final session outcome in this extract and is not used as an independent bounce metric.
5. Revenue currency is unspecified; amounts are called dataset units, not INR. Revenue is not profit.

## Folder structure
- `data/`: cleaned event rows, session summary, purchase events, daily trends and metrics.
- `excel/`: final multi-sheet workbook with quality checks and definitions.
- `sql/`: SQLite-compatible SQL analysis queries.
- `python/`: reproducible Pandas analysis script and requirements.
- `powerbi/`: DAX measures, theme JSON and dashboard build guide.
- `report/`: full PDF report.
- `visuals/`: dashboard preview PNG and interactive HTML preview.

## Reproduce Python analysis
From this project folder:
```bash
pip install -r python/requirements.txt
python python/analyze_funnel.py
```

## Build the Power BI report
Open Power BI Desktop, import `data/session_summary.csv`, `data/purchase_events.csv`, and `data/daily_funnel_trends.csv`. Follow `powerbi/PowerBI_Dashboard_Guide.md`, import `powerbi/PowerBI_Theme.json`, and add measures from `powerbi/DAX_Measures.dax`. The actual `.pbix` must be saved from Power BI Desktop. This package includes all data/model/measure/theme assets but not a native PBIX file.

## Suggested GitHub repository
`Syntecxhub_Ecommerce_Conversion_Funnel_Analysis`

Do not upload private internship communications or personal information. Review the internship submission rules before making the repository public.

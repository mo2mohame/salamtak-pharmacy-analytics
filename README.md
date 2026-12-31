# Salamtak Pharmacies: H1 2026 Sales Analytics

An Excel case study that turns a messy point-of-sale export from ten pharmacy branches in Cairo, Giza and Alexandria into one trusted workbook: cleaned data, a data model, an interactive dashboard and recommendations for management.

**Tools:** Excel, Power Query (M), Power Pivot, DAX, PivotTables, slicers

## The problem

Branch names were typed in different ways, dates came in several formats, prices were missing, returns were mixed with sales and some transactions appeared twice. Monthly reviews turned into arguments about the data.

## Results (January to June 2026)

| Measure | Value |
|---|---|
| Net revenue | EGP 3,033,440 |
| Revenue target | EGP 3,082,200 |
| Target attainment | 98.4% |
| Gross margin | EGP 694,157 |
| Margin | 22.9% |
| Returns rate (by value) | 1.8% |

Gross margin is net revenue minus product cost. It excludes operating costs such as rent and salaries.

## Dashboard

Full H1 2026 dashboard view.

![Full H1 2026 dashboard view](screenshots/dashboard_h1_2026.jpg)

Dashboard filtered to March-May 2026.

![Dashboard filtered to March-May 2026](screenshots/dashboard_filtered_march_may.jpg)

## Key findings

- **April and May** account for EGP 46,536 of the EGP 48,760 shortfall against target.
- **Personal Care and Vitamins** bring 26% of revenue but 41% of gross margin.
- **Insurance customers** earn a 13.6% margin, against about 24% for other customers.
- **Zamalek and Mohandessin** return rates (3.5% and 3.2%) are about double the company rate.

The full recommendations are in the [insights memo](reports/insights_memo.pdf).

## How it works

1. **Clean** (Power Query): remove 120 duplicate rows, standardise dates, branch names and payment methods, and flag returns.
2. **Model** (Power Pivot): sales and targets linked to branch, product and month lookup tables.
3. **Calculate:** revenue after discount, cost, gross margin, target attainment and returns rate.
4. **Present:** PivotTables, charts and slicers for month, city and customer type.

![Data model](docs/data_model.png)

See the [data quality log](docs/data_issues.md) for every issue found and how it was fixed.

## Repository structure

```
├── workbook/     salamtak_h1_2026.xlsx
├── reports/      insights memo (PDF)
├── data/raw/     the four source tables as CSV
├── powerquery/   Power Query (M) code
└── docs/         data model diagram and data quality log
```

## Getting started

1. Download the repository and open `workbook/salamtak_h1_2026.xlsx` in Excel for Windows (Power Pivot is needed to view the model).
2. Go to the **Dashboard** sheet and filter with the slicers.
3. The workbook opens with its data already loaded. To refresh it, first point the file paths in Power Query to your copy of `data/raw/`.

The CSV files were exported from the workbook's `Raw` sheet. `powerquery/queries.m` is a copy of the queries for reading; editing it does not change the workbook.

## Limitations

- Targets exist by branch and month only, so target attainment is not meaningful when filtered by customer type.
- The `Deep Dive` sheet uses formulas and does not respond to the dashboard slicers.

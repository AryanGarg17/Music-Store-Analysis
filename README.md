# 🎵 Music Store Analysis (SQL + Python)

[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-316192?style=for-the-badge&logo=postgresql&logoColor=white)](https://www.postgresql.org/)
[![Python](https://img.shields.io/badge/Python-3.10%2B-3776AB?style=for-the-badge&logo=python&logoColor=white)](https://www.python.org/)
[![Pandas](https://img.shields.io/badge/pandas-150458?style=for-the-badge&logo=pandas&logoColor=white)](https://pandas.pydata.org/)

## Overview

A relational-database analysis of a digital music store (Chinook-style schema: artists, albums, tracks, customers, employees, invoices, and playlists). The project answers concrete business questions — top customers, best-selling genres, revenue trends, and regional performance — using SQL, then validates and visualizes the same findings independently in Python/pandas.

## Skills Demonstrated

- **SQL:** multi-table joins, correlated & non-correlated subqueries, CTEs, window functions (`ROW_NUMBER`, `RANK`, `LAG`), running/cumulative aggregations, `FILTER` clauses
- **Relational database design:** primary/foreign keys, normalized schema across 11 tables
- **Python/pandas:** data loading, merging, groupby aggregation, cross-validation of SQL results
- **Data visualization:** matplotlib charts for revenue trends, top segments, and customer behavior

## Database Schema

The dataset is normalized across 11 related tables:

![Schema Diagram](MusicDatabaseSchema.png)

## Project Structure

```
Music-Store-Analysis/
├── README.md                  # This file
├── analysis.sql                # 20 SQL queries answering business questions
├── music_store_db_query.txt    # DDL script to create the schema
├── music_store_db_backup       # PostgreSQL custom-format DB dump (fast restore)
├── dataset/                    # Raw CSVs for all 11 tables
│   ├── artist.csv, album.csv, track.csv, genre.csv, media_type.csv
│   ├── customer.csv, employee.csv
│   └── invoice.csv, invoice_line.csv, playlist.csv, playlist_track.csv
└── charts/
    ├── generate_charts.py      # Python script: builds charts + summary stats from the CSVs
    ├── top_genres_revenue.png
    ├── monthly_revenue_trend.png
    ├── top_countries_revenue.png
    ├── repeat_customers.png
    └── summary_stats.txt        # Auto-generated headline numbers
```

## Getting Started

### Option A — SQL (PostgreSQL)
1. Create a database, e.g. `createdb music_store`.
2. Fastest path: restore the provided dump — `pg_restore -d music_store music_store_db_backup`.
3. Alternative: run `music_store_db_query.txt` to create the schema, then import each CSV in `dataset/` into its matching table.
4. Run the queries in `analysis.sql` in order, or pick individual ones.

### Option B — Python (no database required)
```bash
pip install pandas matplotlib
python charts/generate_charts.py
```
This reads the CSVs directly and regenerates all charts and `summary_stats.txt` in `charts/`.

## Key Business Questions Answered

1. Who are the most valuable customers, overall and per country?
2. Which genres and artists drive the most revenue?
3. How does monthly revenue trend over time, and what's the month-over-month growth rate?
4. What share of customers are repeat buyers vs. one-time purchasers?
5. Which countries and cities should the store prioritize for marketing (e.g. a promotional festival)?
6. Which sales employees manage the most valuable customer accounts?

The full list of 20 queries — from basic filtering to window-function analytics — is in [`analysis.sql`](analysis.sql).

## Results

Computed independently via both SQL and the Python script (`charts/summary_stats.txt`):

| Metric | Value |
|---|---|
| Total revenue | $4,709.43 |
| Total customers | 59 |
| Repeat customers | 59 (100%) |
| Top genre by revenue | Rock |
| Top country by revenue | USA |
| Date range | Jan 2017 – Dec 2020 |

### Visualizations

**Top 10 Genres by Revenue**
![Top Genres](charts/top_genres_revenue.png)

**Monthly Revenue Trend**
![Monthly Revenue](charts/monthly_revenue_trend.png)

**Top 10 Countries by Revenue**
![Top Countries](charts/top_countries_revenue.png)

**Repeat vs. One-Time Customers**
![Repeat Customers](charts/repeat_customers.png)

## Conclusion

Rock is the store's dominant genre by revenue and the USA is its largest market, but repeat purchases across the entire customer base (100% in this dataset) suggest strong retention — the bigger growth lever is likely acquiring new customers and expanding high-value regions (e.g. via the per-country top-spender and per-country top-genre queries), rather than retention work. The month-over-month revenue query further highlights which periods saw growth or decline, useful for planning promotions like the festival scenario referenced in the queries.

## Tools Used

- PostgreSQL / pgAdmin 4 (schema design, query execution)
- Python (pandas, matplotlib) for independent validation and visualization

## Credits

Dataset structure inspired by the classic Chinook sample database. Original SQL project inspired by [this YouTube walkthrough](https://youtu.be/VFIuIjswMKM).

## License

Free to use for learning and portfolio purposes.

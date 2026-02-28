# Data Dictionary

Etsy Profitability & Growth Strategy Analysis (2025)

This document describes the 4 SQL reporting views that feed the Tableau dashboard. All views are built in PostgreSQL from cleaned source data documented in [`sql/sql_README.md`](../sql/sql_README.md).

**Source:** 10 CSV exports from Etsy Seller account (Jan–Dec 2025), cleaned in Python, loaded into PostgreSQL.
**Currency:** CAD unless noted otherwise.

---

## v_ceo_pnl_monthly

Monthly profit & loss statement with operational KPIs.

**Grain:** 1 row = 1 calendar month
**Rows:** 12
**Source tables:** `cleaned_financial_results`, `fact_order_items`, `dim_listings`

| Column | Type | Description |
|--------|------|-------------|
| month | str | Month name (e.g. "January") |
| month_date | date | First day of month (e.g. 2025-01-01) |
| revenue | float | Gross revenue before refunds |
| net_revenue | float | Revenue after refunds |
| net_orders | float | Orders minus refunded orders |
| aov_net | float | Average order value (net_revenue / orders) |
| operating_profit | float | Net revenue minus operating costs (fees + marketing) |
| net_profit | float | Operating profit minus additional expenses |
| fees_total | float | Total Etsy fees (negative value) |
| listing_fees | float | Listing renewal fees only (negative value) |
| marketing_total | float | Etsy Ads + offsite ads spend (negative value) |
| additional_expenses | float | Software subscriptions and other costs (negative value) |
| operating_costs | float | fees_total + marketing_total (negative value) |
| abs_fees_total | float | Absolute value of fees_total |
| abs_listing_fees | float | Absolute value of listing_fees |
| abs_marketing_total | float | Absolute value of marketing_total |
| abs_additional_expenses | float | Absolute value of additional_expenses |
| abs_fees_other | float | Fees excluding listing fees (transaction + processing + regulatory) |
| fees_other | float | Same as above, negative value |
| abs_total_costs | float | Sum of all absolute cost categories |
| operating_margin | float | Operating profit / net revenue (ratio, not %) |
| net_profit_margin | float | Net profit / net revenue (ratio, not %) |
| marketing_cost_share | float | Marketing spend / net revenue (ratio, not %) |
| fees_share | float | Fees / net revenue (ratio, not %) |
| unique_listings_sold | int | Distinct listings that had at least 1 sale |
| total_listings_sold | int | Total units sold (sum of quantities) |
| listings_per_order | float | Average items per order |
| new_listings | float | New listings created that month (NULL if none) |

**Note:** Margin and share columns are stored as ratios (0 to 1+). Formatted as percentages in Tableau.

---

## v_ceo_category_revenue

Revenue and volume breakdown by product sub-category (annual).

**Grain:** 1 row = 1 sub-category
**Rows:** 17
**Source tables:** `fact_order_items`, `dim_listings`

| Column | Type | Description |
|--------|------|-------------|
| sub_category | str | Product sub-category (e.g. "Gaming Posters", "Floral & Nature") |
| category_revenue | float | Total net revenue for the category (CAD) |
| total_qty_sold | int | Total units sold |
| unique_listings_sold | int | Distinct listings with at least 1 sale |
| total_listings_existing | int | All listings in this category (including unsold) |
| revenue_share | float | Category revenue / total store revenue (ratio) |
| unit_share | float | Category units / total store units (ratio) |

---

## v_ceo_listing_type_revenue_monthly

Monthly revenue split by listing batch (old vs new) and visual design style.

**Grain:** 1 row = 1 month × 1 batch × 1 design style
**Rows:** 54
**Source tables:** `fact_order_items`, `dim_listings`

| Column | Type | Description |
|--------|------|-------------|
| month_date | date | First day of month |
| batch | str | "new" (created after May 2025 redesign) or "old" |
| design | str | Visual style of listing thumbnail (e.g. "light with shadows #1", "black frame, gray wall, gothic room") |
| revenue | float | Net revenue for this combination (CAD) |
| units_sold | int | Units sold for this combination |

---

## v_ceo_listings_performance

Per-listing performance overview — full catalog including unsold listings.

**Grain:** 1 row = 1 listing
**Rows:** 1,428
**Source tables:** `fact_order_items`, `dim_listings`

| Column | Type | Description |
|--------|------|-------------|
| listing_name | str | Full Etsy listing title |
| listing_id | int | Unique Etsy listing identifier (PK) |
| revenue | float | Total net revenue, 0 if unsold (CAD) |
| qty_sold | int | Total units sold, 0 if unsold |
| sub_category | str | Product sub-category ("Uncategorized" if not assigned) |
| batch | str | "new" or "old" ("Uncategorized" for unassigned) |
| design | str | Visual style category |
| creation_date | date | Listing creation date (defaults to 2024-12-31 for pre-2025 listings) |

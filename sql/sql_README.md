# SQL — Etsy Profitability & Growth Strategy

PostgreSQL scripts that build the analytics layer from cleaned data. Run in order listed below.

## Files

### 1. `fact_order_items.sql`
Builds the central fact table from `cleaned_order_items`. Etsy's raw export stores revenue at order level, not item level — multi-item orders show full totals on every row. This script computes order-level totals, then splits them evenly across listings in the order to produce corrected per-item values.

**Source:** `cleaned.cleaned_order_items` (556 rows)
**Output:** `analytics.fact_order_items` — adds 3 columns: `item_total_corrected`, `discount_corrected`, `net_revenue_corrected`
**Key techniques:** CTE, NULLIF, COALESCE, aggregate + JOIN back to row level

### 2. `listings_visuals_categories.sql`
Builds the dimension table by combining active (1,026) and expired (402) listings into a single catalog of 1,428 records. Then enriches each listing with two derived attributes:

- **batch** — `new` (created after May 2025 redesign) vs `old`
- **visuals** — visual style category (e.g. "light with shadows", "black frame") matched by creation date from a reference mapping table

**Source:** `cleaned.cleaned_listings_active`, `cleaned.cleaned_listings_expired`, `mapping.listings_visuals`
**Output:** `analytics.dim_listings` (1,428 rows, PK: `listing_id`)
**Key techniques:** UNION ALL, ALTER/UPDATE, CASE, JOIN on date for category assignment

### 3. `executive_reporting_views.sql`
Creates 4 reporting views that feed the Tableau dashboard. All views are built on top of `dim_listings` and `fact_order_items`.

| View | Grain | What it answers |
|------|-------|-----------------|
| `v_ceo_pnl_monthly` | 1 row = 1 month | What are the monthly P&L results, margins, and operational KPIs? |
| `v_ceo_category_revenue` | 1 row = 1 sub-category | Which categories drive revenue and which underperform? |
| `v_ceo_listing_type_revenue_monthly` | 1 row = 1 month × design type | How did old vs new designs perform over time? |
| `v_ceo_listings_performance` | 1 row = 1 listing | What is each listing's revenue, category, and design? |

**Sources:** `cleaned.cleaned_financial_results`, `analytics.fact_order_items`, `analytics.dim_listings`
**Key techniques:** CTEs, window functions (SUM OVER), COALESCE, NULLIF, DATE_TRUNC, multi-table JOINs, CREATE VIEW

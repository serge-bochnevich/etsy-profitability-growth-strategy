
/* Purpose: Executive reporting views for P&L, categories, listing mix and listing performance.
   Datasource:cleaned.cleaned_financial_results, analytics.fact_order_items, analytics.dim_listings 
*/



-- View #1 — Monthly P&L 2025
-- Purpose: Monthly executive P&L with key operational KPIs
-- Grain: 1 row = 1 month
-- Notes: Margins and shares are ratios (0..1), formatted as % in BI

CREATE OR REPLACE VIEW analytics.v_ceo_pnl_monthly AS
WITH pnl AS (
    SELECT
        month,
        TO_DATE('2025 ' || month, 'YYYY Month')::date AS month_date,
        revenue,
        net_revenue,
        sales_amount - refunds AS net_orders,
        net_revenue / sales_amount AS aov_net,
        net_sales AS operating_profit,
        net_profit,
        fees_total,
        listing_fees,
        marketing_total,
        additional_expenses,
        fees_total + marketing_total AS operating_costs,
        ABS(fees_total) AS abs_fees_total,
        ABS(listing_fees) AS abs_listing_fees,
        ABS(marketing_total) AS abs_marketing_total,
        ABS(additional_expenses) AS abs_additional_expenses,
        (ABS(fees_total) - ABS(listing_fees)) AS abs_fees_other,
        fees_total - listing_fees AS fees_other,
        ABS(fees_total) + ABS(marketing_total) + ABS(additional_expenses) AS abs_total_costs,
        net_sales / net_revenue AS operating_margin,
        net_profit / net_revenue AS net_profit_margin,
        ABS(marketing_total) / net_revenue AS marketing_cost_share,
        ABS(fees_total) / net_revenue AS fees_share
    FROM cleaned.cleaned_financial_results
),
-- Monthly aggregation of sold listings and units
order_items AS (
    SELECT
        DATE_TRUNC('month', sale_date)::date AS month_date,
        COUNT(DISTINCT listing_id) AS unique_listings_sold,
        SUM(quantity) AS total_listings_sold
    FROM analytics.fact_order_items
    GROUP BY month_date
),
-- New listings created in 2025 only (older listings excluded intentionally)
new_listings AS (
    SELECT
        DATE_TRUNC('month', creation_date)::date AS month_date,
        COUNT(*) AS new_listings
    FROM analytics.dim_listings
    WHERE creation_date >= DATE '2025-01-01'
      AND creation_date <  DATE '2026-01-01'
    GROUP BY month_date
)
SELECT
    p.*,
    oi.unique_listings_sold,
    oi.total_listings_sold,
    oi.total_listings_sold / NULLIF(p.net_orders, 0) AS listings_per_order,
    nl.new_listings
FROM pnl p
LEFT JOIN order_items oi
    ON oi.month_date = p.month_date
LEFT JOIN new_listings nl
    ON nl.month_date = p.month_date;



        

-- View #2 — Category revenue 
-- Purpose: Revenue and volume contribution by product sub-category
-- Grain: 1 row = 1 sub_category (2025)
-- Notes: Revenue is based on normalized per-listing revenue

CREATE OR REPLACE VIEW analytics.v_ceo_category_revenue AS
WITH category_aggregation AS (
    SELECT
        COALESCE(dl.sub_category, 'Uncategorized') AS sub_category,
        ROUND(SUM(foi.net_revenue_corrected), 2)    AS category_revenue,
        SUM(foi.quantity)                           AS total_qty_sold,
        COUNT(DISTINCT foi.listing_id)              AS unique_listings_sold
    FROM analytics.fact_order_items foi
    LEFT JOIN analytics.dim_listings dl
        ON dl.listing_id = foi.listing_id
    GROUP BY COALESCE(dl.sub_category, 'Uncategorized')
),
-- Total existing listings per category (including unsold)
listings_totals AS (
    SELECT
        COALESCE(sub_category, 'Uncategorized') AS sub_category,
        COUNT(DISTINCT listing_id) AS total_listings_existing
    FROM analytics.dim_listings
    GROUP BY COALESCE(sub_category, 'Uncategorized')
)
SELECT
    ca.sub_category,
    ca.category_revenue,
    ca.total_qty_sold,
    ca.unique_listings_sold,
    lt.total_listings_existing,
    ca.category_revenue / NULLIF(SUM(ca.category_revenue) OVER (), 0) AS revenue_share,
    ca.total_qty_sold  / NULLIF(SUM(ca.total_qty_sold) OVER (), 0) AS unit_share
FROM category_aggregation ca
LEFT JOIN listings_totals lt
    ON lt.sub_category = ca.sub_category
ORDER BY revenue_share DESC;




-- View #3 — Listing type mix (monthly)
-- Purpose: Monthly revenue and units split by listing attributes (batch, visuals)
-- Grain: 1 row = 1 month x listing type
-- Notes: Used for mix and trend analysis, shares calculated in BI

CREATE OR REPLACE VIEW analytics.v_ceo_listing_type_revenue_monthly AS
SELECT
    DATE_TRUNC('month', foi.sale_date)::date AS month_date,
    COALESCE(dl.batch, 'Uncategorized')   AS batch,
    COALESCE(dl.visuals, 'Uncategorized') AS design,
    ROUND(SUM(foi.net_revenue_corrected), 2) AS revenue,
    SUM(foi.quantity) AS units_sold
FROM analytics.fact_order_items foi
LEFT JOIN analytics.dim_listings dl
    ON dl.listing_id = foi.listing_id
GROUP BY 1, 2, 3
ORDER BY 1, 2, 3;



-- #4 View #4 — Listings performance table
-- Purpose: Per-listing performance overview for business owner
-- Grain: 1 row = 1 listing
-- Notes: Unsold listings are included with zero revenue and quantity;
--		  creation_date changed to 2024 for NULL values (manually checked)

CREATE OR REPLACE VIEW analytics.v_ceo_listings_performance AS
-- Aggregated sales metrics per listing
WITH listing_sales AS (
    SELECT
        listing_id,
        ROUND(SUM(net_revenue_corrected), 2) AS revenue,
        SUM(quantity) AS qty_sold
    FROM analytics.fact_order_items
    GROUP BY listing_id
)
SELECT
    dl.listing_name,
    dl.listing_id,
    COALESCE(ls.revenue, 0)  AS revenue,
    COALESCE(ls.qty_sold, 0) AS qty_sold,
    COALESCE(dl.sub_category, 'Uncategorized') AS sub_category,
    COALESCE(dl.batch, 'Uncategorized')        AS batch,
    COALESCE(dl.visuals, 'Uncategorized')      AS design,
    -- Listings created before 2025 have NULL creation_date, normalized to end of 2024
    COALESCE(dl.creation_date, DATE '2024-12-31') AS creation_date
FROM analytics.dim_listings dl
LEFT JOIN listing_sales ls
    ON ls.listing_id = dl.listing_id
ORDER BY revenue DESC, qty_sold DESC, dl.listing_name;






# Etsy Digital Store: Profitability & Growth Strategy Analysis (2025)

# Project Background

A digital files store on Etsy generated C$3,132 in revenue from 556 items sold across 17 product categories in 2025. Despite 3.6x revenue growth over the year, the store operated at a net loss of C$1,521 — total costs exceeded revenue by 48%. The store owner needed to understand where the money goes, which products actually make money, and what it takes to reach C$3,000/month in net profit. I built a full-year P&L, analyzed unit economics and category performance, and developed a data-driven growth roadmap.


**Stakeholder:** Store Owner (CEO)

## Tools & Methodology

**Stack**
- PostgreSQL  
- Python (Pandas)  
- Tableau  
- Excel  
- Jupyter  
- DBeaver  

**Workflow**
1. Raw Etsy exports (10 CSVs)  
2. Python data cleaning & validation  
   - currency normalization  
   - deduplication  
   - type enforcement  
   - revenue allocation logic  
3. Star schema modeling in PostgreSQL (fact + dimensions, defined grain)  
4. Analytical SQL layer (CTEs, window functions, multi-table joins)  
5. Tableau dashboards (LOD, parameters, unit economics, what-if scenarios)


# **[Interactive Dashboard (Tableau Public Link)](https://public.tableau.com/views/EtsyStoreProfitabilityGrowthStrategy2025/final_dash_1?:language=en-US&publish=yes&:sid=&:redirect=auth&:display_count=n&:origin=viz_share_link)**


# Executive Summary

Revenue grew from C$54 (Jan) to C$389 (Dec), but costs consumed 143% of revenue — the store lost C$2.74 on every item sold. Three cost centers drove the loss: Etsy Ads C$1,537 (49%), listing renewals C$834 (27%), and software subscriptions C$1,236 (28% of total costs). A full visual redesign in May 2025 was the turning point — new-design listings captured 54% of annual revenue in just 7 months and 79% of December sales. To reach C$3,000/month net profit, the store needs ~692 sales/month (15x current volume) — or ~8-10x if AOV doubles through bundles and costs are cut. Detailed ad performance analysis is in [Project 2: Marketing Funnel & Ads Analysis][project-2-link].

# Data Structure

The analysis is built on 10 CSV exports from the Etsy Seller account, cleaned in Python and loaded into PostgreSQL across 3 schemas (cleaned → mapping → analytics). 
![Pipeline](assets/diagrams/Pipeline.png)

and cleaning steps notebook: [`notebooks/eda_cleaning.ipynb`](notebooks/eda_cleaning.ipynb)

Two base tables (`dim_listings`, `fact_order_items`) and 5 supporting tables feed 4 reporting views that power the Tableau dashboard.

![ERD](assets/diagrams/erd.png)

Final views full column-level documentation: [`docs/data_dictionary.md`](docs/data_dictionary.md)
SQL view definitions: [`sql/sql_README.md`](sql/sql_README.md)

# Insights

### The analysis answers 5 business questions, organized across 3 dashboard tabs.

---

# P&L and Cost Structure (Tab 1 — Overview)

**Q1. What are the store's financial results for 2025?**

| Metric | Value |
|--------|-------|
| Revenue | C$3,132 |
| Operating Costs | -C$3,229 |
| Additional Expenses (software) | -C$1,236 |
| Operating Profit | -C$285 |
| Net Profit | -C$1,521 |
| Net Orders | 488 |
| Units Sold | 556 |
| AOV | C$5.73 |

The store made money on each organic sale (C$4.34 gross profit per item) but three cost centers consumed everything: Marketing C$1,537 (47% of costs), Listing Fees C$834 (19%), Other Fees C$859 (19%), and Additional Expenses C$1,236 (28%).

![Tab 1 — Overview](assets/dashboards/tab1_overview.png)

**Q2. Why did the store post profit in some months and losses in others?**

The store was profitable in 4 months: August, September, November, December. The pattern: revenue grew after the May redesign while monthly costs stayed relatively flat. October was an outlier — C$319 in revenue but a C$200 loss because 389 expired listings were bulk-renewed at once (C$253 in fees). December was the best month: C$701 revenue, C$214 operating profit, 18.4% net margin. This proves the model works when costs are managed.

---

# Products and Growth Drivers (Tab 2 — Marketing)

**Q3. Which categories drive revenue, and which are worth investing in?**

Top categories by annual revenue: Christian Art C$516 (17.5%), Gaming Posters C$343 (11.6%), Floral & Nature C$307 (10.4%). However, Christian Art sales were mostly from one old-design listing in H1 — not a growth candidate.

Among new-design categories with the strongest growth trajectory, the best candidates for catalog expansion are **Gaming Posters, Floral & Nature, and Knightcore Medieval**. These showed consistent sales from new listings with good organic traction.

Bundles deserve special attention: only 2 D&D bundle listings averaged C$20/order — 3.5x the store average AOV. Expanding bundle offerings across top categories is the fastest path to raising AOV.

**Q4. What drove sales growth in the second half of 2025?**

The May 2025 redesign — new thumbnail visuals, improved SEO, and video thumbnails. New listings went from 32% of sales in May to 79% in December. The best-performing visual style ("light with shadows #1") generated C$919 across 155 units, outperforming all other styles per month on market. Revenue grew from C$54 (Jan) to C$389 (Dec) — a 7.2x increase over the year.

The owner's most effective tactic: researching competitors' best sellers, then creating fully original listings on the same themes with superior visuals.

![Tab 2 — Marketing](assets/dashboards/tab2_marketing.png)

---

# Unit Economics and Path to C$3,000/month (Tab 3 — Profitability)

**Q5. What does the store need to reach C$3,000/month in net profit?**

Current unit economics per item sold:

| Component | Per Unit |
|-----------|----------|
| Net Revenue | C$5.29 |
| Fees | -C$3.04 |
| Marketing | -C$2.76 |
| Operating Profit | -C$0.51 |
| Additional Expenses | -C$2.22 |
| **Profit per Unit** | **-C$2.74** |

If ads and unnecessary expenses are cut, each organic sale generates C$4.34 in gross profit. At that margin, the store needs **692 sales/month** (~23/day) to hit C$3,000 net profit. That is a 15x increase from the current average of 46 sales/month.

More realistic path: if AOV doubles (through bundles, sets, commercial licensing) and costs are cut, the required multiplier drops to ~8-10x. Revenue concentration analysis shows top 20 listings (5% of SKUs) generate 41% of revenue — the store needs 2-3 "hero" listings that drive consistent organic traffic.

![Tab 3 — Profitability](assets/dashboards/tab3_profitability.png)

# Recommendations

**1. Cut software subscriptions (save C$800-1,000/year).** Use design tools in quarterly batch sessions (create 200-300 listings at once) instead of monthly subscriptions.

**2. Stop bulk renewal of expired listings (save C$834/year).** Instead: create new listings with fresh SEO for designs worth retesting. Cap renewals at 10/day, only from top-performing categories.

**3. Pause Etsy Ads until ROAS improves.** Current ROAS is 0.49, CAC is C$12.81 vs break-even target of C$4.34. Per-category ad analysis and listing keep/pause/drop rules: [Project 2: Marketing Funnel & Ads Analysis][project-2-link].

**4. Scale new-design listings in proven categories.** Launch 100-150 new listings/month in Gaming Posters, Floral & Nature, Knightcore Medieval. Use the "light with shadows" visual style that outperformed all others.

**5. Raise AOV through bundles and commercial licensing.** Current AOV C$5.73. D&D bundles averaged C$20/unit (3.5x store average). Expand bundles across top categories. Add commercial license option to increase per-sale revenue.

**6. Find anchor products.** Top 20 listings = 41% of revenue, but no single product dominates organic traffic. A/B test top-performing listings (duplicate with variations) to find 2-3 hero products that pull traffic to the entire catalog.

# Target Decomposition

| Metric | Current (Monthly Avg) | Target |
|--------|----------------------|--------|
| Net Profit | -C$127 | C$3,000 |
| Sales per Month | 46 | ~692 (or ~350 at 2x AOV) |
| AOV | C$5.73 | C$10-11 |
| Gap to Close | C$3,127/month | C$0 |
| Required Growth | — | 15x (or 8-10x with AOV + cost cuts) |

## Limitations

- Etsy does not provide a single export for all listing and ad metrics — part of the data was collected manually (web scraping from seller dashboard), resulting in monthly aggregation rather than daily granularity. With an Etsy API key, this pipeline could be automated for real-time reporting
- USD to CAD conversion used monthly average rates from Etsy fee reporting, not daily spot rates
- Etsy data exports may contain platform-level inaccuracies in view counts and attribution
- Manual listing-to-category mapping based on creation date; expired listings classified as "Uncategorized"
- Minor data discrepancies are possible due to manual collection — some listings may have been missed. During cleaning and mapping, several listings were found to share identical titles but different IDs (design variations). These were flagged and handled, but represent a small statistical margin of error (documented in [`docs/mapping_log.md`](docs/mapping_log.md))
- No 2024 data available, which prevents YoY and MoM comparisons with the prior year
- Repeat customer analysis and customer segmentation were intentionally excluded — per stakeholder input, repeat purchases represent a negligible share of total orders (B2C digital downloads). B2B segment and commercial licensing are noted as a growth opportunity in Recommendations

## Related Project

The marketing deep dive — sales funnel, traffic channels, Etsy Ads ROAS/CAC/TACoS, and listing-level ad decisions — is in the companion project:

**[Project 2: Etsy Marketing Funnel & Ads Analysis][project-2-link]**

---

[project-2-link]: https://github.com/serge-bochnevich/etsy-marketing-funnel-ads-analysis

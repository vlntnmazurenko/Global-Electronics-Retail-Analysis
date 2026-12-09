# Global Electronics Retailer: Sales Performance Analysis (Jan 2016 – Feb 2021)
## Client Background
[Global Electronics Retailer](https://mavenanalytics.io/data-playground/global-electronics-retailer) is a chain of consumer electronics and home appliance stores with 66 physical stores in 8 countries (the US, UK, Germany, Canada, Australia, Italy, the Netherlands and France) and an online channel. Between January 2016 and February 2021 the company generated $55.76M in revenue ($32.66M gross profit) from 26.3K orders placed by 11.9K customers. The available data covers sales, products, stores, customers and exchange rates. 

The SQL queries used to inspect the data for this analysis can be found [here](https://github.com/vlntnmazurenko/Global-Electronics-Retail-Analysis/blob/main/Electronics_Retail_EDA_SQL.sql).  
Targeted SQL queries regarding various business questions can be found [here](https://github.com/vlntnmazurenko/Global-Electronics-Retail-Analysis/blob/main/Electronics_Retail_SQL_Analysis.sql).

An in-depth analysis was conducted in Power BI to understand what drove the company's growth, why revenue fell in 2020 and where performance can be improved. The insights and recommendations are meant for cross-functional teams (management, sales, marketing, CRM, category management, retail and finance). They focus on the following areas:
## Northstar Metrics
- **Sales trends** – revenue, gross profit and margin, number of orders and customers, and average order value (AOV). Stakeholders: management, finance, sales.
- **Customer behavior** – new vs. existing customers, repeat purchase rate, gender and age (at the first order). Stakeholders: marketing, CRM.
- **Product and channel performance** – revenue and margin by subcategory, online vs. offline share. Stakeholders: category management, procurement, e-commerce.
- **Regional and store results** – revenue share and AOV by country, active stores, revenue per square meter. Stakeholders: management, marketing, retail / real estate.

## Executive Summary
<img width="1322" height="740" alt="image" src="https://github.com/user-attachments/assets/afb35abf-bd48-4743-a3f9-06d9fbce58fc" />  

### 1. Revenue growth and peak performance (2016–2019)
- Revenue grew 2.6x to a peak of $18.3M in 2019, driven by the number of orders (x3.2) and customers (x2.5), not by order value.
- Gross margin stayed stable at 58–59% throughout the period.
### 2. 2020 decline and no visible recovery
- Revenue and gross profit fell 49% in 2020; the first 7 weeks of 2021 are 70% below the same period of 2020.
- The decline is driven by new customer acquisition (new customers −67%), not by order value (AOV flat).
### 3. Concentration and store efficiency
- The US brings 53.6% of revenue, and its share is growing (48% in 2016 → 57% in 2020).
- Store size explains revenue only partially (correlation ~0.6).
### 4. Customers and products
- Existing customers now bring 77% of revenue (19% in 2017), while gender and age barely differentiate customer behavior.
- Desktops are the largest subcategory (17.8% of revenue) with a below-average margin.
### 5. Key takeaways and recommendations
- Restore new customer acquisition and reactivate lapsed buyers.
- Reduce dependence on the US, review the store format by revenue per m², and run an ABC analysis of products by profit.

## Dataset Structure and Data Model
<p align="center">
<img width="800" alt="image" src="https://github.com/user-attachments/assets/f0da1014-baed-40ad-b6d3-484c955bd721" />
</p>

The model is a star schema: the sales fact table (62,884 order lines) is connected to the customers, products and stores dimension tables, with a date_dim calendar table.
- Revenue = quantity × list price in USD from the product table; Gross Profit = quantity × (price − cost). Discounts and exchange rates are not included, so margin changes only through the product mix.
- Age is calculated at the date of each customer's first order (calculated column), grouped into 10-year bands (Under 25 … 75+).
- New customers made their first purchase in the given year; existing customers first purchased in earlier years.

## Insights Deep-Dive
### Sales Trend
| Year | Revenue ($M) | Gross Profit ($M) | Gross Margin (%) | Orders | Customers | AOV ($) |
|------|-------------|------------------|------------------|-------|-----------|--------|
| 2016 | 6.95 | 4.11 | 59.1% | 2,865 | 2,561 | 2,425 |
| 2017 | 7.42 | 4.34 | 58.4% | 3,280 | 2,907 | 2,263 |
| 2018 | 12.79 | 7.46 | 58.4% | 5,965 | 4,765 | 2,144 |
| 2019 | 18.26 | 10.70 | 58.6% | 9,083 | 6,497 | 2,011 |
| 2020 | 9.29 | 5.45 | 58.6% | 4,635 | 3,868 | 2,005 |
### Sales Revenue
1. Strong growth in 2016–2019
   - Revenue grew from $6.95M to $18.26M (2.6x), with gross profit growing from $4.11M to $10.70M.
2. Sharp decline in 2020 that deepened throughout the year
   - January and February 2020 were still above 2019 (+7% and +6%), but by October and November revenue was down 84% and 85% year over year.
   - The decline hit every country (from −32% in France to −57% in Italy), both channels (offline −50%, online −47%) and every product category.
3. No recovery at the start of 2021
   - Revenue for January 1 – February 20, 2021 is $1.04M vs. $3.49M for the same period of 2020 (−70%).

The decline deepened month after month instead of hitting once, which may point to a gradual loss of demand rather than a one-off disruption. The data does not show the cause (the timing coincides with the start of the pandemic, but this is only a hypothesis), so it is worth breaking the decline down into new customers, repeat purchases and order frequency.
### Average Order Value
1. AOV declined before the pandemic
   - AOV fell 17% from $2,425 (2016) to $2,011 (2019) while units per order stayed at ~7.5, so the average price per unit dropped from $319 to $267.
   - A likely driver is the product mix: the share of computers (22% → 38%) and phones (6% → 13%) grew, while home appliances (29% → 15%) and TV & video (18% → 9%) declined.
2. AOV did not cause the 2020 drop
   - AOV stayed flat in 2020 ($2,011 → $2,005); the drop came from fewer orders (−49%) and fewer customers (−40%).
3. Margin is not a problem
   - Gross margin moved only from 59.1% to 58.6%, because categories have similar margins (57–61%).

AOV did not cause the 2020 drop, but its long-term decline deserves attention: if customers keep moving to lower-priced items, more orders are needed to keep revenue at the same level. It is worth checking the average price per unit by category and country to confirm that the product mix explains the change (discounts are not reflected in the data, so they cannot be ruled out).
### New vs. Existing Customers
| Year | New Customers | Existing Customers | Revenue from New Customers ($M) | Revenue from Existing Customers ($M) | Existing Customer Revenue Share (%) |
|------|---------------|-------------------|--------------------------------|--------------------------------------|-------------------------------------|
| 2016 | 2,561 | 0 | 6.95 | — | — |
| 2017 | 2,376 | 531 | 5.99 | 1.43 | 19.3% |
| 2018 | 3,104 | 1,661 | 8.25 | 4.54 | 35.5% |
| 2019 | 2,832 | 3,665 | 7.54 | 10.73 | 58.7% |
| 2020 | 947 | 2,921 | 2.10 | 7.19 | 77.4% |
| 2021* | 67 | 422 | 0.13 | 0.91 | 87.2% |
1. The 2020 decline is first of all an acquisition problem
   - New customers fell from 2,832 to 947 (−67%) and revenue from them by 72% ($7.54M → $2.10M).
   - The existing base was more resilient: active customers −20%, revenue −33% ($10.73M → $7.19M).
2. Growing dependence on the existing base
   - The share of existing customers in revenue grew from 19% in 2017 to 77% in 2020 and 87% in early 2021.
   - Only 67 new customers came in the first 7 weeks of 2021 (~39 per month vs. ~236 in 2019).

The existing base proved resilient, but relying on it for 77–87% of revenue may signal a risk: without new customers the base will gradually shrink and revenue will follow. It is worth investigating what changed in acquisition (channels, marketing spend, store traffic) and how many 2019 customers did not return in 2020, to see whether reactivation can offset the missing new customers.
### Regional Results
| Country | Revenue ($M) | Revenue Share (%) | Gross Profit ($M) | Orders | Customers | AOV ($) | Revenue per Customer ($) |
|---------|--------------|------------------|-------------------|--------|-----------|---------|--------------------------|
| United States | 29.87 | 53.6% | 17.49 | 14,221 | 5,706 | 2,101 | 5,235 |
| United Kingdom | 7.08 | 12.7% | 4.13 | 3,421 | 1,570 | 2,071 | 4,512 |
| Germany | 5.41 | 9.7% | 3.19 | 2,440 | 1,150 | 2,219 | 4,708 |
| Canada | 4.72 | 8.5% | 2.76 | 2,281 | 1,179 | 2,071 | 4,007 |
| Australia | 2.71 | 4.9% | 1.60 | 1,182 | 780 | 2,291 | 3,472 |
| Italy | 2.48 | 4.4% | 1.45 | 1,101 | 530 | 2,249 | 4,671 |
| Netherlands | 1.96 | 3.5% | 1.15 | 976 | 534 | 2,010 | 3,674 |
| France | 1.52 | 2.7% | 0.89 | 704 | 438 | 2,152 | 3,460 |
1. High and growing concentration in the US
   - The US accounts for 53.6% of revenue, 54% of orders and 48% of customers; its revenue share grew from 48% in 2016 to 57% in 2020.
   - The US fell 48% in 2020, no more than other countries, so it drives the totals only through the size of its base.
2. AOV differs little between countries
   - AOV ranges from $2,010 to $2,291 (±8% around the $2,118 average), and the US is only 5th out of 8, so the leadership of Australia, Italy and Germany should be verified before drawing conclusions about "more expensive products".
<p align="center">
<img width="700" alt="image" src="https://github.com/user-attachments/assets/adb8d190-0143-4514-a1cd-ae830a74c20f" />
</p>

Dependence on a single market makes the whole company sensitive to US demand. The UK and Germany combine a sizeable customer base with the next-largest revenue shares, so they may be the most realistic diversification markets.
### Store Performance
| Country | Active Stores | Avg. Store Size (m²) | Revenue ($) | Revenue per m² ($) |
|---------|--------------|---------------------|-------------|-------------------|
| United States | 20 | 1,619 | 1,188,221 | 734 |
| Germany | 8 | 1,393 | 530,785 | 381 |
| United Kingdom | 7 | 1,800 | 821,396 | 456 |
| France | 7 | 341 | 175,649 | 514 |
| Australia | 5 | 1,452 | 419,828 | 289 |
| Netherlands | 4 | 1,225 | 397,836 | 325 |
| Italy | 3 | 1,433 | 686,362 | 479 |
| Canada | 3 | 1,605 | 1,203,854 | 750 |
1. Not every store sells
   - 57 of 66 physical stores had sales; the US has the most active stores (20).
2. Size explains revenue only partially
   - France has 7 stores of 245–400 m² and brings $1.23M, while Canada, with 3 stores of 1,210–2,105 m² each, brings $3.61M.
   - Overall, larger stores generate more revenue, but the relationship is moderate (correlation ~0.6): stores of the same size in the US bring much more than in Australia.
<img width="1312" height="252" alt="image" src="https://github.com/user-attachments/assets/78696658-ad45-4f87-9eec-026f2193faaa" />

Size does not guarantee revenue, which may indicate that location, local demand and store age matter at least as much. It is worth investigating revenue per m² including rent and the opening date of each store. It is also worth clarifying why 9 stores have no sales at all: if they are closed or missing from the data, the picture of the network changes.
### Products and Channels
| Product Subcategory | Revenue Share (%) | Gross Margin (%) |
|-----------------|------------------|------------------|
| Desktops | 17.8% | 56.8% |
| Televisions | 7.7% | 61.1% |
| Projectors & Screens | 6.8% | 62.6% |
| Water Heaters | 6.4% | 57.5% |
| Camcorders | 6.0% | 60.1% |
1. Revenue is concentrated in a few subcategories, not a few products
   - The top 5 subcategories (desktops, televisions, projectors and screens, water heaters, camcorders) bring about 45% of revenue.
   - 8 of the top 10 products are desktops, but they are only 3 models in different colors; the top 5 models out of 888 bring just 13% of revenue.
2. The largest subcategory has a below-average margin
   - Desktops bring 17.8% of revenue ($9.91M) with a 56.8% margin vs. the 58.6% average.

Desktops are both the largest category and one with a below-average margin, so even a small improvement in supplier terms could visibly affect profit. 
### Customer Insights
| Country | Under 25 | 25–34 | 35–44 | 45–54 | 55–64 | 65–74 | 75+ |
|---------|----------|-------|-------|-------|-------|-------|-----|
| Australia | 10.90% | 16.79% | 13.46% | 16.28% | 17.69% | 13.85% | 11.03% |
| Canada | 13.49% | 14.93% | 16.12% | 14.50% | 14.59% | 15.35% | 11.03% |
| France | 11.19% | 13.47% | 13.93% | 15.30% | 13.70% | 17.58% | 14.84% |
| Germany | 11.91% | 15.13% | 15.48% | 15.30% | 14.61% | 14.87% | 12.70% |
| Italy | 13.77% | 14.34% | 14.15% | 17.36% | 15.85% | 12.26% | 12.26% |
| Netherlands | 12.92% | 15.92% | 14.42% | 15.36% | 16.29% | 13.11% | 11.99% |
| United Kingdom | 14.71% | 15.16% | 15.22% | 13.12% | 15.92% | 14.71% | 11.15% |
| United States | 13.51% | 15.23% | 14.74% | 15.02% | 14.42% | 15.07% | 12.00% |
| **Total** | **13.24%** | **15.21%** | **14.86%** | **14.96%** | **14.99%** | **14.83%** | **11.91%** |
1. Gender does not differentiate customers
   - Men bring $28.33M and women $27.42M (a 1.6% difference) with the same AOV ($2.12K vs. $2.11K).
2. Customers are evenly spread across age groups
   - Each age group holds 12–15% of customers, and the repeat purchase rate is 60–65% in every group (61.2% overall).
   - The 61% figure is cumulative over five years, so it does not show how quickly customers return.
<p align="center">
<img width="437" height="282" alt="image" src="https://github.com/user-attachments/assets/a741f920-c0db-40dc-8e6d-c8a2315e36c2" />
</p>

Because gender and age do not differentiate customer behavior, demographic targeting is unlikely to add much; behavioral segmentation (recency, frequency, order value) is worth testing instead.
## Recommendations
Based on the uncovered insights, here are actionable items that the company can take away from this analysis.
| Area | Recommendation | Supporting Data |
|------|----------------|-----------------|
| **Sales and Marketing** | Restore new customer acquisition | New customers fell 67% in 2020 (2,832 → 947), and revenue from them fell 72%.<br>Only ~39 new customers per month came in early 2021 vs. ~236 in 2019. Track this as a separate KPI. |
| | Monitor the recovery monthly against the same months of 2019 and 2020 | Revenue for January 1 – February 20, 2021 is 70% below the same period of 2020. |
| **Customers and CRM** | Retain and reactivate existing customers | Existing customers bring 77% of revenue (87% in early 2021).<br>Launch a reactivation campaign for 2019 buyers who did not return in 2020. |
| | Segment by behavior instead of demographics (recency, frequency, order value) | Gender differs by only 1.6% in revenue, and age groups are evenly distributed. |
| | Run a cohort retention analysis and evaluate the loyalty program and discounts | The 61% repeat rate is cumulative and does not show retention speed. |
| **Products** | Run an ABC analysis by profit at the model level and review supplier terms for desktops | Desktops bring 17.8% of revenue with a 56.8% margin vs. the 58.6% average. |
| | Investigate the AOV decline (−17% in 2016–2019) | Average price per unit fell from $319 to $267 as the share of home appliances and TV & video shrank. |
| | Assess online potential by country | Online brings ~20% of revenue and fell 47% in 2020. |
| **Regions** | Reduce dependence on the US and grow the UK and Germany | The US brings 53.6% of revenue, and its share grew from 48% to 57%.<br>The UK (12.7%) and Germany (9.7%) are the next largest markets. |
| | Check units per order and price per unit by country before acting on AOV differences | AOV differs by only ±8% between countries. |
| **Stores** | Evaluate stores by revenue per m² including rent and store age before expanding or downsizing a format | France (7 stores, ~341 m² on average) brings $1.23M, while Canada (3 stores, ~1,605 m²) brings $3.61M.<br>The correlation between store size and revenue is only ~0.6. |
| | Clarify the status of the 9 stores without sales (closed or missing from the data) | Only 57 of 66 physical stores had sales. |
| **Data and Reporting** | Add actual transaction prices and discounts to calculate real margin | Revenue is currently calculated at list price, so margin changes only through the product mix. |
| | Compare 2021 only with the same period of previous years | The data ends on February 20, 2021. |

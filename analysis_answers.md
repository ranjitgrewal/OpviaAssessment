Dashboard Title
Global Construction Equipment Pricing and Supply Overview

Target Stakeholder Persona
1. COO / Head of Operations to understand market supply, identify regional demand ,monitor pricing trends and optimize inventory & sourcing strategy

2. CFO  to get Pricing trends, valuation insights

 Top 6 KPIs
| KPI                            | Description                       |
| -------------------------------| --------------------------------- |
|  Total Active Listings         | Count of scraped listings         |
|  Avg Listing Price (INR)       | Average price across all listings |
|  Median Price (INR)            | Removes outlier distortion        |
|  Listings Added (Last 7 Days)  | Based on timestamp.               |
|  Top Category                  | Category with most listings       |
|  Top Region by Listings        | Geographic supply concentration   |


Top 6 Charts
1. Price Trend Over Time (Line Chart)

X-axis: Date (from timestamp)

Y-axis: Avg price (INR)


2. Listings Volume Over Time (Bar Chart)

Listings per day/week- Indicates market activity & supply growth

3. Category Distribution (Bar / Pie Chart)

Category vs number of listings

4. Geographic Distribution (Map or Bar Chart)

Country / region vs listings

Supports regional strategy decisions

5. Top Products by Price (Table or Bar)- Identifies premium / high-value equipment

6. Equipment Age vs Price (Scatter Plot)

X-axis: Year

Y-axis: Price

Shows depreciation trends

Essential filters for this dataset:

1. Category (construction, etc.)
2. Country / Region
3. Price Range 
4. Manufacturing Year
5. Date Range (timestamp)
6. Product Keyword Search e.g. Caterpiller


One  page: Executive Overview:For COO / CFO quick decisions

KPIs

Price trend

Listings volume

Geo distribution

Obvious stakeholders insights:
1. What are the most expensive products right now?
2. Which categories/regions have most listings?
3. What is the average price of an equipment in each region?
4. How does equipment age affect price?

Non-obvious  insights:
1. Co-relation between price and location
2. Price fluctuation trend



The top 5 data quality checks:
1. Price validity check-is numeric and not negative or zero
2. Mandatory fields are not null-price,location,product,category,location,year,timestamp
3. Timestamp checck to see if data is recent within last 24-48 hours
4. Duplicate listing detection- scraping retries can cause duplicates
5. Category should be one in a set and location must not be empty or junk
How would you detect that a website layout has changed and scraping is broken?
How would you version and track historical data changes?
How would you handle duplicates?

LLM Use Cases
A. Natural Language Market Intelligence Assistant: 
    1.Enables business users to ask natural-language questions about pricing, supply, and geography without writing SQL. 
    Example- What is the average price of construction machinery in UAE as compared to India over the last month?
    2. Data retreived
    Fields:price , category, location / region, timestamp
    Aggregated metrics:Average price,Listing count,Region grouping,Date filters
    3. LLM Outputs: a concise analytical summary:

        Numerical comparison (avg price, % difference)
        Trend direction (increasing / stable / decreasing)
    4 | Risk          | Description                         |
    | ------------- | ----------------------------------- |
    | Hallucination | LLM invents numbers not in data     |
    | Data mismatch | User expects real-time data         |
    | Cost          | Repeated queries increase LLM usage |
    | Trust         | Users may over-trust text answers   |
    5. Mitigation of Risk
    RAG architecture reads only query result
    Numerical values come from SQQL only
    Cache common queries
B. Automated Listing Quality and Price Anomaly Detection
    1. Find suspicious or mispriced listing and the reason
    Example prompt: “Are there any unusually cheap construction equipment listings this week? Explain why.
    2. Data retreived
    Recent Listings: last week 
    Fields: product, price , year, category, location / region
    Baseline metrics:Median price,Region averages
    3. LLM Outputs-A ranked list of anomalous listings
        Natural-language explanation of why they stand out
    Example output:
    “The Caterpillar 3412 engine listed at ₹91 is 98% below the median construction equipment price in the UAE, likely due to missing zeros or incomplete price data.”

    4.   Risk	            Description
        False positives	    Legitimate bargains flagged
        Hallucination	    Incorrect reasoning
        Compliance	        Labeling sellers incorrectly
        Cost	            High-volume analysis
    5.   Mitigate risks by:
        Use rules + stats first, LLM only explains
        LLM does not modify data, only annotates
        Use cautious language (“potential anomaly”)
        Run LLM on filtered candidate rows only
        Human review loop for flagged listings

n8n Workflow Automation Design
Weekly Market Monitoring & Alert Workflow

1. Trigger condition: Runs a cron job weekly Monday 9:00 am
    Review the last 7 days construction equipment listings data
2. Workflow steps:
    Extract:
    Run SQL query against Snowflake and retrieve:
    --Listings from last 7 days
    --Fields-product,category,location,price,year,timestamp
    --Aggregated metrics- avg price,median price, listing count by category and region
    Transform:
        Clean results-convert price to numeric and normalize region names,like take city or country 
        Calculate-Week over week price change, New listings count vs previous week
    Logic: Evaluate conditions like:
        --Price drop or spike > 20%
        --Price anamolies, low priced listing < 50% of medial price for that region>
        --Sudden surge or drop in region or category
3. Alert: 
    --significant price anamoly detected
    --Abnormal supply change in a region
    --Scraping failure -data size or ingestion volume drops unexpectedly
4. Output destinations:
    --email CFOor COO- weekly summary and highlights or anomalies
    --Slack/Teams/- Executive summary,key metrics/insights, link to BI Dashboard
5. Failure handling and retry strategy
    --Retries upto 3 times
    --Falback-If Snowflake query fails send alert to channel
    --Timeout-If workflow times out, mark as failed run
    --Logging- log status and row count for tracing

Memo: Construction Equipment Market Intelligence Dashboard

We built an end-to-end market intelligence pipeline that automatically collects publicly  construction-equipment data as listings, stores them centrally, and turns them into decision-ready insights.

Public marketplace data is scraped and ingested into Snowflake as raw records for traceability. Using dbt, this raw data is cleaned, deduplicated, standardized (price, location, category, time), and transformed into analytics-ready tables. These tables power a BI dashboard that provides a  view of pricing trends, regional distribution, and high-value equipment across markets.

Business value:
This platform gives Operations and Finance a single source of truth for external market supply and pricing based on regional distribution. It enables faster sourcing decisions, regional supply comparisons, valuation benchmarking, and early detection of pricing anomalies or market shifts—without manual research.

Recommended next phase:
Automate the processs to run a scheduled basis 

Automate daily ingestion and data quality alerts

Expand coverage to additional regions and categories

Add predictive analytics (price trends, supply signals)

Introduce an AI assistant for natural-language market queries

This positions the company to move from descriptive reporting to proactive, data-driven decision-making.
DROP TABLE IF EXISTS summer_clean;
DROP TABLE IF EXISTS computed;
DROP TABLE IF EXISTS unique_tags;
DROP TABLE IF EXISTS unique_sorted;

CREATE TABLE summer_clean (
    title                         TEXT,
    title_orig                    TEXT,
    price                         NUMERIC(10,2),
    retail_price                  INTEGER,
    currency_buyer                TEXT,
    units_sold                    INTEGER,
    uses_ad_boosts                INTEGER,
    rating                        NUMERIC(4,2),
    rating_count                  INTEGER,
    rating_five_count             NUMERIC,
    rating_four_count             NUMERIC,
    rating_three_count            NUMERIC,
    rating_two_count              NUMERIC,
    rating_one_count              NUMERIC,
    badges_count                  INTEGER,
    badge_local_product           INTEGER,
    badge_product_quality         INTEGER,
    badge_fast_shipping           INTEGER,
    tags                          TEXT,
    product_color                 TEXT,
    product_variation_size_id     TEXT,
    product_variation_inventory   INTEGER,
    shipping_option_name          TEXT,
    shipping_option_price         INTEGER,
    shipping_is_express           INTEGER,
    countries_shipped_to          INTEGER,
    inventory_total               INTEGER,
    has_urgency_banner            NUMERIC,
    urgency_text                  TEXT,
    origin_country                TEXT,
    merchant_title                TEXT,
    merchant_name                 TEXT,
    merchant_info_subtitle        TEXT,
    merchant_rating_count         INTEGER,
    merchant_rating               NUMERIC(10,6),
    merchant_id                   TEXT,
    merchant_has_profile_picture  INTEGER,
    merchant_profile_picture      TEXT,
    product_url                   TEXT,
    product_picture               TEXT,
    product_id                    TEXT PRIMARY KEY,
    theme                         TEXT,
    crawl_month                   TEXT
);

CREATE TABLE computed (
    merchantid                 TEXT PRIMARY KEY,
    listedproducts             INTEGER,
    totalunitssold             INTEGER,
    meanunitssoldperproduct    NUMERIC,
    rating                     NUMERIC(6,3),
    merchantratingscount       NUMERIC,
    meanproductprices          NUMERIC,
    meanretailprices           NUMERIC,
    averagediscount            NUMERIC,
    meandiscount               NUMERIC,
    meanproductratingscount    NUMERIC,
    totalurgencycount          NUMERIC,
    urgencytextrate            NUMERIC
);

CREATE TABLE unique_tags (
    tag TEXT
);

CREATE TABLE unique_sorted (
    count    INTEGER,
    keyword  TEXT
);

-- Q1. Merchants with the highest estimated revenue
SELECT merchant_name,
       SUM(units_sold) AS total_units,
       ROUND(SUM(price * units_sold), 0) AS est_revenue
FROM summer_clean
GROUP BY merchant_id, merchant_name
ORDER BY est_revenue DESC
LIMIT 10;

-- Q2. Which price band sells best?
SELECT CASE WHEN price < 5 THEN 'Under 5'
            WHEN price < 10 THEN '5-9.99'
            WHEN price < 20 THEN '10-19.99'
            ELSE '20+' END AS price_band,
       COUNT(*) AS products,
       ROUND(AVG(units_sold), 0) AS avg_units,
       ROUND(AVG(rating), 2) AS avg_rating
FROM summer_clean
GROUP BY 1
ORDER BY MIN(price);

-- Q3. Sales by origin country
SELECT origin_country, COUNT(*) AS products, SUM(units_sold) AS units
FROM summer_clean
GROUP BY origin_country
ORDER BY units DESC;

-- Q4. Do ad boosts increase sales?
SELECT uses_ad_boosts,
       COUNT(*) AS products,
       ROUND(AVG(units_sold), 0) AS avg_units,
       ROUND(AVG(rating), 2) AS avg_rating
FROM summer_clean
GROUP BY uses_ad_boosts
ORDER BY uses_ad_boosts;

-- Q5. Does cheaper shipping lead to more sales?
SELECT shipping_option_price,
       COUNT(*) AS products,
       ROUND(AVG(units_sold), 0) AS avg_units
FROM summer_clean
GROUP BY shipping_option_price
ORDER BY shipping_option_price;

-- Q6. Do badges help sales?
SELECT badge_product_quality, badge_fast_shipping,
       COUNT(*) AS products,
       ROUND(AVG(units_sold), 0) AS avg_units
FROM summer_clean
GROUP BY badge_product_quality, badge_fast_shipping
ORDER BY 1, 2;

-- Q7. Average discount from retail price
SELECT ROUND(AVG((retail_price - price) * 100.0 / retail_price), 1) AS avg_discount_pct
FROM summer_clean
WHERE retail_price > 0;

-- Q8. Best-sellers with weak ratings
SELECT product_id, merchant_name, units_sold, rating, rating_count
FROM summer_clean
WHERE units_sold >= 10000 AND rating < 3.5
ORDER BY units_sold DESC, rating;

-- Q9. Highest share of 1-star and 2-star reviews
SELECT merchant_name, product_id,
       ROUND((rating_one_count + rating_two_count) * 100.0 / rating_count, 1) AS negative_pct,
       rating_count
FROM summer_clean
WHERE rating_count >= 1000
ORDER BY negative_pct DESC
LIMIT 10;

-- Q10. Top merchants with overall performance (JOIN)
SELECT s.merchant_name, c.listedproducts, c.totalunitssold, c.rating
FROM summer_clean s
JOIN computed c ON s.merchant_id = c.merchantid
GROUP BY s.merchant_id, s.merchant_name, c.listedproducts, c.totalunitssold, c.rating
ORDER BY c.totalunitssold DESC
LIMIT 10;

-- Q11. Many products or few?
SELECT CASE WHEN listedproducts = 1 THEN '1 product'
            WHEN listedproducts <= 5 THEN '2-5 products'
            ELSE '6+ products' END AS catalog_size,
       COUNT(*) AS merchants,
       ROUND(AVG(meanunitssoldperproduct), 0) AS avg_units_per_product,
       ROUND(AVG(rating), 2) AS avg_rating
FROM computed
GROUP BY 1
ORDER BY 1;

-- Q12. Most common tags
SELECT keyword, count
FROM unique_sorted
ORDER BY count DESC
LIMIT 10;
CREATE TABLE IF NOT EXISTS dim_customer (
    customer_key   INTEGER PRIMARY KEY AUTOINCREMENT,
    customer_id    TEXT NOT NULL UNIQUE,
    customer_name  TEXT,
    segment        TEXT
);

CREATE TABLE IF NOT EXISTS dim_product (
    product_key    INTEGER PRIMARY KEY AUTOINCREMENT,
    product_id     TEXT NOT NULL UNIQUE,
    product_name   TEXT,
    category       TEXT,
    sub_category   TEXT
);

CREATE TABLE IF NOT EXISTS dim_location (
    location_key   INTEGER PRIMARY KEY AUTOINCREMENT,
    city           TEXT,
    state          TEXT,
    country        TEXT,
    region         TEXT,
    postal_code    TEXT
);

CREATE TABLE IF NOT EXISTS dim_date (
    date_key       INTEGER PRIMARY KEY AUTOINCREMENT,
    full_date      TEXT NOT NULL UNIQUE,
    day            INTEGER,
    month          INTEGER,
    quarter        INTEGER,
    year           INTEGER
);

CREATE TABLE IF NOT EXISTS dim_shipping (
    shipping_key   INTEGER PRIMARY KEY AUTOINCREMENT,
    ship_mode      TEXT NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS fact_sales (
    sale_id        INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id       TEXT NOT NULL,
    customer_key   INTEGER REFERENCES dim_customer(customer_key),
    product_key    INTEGER REFERENCES dim_product(product_key),
    location_key   INTEGER REFERENCES dim_location(location_key),
    order_date_key INTEGER REFERENCES dim_date(date_key),
    ship_date_key  INTEGER REFERENCES dim_date(date_key),
    shipping_key   INTEGER REFERENCES dim_shipping(shipping_key),
    sales_amount   REAL,
    quantity       INTEGER
);

INSERT OR IGNORE INTO dim_customer (customer_id, customer_name, segment)
SELECT DISTINCT "Customer ID", "Customer Name", Segment
FROM superstore;

INSERT OR IGNORE INTO dim_product (product_id, product_name, category, sub_category)
SELECT DISTINCT "Product ID", "Product Name", Category, "Sub-Category"
FROM superstore;

INSERT OR IGNORE INTO dim_location (city, state, country, region, postal_code)
SELECT DISTINCT City, State, Country, Region, CAST("Postal Code" AS TEXT)
FROM superstore;

INSERT OR IGNORE INTO dim_shipping (ship_mode)
SELECT DISTINCT "Ship Mode"
FROM superstore;

INSERT OR IGNORE INTO dim_date (full_date, day, month, quarter, year)
SELECT DISTINCT
    "Order Date",
    CAST(strftime('%d', substr("Order Date",7,4)||'-'||substr("Order Date",4,2)||'-'||substr("Order Date",1,2)) AS INTEGER),
    CAST(strftime('%m', substr("Order Date",7,4)||'-'||substr("Order Date",4,2)||'-'||substr("Order Date",1,2)) AS INTEGER),
    CAST((CAST(strftime('%m', substr("Order Date",7,4)||'-'||substr("Order Date",4,2)||'-'||substr("Order Date",1,2)) AS INTEGER) + 2) / 3 AS INTEGER),
    CAST(strftime('%Y', substr("Order Date",7,4)||'-'||substr("Order Date",4,2)||'-'||substr("Order Date",1,2)) AS INTEGER)
FROM superstore;

DELETE FROM dim_date;
INSERT OR IGNORE INTO dim_date (full_date, day, month, quarter, year)
SELECT DISTINCT
    "Order Date",
    CAST(strftime('%d', date("Order Date")) AS INTEGER),
    CAST(strftime('%m', date("Order Date")) AS INTEGER),
    CAST((CAST(strftime('%m', date("Order Date")) AS INTEGER) + 2) / 3 AS INTEGER),
    CAST(strftime('%Y', date("Order Date")) AS INTEGER)
FROM superstore;

SELECT full_date FROM dim_date LIMIT 5;

SELECT COUNT(*) FROM superstore r
JOIN dim_customer c ON c.customer_id = r."Customer ID";

SELECT COUNT(*) FROM superstore r
JOIN dim_product p ON p.product_id = r."Product ID";

SELECT COUNT(*) FROM superstore r
JOIN dim_location l ON l.city = r.City AND l.state = r.State;

SELECT COUNT(*) FROM superstore r
JOIN dim_date d ON d.full_date = r."Order Date";


SELECT COUNT(*) FROM dim_product;
SELECT COUNT(*) FROM dim_location;
SELECT COUNT(*) FROM dim_customer;

INSERT OR IGNORE INTO dim_product (product_id, product_name, category, sub_category)
SELECT DISTINCT "Product ID", "Product Name", Category, "Sub-Category"
FROM superstore;


INSERT OR IGNORE INTO dim_location (city, state, country, region, postal_code)
SELECT DISTINCT City, State, Country, Region, CAST("Postal Code" AS TEXT)
FROM superstore;


SELECT * FROM superstore LIMIT 1;

PRAGMA table_info(superstore);

INSERT OR IGNORE INTO dim_product (product_id, product_name, category, sub_category)
SELECT DISTINCT [Product ID], [Product Name], Category, [Sub-Category]
FROM superstore;

SELECT DISTINCT [Product ID] FROM superstore LIMIT 5;

SELECT DISTINCT [Sub-Category] FROM superstore LIMIT 5;

DELETE FROM dim_product;

INSERT INTO dim_product (product_id, product_name, category, sub_category)
SELECT DISTINCT [Product ID], [Product Name], Category, [Sub-Category]
FROM superstore;


INSERT INTO dim_product (product_id, product_name, category, sub_category)
SELECT [Product ID], MAX([Product Name]), MAX(Category), MAX([Sub-Category])
FROM superstore
GROUP BY [Product ID];

SELECT COUNT(*) FROM superstore r
JOIN dim_product p ON p.product_id = r."Product ID";

SELECT COUNT(*) FROM superstore r
JOIN dim_location l ON l.city = r.City AND l.state = r.State;

SELECT COUNT(*) FROM superstore r
JOIN dim_date d ON d.full_date = r."Order Date";


SELECT COUNT(*) 
FROM superstore r
JOIN dim_customer c ON c.customer_id = r."Customer ID"
JOIN dim_product p ON p.product_id = r."Product ID"
JOIN dim_date d ON d.full_date = r."Order Date"
JOIN dim_shipping s ON s.ship_mode = r."Ship Mode";


INSERT INTO dim_shipping (ship_mode)
SELECT DISTINCT "Ship Mode"
FROM superstore;


SELECT * FROM dim_shipping;

SELECT DISTINCT "Ship Mode" FROM superstore;




INSERT INTO fact_sales (
    order_id, customer_key, product_key,
    order_date_key, shipping_key, sales_amount, quantity
)
SELECT
    r."Order ID",
    c.customer_key,
    p.product_key,
    d.date_key,
    s.shipping_key,
    r.Sales,
    r.Quantity
FROM superstore r
JOIN dim_customer  c ON c.customer_id = r."Customer ID"
JOIN dim_product   p ON p.product_id = r."Product ID"
JOIN dim_date      d ON d.full_date = r."Order Date"
JOIN dim_shipping  s ON s.ship_mode = r."Ship Mode";






DELETE FROM dim_location;


INSERT INTO dim_location (city, state, country, region, postal_code)
SELECT DISTINCT City, State, Country, Region, CAST("Postal Code" AS TEXT)
FROM superstore;








INSERT INTO fact_sales (
    order_id, customer_key, product_key, location_key,
    order_date_key, shipping_key, sales_amount, quantity
)
SELECT
    r."Order ID",
    c.customer_key,
    p.product_key,
    l.location_key,
    d.date_key,
    s.shipping_key,
    r.Sales,
    r.Quantity
FROM superstore r
JOIN dim_customer  c ON c.customer_id = r."Customer ID"
JOIN dim_product   p ON p.product_id = r."Product ID"
JOIN dim_location  l ON l.city = r.City AND l.state = r.State AND l.postal_code = CAST(r."Postal Code" AS TEXT)
JOIN dim_date      d ON d.full_date = r."Order Date"
JOIN dim_shipping  s ON s.ship_mode = r."Ship Mode";



-- Total sales by category
SELECT p.category, ROUND(SUM(f.sales_amount), 2) AS total_sales
FROM fact_sales f
JOIN dim_product p ON f.product_key = p.product_key
GROUP BY p.category
ORDER BY total_sales DESC;


-- Sales by region
SELECT l.region, ROUND(SUM(f.sales_amount), 2) AS total_sales
FROM fact_sales f
JOIN dim_location l ON f.location_key = l.location_key
GROUP BY l.region
ORDER BY total_sales DESC;


-- Top 10 customers by revenue
SELECT c.customer_name, ROUND(SUM(f.sales_amount), 2) AS total_spent
FROM fact_sales f
JOIN dim_customer c ON f.customer_key = c.customer_key
GROUP BY c.customer_name
ORDER BY total_spent DESC
LIMIT 10;


UPDATE dim_date 
SET 
    year = CAST(SUBSTR(full_date, INSTR(full_date, '/') + INSTR(SUBSTR(full_date, INSTR(full_date, '/')+1), '/') + INSTR(full_date, '/'), 4) AS INTEGER),
    month = CAST(SUBSTR(full_date, 1, INSTR(full_date, '/') - 1) AS INTEGER),
    day = CAST(SUBSTR(full_date, INSTR(full_date, '/') + 1, INSTR(SUBSTR(full_date, INSTR(full_date, '/')+1), '/') - 1) AS INTEGER);





-- Sales by year
SELECT d.year, ROUND(SUM(f.sales_amount), 2) AS total_sales
FROM fact_sales f
JOIN dim_date d ON f.order_date_key = d.date_key
GROUP BY d.year
ORDER BY d.year;





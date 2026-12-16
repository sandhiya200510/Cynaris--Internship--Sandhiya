-- =====================================================================
-- Sales Database: schema, sample data, and 10 SELECT queries
-- Run with:  sqlite3 sales.db < sales_queries.sql
-- =====================================================================

PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    customer_id INTEGER PRIMARY KEY,
    name        TEXT NOT NULL,
    email       TEXT,
    city        TEXT,
    phone       TEXT              -- NULL when not provided
);

CREATE TABLE products (
    product_id  INTEGER PRIMARY KEY,
    name        TEXT NOT NULL,
    category    TEXT NOT NULL,
    price       REAL NOT NULL
);

CREATE TABLE orders (
    order_id    INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL REFERENCES customers(customer_id),
    product_id  INTEGER NOT NULL REFERENCES products(product_id),
    quantity    INTEGER NOT NULL,
    order_date  TEXT NOT NULL,    -- ISO format YYYY-MM-DD
    ship_date   TEXT,             -- NULL = not shipped yet
    status      TEXT NOT NULL,    -- Pending / Shipped / Delivered / Cancelled
    discount    REAL              -- NULL = no discount applied
);

INSERT INTO customers VALUES
 (1, 'Aarav Sharma',  'aarav.sharma@gmail.com',  'Mumbai',    '9820011111'),
 (2, 'Anita Desai',   'anita.d@yahoo.com',       'Delhi',     NULL),
 (3, 'Rohan Mehta',   'rohan.m@gmail.com',       'Bengaluru', '9845022222'),
 (4, 'Priya Nair',    'priya.nair@outlook.com',  'Chennai',   '9444033333'),
 (5, 'Vikram Singh',  'vikram.s@company.in',     'Delhi',     '9810044444'),
 (6, 'Sneha Iyer',    'sneha.iyer@gmail.com',    'Bengaluru', NULL),
 (7, 'Arjun Reddy',   'arjun.r@company.in',      'Hyderabad', '9900055555'),
 (8, 'Meera Kapoor',  NULL,                      'Mumbai',    '9821066666');

INSERT INTO products VALUES
 (101, 'Laptop Pro 14',      'Electronics',  85000),
 (102, 'Wireless Mouse',     'Accessories',   1200),
 (103, 'Office Chair',       'Furniture',     9500),
 (104, 'Standing Desk',      'Furniture',    22000),
 (105, 'Smartphone X',       'Electronics',  45000),
 (106, 'USB-C Hub',          'Accessories',   2800),
 (107, 'Noise-Cancel Headset','Electronics', 12000),
 (108, 'Desk Lamp',          'Furniture',     1800);

INSERT INTO orders VALUES
 (1001, 1, 101, 1, '2026-01-05', '2026-01-07', 'Delivered', 0.05),
 (1002, 2, 102, 3, '2026-01-18', '2026-01-20', 'Delivered', NULL),
 (1003, 3, 105, 1, '2026-02-02', '2026-02-04', 'Shipped',   0.10),
 (1004, 4, 103, 2, '2026-02-14', NULL,         'Pending',   NULL),
 (1005, 5, 104, 1, '2026-02-27', '2026-03-01', 'Delivered', NULL),
 (1006, 6, 106, 4, '2026-03-09', '2026-03-10', 'Delivered', 0.00),
 (1007, 7, 107, 2, '2026-03-21', NULL,         'Cancelled', NULL),
 (1008, 1, 108, 5, '2026-04-03', '2026-04-05', 'Delivered', 0.15),
 (1009, 3, 101, 1, '2026-04-22', NULL,         'Pending',   NULL),
 (1010, 8, 105, 2, '2026-05-11', '2026-05-13', 'Shipped',   0.05),
 (1011, 5, 102, 10,'2026-06-01', '2026-06-02', 'Delivered', 0.20),
 (1012, 2, 107, 1, '2026-06-15', NULL,         'Pending',   NULL);

-- =====================================================================
-- Q1. AND: Large delivered orders (quantity >= 2 AND status = Delivered)
-- =====================================================================
SELECT order_id, customer_id, product_id, quantity, status
FROM orders
WHERE status = 'Delivered' AND quantity >= 2;

-- =====================================================================
-- Q2. OR: Customers located in Mumbai OR Delhi
-- =====================================================================
SELECT customer_id, name, city
FROM customers
WHERE city = 'Mumbai' OR city = 'Delhi';

-- =====================================================================
-- Q3. NOT: Products that are NOT in the Accessories category
-- =====================================================================
SELECT product_id, name, category, price
FROM products
WHERE NOT category = 'Accessories';

-- =====================================================================
-- Q4. LIKE: Customers with a Gmail address
-- =====================================================================
SELECT customer_id, name, email
FROM customers
WHERE email LIKE '%@gmail.com';

-- =====================================================================
-- Q5. LIKE + OR: Names starting with 'A' OR containing 'ya'
-- =====================================================================
SELECT customer_id, name
FROM customers
WHERE name LIKE 'A%' OR name LIKE '%ya%';

-- =====================================================================
-- Q6. IN: Products in Electronics or Furniture
-- =====================================================================
SELECT product_id, name, category, price
FROM products
WHERE category IN ('Electronics', 'Furniture')
ORDER BY category, price DESC;

-- =====================================================================
-- Q7. BETWEEN: Orders placed in Q1 2026 (inclusive date range)
-- =====================================================================
SELECT order_id, customer_id, order_date, status
FROM orders
WHERE order_date BETWEEN '2026-01-01' AND '2026-03-31'
ORDER BY order_date;

-- =====================================================================
-- Q8. IS NULL: Orders not yet shipped (no ship_date)
-- =====================================================================
SELECT order_id, customer_id, order_date, status
FROM orders
WHERE ship_date IS NULL;

-- =====================================================================
-- Q9. NOT + IS NULL + NOT IN: Customers with a phone number
--     who are NOT in Delhi or Mumbai
-- =====================================================================
SELECT customer_id, name, city, phone
FROM customers
WHERE phone IS NOT NULL
  AND city NOT IN ('Delhi', 'Mumbai');

-- =====================================================================
-- Q10. Combined (AND / OR / NOT / BETWEEN / IN / IS NULL / LIKE) + JOIN
--      Sales report: orders from customers whose email is NOT a
--      company.in address, for Electronics or Furniture, valued
--      between 10,000 and 100,000, that are either unshipped (NULL
--      ship_date) or carry a discount. Excludes cancelled orders.
-- =====================================================================
SELECT o.order_id,
       c.name                         AS customer,
       c.city,
       p.name                         AS product,
       p.category,
       o.quantity,
       o.quantity * p.price           AS order_value,
       o.status,
       o.discount
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
JOIN products  p ON p.product_id  = o.product_id
WHERE p.category IN ('Electronics', 'Furniture')
  AND (o.quantity * p.price) BETWEEN 10000 AND 100000
  AND (c.email IS NULL OR c.email NOT LIKE '%@company.in')
  AND (o.ship_date IS NULL OR o.discount IS NOT NULL)
  AND NOT o.status = 'Cancelled'
ORDER BY order_value DESC;

-- =====================================================================
-- EXPORT TO CSV: Q10 result set  (SQLite CLI dot-commands)
-- =====================================================================
.headers on
.mode csv
.once q10_sales_report.csv
SELECT o.order_id,
       c.name                         AS customer,
       c.city,
       p.name                         AS product,
       p.category,
       o.quantity,
       o.quantity * p.price           AS order_value,
       o.status,
       o.discount
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
JOIN products  p ON p.product_id  = o.product_id
WHERE p.category IN ('Electronics', 'Furniture')
  AND (o.quantity * p.price) BETWEEN 10000 AND 100000
  AND (c.email IS NULL OR c.email NOT LIKE '%@company.in')
  AND (o.ship_date IS NULL OR o.discount IS NOT NULL)
  AND NOT o.status = 'Cancelled'
ORDER BY order_value DESC;

-- Equivalents in other databases:
--   MySQL:      SELECT ... INTO OUTFILE '/tmp/q10.csv'
--               FIELDS TERMINATED BY ',' ENCLOSED BY '"' LINES TERMINATED BY '\n';
--   PostgreSQL: \copy (SELECT ...) TO 'q10.csv' WITH CSV HEADER

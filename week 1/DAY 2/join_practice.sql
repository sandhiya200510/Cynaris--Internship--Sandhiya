-- Week 1 - Day 2 : SQL Joins - full practice script (tables, data, queries)

PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS city_regions;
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

CREATE TABLE city_regions (
    city   TEXT PRIMARY KEY,
    region TEXT NOT NULL
);

INSERT INTO city_regions VALUES
 ('Mumbai', 'West'),
 ('Delhi', 'North'),
 ('Bengaluru', 'South'),
 ('Chennai', 'South'),
 ('Hyderabad', 'South');


-- ===== QUERIES =====

-- INNER JOIN
SELECT c.name AS customer, p.name AS product, o.order_id, o.status
FROM orders o
INNER JOIN customers c ON c.customer_id = o.customer_id
INNER JOIN products  p ON p.product_id  = o.product_id;

-- LEFT JOIN
SELECT c.name AS customer, o.order_id, o.status
FROM customers c
LEFT JOIN orders o ON o.customer_id = c.customer_id AND o.status = 'Pending'
ORDER BY c.customer_id;

-- RIGHT JOIN
SELECT c.name AS customer, o.order_id, o.status
FROM customers c
RIGHT JOIN orders o ON o.customer_id = c.customer_id AND c.city = 'Delhi'
ORDER BY o.order_id;

-- FULL OUTER JOIN
SELECT c.name AS customer, o.order_id, o.status
FROM customers c
FULL OUTER JOIN orders o ON o.customer_id = c.customer_id AND o.status = 'Pending'
ORDER BY c.customer_id, o.order_id;

-- DUPLICATE ROWS (PROBLEM)
SELECT c.name
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id;

-- DISTINCT (FIX 1)
SELECT DISTINCT c.name
FROM customers c
JOIN orders o ON o.customer_id = c.customer_id;

-- GROUP BY (FIX 2)
SELECT c.name,
       COUNT(*)                  AS orders_placed,
       SUM(o.quantity * p.price) AS total_spent
FROM customers c
JOIN orders   o ON o.customer_id = c.customer_id
JOIN products p ON p.product_id  = o.product_id
GROUP BY c.customer_id, c.name
ORDER BY c.name;

-- SELF JOIN: SAME CITY
SELECT c1.name AS customer_1, c2.name AS customer_2, c1.city
FROM customers c1
JOIN customers c2
  ON c1.city = c2.city
 AND c1.customer_id < c2.customer_id
ORDER BY c1.city;

-- SELF JOIN: REPEAT ORDERS
SELECT c.name AS customer,
       o1.order_id AS first_order,
       o2.order_id AS second_order,
       CAST(julianday(o2.order_date) - julianday(o1.order_date) AS INTEGER) AS days_between
FROM orders o1
JOIN orders o2
  ON o1.customer_id = o2.customer_id
 AND o1.order_id < o2.order_id
JOIN customers c ON c.customer_id = o1.customer_id
ORDER BY c.name;

-- TABLE ALIASES
SELECT c.name                AS customer,
       p.name                AS product,
       o.quantity * p.price  AS order_value
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
JOIN products  p ON p.product_id  = o.product_id
ORDER BY order_value DESC;

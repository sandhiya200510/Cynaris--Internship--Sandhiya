-- Week 1 - Day 2 : SQL Joins - queries only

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

-- Week 1 - Day 4 : Subqueries and CTEs
-- Database: sales.db  (region = customer city)


-- 1. NON-CORRELATED SUBQUERY: products priced above the average price
SELECT name, category, price
FROM products
WHERE price > (SELECT AVG(price) FROM products);

-- 2. NON-CORRELATED SUBQUERY: orders with above-average units sold
SELECT order_id, customer_id, quantity
FROM orders
WHERE quantity > (SELECT AVG(quantity) FROM orders);

-- 3. CORRELATED SUBQUERY: top order (most units) in each region
SELECT c.city AS region, c.name AS customer, o.order_id, o.quantity
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
WHERE o.quantity = (SELECT MAX(o2.quantity)
                    FROM orders o2
                    JOIN customers c2 ON o2.customer_id = c2.customer_id
                    WHERE c2.city = c.city);

-- 4. CORRELATED SUBQUERY: products priced above their own category average
SELECT name, category, price
FROM products p
WHERE price > (SELECT AVG(price) FROM products WHERE category = p.category);

-- 5. NESTED SUBQUERY (before): regions with more than 5 units sold
SELECT city, total_units
FROM (SELECT c.city, SUM(o.quantity) AS total_units
      FROM orders o
      JOIN customers c ON o.customer_id = c.customer_id
      GROUP BY c.city)
WHERE total_units > 5;

-- 6. SAME QUERY AS A CTE (after, using WITH)
WITH city_units AS (
    SELECT c.city, SUM(o.quantity) AS total_units
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    GROUP BY c.city
)
SELECT city, total_units
FROM city_units
WHERE total_units > 5;

-- 7. CHAINED CTEs: regions selling more than the average region
WITH city_units AS (
    SELECT c.city, SUM(o.quantity) AS total_units
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    GROUP BY c.city
),
avg_units AS (
    SELECT AVG(total_units) AS avg_total
    FROM city_units
)
SELECT city, total_units
FROM city_units, avg_units
WHERE total_units > avg_total;

-- 8. CHAINED CTEs: top customer (by revenue) in each region
WITH customer_total AS (
    SELECT c.city, c.name, SUM(o.quantity * p.price) AS total_spent
    FROM orders o
    JOIN customers c ON o.customer_id = c.customer_id
    JOIN products p ON o.product_id = p.product_id
    GROUP BY c.customer_id
),
region_best AS (
    SELECT city, MAX(total_spent) AS best
    FROM customer_total
    GROUP BY city
)
SELECT t.city AS region, t.name, t.total_spent
FROM customer_total t
JOIN region_best b ON t.city = b.city AND t.total_spent = b.best;

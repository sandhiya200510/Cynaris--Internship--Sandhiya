-- Week 1 - Day 3 : Aggregate functions, GROUP BY, HAVING, Window function
-- Database: sales.db


-- ===== PART 1: 8 AGGREGATE QUERIES =====

-- 1. COUNT: delivered orders
SELECT COUNT(*) AS total_orders
FROM orders
WHERE status = 'Delivered';

-- 2. SUM: units sold (not cancelled)
SELECT SUM(quantity) AS total_units
FROM orders
WHERE status <> 'Cancelled';

-- 3. AVG: average price of Electronics
SELECT AVG(price) AS avg_price
FROM products
WHERE category = 'Electronics';

-- 4. MAX: highest price in Furniture
SELECT MAX(price) AS highest_price
FROM products
WHERE category = 'Furniture';

-- 5. MIN: lowest price in Accessories
SELECT MIN(price) AS lowest_price
FROM products
WHERE category = 'Accessories';

-- 6. COUNT DISTINCT: customers with pending orders
SELECT COUNT(DISTINCT customer_id) AS unique_customers
FROM orders
WHERE status = 'Pending';

-- 7. SUM: total revenue
SELECT SUM(o.quantity * p.price) AS total_revenue
FROM orders o
JOIN products p ON o.product_id = p.product_id;

-- 8. AVG: average order value
SELECT AVG(o.quantity * p.price) AS avg_order_value
FROM orders o
JOIN products p ON o.product_id = p.product_id;


-- ===== PART 2: GROUP BY REGION, CATEGORY, MONTH =====

-- 9. By region (city)
SELECT c.city AS region, SUM(o.quantity) AS total_units
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.city;

-- 10. By category
SELECT p.category, SUM(o.quantity) AS total_units
FROM orders o
JOIN products p ON o.product_id = p.product_id
GROUP BY p.category;

-- 11. By month
SELECT strftime('%m', order_date) AS month, SUM(quantity) AS total_units
FROM orders
GROUP BY month
ORDER BY month;

-- 12. By region + category + month together
SELECT c.city AS region, p.category, strftime('%m', o.order_date) AS month,
       SUM(o.quantity) AS total_units
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
JOIN products p ON o.product_id = p.product_id
GROUP BY c.city, p.category, month;


-- ===== PART 3: HAVING =====

-- 13. Regions with more than 2 orders
SELECT c.city AS region, COUNT(*) AS total_orders
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id
GROUP BY c.city
HAVING COUNT(*) > 2;

-- 14. Categories with more than 10 units sold
SELECT p.category, SUM(o.quantity) AS total_units
FROM orders o
JOIN products p ON o.product_id = p.product_id
GROUP BY p.category
HAVING SUM(o.quantity) > 10;

-- 15. Months with more than 5 units sold
SELECT strftime('%m', order_date) AS month, SUM(quantity) AS total_units
FROM orders
GROUP BY month
HAVING SUM(quantity) > 5;


-- ===== PART 4: WINDOW FUNCTION (SUM OVER) =====

-- 16. SUM() OVER (): total quantity next to every order
SELECT order_id, quantity,
       SUM(quantity) OVER () AS total_quantity
FROM orders;

-- 17. SUM() OVER (ORDER BY ...): running total
SELECT order_id, order_date, quantity,
       SUM(quantity) OVER (ORDER BY order_date) AS running_total
FROM orders;

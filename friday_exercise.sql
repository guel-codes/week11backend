-- 1. Get a combined unique list of all product names-- across both current and old products
SELECT name AS product_name FROM products UNION SELECT name FROM old_products; (Kendall)
-- 2. Get a combined list including duplicates-- and add a column that labels which table each row came from
SELECT name, 'current' AS source FROM products UNION ALL select name, 'old' AS source FROM old_products; (Michelle)
-- 3. How many total unique product names exist across both tables? (Hint: wrap a UNION in a subquery and COUNT)
SELECT COUNT(*) FROM (SELECT name FROM products UNION SELECT name FROM old_products) AS combined; (Michelle)

-- 1. Show every order with the customer name, order status,
--    and total order value (unit_price * quantity summed)
--    Order by total value descending
SELECT orders.id AS orderid, customers.name AS customer, orders.status, SUM(order_items.unit_price*order_items.quantity) AS total_value FROM orders JOIN customers ON customers.id = orders.customer_id JOIN order_items ON order_items.order_id = orders.i
d GROUP BY orders.id, customers.name, orders.status ORDER BY total_value DESC; (Max)

-- 2. List every product with its category name and price
--    Only show products that are in stock (stock_quantity > 0)
--    Order by category name then price ascending
SELECT p.name AS product_name, c.name AS category_name, p.price, p.stock_quantity FROM products p JOIN categories c ON p.category_id = c.id WHERE p.stock_quantity > 0 ORDER BY c.name ASC, p.price ASC; (Kendall)

-- 3. Find all customers who have placed at least one delivered order
--    Show their name and email — no duplicates
SELECT DISTINCT c.name, c.email FROM customers c JOIN orders o ON o.customer_id = c.id WHERE o.status = 'delivered'; (Juan)

-- 4. Show the total amount spent per customer
--    Include their name, email, and total spent
--    Only show customers who have spent more than $100
SELECT c.name, c.email, SUM(oi.unit_price*oi.quantity) AS total_spent FROM customers c JOIN orders o ON o.customer_id =
 c.id JOIN order_items oi ON oi.order_id = o.id GROUP BY c.id, c.name, c.email HAVING SUM(oi.unit_price*oi.quantity) > 100; (Jerusalem)

-- 5. Using UNION — create a single list of all product names
--    labeled by whether they are 'Expensive' (over $100)
--    or 'Affordable' ($100 or under)
--    Each row should show: product name, price, and the label
SELECT name, price, 'expensive' AS label FROM products WHERE price > 100 UNION SELECT name, price, 'affordable' AS label
FROM products WHERE price <= 100; (Rojika)
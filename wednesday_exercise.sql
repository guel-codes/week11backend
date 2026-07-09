-- 1. List all products that are low stock (under 30 units)
--    ordered by stock quantity ascending. Answered by Abyssinia
SELECT * FROM products WHERE stock_quantity < 30 ORDER BY stock_quantity ASC;

-- 2. What is the total value of all inventory?
--    (Hint: price * stock_quantity for each product, then sum it all). Answered by Jerusalem
SELECT SUM(price * stock_quantity) AS total_value FROM products;

-- 3. How many orders are in each status?
--    Show status and count, ordered by count descending. Answered by Rojika
SELECT status, COUNT(*) AS status_count FROM orders GROUP BY status ORDER BY status_count DESC;

-- 4. What is the most expensive product in the entire catalog?
--    Show only that one product. Answered by Shahem
SELECT * FROM products WHERE price = (SELECT MAX(price) FROM products);

-- 5. What is the average price of products grouped by category_id?
--    Only show categories where the average price is above $50. Answered by Kendall
SELECT AVG(price) AS average_price FROM products GROUP BY category_id HAVING AVG(price) > 50;

-- 6. Label every order as 'Recent' if placed in 2025,
--    or 'Old' if placed before 2025. Show order id, customer_id,
--    order_date, and the label. Answered by Juan
SELECT id, customer_id, order_date, CASE WHEN order_date >= '2025-01-01' THEN 'Recent' ELSE 'Old' 
END AS label FROM orders;

-- 7. How many products are in each price tier?
--    Budget (under $30), Mid Range ($30–$100), Premium (over $100)
--    Show the tier name and count. Answered by Michelle
SELECT CASE WHEN price < 30 THEN 'Budget' WHEN price <= 100 THEN 'Mid Range' ELSE 'Premium' 
END AS price_tier, COUNT(*) AS product_count FROM products GROUP BY price_tier;
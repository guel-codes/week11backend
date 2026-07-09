-- 1. List all orders placed in 2025, ordered by order_date descending. Answered by Jordan
SELECT * FROM orders WHERE EXTRACT (year FROM order_date) = 2025 ORDER BY order_date DESC;

-- 2. What is the total revenue across all order items?
--    (Hint: unit_price * quantity for each item, then sum). Answered by Abyssinia
SELECT SUM(unit_price * quantity) AS total_revenue FROM order_items;

-- 3. Which single order item had the highest total value?
--    (unit_price * quantity — show order_id, product_id, and the total)
SELECT order_id, product_id, (unit_price * quantity) AS item_total FROM order_items ORDER BY item_total DESC LIMIT 1;

-- 4. How many items were ordered in each order?
--    Show order_id and total quantity, ordered by total quantity descending. Answered by Juan
SELECT order_id, SUM(quantity) AS total_quantity FROM order_items GROUP BY order_id ORDER BY total_quantity DESC;

-- 5. What is the average unit price of items sold across all orders?
--    Round to 2 decimal places. Answered by Michelle
SELECT ROUND(AVG(unit_price), 2) AS avg_unit_price FROM order_items;

-- 6. How many orders does each customer_id have?
--    Only show customers who have placed more than 1 order. Answered by Jerusalem
SELECT customer_id, COUNT(*) AS order_count FROM orders GROUP BY customer_id having count(*) > 1;

-- 7. Label each order as 'High Value' if the total items in that order
--    exceed 3 quantity, or 'Standard' if not.
--    Show order_id and the label. Answered by Jerusalem
--    (Hint: GROUP BY order_id and use HAVING or CASE with SUM)
SELECT order_id, CASE WHEN SUM(quantity) > 3 THEN 'High Value' ELSE 'Standard' END AS label FROM order_items GROUP BY order_id;
-- 1.
SELECT * FROM products
WHERE price > 50 AND stock_quantity > 0
ORDER BY price DESC;

-- 2.
SELECT status, COUNT(*) AS order_count
FROM orders
GROUP BY status;

-- 3.
SELECT SUM(quantity) AS total_items_sold
FROM order_items;

-- 4.
SELECT * FROM products
WHERE stock_quantity BETWEEN 50 AND 150;

-- 5.
SELECT category_id, MAX(price) AS most_expensive
FROM products
GROUP BY category_id;

-- 6.
SELECT
  name,
  stock_quantity,
  CASE
    WHEN stock_quantity = 0 THEN 'Out of Stock'
    WHEN stock_quantity < 30 THEN 'Low Stock'
    ELSE 'In Stock'
  END AS stock_status
FROM products;

-- 7.
SELECT COUNT(DISTINCT customer_id) AS unique_customers
FROM orders;
-- Update the tables to have some rows that are not present in the other tables

DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  email TEXT NOT NULL UNIQUE,
  created_at TIMESTAMP DEFAULT NOW()
);

CREATE TABLE categories (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL UNIQUE
);

CREATE TABLE products (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  category_id INT NOT NULL,
  price NUMERIC(10,2) NOT NULL,
  stock_quantity INT DEFAULT 0,

  CONSTRAINT fk_category
    FOREIGN KEY (category_id)
    REFERENCES categories(id)
);

CREATE TABLE orders (
  id SERIAL PRIMARY KEY,
  customer_id INT NOT NULL,
  order_date TIMESTAMP DEFAULT NOW(),
  status TEXT DEFAULT 'pending',

  CONSTRAINT fk_customer
    FOREIGN KEY (customer_id)
    REFERENCES customers(id)
);

CREATE TABLE order_items (
  id SERIAL PRIMARY KEY,
  order_id INT NOT NULL,
  product_id INT NOT NULL,
  quantity INT NOT NULL DEFAULT 1,
  unit_price NUMERIC(10,2) NOT NULL,

  CONSTRAINT fk_order
    FOREIGN KEY (order_id)
    REFERENCES orders(id),

  CONSTRAINT fk_product
    FOREIGN KEY (product_id)
    REFERENCES products(id)
);


INSERT INTO customers (id, name, email)
VALUES
(1, 'Alice Johnson', 'alice.j@example.com'),
(2, 'Marcus Lee', 'marcus.lee@example.com'),
(3, 'Priya Patel', 'priya.p@example.com'),
(4, 'Diego Ramirez', 'diego.r@example.com'),
(5, 'Sofia Novak', 'sofia.novak@example.com'),
(6, 'Ethan Brooks', 'ethan.b@example.com');

INSERT INTO categories (id, name)
VALUES
(1, 'Electronics'),
(2, 'Home & Kitchen'),
(3, 'Books'),
(4, 'Apparel'),
(5, 'Sports & Outdoors'),
(6, 'Toys & Games');

INSERT INTO products (id, name, category_id, price, stock_quantity)
VALUES
(1, 'Wireless Earbuds', 1, 59.99, 120),
(2, '4K Monitor', 1, 249.99, 35),
(3, 'Stand Mixer', 2, 189.50, 20),
(4, 'Non-Stick Pan Set', 2, 74.99, 60),
(5, 'The Pragmatic Programmer', 3, 34.99, 80),
(6, 'Atomic Habits', 3, 16.99, 150),
(7, 'Men''s Running Jacket', 4, 89.00, 45),
(8, 'Women''s Yoga Leggings', 4, 44.00, 90),
(9, 'Camping Tent (4-Person)', 5, 129.99, 25),
(10, 'Insulated Water Bottle', 5, 22.50, 200),
(11, 'Bluetooth Speaker', 1, 39.99, 75);

INSERT INTO orders (id, customer_id, order_date, status)
VALUES
(1, 1, '2025-01-10 09:15:00', 'delivered'),
(2, 2, '2025-02-03 14:22:00', 'delivered'),
(3, 1, '2025-03-18 11:05:00', 'shipped'),
(4, 3, '2025-04-02 16:40:00', 'delivered'),
(5, 4, '2025-05-11 10:30:00', 'pending'),
(6, 5, '2025-06-07 13:50:00', 'delivered'),
(7, 2, '2025-06-25 08:12:00', 'shipped'),
(8, 3, '2025-07-01 09:00:00', 'cancelled');

INSERT INTO order_items (order_id, product_id, quantity, unit_price)
VALUES
(1, 1, 2, 59.99),
(1, 6, 1, 16.99),
(2, 2, 1, 249.99),
(3, 5, 1, 34.99),
(3, 9, 1, 129.99),
(4, 3, 1, 189.50),
(4, 4, 1, 74.99),
(5, 7, 2, 89.00),
(5, 10, 3, 22.50),
(6, 8, 2, 44.00),
(6, 6, 1, 16.99),
(7, 1, 1, 59.99),
(7, 2, 1, 249.99);



----
-- 1. Show every customer and how many orders they've placed, including customers with zero orders.
SELECT c.name,COUNT(o.id) AS order_count
FROM customers c
LEFT JOIN orders o
ON c.id= o.customer_id
GROUP BY c.name
ORDER BY order_count DESC;
-- 2. List all categories and the number of products in each, including categories with no products.
SELECT cat.name, COUNT(p.id) AS product_count
FROM categories cat
LEFT JOIN products p
ON cat.id = p.category_id
GROUP BY cat.name
ORDER BY product_count DESC;

-- 3. Find every product that has never appeared in an order.
SELECT p.name
FROM products p
LEFT JOIN order_items oi
ON p.id= oi.product_id
WHERE oi.order_id IS NULL;

-- 4. Find every customer who has never placed an order.
SELECT c.name
FROM customers c
LEFT JOIN orders o
ON c.id= o.customer_id
WHERE o.id IS NULL;


---------------

-- add new table call old products to test union/union all

DROP TABLE IF EXISTS old_products;

CREATE TABLE old_products (
  id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  category_id INT NOT NULL,
  price NUMERIC(10,2) NOT NULL,
  stock_quantity INT DEFAULT 0,

  CONSTRAINT fk_category_old
    FOREIGN KEY (category_id)
    REFERENCES categories(id)
);

INSERT INTO old_products (id, name, category_id, price, stock_quantity)
VALUES
(1, 'Wireless Earbuds', 1, 59.99, 120),      -- EXACT duplicate of products.id 1
(2, 'DVD Player', 1, 29.99, 10),             -- discontinued, unique to old_products
(3, 'Stand Mixer', 2, 189.50, 20),           -- EXACT duplicate of products.id 3
(4, 'Fax Machine', 2, 149.00, 5),            -- discontinued, unique to old_products
(5, 'The Pragmatic Programmer', 3, 29.99, 0), -- SAME product, DIFFERENT price (shows up as distinct row in UNION)
(6, 'VHS Rewinder', 3, 14.99, 3);            -- discontinued, unique to old_products


-- union removes exact duplicates
select name, price from products
union
select name, price from old_products;

-- union all preserves exact duplicates
select name, price from products
union all
select name, price from old_products;
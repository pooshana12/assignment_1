CREATE DATABASE cart2insights;
use cart2insights;

CREATE TABLE customers (
    customer_id VARCHAR(50) PRIMARY KEY,
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix INTEGER,
    customer_city VARCHAR(100),
    customer_state VARCHAR(10)
);

CREATE TABLE geolocation (
    geolocation_zip_code_prefix INTEGER,
    geolocation_lat DECIMAL(10, 8),
    geolocation_lng DECIMAL(11, 8),
    geolocation_city VARCHAR(100),
    geolocation_state VARCHAR(10)
);


CREATE TABLE orders (
    order_id VARCHAR(50) PRIMARY KEY,
    customer_id VARCHAR(50),
    order_status VARCHAR(20),
    order_purchase_timestamp TIMESTAMP,
    order_delivered_customer_date TIMESTAMP,
    order_estimated_delivery_date TIMESTAMP,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);
    
CREATE TABLE products (
    product_id VARCHAR(50) PRIMARY KEY,
    product_category_name VARCHAR(100),
    product_name_lenght INTEGER,
    product_description_lenght INTEGER,
    product_photos_qty INTEGER,
    product_weight_g INTEGER,
    product_length_cm INTEGER,
    product_height_cm INTEGER,
    product_width_cm INTEGER
);

CREATE TABLE sellers (
    seller_id VARCHAR(50) PRIMARY KEY,
    seller_zip_code_prefix INTEGER,
    seller_city VARCHAR(100),
    seller_state VARCHAR(10)
);

CREATE TABLE order_items (
    order_id VARCHAR(50),
    order_item_id INTEGER,
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date TIMESTAMP,
    price DECIMAL(10, 2),
    freight_value DECIMAL(10, 2),
    PRIMARY KEY (order_id, order_item_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    FOREIGN KEY (seller_id) REFERENCES sellers(seller_id)
);

CREATE TABLE order_payments (
    order_id VARCHAR(50),
    payment_sequential INTEGER,
    payment_type VARCHAR(30),
    payment_installments INTEGER,
    payment_value DECIMAL(10, 2),
    PRIMARY KEY (order_id, payment_sequential),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

CREATE TABLE order_reviews (
    review_id VARCHAR(50) PRIMARY KEY,
    order_id VARCHAR(50),
    review_score INTEGER,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date TIMESTAMP,
    review_answer_timestamp TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

CREATE TABLE product_category_name_translation (
    product_category_name VARCHAR(100) PRIMARY KEY,
    product_category_name_english VARCHAR(100)
);
SELECT COUNT(*) FROM customers;
SELECT * FROM customers
LIMIT 5;


SELECT COUNT(*) FROM geolocation;
SELECT * FROM geolocation
LIMIT 5;

SELECT COUNT(*) FROM order_items;
SELECT * FROM order_items
LIMIT 5;

SELECT COUNT(*) FROM order_payments;
SELECT * FROM order_payments
LIMIT 5;

SELECT COUNT(*) FROM order_reviews;
SELECT * FROM order_reviews
LIMIT 5;
SELECT COUNT(*) FROM orders;
SELECT * FROM orders
LIMIT 5;
SELECT COUNT(*) FROM product;
SELECT * FROM product
LIMIT 5;
SELECT COUNT(*) FROM products;
SELECT * FROM products
LIMIT 5;
SELECT COUNT(*) FROM sellers;
SELECT * FROM sellers
LIMIT 5;
SELECT
    order_id,
    SUM(price + freight_value) AS total_order_value
FROM order_items
GROUP BY order_id;

SELECT
    order_id,
    TIMESTAMPDIFF(
        DAY,
        order_purchase_timestamp,
        order_delivered_customer_date
    ) AS delivery_days
FROM orders
WHERE order_delivered_customer_date IS NOT NULL;

SELECT
    order_id,
    TIMESTAMPDIFF(
        DAY,
        order_estimated_delivery_date,
        order_delivered_customer_date
    ) AS delivery_delay
FROM orders
WHERE order_estimated_delivery_date IS NOT NULL
  AND order_delivered_customer_date IS NOT NULL;
  
  SELECT
    customer_id,
    COUNT(order_id) AS total_orders
FROM orders
GROUP BY customer_id
ORDER BY total_orders DESC;
SELECT 
    o.customer_id, SUM(p.payment_value) AS total_spending
FROM
    orders o
        JOIN
    order_payments p ON o.order_id = p.order_id
GROUP BY o.customer_id
ORDER BY total_spending DESC;
SELECT
    AVG(order_total) AS average_order_value
FROM (
    SELECT
        order_id,
        SUM(payment_value) AS order_total
    FROM order_payments
    GROUP BY order_id
) AS order_summary;

SELECT
    seller_id,
    SUM(price + freight_value) AS total_revenue
FROM order_items
GROUP BY seller_id
ORDER BY total_revenue DESC;
SELECT
    seller_id,
    COUNT(DISTINCT order_id) AS total_orders
FROM order_items
GROUP BY seller_id
ORDER BY total_orders DESC;
SELECT
    customer_id,
    COUNT(order_id) AS total_orders,
    CASE
        WHEN COUNT(order_id) > 1 THEN 'Repeat Customer'
        ELSE 'One-Time Customer'
    END AS customer_type
FROM orders
GROUP BY customer_id
ORDER BY total_orders DESC;

SELECT table_name
FROM information_schema.tables
WHERE table_schema = 'cart2insights'
ORDER BY table_name;

SELECT COUNT(*) AS total_customers FROM customers;
SELECT COUNT(*) AS total_geolocation FROM geolocation;
SELECT COUNT(*) AS total_order_items FROM order_items;
SELECT COUNT(*) AS total_payments FROM order_payments;
SELECT COUNT(*) AS total_reviews FROM order_reviews;
SELECT COUNT(*) AS total_orders FROM orders;
SELECT COUNT(*) AS product;
SELECT COUNT(*) AS total_sellers FROM sellers;
SELECT COUNT(*) AS total_products FROM products;

SELECT
    ROUND(SUM(payment_value), 2) AS total_revenue
FROM order_payments;

SELECT
    COUNT(DISTINCT order_id) AS total_orders
FROM orders;

SELECT
    COUNT(DISTINCT customer_unique_id) AS total_customers
FROM customers;
SELECT
    COUNT(*) AS total_sellers
FROM sellers;

SELECT ROUND(AVG(order_total), 2) AS average_order_value 
FROM ( 
    SELECT order_id, SUM(payment_value) AS order_total 
    FROM order_payments 
    GROUP BY order_id 
) AS order_summary;

SELECT ROUND(AVG(review_score), 2) AS average_review_score 
FROM order_reviews;

SELECT
    p.product_category_name,
    ROUND(SUM(oi.price), 2) AS category_revenue
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
GROUP BY p.product_category_name
ORDER BY category_revenue DESC;

SELECT
    product_id,
    COUNT(*) AS total_sold,
    ROUND(SUM(price), 2) AS total_revenue
FROM order_items
GROUP BY product_id
ORDER BY total_sold DESC
LIMIT 10;
SELECT
    c.customer_state,
    ROUND(SUM(p.payment_value), 2) AS total_sales
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_payments p
    ON o.order_id = p.order_id
GROUP BY c.customer_state
ORDER BY total_sales DESC;

SELECT
    customer_city,
    COUNT(DISTINCT customer_unique_id) AS total_customers
FROM customers
GROUP BY customer_city
ORDER BY total_customers DESC
LIMIT 10;
SELECT
    c.customer_unique_id,
    ROUND(SUM(p.payment_value), 2) AS total_spending
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_payments p
    ON o.order_id = p.order_id
GROUP BY c.customer_unique_id
ORDER BY total_spending DESC;

SELECT
    CASE
        WHEN total_orders = 1 THEN 'New Customer'
        ELSE 'Repeat Customer'
    END AS customer_type,
    COUNT(*) AS total_customers
FROM (
    SELECT
        c.customer_unique_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
) AS customer_orders
GROUP BY customer_type;
SELECT
    c.customer_unique_id,
    COUNT(DISTINCT o.order_id) AS total_orders,
    ROUND(SUM(p.payment_value), 2) AS total_spending
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_payments p
    ON o.order_id = p.order_id
GROUP BY c.customer_unique_id
ORDER BY total_spending DESC
LIMIT 10;

SELECT
    seller_id,
    COUNT(*) AS total_products_sold,
    COUNT(DISTINCT order_id) AS total_orders
FROM order_items
GROUP BY seller_id
ORDER BY total_products_sold DESC
LIMIT 10;
SELECT
    seller_id,
    ROUND(SUM(price), 2) AS total_revenue,
    COUNT(DISTINCT order_id) AS total_orders
FROM order_items
GROUP BY seller_id
ORDER BY total_revenue DESC;
SELECT
    p.product_category_name,
    COUNT(oi.product_id) AS total_products_sold,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM order_items oi
JOIN products p
    ON oi.product_id = p.product_id
GROUP BY p.product_category_name
ORDER BY total_revenue DESC
LIMIT 10;

SELECT
    oi.seller_id,
    ROUND(AVG(r.review_score), 2) AS average_rating,
    COUNT(DISTINCT r.review_id) AS total_reviews
FROM order_items oi
JOIN order_reviews r
    ON oi.order_id = r.order_id
GROUP BY oi.seller_id
HAVING COUNT(DISTINCT r.review_id) >= 5
ORDER BY average_rating DESC;

SELECT
    review_score,
    COUNT(*) AS total_reviews,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM order_reviews),
        2
    ) AS percentage
FROM order_reviews
GROUP BY review_score
ORDER BY review_score;

SELECT
    p.product_category_name,
    COUNT(DISTINCT r.review_id) AS total_reviews,
    ROUND(AVG(r.review_score), 2) AS average_review_score
FROM order_reviews r
JOIN order_items oi
    ON r.order_id = oi.order_id
JOIN products p
    ON oi.product_id = p.product_id
GROUP BY p.product_category_name
HAVING COUNT(DISTINCT r.review_id) >= 5
ORDER BY average_review_score DESC;



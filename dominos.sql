

CREATE TABLE project_customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    city VARCHAR(50),
    phone VARCHAR(15),
    registration_date DATE
);


CREATE TABLE project_products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50),
    size VARCHAR(20),
    price NUMERIC(10,2) NOT NULL,
    availability BOOLEAN DEFAULT TRUE
);



CREATE TABLE project_orders (
    order_id INT PRIMARY KEY,
    customer_id INT REFERENCES project_customers(customer_id),
    product_id INT REFERENCES project_products(product_id),
    order_date DATE,
    quantity INT CHECK (quantity > 0),
    order_status VARCHAR(30),
    payment_method VARCHAR(30)
);



SELECT * FROM project_customers;

SELECT * FROM project_products;

SELECT * FROM project_orders;

SELECT COUNT(*) AS total_customers
FROM project_customers;

-- 5. Find total products

SELECT COUNT(*) AS total_products
FROM project_products;

-- 6. Find total orders

SELECT COUNT(*) AS total_orders
FROM project_orders;

-- 7. Find expensive products

SELECT *
FROM project_products
WHERE price > 250;

-- 8. Find available products

SELECT *
FROM project_products
WHERE availability = TRUE;

-- 9. Find Chennai customers

SELECT *
FROM project_customers
WHERE city = 'Chennai';

-- 10. Sort products by price

SELECT *
FROM project_products
ORDER BY price DESC;


-- 11. Customer and order details using INNER JOIN

SELECT
    c.customer_name,
    c.city,
    o.order_id,
    o.order_date,
    o.order_status
FROM project_customers c
INNER JOIN project_orders o
ON c.customer_id = o.customer_id;

-- 12. Product details with order information

SELECT
    o.order_id,
    p.product_name,
    p.category,
    o.quantity,
    p.price
FROM project_orders o
INNER JOIN project_products p
ON o.product_id = p.product_id;

-- 13. Calculate total order amount

SELECT
    o.order_id,
    p.product_name,
    o.quantity,
    p.price,
    o.quantity * p.price AS total_amount
FROM project_orders o
JOIN project_products p
ON o.product_id = p.product_id;

-- 14. Total revenue

SELECT
    SUM(o.quantity * p.price) AS total_revenue
FROM project_orders o
JOIN project_products p
ON o.product_id = p.product_id
WHERE o.order_status = 'Delivered';

-- 15. Total quantity sold for each product

SELECT
    p.product_name,
    SUM(o.quantity) AS total_quantity
FROM project_products p
JOIN project_orders o
ON p.product_id = o.product_id
GROUP BY p.product_name
ORDER BY total_quantity DESC;

-- 16. Count orders by status

SELECT
    order_status,
    COUNT(*) AS total_orders
FROM project_orders
GROUP BY order_status;

-- 17. Find customers who placed more than one order

SELECT
    c.customer_name,
    COUNT(o.order_id) AS order_count
FROM project_customers c
JOIN project_orders o
ON c.customer_id = o.customer_id
GROUP BY c.customer_name
HAVING COUNT(o.order_id) > 1;

-- 18. Find the most expensive product

SELECT *
FROM project_products
WHERE price = (
    SELECT MAX(price)
    FROM project_products
);

-- 19. Find products above average price

SELECT *
FROM project_products
WHERE price > (
    SELECT AVG(price)
    FROM project_products
);

-- 20. Find customers who never placed an order

SELECT c.*
FROM project_customers c
LEFT JOIN project_orders o
ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL;

-- 21. Revenue by product category

SELECT
    p.category,
    SUM(o.quantity * p.price) AS revenue
FROM project_products p
JOIN project_orders o
ON p.product_id = o.product_id
WHERE o.order_status = 'Delivered'
GROUP BY p.category
ORDER BY revenue DESC;

-- 22. Find the highest order amount

SELECT
    o.order_id,
    c.customer_name,
    p.product_name,
    o.quantity * p.price AS order_amount
FROM project_orders o
JOIN project_customers c
ON o.customer_id = c.customer_id
JOIN project_products p
ON o.product_id = p.product_id
ORDER BY order_amount DESC
LIMIT 1;

-- 23. Monthly order count

SELECT
    DATE_TRUNC('month', order_date) AS order_month,
    COUNT(*) AS total_orders
FROM project_orders
GROUP BY DATE_TRUNC('month', order_date)
ORDER BY order_month;

-- 24. Payment method analysis

SELECT
    payment_method,
    COUNT(*) AS total_orders
FROM project_orders
GROUP BY payment_method
ORDER BY total_orders DESC;


SELECT
    category,
    ROUND(AVG(price), 2) AS average_price
FROM project_products
GROUP BY category;


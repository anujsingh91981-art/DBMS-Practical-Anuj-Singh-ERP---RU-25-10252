-- ============================================================
-- Name            : Anuj Singh
-- Roll Number     : RU-25-10332
-- Unit Number     : 3
-- Question Number : 3.2
-- Practical Title : Retail Analytics Using Joins, Subqueries and Aggregates
-- Database        : PostgreSQL (run with psql)
-- ============================================================
DROP SCHEMA IF EXISTS q32 CASCADE;
CREATE SCHEMA q32;
SET search_path TO q32;
CREATE TABLE customer (customer_id INT PRIMARY KEY, name VARCHAR(50) NOT NULL, city VARCHAR(40));
CREATE TABLE product (product_id INT PRIMARY KEY, name VARCHAR(50) NOT NULL, category VARCHAR(30) NOT NULL, price NUMERIC(10,2) NOT NULL CHECK (price > 0));
CREATE TABLE orders (order_id INT PRIMARY KEY, customer_id INT NOT NULL REFERENCES customer, order_date DATE NOT NULL);
CREATE TABLE order_item (order_id INT REFERENCES orders, product_id INT REFERENCES product, quantity INT NOT NULL CHECK (quantity > 0), unit_price NUMERIC(10,2) NOT NULL, PRIMARY KEY (order_id, product_id));

INSERT INTO customer VALUES (1,'Ananya','Bhopal'),(2,'Rahul','Indore'),(3,'Farhan','Pune'),(4,'Priya','Delhi'),(5,'Karan','Jaipur');
INSERT INTO product VALUES (1,'Laptop','Electronics',50000),(2,'Mouse','Electronics',600),(3,'Office Chair','Furniture',4500),(4,'Desk','Furniture',7000),(5,'Notebook','Stationery',80),(6,'Printer','Electronics',9000);
INSERT INTO orders VALUES (101,1,'2026-09-05'),(102,2,'2026-09-18'),(103,1,'2026-10-02'),(104,3,'2026-10-20'),(105,4,'2026-11-11'),(106,2,'2026-11-25');
INSERT INTO order_item VALUES (101,1,1,50000),(101,2,2,600),(102,3,2,4500),(103,5,10,80),(104,4,1,7000),(104,3,1,4500),(105,2,3,600),(106,1,1,50000);

CREATE VIEW order_total AS SELECT order_id, SUM(quantity*unit_price) AS total FROM order_item GROUP BY order_id;

-- 1. Customer-wise order totals (includes customers with no orders)
SELECT c.name, COUNT(t.order_id) AS orders, COALESCE(SUM(t.total),0) AS total_spent
FROM customer c LEFT JOIN orders o USING (customer_id) LEFT JOIN order_total t USING (order_id)
GROUP BY c.customer_id, c.name ORDER BY total_spent DESC;

-- 2. Products never ordered (correlated subquery)
SELECT name FROM product p WHERE NOT EXISTS (SELECT 1 FROM order_item oi WHERE oi.product_id = p.product_id);

-- 3. Highest-value order (non-correlated subquery)
SELECT o.order_id, c.name, t.total FROM orders o JOIN customer c USING (customer_id) JOIN order_total t USING (order_id)
WHERE t.total = (SELECT MAX(total) FROM order_total);

-- 4. Monthly revenue
SELECT to_char(o.order_date,'YYYY-MM') AS month, SUM(t.total) AS revenue
FROM orders o INNER JOIN order_total t USING (order_id) GROUP BY 1 ORDER BY 1;

-- 5. Category-wise sales above 5000 (HAVING)
SELECT p.category, SUM(oi.quantity) AS units, SUM(oi.quantity*oi.unit_price) AS sales
FROM product p INNER JOIN order_item oi USING (product_id)
GROUP BY p.category HAVING SUM(oi.quantity*oi.unit_price) > 5000 ORDER BY sales DESC;

-- 6. Customers spending above average (average over customers who ordered)
SELECT c.name, SUM(t.total) AS spent
FROM customer c JOIN orders o USING (customer_id) JOIN order_total t USING (order_id)
GROUP BY c.customer_id, c.name
HAVING SUM(t.total) > (SELECT AVG(s) FROM (SELECT SUM(t2.total) AS s FROM orders o2 JOIN order_total t2 USING (order_id) GROUP BY o2.customer_id) x)
ORDER BY spent DESC;

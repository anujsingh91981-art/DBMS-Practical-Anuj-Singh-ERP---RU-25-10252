-- ============================================================
-- Name            : Anuj Singh
-- Roll Number     : RU-25-10332
-- Unit Number     : 4
-- Question Number : 4.2
-- Practical Title : Normalization Case Study: 1NF to BCNF
-- Database        : PostgreSQL (run with psql)
-- ============================================================
DROP SCHEMA IF EXISTS q42 CASCADE;
CREATE SCHEMA q42;
SET search_path TO q42;
-- Anomalies, FDs and proofs: see Unit_4_Q4_2_notes.md
-- 1NF: atomic values, one product per row
CREATE TABLE order_flat (
    order_id INT, order_date DATE, customer_id INT, customer_name TEXT, customer_city TEXT,
    product_id INT, product_name TEXT, unit_price NUMERIC(10,2), quantity INT,
    PRIMARY KEY (order_id, product_id)
);
INSERT INTO order_flat VALUES
(1,'2026-11-01',11,'Ananya','Bhopal',101,'Keyboard',900,1),
(1,'2026-11-01',11,'Ananya','Bhopal',102,'Mouse',500,2),
(2,'2026-11-05',12,'Rahul','Indore',101,'Keyboard',900,1),
(3,'2026-11-09',11,'Ananya','Bhopal',103,'Monitor',8000,1);

-- 2NF: remove partial dependencies
CREATE TABLE product_2nf AS SELECT DISTINCT product_id, product_name, unit_price FROM order_flat;
CREATE TABLE order_2nf AS SELECT DISTINCT order_id, order_date, customer_id, customer_name, customer_city FROM order_flat;
CREATE TABLE order_item_2nf AS SELECT order_id, product_id, quantity FROM order_flat;

-- 3NF / BCNF: remove the transitive dependency through customer_id
CREATE TABLE customer (customer_id INT PRIMARY KEY, customer_name TEXT NOT NULL, customer_city TEXT NOT NULL);
CREATE TABLE product (product_id INT PRIMARY KEY, product_name TEXT NOT NULL, unit_price NUMERIC(10,2) NOT NULL);
CREATE TABLE orders (order_id INT PRIMARY KEY, order_date DATE NOT NULL, customer_id INT NOT NULL REFERENCES customer);
CREATE TABLE order_item (order_id INT REFERENCES orders, product_id INT REFERENCES product, quantity INT NOT NULL CHECK (quantity > 0), PRIMARY KEY (order_id, product_id));
INSERT INTO customer SELECT DISTINCT customer_id, customer_name, customer_city FROM order_2nf;
INSERT INTO product SELECT * FROM product_2nf;
INSERT INTO orders SELECT order_id, order_date, customer_id FROM order_2nf;
INSERT INTO order_item SELECT * FROM order_item_2nf;

SELECT * FROM customer ORDER BY 1;
SELECT * FROM product ORDER BY 1;
SELECT * FROM orders ORDER BY 1;
SELECT * FROM order_item ORDER BY 1,2;

-- Lossless join check: both counts must be 0
CREATE VIEW rejoined AS
SELECT order_id, order_date, customer_id, customer_name, customer_city, product_id, product_name, unit_price, quantity
FROM order_item JOIN orders USING (order_id) JOIN customer USING (customer_id) JOIN product USING (product_id);
SELECT COUNT(*) AS missing_rows FROM (SELECT * FROM order_flat EXCEPT SELECT * FROM rejoined) a;
SELECT COUNT(*) AS extra_rows FROM (SELECT * FROM rejoined EXCEPT SELECT * FROM order_flat) b;

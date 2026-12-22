# 4.2 Normalization to BCNF

**Anuj Singh | RU-25-10332**

## Anomalies
- **Insertion:** a new product cannot be added until someone orders it.
- **Deletion:** deleting order 2 removes all details of customer Rahul.
- **Update:** changing Ananya's city needs several rows to be updated.

## Functional dependencies
- order_id → order_date, customer_id
- customer_id → customer_name, customer_city
- product_id → product_name, unit_price
- order_id, product_id → quantity

Candidate key: **(order_id, product_id)**

## Steps
- **1NF:** order_flat(<u>order_id, product_id</u>, ...), all values atomic.
- **2NF:** product(<u>product_id</u>, name, price), order(<u>order_id</u>, date, customer fields), order_item(<u>order_id, product_id</u>, quantity).
- **3NF:** move customer fields to customer(<u>customer_id</u>, name, city).
- **BCNF:** every determinant is a key of its table, so no further split is needed.

**Lossless join:** each split joins on a key of one side (product_id, order_id, customer_id). The EXCEPT checks in the script confirm it for the sample data.

**Dependency preservation:** all four dependencies can be enforced inside a single table.

*Assumption:* unit_price depends only on product_id. If price history matters, store the sale price in order_item.

#Cleaning: remove duplicates and test orders, fix city names, convert UTC to IST
USE zippto;
DROP TABLE IF EXISTS orders;

CREATE TABLE orders AS
WITH ranked AS (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY order_id, status ORDER BY row_no) AS rn
  FROM raw_orders)
SELECT order_id, customer_id, store_id, status, gmv, discount, delivery_fee,
       promised_minutes, delivered_minutes,
       CASE LOWER(TRIM(city))
            WHEN 'bombay' THEN 'Mumbai'       WHEN 'mumbai' THEN 'Mumbai'
            WHEN 'bangalore' THEN 'Bengaluru' WHEN 'blr' THEN 'Bengaluru'
            WHEN 'bengaluru' THEN 'Bengaluru' WHEN 'gurgaon' THEN 'Gurugram'
            WHEN 'gurugram' THEN 'Gurugram'   WHEN 'hyd' THEN 'Hyderabad'
            WHEN 'hyderabad' THEN 'Hyderabad' END AS city,
       DATE_ADD(CAST(REPLACE(REPLACE(created_at,'T',' '),'Z','') AS DATETIME),
                INTERVAL IF(source_system='legacy_pos',330,0) MINUTE) AS created_ist
FROM ranked
WHERE rn = 1 AND is_test = 0;

ALTER TABLE orders ADD INDEX (order_id), ADD INDEX (customer_id);
ALTER TABLE experiment_assignment ADD INDEX (customer_id);

SELECT COUNT(*), SUM(status='DELIVERED') FROM orders;   
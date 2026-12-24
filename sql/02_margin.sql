USE zippto;
DROP TABLE IF EXISTS d;

CREATE TABLE d AS
SELECT o.*,
       IF(HOUR(o.created_ist) < 4, 'night', 'day') AS period,
       0.22*(o.gmv - o.discount) + o.delivery_fee - r.rider_cost_per_order - 7 AS margin
FROM orders o
JOIN cost_rider_by_hour r ON r.hour = HOUR(o.created_ist)
WHERE o.status = 'DELIVERED' AND o.created_ist >= '2026-09-28';

ALTER TABLE d ADD INDEX (customer_id);

SELECT period, COUNT(*) AS orders, ROUND(AVG(margin),2) AS margin_before_store
FROM d GROUP BY period;
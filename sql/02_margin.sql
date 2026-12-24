USE zippto;
DROP TABLE IF EXISTS d;

-- Margin table: delivered orders since launch
CREATE TABLE d AS
SELECT o.*,
       IF(HOUR(o.created_ist) < 4, 'night', 'day') AS period,
       0.22*(o.gmv - o.discount) + o.delivery_fee - r.rider_cost_per_order - 7 AS margin
FROM orders o
JOIN cost_rider_by_hour r ON r.hour = HOUR(o.created_ist)
WHERE o.status = 'DELIVERED' AND o.created_ist >= '2026-09-28';

ALTER TABLE d ADD INDEX (customer_id);

-- Margin build-up, day vs night
SELECT period, ROUND(AVG(gmv),2) AS gmv, ROUND(AVG(discount),2) AS discount,
       ROUND(AVG(0.22*(gmv-discount)),2) AS goods_margin,
       ROUND(AVG(delivery_fee),2) AS fee, ROUND(AVG(r.rider_cost_per_order),2) AS rider
FROM d JOIN cost_rider_by_hour r ON r.hour = HOUR(d.created_ist)
GROUP BY period;

-- Margin per order by hour band and city
SELECT CASE WHEN HOUR(created_ist) < 4 THEN 'Night' WHEN HOUR(created_ist) < 12 THEN 'Morning'
            WHEN HOUR(created_ist) < 17 THEN 'Afternoon' ELSE 'Evening' END AS hour_band,
       d.city,
       ROUND((SUM(margin) - IF(MAX(period)='night',
             MAX(s.n) * (SELECT COUNT(DISTINCT DATE(created_ist)) FROM d) * 2300, 0))
             / COUNT(*), 2) AS margin_per_order
FROM d JOIN (SELECT city, SUM(night_enabled) AS n FROM stores GROUP BY city) s ON s.city = d.city
GROUP BY hour_band, d.city
ORDER BY hour_band, d.city;
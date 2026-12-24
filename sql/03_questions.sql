USE zippto;

#Q1: delivered orders
SELECT COUNT(*) AS delivered FROM orders WHERE status = 'DELIVERED';

#Q2: net GMV by city (GMV minus refunds)
WITH ref AS (
  SELECT REPLACE(order_id,'-R','') AS order_id, SUM(gmv) AS refund
  FROM orders WHERE status = 'REFUNDED'
  GROUP BY 1)
SELECT city, ROUND(SUM(gmv + COALESCE(refund,0))) AS net_gmv
FROM d LEFT JOIN ref USING (order_id)
GROUP BY city
ORDER BY net_gmv DESC;

#Q3: night orders %
SELECT ROUND(AVG(period = 'night')*100, 2) AS night_pct FROM d;

#Q4 & Q5: average order value and on-time %
SELECT period,
       ROUND(AVG(gmv), 2) AS aov,
       ROUND(AVG(COALESCE(delivered_minutes <= promised_minutes, 0))*100, 2) AS on_time_pct
FROM d
GROUP BY period;

#Q6: margin per order, night store cost included
SELECT period,
       ROUND((SUM(margin) - IF(period = 'night',
              (SELECT SUM(night_enabled) FROM stores)
              * (SELECT COUNT(DISTINCT DATE(created_ist)) FROM d)
              * 2300, 0)) / COUNT(*), 2) AS margin_per_order
FROM d
GROUP BY period;

#Q7: night margin per order by city (worst first)
SELECT d.city,
       ROUND((SUM(d.margin) - MAX(s.night_stores)
              * (SELECT COUNT(DISTINCT DATE(created_ist)) FROM d)
              * 2300) / COUNT(*), 2) AS margin_per_order
FROM d
JOIN (SELECT city, SUM(night_enabled) AS night_stores
      FROM stores GROUP BY city) s ON s.city = d.city
WHERE d.period = 'night'
GROUP BY d.city
ORDER BY margin_per_order;

#Q8: night repeat rate
SELECT ROUND(AVG(n >= 2)*100, 2) AS repeat_pct
FROM (SELECT customer_id, COUNT(*) AS n
      FROM d WHERE period = 'night'
      GROUP BY customer_id) k;

-- Q9: refund rate
WITH ref AS (
  SELECT REPLACE(order_id,'-R','') AS order_id, SUM(gmv) AS refund
  FROM orders WHERE status = 'REFUNDED'
  GROUP BY 1)
SELECT period,
       ROUND(-SUM(COALESCE(refund,0)) / SUM(gmv)*100, 2) AS refund_pct
FROM d LEFT JOIN ref USING (order_id)
GROUP BY period;

#Q10: duplicate rows removed
SELECT COUNT(*) - COUNT(DISTINCT order_id, status) AS duplicates FROM raw_orders;

#Q11: raw rows stamped in UTC
SELECT SUM(created_at LIKE '%Z') AS utc_rows FROM raw_orders;

#Q12: night orders per assigned user, and lift %
WITH g AS (
  SELECT e.experiment_group AS grp,
         COUNT(d.order_id) / COUNT(DISTINCT e.customer_id) AS per_user
  FROM experiment_assignment e
  LEFT JOIN d ON d.customer_id = e.customer_id AND d.period = 'night'
  GROUP BY e.experiment_group)
SELECT ROUND(f.per_user, 4) AS free_delivery,
       ROUND(c.per_user, 4) AS control_group,
       ROUND((f.per_user / c.per_user - 1)*100, 2) AS lift_pct
FROM g f JOIN g c ON f.grp = 'free_delivery' AND c.grp = 'control';
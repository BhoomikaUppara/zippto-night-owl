# Zippto Night Owl: Report

Author: Uppara Bhoomika

## CFO memo

**Decision:** Do not continue night delivery in its current form. End the free-delivery offer, keep nights in Bengaluru and Mumbai as a monitored trial, and stop nights in Gurugram and Hyderabad.

**Evidence**
1. Night orders lose ₹21.52 each, while day orders earn ₹97.17 (since 28 Sep 2026).
2. The loss is uneven: Bengaluru -₹1.77 and Mumbai -₹9.41, against Gurugram -₹50.65 and Hyderabad -₹52.14.
3. Free delivery raised night orders per user by 14.85% overall, but the lift fell from 36.6% in week 1 to about 0% in week 8, and margin per assigned user (before store cost) fell by ₹12.48.

**Estimate without free delivery**(control-group behaviour applied to all users; estimated by me using MySQL, with AI assistance for the calculation approach): Bengaluru about +₹8, Mumbai about -₹1, Gurugram about -₹46, and Hyderabad about -₹43 per night order.

**Risks**
- This is an estimate, not a tested result. Mumbai is only near break-even.
- Stopping nights in two cities may lose customers and some of their day orders. I have not measured this.
- Eight weeks is a short period. Review Bengaluru and Mumbai again after 4 weeks, and stop if the margin is still negative.

## 1. Data quality

| Issue | Rows affected | Fix |
|---|---|---|
| Duplicate rows (same order_id and status) | 3,702 | Removed: 340,249 to 336,547 |
| Test orders | 900 | Removed: 336,547 to 335,647 |
| City spelling variants (raw rows) | 102,359 | Mapped to 4 city names |
| UTC timestamps mixed with IST (raw rows) | 102,224 | Added 5:30 to legacy_pos rows |
| Refunds stored as negative rows (after cleaning) | 10,005 | Linked to the original order by id |

After cleaning: 316,981 delivered orders.

## 2. Unit economics (average per delivered order since launch, ₹)

| Item | Day | Night |
|---|---|---|
| GMV | 575.30 | 475.08 |
| Discount | 11.73 | 10.84 |
| GMV after discount | 563.57 | 464.24 |
| 22% goods margin | 123.99 | 102.13 |
| Delivery fee | 15.00 | 11.58 |
| Rider | 34.81 | 58.00 |
| Packaging | 7.00 | 7.00 |
| Night store | 0.00 | 70.23 |
| Contribution | 97.17 | -21.52 |

Refunds are reported separately and not deducted here (assumption). SQL: [sql/02_margin.sql](../sql/02_margin.sql).

### Contribution per order by hour band and city (₹)

| Hour band | Bengaluru | Gurugram | Hyderabad | Mumbai |
|---|---|---|---|---|
| Night (12-4 AM) | -1.77 | -50.65 | -52.14 | -9.41 |
| Morning | 97.70 | 98.12 | 96.94 | 97.62 |
| Afternoon | 99.50 | 99.33 | 98.11 | 98.39 |
| Evening | 95.38 | 96.50 | 96.69 | 96.29 |

**Night orders are not margin-positive.**

## 3. The 12 questions

MySQL queries (full file: [sql/03_questions.sql](../sql/03_questions.sql)). `orders` = cleaned orders, `d` = delivered orders since launch, `ref` = refunds summed by original order_id, `s` = night stores per city (n), `nights` = number of nights since launch.

| Q | Answer | Query |
|---|---|---|
| 1 | 316,981 delivered orders | `SELECT COUNT(*) FROM orders WHERE status='DELIVERED'` |
| 2 | Net GMV: Bengaluru ₹3,21,23,772; Mumbai ₹2,91,64,027; Gurugram ₹1,70,17,373; Hyderabad ₹1,68,15,853 | `SELECT city, SUM(gmv+COALESCE(refund,0)) FROM d LEFT JOIN ref USING (order_id) GROUP BY city ORDER BY 2 DESC` |
| 3 | 16.89% night orders | `SELECT AVG(period='night')*100 FROM d` |
| 4 | AOV: night ₹475.08, day ₹575.30 | `SELECT period, AVG(gmv) FROM d GROUP BY period` |
| 5 | On-time: night 80.31%, day 66.58% | `SELECT period, AVG(COALESCE(delivered_minutes<=promised_minutes,0))*100 FROM d GROUP BY period` |
| 6 | Margin per order: night -₹21.52, day ₹97.17 | `SELECT period, (SUM(margin)-IF(period='night',(SELECT SUM(night_enabled) FROM stores)*nights*2300,0))/COUNT(*) FROM d GROUP BY period` |
| 7 | Hyderabad (-₹52.14) | `SELECT d.city, (SUM(margin)-MAX(s.n)*nights*2300)/COUNT(*) FROM d JOIN s USING (city) WHERE period='night' GROUP BY d.city ORDER BY 2` |
| 8 | 85.72% repeat | `SELECT AVG(c>=2)*100 FROM (SELECT customer_id, COUNT(*) c FROM d WHERE period='night' GROUP BY 1) k` |
| 9 | Refund rate: night 2.72%, day 1.81% | `SELECT period, -SUM(COALESCE(refund,0))/SUM(gmv)*100 FROM d LEFT JOIN ref USING (order_id) GROUP BY period` |
| 10 | 3,702 duplicates | `SELECT COUNT(*)-COUNT(DISTINCT order_id,status) FROM raw_orders` |
| 11 | 102,224 UTC rows | `SELECT SUM(created_at LIKE '%Z') FROM raw_orders` |
| 12 | Free 0.7467, control 0.6501, lift 14.85% | `SELECT experiment_group, COUNT(d.order_id)/COUNT(DISTINCT e.customer_id) FROM experiment_assignment e LEFT JOIN d ON d.customer_id=e.customer_id AND d.period='night' GROUP BY 1` |

## 4. Experiment readout

Randomisation: 21,098 free delivery and 20,902 control (chi-square p = 0.339), a fair split.

| Metric (free minus control) | Difference | 95% CI | p |
|---|---|---|---|
| Conversion (share with a night order) | +0.0035 | -0.0043 to 0.0114 | 0.377 |
| Night orders per user | +0.0966 | 0.067 to 0.126 | <0.001 |
| AOV, ₹ (per ordering user) | -0.45 | -6.45 to 5.56 | 0.885 |
| Margin per user before store cost, ₹ | -12.48 | -14.16 to -10.80 | <0.001 |

Novelty effect: weekly lift in orders was 36.6, 27.2, 12.0, 14.4, 10.2, 12.5, 7.5 and 0.0% (weeks 1 to 8).

Pre-launch check: day orders per user in the 8 weeks before launch were 3.408 (free delivery) and 3.414 (control), p = 0.826. I found no significant difference between the groups before the offer.

## Bonus: do night users order more during the day?

Day orders per user, 8 weeks before and after launch: night users 3.454 to 3.439, other users 3.399 to 3.437. Night users were not randomly chosen, so the fairer test is the experiment: free delivery minus control = +0.033 day orders per user (p = 0.275), not significant. I found no evidence that night delivery builds a day-time habit.

## 5. AI judgment

**Where AI helped:**  I wrote the Python, SQL and Streamlit code with the help of Claude (AI assistant). Whenever I encountered errors or difficulties while writing the code, I used AI to understand the errors, identify issues and get suggestions for corrections. I also used AI for ideas and guidance while planning the analysis and preparing this report. I reviewed and tested the code and made the final decisions myself.

**What I did:** I executed the Python code and SQL queries myself, checked the outputs and compared the results to ensure they were correct. I also verified that the dashboard displayed the expected results.

**Why SQL as well:** I initially performed the analysis using Python and then repeated the data cleaning, margin calculations and 12 business questions using MySQL to cross-check the results. I used Python for statistical analysis and dashboard development.

**One place AI was wrong:** The initial dashboard chart suggested by AI did not display the negative night margin bar correctly. I identified the issue while checking the dashboard screenshot and corrected the chart using Altair.

**My judgment:** AI was used as a supporting tool for coding assistance, ideas and error correction. I did not blindly accept its suggestions. I tested the code, verified the outputs and made the final decisions myself.

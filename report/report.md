# Zippto Night Owl: Report

Author: Uppara Bhoomika

## CFO memo

**Decision:** Do not continue night delivery in its current form. End the free-delivery offer, keep nights in Bengaluru and Mumbai as a monitored trial, and stop nights in Gurugram and Hyderabad.

**Evidence**
1. Night orders lose ₹21.52 each, while day orders earn ₹97.17 (since 28 Sep 2026).
2. The loss is uneven: Bengaluru -₹1.77 and Mumbai -₹9.41, against Gurugram -₹50.65 and Hyderabad -₹52.14.
3. Free delivery raised night orders per user by 14.85% overall, but the lift fell from 36.6% in week 1 to about 0% in week 8, and margin per assigned user (before store cost) fell by ₹12.48.

**Estimate without free delivery** (control-group behaviour applied to all users): Bengaluru about +₹8, Mumbai about -₹1, Gurugram about -₹46, Hyderabad about -₹43 per night order.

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

Refunds are reported separately and not deducted here (assumption).

### Contribution per order by hour band and city (₹)

| Hour band | Bengaluru | Gurugram | Hyderabad | Mumbai |
|---|---|---|---|---|
| Night (12-4 AM) | -1.77 | -50.65 | -52.14 | -9.41 |
| Morning | 97.70 | 98.12 | 96.94 | 97.62 |
| Afternoon | 99.50 | 99.33 | 98.11 | 98.39 |
| Evening | 95.38 | 96.50 | 96.69 | 96.29 |

**Night orders are not margin-positive.**

## 3. The 12 questions

Full code: [notebooks/02_cleaning.ipynb](../notebooks/02_cleaning.ipynb). `d` = delivered orders since launch, `night` = night rows of `d`, `x` = `d` with refunds joined.

| Q | Answer | Query |
|---|---|---|
| 1 | 316,981 | `(o.status=="DELIVERED").sum()` |
| 2 | Bengaluru ₹3,21,23,772; Mumbai ₹2,91,64,027; Gurugram ₹1,70,17,373; Hyderabad ₹1,68,15,853 | `x.groupby("city").net_gmv.sum()` |
| 3 | 16.89% | `(d.period=="night").mean()*100` |
| 4 | Night ₹475.08, day ₹575.30 | `d.groupby("period").gmv.mean()` |
| 5 | Night 80.31%, day 66.58% | `on_time.groupby(d.period).mean()*100` |
| 6 | Night -₹21.52, day ₹97.17 | `s.per_order` |
| 7 | Hyderabad (-₹52.14) | `(c["sum"]-city_cost)/c["count"]` |
| 8 | 85.72% | `(k>=2).mean()*100` |
| 9 | Night 2.72%, day 1.81% | `-t9.refund/t9.gmv*100` |
| 10 | 3,702 | `len(raw)-len(raw.drop_duplicates(subset=["order_id","status"]))` |
| 11 | 102,224 | `raw.created_at.str.endswith("Z").sum()` |
| 12 | Free 0.7467, control 0.6501, lift 14.85% | `orders/e.experiment_group.value_counts()` |

## 4. Experiment readout

Randomisation: 21,098 free delivery and 20,902 control (chi-square p = 0.339), a fair split.

| Metric (free minus control) | Difference | 95% CI | p |
|---|---|---|---|
| Conversion (share with a night order) | +0.0035 | -0.0043 to 0.0114 | 0.377 |
| Night orders per user | +0.0966 | 0.067 to 0.126 | <0.001 |
| AOV, ₹ (per ordering user) | -0.45 | -6.45 to 5.56 | 0.885 |
| Margin per user before store cost, ₹ | -12.48 | -14.16 to -10.80 | <0.001 |

Novelty effect: weekly lift in orders was 36.6, 27.2, 12.0, 14.4, 10.2, 12.5, 7.5 and 0.0% (weeks 1 to 8).

## Bonus: do night users order more during the day?

Day orders per user, 8 weeks before and after launch: night users 3.454 to 3.439, other users 3.399 to 3.437. Night users were not randomly chosen, so the fairer test is the experiment: free delivery minus control = +0.033 day orders per user (p = 0.275), not significant. I found no evidence that night delivery builds a day-time habit.

## 5. AI judgment

**Where AI helped:** I used Claude (an AI assistant) to plan the steps, run the dataset first, write the Python and Streamlit code, propose the decision options and draft this report. I chose the option.

**How I checked it:** I ran each notebook cell myself and compared the outputs with the values the AI expected, and checked that the dashboard night margin (-₹21.52) matches the notebook.

**One place AI was wrong:** the first dashboard chart code from the AI did not show the night bar, because the negative value was cut off. It was found while checking a screenshot of my dashboard, and the chart was changed to Altair.
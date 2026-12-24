# Zippto Night Owl

**Are late-night (12-4 AM) grocery orders making or losing money?**

**Answer:** losing. Night orders lose ₹21.52 each, while day orders earn ₹97.17.

- **Live dashboard:** https://zippto-night-owl-bhoomika.streamlit.app/
- **Report and CFO memo:** [report/report.md](report/report.md)
- **SQL (MySQL):** [sql/](sql/) for cleaning, margin and the 12 questions
- **Python notebook:** [notebooks/02_cleaning.ipynb](notebooks/02_cleaning.ipynb) for statistics and dashboard data

## Key findings
- Hyderabad (-₹52.14) and Gurugram (-₹50.65) lose the most per night order.
- Free delivery raised night orders by 14.85%, but the lift faded to about 0% by week 8.
- No evidence that night delivery builds a day-time ordering habit.

## Recommendation
End free delivery, trial nights only in Bengaluru and Mumbai, and stop them in Gurugram and Hyderabad.

## Tools
MySQL, Python, pandas, SciPy, Streamlit, Altair. AI assistance is described in the report.

## Run it
1. Download the competition dataset into `data/`.
2. Create a MySQL database named `zippto`, then run `notebooks/03_sql_analysis.ipynb` to load the data.
3. Run the files in `sql/` in order (01, 02, 03).
4. For statistics, run `notebooks/02_cleaning.ipynb`.
5. `streamlit run dashboard/app.py`
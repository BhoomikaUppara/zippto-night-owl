# Zippto Night Owl

**Are late-night (12-4 AM) grocery orders making or losing money?**

**Answer:** losing. Night orders lose ₹21.52 each, while day orders earn ₹97.17.

- **Live dashboard:** https://zippto-night-owl-bhoomika.streamlit.app/
- **Report and CFO memo:** [report/report.md](report/report.md)
- **Analysis code:** [notebooks/02_cleaning.ipynb](notebooks/02_cleaning.ipynb)

## Key findings
- Hyderabad (-₹52.14) and Gurugram (-₹50.65) lose the most per night order.
- Free delivery raised night orders by 14.85%, but the lift faded to about 0% by week 8.
- No evidence that night delivery builds a day-time ordering habit.

## Recommendation
End free delivery, trial nights only in Bengaluru and Mumbai, and stop them in Gurugram and Hyderabad.

## Tools
Python, pandas, SciPy, Streamlit, Altair. AI assistance is described in the report.

## Run it
1. Download the competition dataset into `data/`.
2. Run the notebook from top to bottom.
3. `streamlit run dashboard/app.py`
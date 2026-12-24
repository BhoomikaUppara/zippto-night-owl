import pandas as pd
import streamlit as st

st.set_page_config(page_title="Zippto Night Owl", layout="wide")
st.title("Zippto Night Owl Dashboard")
st.caption("Delivered orders since night launch (28 Sep 2026). Night margin includes night store cost.")

@st.cache_data
def load():
    return pd.read_csv("dashboard/dashboard_data.csv.gz")

df = load()

# filters
st.sidebar.header("Filters")
for col, label in [("city", "City"), ("hour_band", "Hour band"), ("week", "Week"), ("experiment_group", "Experiment group")]:
    chosen = st.sidebar.multiselect(label, sorted(df[col].unique()))
    if chosen:
        df = df[df[col].isin(chosen)]

if df.empty:
    st.warning("No orders for these filters.")
    st.stop()

# KPI cards
per_customer = df.groupby("customer_id").size()
a, b, c = st.columns(3)
a.metric("Orders", f"{len(df):,}")
b.metric("GMV", f"₹{df.gmv.sum()/1e7:.2f} Cr")
c.metric("AOV", f"₹{df.gmv.mean():.2f}")
a, b, c = st.columns(3)
a.metric("Margin per order", f"₹{df.margin.mean():.2f}")
b.metric("Repeat rate", f"{(per_customer >= 2).mean()*100:.2f}%")
c.metric("On-time", f"{df.on_time.mean()*100:.2f}%")

# charts
left, right = st.columns(2)
left.subheader("Margin per order by hour band")
left.bar_chart(df.groupby("hour_band").margin.mean())
right.subheader("Margin per order by city")
right.bar_chart(df.groupby("city").margin.mean())
left.subheader("Weekly orders")
left.line_chart(df.groupby("week").size())
right.subheader("Weekly margin per order")
right.line_chart(df.groupby("week").margin.mean())

# drill down
st.subheader("Drill-down: city to store")
city = st.selectbox("Select a city", sorted(df.city.unique()))
table = df[df.city == city].groupby(["store_id", "period"]).agg(
    orders=("gmv", "size"), aov=("gmv", "mean"),
    margin_per_order=("margin", "mean"), on_time_pct=("on_time", "mean"))
table["on_time_pct"] *= 100
st.dataframe(table.round(2))
from pathlib import Path

import pandas as pd
import plotly.express as px
import streamlit as st

st.set_page_config(page_title="PayShield Dashboard", page_icon="🛡️", layout="wide")
DATA = Path(__file__).parent / "data"

st.markdown("""<style>
.block-container {padding-top: 2.5rem;}
.hero, .card {color: white; border-radius: 16px; padding: 18px 22px; margin-bottom: 14px;}
.hero {background: linear-gradient(120deg, #0f172a, #1d4ed8);}
.card {box-shadow: 0 6px 18px rgba(0,0,0,.15);}
.card small {opacity: .85;} .card b {display: block; font-size: 1.8rem;}
</style>
<div class="hero"><h2 style="color:white;margin:0">🛡️ PayShield Fraud Analytics</h2>
Digital payment risk monitoring (synthetic data)</div>""", unsafe_allow_html=True)

@st.cache_data
def load():
    df = (pd.read_csv(DATA / "transactions.csv", parse_dates=["txn_time"])
          .merge(pd.read_csv(DATA / "customers.csv"), on="customer_id")
          .merge(pd.read_csv(DATA / "merchants.csv"), on="merchant_id"))
    df["hour"] = df["txn_time"].dt.hour
    df["month"] = df["txn_time"].dt.strftime("%Y-%m")
    return df

df = load()
st.sidebar.header("🔎 Filters")
for col in ["month", "state", "channel", "category"]:
    chosen = st.sidebar.multiselect(col.title(), sorted(df[col].unique()))
    if chosen:
        df = df[df[col].isin(chosen)]
if df.empty:
    st.warning("No transactions match these filters.")
    st.stop()

fraud = df[df["is_fraud"] == 1]
cards = [("Total Transactions", f"{len(df):,}", "#2563eb"),
         ("Fraud Cases", f"{len(fraud):,}", "#dc2626"),
         ("Fraud Rate", f"{df['is_fraud'].mean():.2%}", "#d97706"),
         ("Fraud Amount", f"₹{fraud['amount'].sum():,.0f}", "#7c3aed")]
for box, (label, value, color) in zip(st.columns(4), cards):
    box.markdown(f'<div class="card" style="background:{color}"><small>{label}</small>'
                 f'<b>{value}</b></div>', unsafe_allow_html=True)

def summary(col):
    return df.groupby(col, as_index=False).agg(
        rate=("is_fraud", "mean"), cases=("is_fraud", "sum"))

def bar(box, col, title):
    fig = px.bar(summary(col), x=col, y="rate", color="rate", title=title,
                 color_continuous_scale="Reds", hover_data=["cases"],
                 labels={"rate": "Fraud rate", col: col.title()})
    fig.update_layout(yaxis_tickformat=".1%", coloraxis_showscale=False)
    box.plotly_chart(fig)

overview, risk, records = st.tabs(["📈 Overview", "⚠️ Risk", "📋 Records"])
with overview:
    fig = px.area(summary("month"), x="month", y="cases", markers=True,
                  title="Monthly fraud cases")
    fig.update_xaxes(type="category")
    st.plotly_chart(fig)
    left, right = st.columns(2)
    bar(left, "hour", "Fraud rate by hour")
    bar(right, "category", "Fraud rate by category")
with risk:
    left, right = st.columns(2)
    if len(fraud):
        left.plotly_chart(px.pie(fraud, names="channel", hole=.55,
                                 title="Fraud cases by channel"))
    bar(right, "state", "Fraud rate by state")
    st.subheader("Top 10 customers by fraud amount")
    st.dataframe(fraud.groupby("customer_id")["amount"].sum().nlargest(10)
                 .reset_index(), hide_index=True)
with records:
    cols = ["transaction_id", "txn_time", "customer_id", "merchant_name",
            "state", "channel", "amount"]
    st.dataframe(fraud[cols], hide_index=True)
    st.download_button("⬇️ Download fraud records", fraud[cols].to_csv(index=False),
                       "fraud_records.csv", "text/csv")
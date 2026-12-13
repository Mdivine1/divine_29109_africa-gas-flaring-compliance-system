# innovation/app.py
# Name: Divine Mahoro | ID: 29109 | Group: Thursday Group D
# Project: Africa Gas Flaring Compliance System
# Run: streamlit run innovation/app.py
import streamlit as st, oracledb, pandas as pd
st.set_page_config(page_title="Gas Flaring Compliance", layout="wide")
st.title("Africa Gas Flaring Compliance — Live Dashboard")
st.caption("PDB: thu_d_29109_divine_flare_db | Data: World Bank GFMR 2012-2025")

# Connection - user enters password, never hardcoded
user = st.sidebar.text_input("DB User", "divine_admin")
pwd = st.sidebar.text_input("Password", type="password")
dsn = st.sidebar.text_input("DSN", "localhost:1521/thu_d_29109_divine_flare_db")
if st.sidebar.button("Connect"):
    conn = oracledb.connect(user=user, password=pwd, dsn=dsn)
    # KPI: Total 2024 - must match Link 3 ~151 bcm global, and Nigeria/Algeria/Libya subset
    df = pd.read_sql("SELECT SUM(volume_bcm) AS total_2024 FROM SATELLITE_VOLUME WHERE year_val=2024", conn)
    st.metric("Total Flaring 2024 (BCM)", round(float(df.iloc[0,0]),2))
    # Trend: uses vw_country_year_total
    trend = pd.read_sql("SELECT * FROM vw_country_year_total WHERE country_name IN ('Nigeria','Algeria','Libya') ORDER BY year_val", conn)
    st.line_chart(trend, x="YEAR_VAL", y="TOTAL_BCM", color="COUNTRY_NAME")
    # Violations
    viol = pd.read_sql("SELECT * FROM vw_violation_public", conn)
    st.dataframe(viol)
    # Call PL/SQL function live: CO2 for Nigeria 2024
    cur = conn.cursor()
    co2 = cur.callfunc("fn_calc_co2", float, [10, 2024])  # demo: 10 BCM -> 25.8
    st.write(f"Demo: fn_calc_co2(10, 2024) = {co2} MtCO2e — calculated in DB, not in Python")
    # Try insert button - will be DENIED on weekday by trigger, proving dashboard cannot bypass rules
    if st.button("Test: Try INSERT on SATELLITE_VOLUME (should be denied on weekday)"):
        try:
            cur.execute("INSERT INTO SATELLITE_VOLUME VALUES ('m_1', 2024, 1)")
            st.success("Allowed - today is weekend")
        except Exception as e:
            st.error(f"DENIED by trigger: {e}")
    conn.close()
    
    

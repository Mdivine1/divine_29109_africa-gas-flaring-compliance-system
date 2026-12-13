# Innovation — Live Flaring Dashboard

**Name:** Divine Mahoro | **Student ID:** 29109 | **Group:** Thursday Group D
**Project:** Africa Gas Flaring Compliance System
**PDB:** `thu_d_29109_divine_flare_db` | **Admin:** `divine_admin`

## Tool
Python 3.11 + Streamlit 1.35 + oracledb (thin mode)

## What It Does
KPIs (Total BCM 2024, CO2, Lost Revenue, Violations), trend by country, top operators, compliance score. All from live PDB.

- Reads `vw_country_year_total` for trend
- Reads `vw_violation_public` for violations
- Calls `fn_calc_co2` + `fn_compliance_score` live in the database, not in Python

## How To Connect
Edit `.env` with DSN, NEVER commit password. Use placeholders `<your_password>`.

Create a file named `.env` in the `innovation/` folder with this inside:

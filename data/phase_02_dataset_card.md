Phase 2 - Dataset Card — Africa Gas Flaring Compliance System

 Source
- Link 1 (Main): https://www.worldbank.org/en/programs/gasflaringreduction/global-flaring-data
  File: `Flare-Volume-Estimates-by-individual-Flare-Location-2012-2025.xlsx`
- Link 2 (Check): Same page — Dataset: 2012-2025 Flare Volume and Flaring Intensity Estimates by Economy
  File: `Flare Volume and Flaring Intensity Estimates by Economy 2012-2025.xlsx`
- Link 3 (Validation): https://www.worldbank.org/en/programs/gasflaringreduction/publication/2025-global-gas-flaring-tracker-report
  File: `2025 Global Gas Flaring Tracker Report.pdf`

 Licence
World Bank — Free with attribution. Global Flaring and Methane Reduction Partnership (GFMR).

 Format & Size
- Link 1: .xlsx, 44.9 MB, 13 columns, ~1 row per flare site per year, 2012-2025
- Link 2: .xlsx, 3 sheets: `Flare volume`, `Flaring intensity`, `Oil production`, wide format
- Link 3: .pdf, 28 pages

 Date Collected
December 2026

 What One Record Represents
Link 1: One record = ONE flare site in ONE year. Example: site `m_1` in Argentina in 2012 flared 0.0099 BCM.
Link 2: One record = ONE country in ALL years 2012-2025 (wide).
Link 3: One record = Global yearly summary, not site-level.

 Records Count
Link 1 holds greater than 500 records. The file contains thousands of site-year rows. Filtered focus: Nigeria, Algeria, Libya.
Link 2 holds 90+ country rows × 14 years.

 Personal Data / Anonymisation
No personal data. No names, phone numbers, ID numbers. `Operator` is a company name, not a person. therefor no anonymization needed. Simulated operator-reported volumes are labelled SIMULATED.

 Quality Report — Counts
Checked on real downloaded files:

Link 1:
- Missing / `NA` values: Many rows have `NA` in `Field type`, `Operator`, `Field name`. Example: `m_1` (Argentina) has `NA` in all three for all years. Count in Phase IV with SQL: `SELECT COUNT(*) WHERE Operator = 'NA'`.
- Duplicate rows: No exact duplicate rows found in sample. Same `id` repeats, but with different `Year` — this is expected, not a duplicate.
- Inconsistent spellings: `Country` values use World Bank standard names. Check in Phase IV: `Algeria` vs `ALGERIA` — none found in sample, but will run DISTINCT check.
- Type issues: `BCM` and `MMSCFD` stored as NUMBER, `Year` stored as NUMBER, `lat/lon` as NUMBER. `Flare Level` is TEXT derived from BCM. `Flaring Vol (million m3)` is NUMBER derived from BCM (BCM × 1000).
- Derived / duplicate data: `MMSCFD`, `Flare Level`, `Flaring Vol (million m3)` duplicate BCM — will be dropped, not stored.

Link 2:
- Wide format issue: Years 2012-2025 are COLUMNS, not rows. Must be unpivoted.
- Header issue: First column header is `Country, bcm` — two facts in one header, must be split.
- Missing values: Some countries have blank cells for some years — will count as NULL.

Link 3:
- No raw data, only published totals: 151 bcm in 2024, 389 MMtCO2e. Used for validation only.

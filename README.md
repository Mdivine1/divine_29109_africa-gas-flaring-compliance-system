# Africa Gas Flaring Compliance System
**Name:** Divine Mahoro | **Student ID:** 29109 | **Group:** Thursday Group D
**PDB:** `thu_d_29109_divine_flare_db` | **Admin:** `divine_admin`

## Problem and Objectives
**Problem:** In Nigeria, Algeria and Libya, operators report less gas flaring than satellites see. Regulators cannot easily prove under-reporting, calculate CO2, lost revenue, or apply penalties. World Bank data shows 151 bcm flared globally in 2024, 389 MMtCO2e emitted.
**Main Objective:** Build an Oracle system that reconciles satellite vs operator volumes, flags violations, calculates CO2 + lost revenue + penalties, and audits every change.
**Specific Objectives:** (1) Design 3NF database, (2) Load real GFMR data, (3) Build PL/SQL reconciliation, (4) Enforce weekday/holiday rule + audit, (5) Build live dashboard innovation.

## Data Source
- Link: https://www.worldbank.org/en/programs/gasflaringreduction/global-flaring-data
- Licence: World Bank GFMR, free with attribution
- Size: 44.9 MB, 13 columns, 2012-2025, thousands of site-year rows
- Full card: [data/dataset_card.md](data/dataset_card.md)

## Business Process
Tool: draw.io swimlane. Diagram: [docs/business_process/](docs/business_process/)
Flow: Satellite measures -> Operator reports -> System reconciles -> If diff >10% or no permit -> Violation -> Penalty -> Regulator reviews -> Audit logged.

## Database Design
ERD: ![ERD](docs/design/erd.png)
Dictionary: [docs/design/data_dictionary.md](docs/design/data_dictionary.md)
12 tables, 3NF. Main: COUNTRY, OPERATOR, OIL_FIELD, FLARE_SITE, SATELLITE_VOLUME, REPORTED_VOLUME, VIOLATION, PENALTY_RULE, FLARING_PERMIT, EMISSION_FACTOR, GAS_PRICE, AUDIT_LOG + HOLIDAYS + AUDIT_ACCESS (Phase VI).

## How To Run (in order)
1. `database/setup/01_create_pdb.sql` -> 05_verify.sql — Create PDB thu_d_29109_divine_flare_db
2. `database/ddl/01_create_tables.sql` -> 04_views.sql — Tables, indexes, views
3. `database/dml/05_staging_load.sql` -> 07_load_tables.sql — Staging, clean, load
4. `plsql/functions/` -> `plsql/procedures/` -> `plsql/packages/` -> `plsql/triggers/` — PL/SQL
5. `database/tests/` + `tests/` — Constraint, cascade, validation tests
6. `innovation/` — Run dashboard: `streamlit run app.py`

## PL/SQL, Triggers and Security
- Procedures: prc_reconcile_volumes, prc_process_violations (cursor + BULK), prc_load_reported_volume
- Functions: fn_calc_co2, fn_calc_lost_revenue, fn_compliance_score, fn_get_penalty, fn_validate_permit, fn_is_forbidden_day
- Package: pkg_flaring (public reconcile + CO2, private penalty helper)
- Triggers: trg_block_satellite, trg_block_reported, trg_compound_violation, trg_audit_satellite
- Audit: AUDIT_ACCESS with ALLOWED/DENIED, autonomous transaction so DENIED survives rollback
- Security: regulator_read SELECT only, operator_user EXECUTE only, bind variables (no string concatenation), weekday/holiday block ORA-20030

## Innovation
Live Streamlit dashboard connected to real PDB. Reads vw_country_year_total, calls fn_calc_co2 + fn_compliance_score, shows KPIs + trends. If user tries to insert on weekday, Phase VI trigger still denies it — dashboard cannot bypass PL/SQL. See [innovation/README.md](innovation/README.md)

## Data Pipeline, Challenges, Future Work
Pipeline: [docs/pipeline/data_pipeline.png](docs/pipeline/data_pipeline.png)
**Challenges:** (1) Link 2 was wide format, years as columns -> solved by unpivot. (2) Many NA in Operator/Field -> solved by NULL FK + SET NULL rule. (3) DENIED audit disappeared on rollback -> solved by autonomous transaction. (4) Testing date rule on weekday -> solved by parameterised fn_is_forbidden_day(p_date).
**Future Work:** (1) Auto-load new GFMR year via DBMS_SCHEDULER nightly job, (2) Email alerts via UTL_MAIL when violation created, (3) Add FGA auditing for SELECT on VIOLATION, (4) Machine learning forecast of flaring trend.

## References
World Bank. (2025). *2025 Global Gas Flaring Tracker Report*. Global Flaring and Methane Reduction Partnership. https://www.worldbank.org/en/programs/gasflaringreduction/publication/2025-global-gas-flaring-tracker-report
World Bank. (2025). *Global gas flaring data 2012-2025*. https://www.worldbank.org/en/programs/gasflaringreduction/global-flaring-data
-- Name: Divine Mahoro | ID: 29109 | Group: Thursday Group D
-- Phase IV - Task 5: Indexes in flare_idx

CREATE INDEX idx_flaresite_country ON FLARE_SITE(country_id) TABLESPACE flare_idx;
CREATE INDEX idx_flaresite_operator ON FLARE_SITE(operator_id) TABLESPACE flare_idx;
CREATE INDEX idx_flaresite_field ON FLARE_SITE(field_id) TABLESPACE flare_idx;
CREATE INDEX idx_satellite_flare ON SATELLITE_VOLUME(flare_code) TABLESPACE flare_idx;
CREATE INDEX idx_reported_flare ON REPORTED_VOLUME(flare_code) TABLESPACE flare_idx;
CREATE INDEX idx_permit_flare ON FLARING_PERMIT(flare_code) TABLESPACE flare_idx;
CREATE INDEX idx_violation_flare ON VIOLATION(flare_code) TABLESPACE flare_idx;
CREATE INDEX idx_violation_rule ON VIOLATION(rule_id) TABLESPACE flare_idx;
CREATE INDEX idx_oilfield_country ON OIL_FIELD(country_id) TABLESPACE flare_idx;
CREATE INDEX idx_satellite_country_year ON SATELLITE_VOLUME(flare_code, year_val) TABLESPACE flare_idx;
CREATE INDEX idx_country_upper ON COUNTRY(UPPER(country_name)) TABLESPACE flare_idx;
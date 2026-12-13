-- Name: Divine Mahoro | ID: 29109 | Group: Thursday Group D
-- Phase IV - Task 6: Views

CREATE OR REPLACE VIEW vw_flare_report AS
SELECT s.flare_code, c.country_name, o.operator_name, f.field_name,
       s.year_val, s.volume_bcm, fs.latitude, fs.longitude
FROM SATELLITE_VOLUME s
JOIN FLARE_SITE fs ON s.flare_code = fs.flare_code
JOIN COUNTRY c ON fs.country_id = c.country_id
LEFT JOIN OPERATOR o ON fs.operator_id = o.operator_id
LEFT JOIN OIL_FIELD f ON fs.field_id = f.field_id;

CREATE OR REPLACE VIEW vw_country_year_total AS
SELECT c.country_name, s.year_val, SUM(s.volume_bcm) AS total_bcm, COUNT(*) AS site_count
FROM SATELLITE_VOLUME s
JOIN FLARE_SITE fs ON s.flare_code = fs.flare_code
JOIN COUNTRY c ON fs.country_id = c.country_id
GROUP BY c.country_name, s.year_val;

CREATE OR REPLACE VIEW vw_violation_public AS
SELECT v.violation_id, c.country_name, v.flare_code, v.year_val,
       v.satellite_bcm, v.reported_bcm, v.difference_pct, v.status
FROM VIOLATION v
JOIN FLARE_SITE fs ON v.flare_code = fs.flare_code
JOIN COUNTRY c ON fs.country_id = c.country_id
WITH READ ONLY;
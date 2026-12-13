-- === SETUP TEST DATA ===
INSERT INTO COUNTRY(country_name) VALUES ('TESTLAND');
INSERT INTO OPERATOR(operator_name) VALUES ('TESTOP');
INSERT INTO OIL_FIELD(field_name, field_type, country_id)
SELECT 'TESTFIELD', 'OIL', country_id FROM COUNTRY WHERE country_name='TESTLAND';

INSERT INTO FLARE_SITE(flare_code, latitude, longitude, location_type, country_id, operator_id, field_id)
SELECT 'TESTCASCADE', 0, 0, 'ONSHORE', c.country_id, o.operator_id, f.field_id
FROM COUNTRY c, OPERATOR o, OIL_FIELD f
WHERE c.country_name='TESTLAND' AND o.operator_name='TESTOP' AND f.field_name='TESTFIELD';

INSERT INTO SATELLITE_VOLUME(flare_code, year_val, volume_bcm) VALUES ('TESTCASCADE', 2024, 1.5);
INSERT INTO REPORTED_VOLUME(flare_code, year_val, volume_bcm) VALUES ('TESTCASCADE', 2024, 1.2);
COMMIT;

-- Check: should be 1, 1
SELECT COUNT(*) FROM SATELLITE_VOLUME WHERE flare_code='TESTCASCADE';
SELECT COUNT(*) FROM REPORTED_VOLUME WHERE flare_code='TESTCASCADE';

-- === TEST 1: SET NULL - delete operator ===
DELETE FROM OPERATOR WHERE operator_name='TESTOP';
COMMIT;
-- Expect: site STILL exists, but operator_id is NULL
SELECT flare_code, operator_id FROM FLARE_SITE WHERE flare_code='TESTCASCADE';

-- === TEST 2: CASCADE - delete site ===
DELETE FROM FLARE_SITE WHERE flare_code='TESTCASCADE';
COMMIT;
-- Expect: BOTH 0 - volumes cascaded away
SELECT COUNT(*) AS sat_left FROM SATELLITE_VOLUME WHERE flare_code='TESTCASCADE';
SELECT COUNT(*) AS rep_left FROM REPORTED_VOLUME WHERE flare_code='TESTCASCADE';

-- === TEST 3: NO ACTION - try delete country with sites ===
-- First re-create a site so country has a child
INSERT INTO OPERATOR(operator_name) VALUES ('TESTOP2');
INSERT INTO FLARE_SITE(flare_code, latitude, longitude, location_type, country_id, operator_id, field_id)
SELECT 'TESTNOACTION', 0, 0, 'ONSHORE', c.country_id, o.operator_id, f.field_id
FROM COUNTRY c, OPERATOR o, OIL_FIELD f
WHERE c.country_name='TESTLAND' AND o.operator_name='TESTOP2' AND f.field_name='TESTFIELD';
COMMIT;

DELETE FROM COUNTRY WHERE country_name='TESTLAND';
-- Expect: ORA-02292 child record found - REJECTED, history protected

-- === CLEANUP ===
DELETE FROM FLARE_SITE WHERE flare_code='TESTNOACTION';
DELETE FROM OIL_FIELD WHERE field_name='TESTFIELD';
DELETE FROM OPERATOR WHERE operator_name='TESTOP2';
DELETE FROM COUNTRY WHERE country_name='TESTLAND';
COMMIT;

-- Final check: all 0
SELECT COUNT(*) FROM COUNTRY WHERE country_name='TESTLAND';
SELECT COUNT(*) FROM FLARE_SITE WHERE flare_code LIKE 'TEST%';
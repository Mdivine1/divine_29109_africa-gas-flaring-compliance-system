-- 1. PK duplicate country
INSERT INTO COUNTRY(country_name) VALUES ('Algeria'); -- expect ORA-00001

-- 4. UNIQUE duplicate operator
INSERT INTO OPERATOR(operator_name) VALUES ('ACREP'); -- expect ORA-00001

-- 2. FK
INSERT INTO FLARE_SITE(flare_code, latitude, longitude, location_type, country_id, operator_id, field_id)
VALUES ('TEST1', 0, 0, 'ONSHORE', 99999, NULL, NULL); -- expect ORA-02291

-- 3. NOT NULL
INSERT INTO FLARE_SITE(flare_code, longitude, location_type, country_id)
VALUES ('TEST2', 0, 'ONSHORE', 1); -- expect ORA-01400

-- 6. CHECK location
INSERT INTO FLARE_SITE(flare_code, latitude, longitude, location_type, country_id, operator_id, field_id)
VALUES ('TEST3', 0, 0, 'UNDERWATER', 1, NULL, NULL); -- expect ORA-02290
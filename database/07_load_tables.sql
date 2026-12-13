INSERT INTO COUNTRY(country_name) SELECT DISTINCT country FROM STG_FLARE_RAW WHERE country IS NOT NULL;
INSERT INTO OPERATOR(operator_name) SELECT DISTINCT OPERATOR FROM STG_FLARE_RAW WHERE OPERATOR IS NOT NULL;

INSERT INTO OIL_FIELD(field_name, field_type, country_id)
SELECT DISTINCT s.FIELD_NAME, s.FIELD_TYPE, c.country_id
FROM STG_FLARE_RAW s JOIN COUNTRY c ON c.country_name = s.country
WHERE s.FIELD_NAME IS NOT NULL;

INSERT INTO FLARE_SITE(flare_code, latitude, longitude, location_type, country_id, operator_id, field_id)
SELECT DISTINCT s.ID, TO_NUMBER(s.LAT), TO_NUMBER(s.LON), s.LOCATION, c.country_id, o.operator_id, f.field_id
FROM STG_FLARE_RAW s
JOIN COUNTRY c ON c.country_name = s.country
LEFT JOIN OPERATOR o ON o.operator_name = s.OPERATOR
LEFT JOIN OIL_FIELD f ON f.field_name = s.FIELD_NAME AND f.country_id = c.country_id;

INSERT INTO SATELLITE_VOLUME(flare_code, year_val, volume_bcm)
SELECT ID, TO_NUMBER(YEAR), TO_NUMBER(BCM) FROM STG_FLARE_RAW;

INSERT INTO EMISSION_FACTOR(gas_type, factor_value, year_val) VALUES ('CO2', 2.58, 2024);
INSERT INTO GAS_PRICE(year_val, price_per_bcm) VALUES (2024, 150.00);
INSERT INTO PENALTY_RULE(min_excess_bcm, max_excess_bcm, penalty_per_bcm, description) VALUES (0, 0.5, 1000, 'Grade 1 - Minor');
INSERT INTO PENALTY_RULE(min_excess_bcm, max_excess_bcm, penalty_per_bcm, description) VALUES (0.5, NULL, 5000, 'Grade 2 - Major');

INSERT INTO REPORTED_VOLUME(flare_code, year_val, volume_bcm)
SELECT flare_code, year_val, volume_bcm * 0.90 FROM SATELLITE_VOLUME;

COMMIT;
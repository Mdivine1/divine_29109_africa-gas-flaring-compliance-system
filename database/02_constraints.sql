-- Name: Divine Mahoro | ID: 29109 | Group: Thursday Group D
-- Phase IV - Verify constraints are ENABLED + VALIDATED
SELECT constraint_name, constraint_type, table_name, status, validated
FROM user_constraints
WHERE table_name IN ('COUNTRY','OIL_FIELD','OPERATOR','FLARE_SITE','SATELLITE_VOLUME','REPORTED_VOLUME','EMISSION_FACTOR','GAS_PRICE','FLARING_PERMIT','PENALTY_RULE','VIOLATION','AUDIT_LOG')
ORDER BY table_name, constraint_type;
-- Name: Divine Mahoro | ID: 29109 | Group: Thursday Group D
-- Staging: ALL columns TEXT so no row is rejected
CREATE TABLE STG_FLARE_RAW (
  id VARCHAR2(50), lat VARCHAR2(50), lon VARCHAR2(50),
  country VARCHAR2(100), bcm VARCHAR2(50), mmscfd VARCHAR2(50),
  year_val VARCHAR2(20), field_type VARCHAR2(50), operator_name VARCHAR2(150),
  field_name VARCHAR2(150), location VARCHAR2(50),
  flare_level VARCHAR2(50), flaring_vol VARCHAR2(50)
) TABLESPACE flare_data;
-- Name: Divine Mahoro | ID: 29109 | Group: Thursday Group D
-- Transaction example: must succeed or fail as one unit. Uses SAVEPOINT.
CREATE OR REPLACE PROCEDURE prc_load_reported_volume(
  p_flare_code IN VARCHAR2, p_year IN NUMBER, p_bcm IN NUMBER
) IS
BEGIN
  SAVEPOINT sp_load;
  IF p_bcm < 0 THEN RAISE_APPLICATION_ERROR(-20001, 'BCM cannot be negative'); END IF;
  INSERT INTO REPORTED_VOLUME(flare_code, year_val, volume_bcm) VALUES (p_flare_code, p_year, p_bcm);
  -- Caller does COMMIT. If caller ROLLBACKs, this insert is undone too.
EXCEPTION
  WHEN DUP_VAL_ON_INDEX THEN ROLLBACK TO SAVEPOINT sp_load; RAISE_APPLICATION_ERROR(-20011, 'Reported volume already exists');
  WHEN OTHERS THEN ROLLBACK TO SAVEPOINT sp_load; RAISE;
END;
/
SHOW ERRORS;

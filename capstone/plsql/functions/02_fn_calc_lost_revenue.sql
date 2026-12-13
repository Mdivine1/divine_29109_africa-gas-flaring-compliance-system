CREATE OR REPLACE FUNCTION fn_calc_co2(
  p_bcm IN SATELLITE_VOLUME.volume_bcm%TYPE,
  p_year IN SATELLITE_VOLUME.year_val%TYPE
) RETURN NUMBER IS
  v_factor EMISSION_FACTOR.factor_value%TYPE;
BEGIN
  IF p_bcm IS NULL OR p_bcm < 0 THEN
    RAISE_APPLICATION_ERROR(-20001, 'Invalid BCM: must be >= 0');
  END IF;

  SELECT factor_value INTO v_factor FROM EMISSION_FACTOR
  WHERE gas_type='CO2' AND year_val=p_year;

  RETURN ROUND(p_bcm * v_factor, 4);

EXCEPTION
  WHEN NO_DATA_FOUND THEN
    SELECT factor_value INTO v_factor FROM EMISSION_FACTOR
    WHERE gas_type='CO2' ORDER BY year_val DESC FETCH FIRST 1 ROW ONLY;
    RETURN ROUND(p_bcm * v_factor, 4);
  WHEN OTHERS THEN
    IF SQLCODE = -20001 THEN RAISE; END IF;
    RAISE_APPLICATION_ERROR(-20099, 'fn_calc_co2 failed: ' || SQLERRM);
END;
/
SHOW ERRORS;
SELECT fn_calc_co2(-5, 2024) FROM DUAL;
-- Now should show clean ORA-20001

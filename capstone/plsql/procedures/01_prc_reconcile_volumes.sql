-- Name: Divine Mahoro | ID: 29109 | Group: Thursday Group D
-- Reconciles ONE site-year: compares satellite vs reported, creates VIOLATION if diff >10% or no permit
-- Params: IN flare_code, year, OUT violation_id, OUT message
CREATE OR REPLACE PROCEDURE prc_reconcile_volumes(
  p_flare_code IN FLARE_SITE.flare_code%TYPE,
  p_year IN NUMBER,
  p_violation_id OUT VIOLATION.violation_id%TYPE,
  p_message OUT VARCHAR2
) IS
  v_sat SATELLITE_VOLUME.volume_bcm%TYPE;
  v_rep REPORTED_VOLUME.volume_bcm%TYPE;
  v_diff NUMBER; v_permit VARCHAR2(20);
  e_no_sat EXCEPTION; e_no_rep EXCEPTION;
BEGIN
  SELECT volume_bcm INTO v_sat FROM SATELLITE_VOLUME WHERE flare_code=p_flare_code AND year_val=p_year;
  BEGIN
    SELECT volume_bcm INTO v_rep FROM REPORTED_VOLUME WHERE flare_code=p_flare_code AND year_val=p_year;
  EXCEPTION WHEN NO_DATA_FOUND THEN v_rep := 0; END;

  IF v_sat = 0 THEN v_diff := 0; ELSE v_diff := ROUND((v_sat - v_rep)/v_sat*100,2); END IF;
  v_permit := fn_validate_permit(p_flare_code, p_year);

  IF ABS(v_diff) > 10 OR v_permit='NO_PERMIT' THEN
    INSERT INTO VIOLATION(flare_code, year_val, satellite_bcm, reported_bcm, difference_pct, status)
    VALUES (p_flare_code, p_year, v_sat, v_rep, v_diff, 'OPEN')
    RETURNING violation_id INTO p_violation_id;
    p_message := 'VIOLATION created. Diff='||v_diff||'%, Permit='||v_permit;
  ELSE
    p_violation_id := NULL;
    p_message := 'COMPLIANT. Diff='||v_diff||'%';
  END IF;
EXCEPTION
  WHEN NO_DATA_FOUND THEN RAISE_APPLICATION_ERROR(-20010, 'No satellite data for '||p_flare_code||' year '||p_year);
  WHEN DUP_VAL_ON_INDEX THEN RAISE_APPLICATION_ERROR(-20011, 'Violation already exists for this site/year');
  WHEN OTHERS THEN RAISE_APPLICATION_ERROR(-20099, 'prc_reconcile_volumes: ' || SQLERRM);
END;
/
SHOW ERRORS;

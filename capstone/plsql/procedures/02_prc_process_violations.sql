-- Name: Divine Mahoro | ID: 29109 | Group: Thursday Group D
CREATE OR REPLACE PROCEDURE prc_process_violations(
  p_year IN NUMBER,
  p_processed OUT NUMBER
) IS
  CURSOR cur_volumes IS
    SELECT flare_code FROM SATELLITE_VOLUME WHERE year_val = p_year;
  TYPE t_flare IS TABLE OF VARCHAR2(50);
  v_flares t_flare;
  v_vid NUMBER; v_msg VARCHAR2(200);
  v_total NUMBER := 0;
  v_err VARCHAR2(4000);
BEGIN
  OPEN cur_volumes;
  LOOP
    FETCH cur_volumes BULK COLLECT INTO v_flares LIMIT 100;
    EXIT WHEN v_flares.COUNT = 0;
    v_total := v_total + v_flares.COUNT;
    FOR i IN 1..v_flares.COUNT LOOP
      BEGIN
        prc_reconcile_volumes(v_flares(i), p_year, v_vid, v_msg);
      EXCEPTION WHEN OTHERS THEN
        v_err := SQLERRM; -- FIX for ORA-00984: save first, then insert
        INSERT INTO AUDIT_LOG(table_name, action, new_value)
        VALUES ('VIOLATION','ERROR', v_flares(i)||': '||v_err);
      END;
    END LOOP;
  END LOOP;
  CLOSE cur_volumes;
  p_processed := v_total;
EXCEPTION WHEN OTHERS THEN
  IF cur_volumes%ISOPEN THEN CLOSE cur_volumes; END IF;
  RAISE;
END;
/
SHOW ERRORS;

-- Name: Divine Mahoro | ID: 29109 | Group: Thursday Group D
-- Phase VI - Task 3+4: Block + Log EVERY attempt

-- Helper: autonomous log procedure so DENIED rows survive ROLLBACK
CREATE OR REPLACE PROCEDURE prc_log_access(
  p_table IN VARCHAR2, p_op IN VARCHAR2, p_result IN VARCHAR2, p_reason IN VARCHAR2
) IS PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
  INSERT INTO AUDIT_ACCESS(username, table_name, operation, result, reason)
  VALUES (USER, p_table, p_op, p_result, p_reason);
  COMMIT;
END;
/

-- SIMPLE TRIGGER 1: On SATELLITE_VOLUME - blocks INSERT/UPDATE/DELETE on forbidden days
CREATE OR REPLACE TRIGGER trg_block_satellite
BEFORE INSERT OR UPDATE OR DELETE ON SATELLITE_VOLUME
FOR EACH ROW
DECLARE v_check VARCHAR2(50);
BEGIN
  v_check := fn_is_forbidden_day(SYSDATE);
  IF v_check != 'ALLOWED' THEN
    prc_log_access('SATELLITE_VOLUME', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END, 'DENIED', v_check);
    RAISE_APPLICATION_ERROR(-20030, 'ACTION DENIED: Employees cannot change data on weekdays or holidays. Reason: ' || v_check || '. Try on weekend.');
  ELSE
    prc_log_access('SATELLITE_VOLUME', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END, 'ALLOWED', 'Weekend, not holiday');
  END IF;
END;
/

-- SIMPLE TRIGGER 2: On REPORTED_VOLUME - same rule
CREATE OR REPLACE TRIGGER trg_block_reported
BEFORE INSERT OR UPDATE OR DELETE ON REPORTED_VOLUME
FOR EACH ROW
DECLARE v_check VARCHAR2(50);
BEGIN
  v_check := fn_is_forbidden_day(SYSDATE);
  IF v_check != 'ALLOWED' THEN
    prc_log_access('REPORTED_VOLUME', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END, 'DENIED', v_check);
    RAISE_APPLICATION_ERROR(-20030, 'ACTION DENIED: Weekday/holiday block. Reason: ' || v_check);
  ELSE
    prc_log_access('REPORTED_VOLUME', CASE WHEN INSERTING THEN 'INSERT' WHEN UPDATING THEN 'UPDATE' ELSE 'DELETE' END, 'ALLOWED', 'Weekend');
  END IF;
END;
/

-- COMPOUND TRIGGER: On VIOLATION - one trigger for all timings, avoids mutating-table error
-- Why compound? See Report Q2 below.
CREATE OR REPLACE TRIGGER trg_compound_violation
FOR INSERT OR UPDATE OR DELETE ON VIOLATION
COMPOUND TRIGGER
  v_check VARCHAR2(50);
  v_op VARCHAR2(10);
  BEFORE STATEMENT IS BEGIN v_check := fn_is_forbidden_day(SYSDATE); END;
  BEFORE EACH ROW IS
  BEGIN
    IF INSERTING THEN v_op := 'INSERT'; ELSIF UPDATING THEN v_op := 'UPDATE'; ELSE v_op := 'DELETE'; END IF;
    IF v_check != 'ALLOWED' THEN
      prc_log_access('VIOLATION', v_op, 'DENIED', v_check);
      RAISE_APPLICATION_ERROR(-20030, 'ACTION DENIED on VIOLATION: ' || v_check || '. Changes allowed only on weekends (non-holiday).');
    ELSE
      prc_log_access('VIOLATION', v_op, 'ALLOWED', 'Weekend');
    END IF;
  END;
END trg_compound_violation;
/
SHOW ERRORS;
SELECT object_name, status FROM user_objects WHERE object_name LIKE 'TRG_%' OR object_name LIKE 'FN_IS%';

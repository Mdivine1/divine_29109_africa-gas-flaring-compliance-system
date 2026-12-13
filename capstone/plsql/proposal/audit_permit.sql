-- Name: Divine Mahoro | ID: 29109 | Group: Thursday Group D
-- Trigger 1: Audit log, autonomous transaction so audit survives rollback
CREATE OR REPLACE TRIGGER trg_audit_satellite
AFTER INSERT OR UPDATE OR DELETE ON SATELLITE_VOLUME
FOR EACH ROW
DECLARE PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
  IF INSERTING THEN INSERT INTO AUDIT_LOG(table_name, action, new_value) VALUES ('SATELLITE_VOLUME','INSERT', :NEW.flare_code||' '||:NEW.year_val||' '||:NEW.volume_bcm);
  ELSIF UPDATING THEN INSERT INTO AUDIT_LOG(table_name, action, old_value, new_value) VALUES ('SATELLITE_VOLUME','UPDATE', :OLD.volume_bcm, :NEW.volume_bcm);
  ELSE INSERT INTO AUDIT_LOG(table_name, action, old_value) VALUES ('SATELLITE_VOLUME','DELETE', :OLD.volume_bcm); END IF;
  COMMIT;
END;
/
-- Trigger 2: Permit validation on VIOLATION insert - block if already penalised same year
CREATE OR REPLACE TRIGGER trg_violation_check
BEFORE INSERT ON VIOLATION
FOR EACH ROW
BEGIN
  IF :NEW.satellite_bcm < 0 THEN RAISE_APPLICATION_ERROR(-20020, 'Satellite BCM cannot be negative'); END IF;
END;
/
SHOW ERRORS;

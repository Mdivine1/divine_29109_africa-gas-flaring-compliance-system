-- Name: Divine Mahoro | ID: 29109 | Group: Thursday Group D
-- Normal: fn_calc_co2(10, 2024) Expected: 25.8 (10*2.58) | Actual: run and record
SELECT fn_calc_co2(10, 2024) AS co2_test FROM DUAL;
-- Normal: fn_calc_lost_revenue(10, 2024) Expected: 1500 (10*150)
SELECT fn_calc_lost_revenue(10, 2024) FROM DUAL;
-- Edge: diff exactly 10% -> should be COMPLIANT (rule is >10, not >=)
-- Insert sat 10, rep 9, call prc_reconcile_volumes -> Expected: COMPLIANT, no violation
-- Edge: diff 10.01% -> VIOLATION
-- Invalid: negative BCM -> Expected ORA-20001
SELECT fn_calc_co2(-5, 2024) FROM DUAL;
-- Invalid: duplicate reported -> ORA-20011
-- Transaction proof: BEGIN prc_load...; ROLLBACK; SELECT -> row must NOT exist (proves atomicity)
-- Compile proof:
SELECT object_name, object_type, status FROM user_objects WHERE object_type IN ('PROCEDURE','FUNCTION','PACKAGE','TRIGGER') ORDER BY object_name;
-- Must show all VALID, 0 INVALID

-- Name: Divine Mahoro | ID: 29109 | Group: Thursday Group D
-- Public spec: what users can call. Private: hidden helper.
CREATE OR REPLACE PACKAGE pkg_flaring IS
  c_threshold_pct CONSTANT NUMBER := 10; -- never hardcode 10 in body, use this
  PROCEDURE prc_reconcile_all(p_year IN NUMBER, p_processed OUT NUMBER);
  FUNCTION fn_calc_co2_pub(p_bcm IN NUMBER, p_year IN NUMBER) RETURN NUMBER;
  FUNCTION fn_compliance_score_pub(p_operator_id IN NUMBER) RETURN NUMBER;
  -- fn_calc_penalty_internal is PRIVATE: not in spec, only in body, hidden from users
END pkg_flaring;
/
CREATE OR REPLACE PACKAGE BODY pkg_flaring IS
  FUNCTION fn_calc_penalty_internal(p_excess IN NUMBER) RETURN NUMBER IS BEGIN RETURN fn_get_penalty(p_excess); END;
  PROCEDURE prc_reconcile_all(p_year IN NUMBER, p_processed OUT NUMBER) IS BEGIN prc_process_violations(p_year, p_processed); END;
  FUNCTION fn_calc_co2_pub(p_bcm IN NUMBER, p_year IN NUMBER) RETURN NUMBER IS BEGIN RETURN fn_calc_co2(p_bcm, p_year); END;
  FUNCTION fn_compliance_score_pub(p_operator_id IN NUMBER) RETURN NUMBER IS BEGIN RETURN fn_compliance_score(p_operator_id); END;
END pkg_flaring;
/
SHOW ERRORS;
SELECT object_name, status FROM user_objects WHERE object_name='PKG_FLARING';

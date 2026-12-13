CREATE OR REPLACE FUNCTION fn_compliance_score(
  p_operator_id IN OPERATOR.operator_id%TYPE
) RETURN NUMBER IS
  v_violations NUMBER; v_avg_diff NUMBER; v_score NUMBER;
BEGIN
  SELECT COUNT(*), NVL(AVG(difference_pct),0) INTO v_violations, v_avg_diff
  FROM VIOLATION v JOIN FLARE_SITE f ON v.flare_code=f.flare_code
  WHERE f.operator_id=p_operator_id;
  v_score := 100 - (v_violations*10) - v_avg_diff;
  IF v_score < 0 THEN v_score := 0; END IF;
  RETURN ROUND(v_score,2);
EXCEPTION
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20099, 'fn_compliance_score: ' || SQLERRM);
END;
/
SHOW ERRORS;

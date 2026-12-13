CREATE OR REPLACE FUNCTION fn_get_penalty(
  p_excess_bcm IN NUMBER
) RETURN NUMBER IS
  v_penalty NUMBER;
BEGIN
  SELECT penalty_per_bcm INTO v_penalty FROM PENALTY_RULE
  WHERE p_excess_bcm >= min_excess_bcm
  AND (max_excess_bcm IS NULL OR p_excess_bcm < max_excess_bcm)
  FETCH FIRST 1 ROW ONLY;
  RETURN p_excess_bcm * v_penalty;
EXCEPTION
  WHEN NO_DATA_FOUND THEN RETURN 0;
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR(-20099, 'fn_get_penalty: ' || SQLERRM);
END;
/
SHOW ERRORS;

-- Name: Divine Mahoro | ID: 29109 | Group: Thursday Group D
-- Phase VI - Task 2: Check weekday OR holiday in upcoming month
CREATE OR REPLACE FUNCTION fn_is_forbidden_day(
  p_check_date IN DATE DEFAULT SYSDATE
) RETURN VARCHAR2 IS
  v_day VARCHAR2(10);
  v_count NUMBER;
  v_next_month_start DATE;
  v_next_month_end DATE;
BEGIN
  -- Weekday check: Mon=1 ... Sun=7 in NLS, use TO_CHAR 'DY' to be safe
  v_day := TO_CHAR(p_check_date, 'DY', 'NLS_DATE_LANGUAGE=ENGLISH');
  IF v_day IN ('MON','TUE','WED','THU','FRI') THEN
    RETURN 'WEEKDAY: ' || v_day;
  END IF;


  v_next_month_start := TRUNC(ADD_MONTHS(TRUNC(p_check_date,'MM'), 1), 'MM');
  v_next_month_end := LAST_DAY(v_next_month_start);

  SELECT COUNT(*) INTO v_count FROM HOLIDAYS
  WHERE holiday_date BETWEEN v_next_month_start AND v_next_month_end
  AND holiday_date = TRUNC(p_check_date);


  IF v_count > 0 THEN RETURN 'HOLIDAY_IN_UPCOMING_MONTH'; END IF;

  SELECT COUNT(*) INTO v_count FROM HOLIDAYS WHERE holiday_date = TRUNC(p_check_date);
  IF v_count > 0 THEN RETURN 'HOLIDAY'; END IF;

  RETURN 'ALLOWED';
END;
/
SHOW ERRORS;


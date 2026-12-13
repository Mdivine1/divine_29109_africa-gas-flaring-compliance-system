SELECT * FROM AUDIT_ACCESS ORDER BY action_date DESC;
-- Should show 2 rows now

SELECT result, COUNT(*) FROM AUDIT_ACCESS GROUP BY result;
-- ALLOWED 1, DENIED 1

SELECT username, table_name, operation, result, reason, action_date
FROM AUDIT_ACCESS WHERE result='DENIED';
-- Should show the GUEST row

SELECT * FROM HOLIDAYS ORDER BY holiday_date;
-- Already works: 3 rows

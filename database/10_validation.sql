SELECT object_name, object_type, status FROM user_objects
WHERE object_type IN ('PROCEDURE','FUNCTION')
ORDER BY 1;

SELECT COUNT(*) AS violation_rows FROM VIOLATION;
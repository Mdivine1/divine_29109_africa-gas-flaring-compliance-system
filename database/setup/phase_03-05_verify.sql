SELECT name, open_mode FROM v$pdbs;
SHOW PDBS;
SHOW CON_NAME;

SELECT username, default_tablespace, temporary_tablespace
FROM dba_users WHERE username = 'DIVINE_ADMIN';

SELECT tablespace_name, file_name,
  bytes/1024/1024 AS size_mb,
  autoextensible, increment_by*8192/1024/1024 AS next_mb,
  maxbytes/1024/1024 AS maxsize_mb
FROM dba_data_files
WHERE tablespace_name IN ('FLARE_DATA','FLARE_IDX')
UNION ALL
SELECT tablespace_name, file_name,
  bytes/1024/1024, autoextensible, increment_by*8192/1024/1024, maxbytes/1024/1024
FROM dba_temp_files
WHERE tablespace_name = 'FLARE_TEMP';

SELECT log_mode FROM v$database;
SHOW USER;

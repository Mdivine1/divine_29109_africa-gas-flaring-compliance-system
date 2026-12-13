-- Transaction 1: Single-row reconcile (fast, low parse)
ALTER SESSION SET SQL_TRACE=TRUE;
EXEC prc_reconcile_volumes('m_100', 2024, :vid, :msg);
ALTER SESSION SET SQL_TRACE=FALSE;
-- Transaction 2: Bulk process all 2024 (many rows, bulk collect)
ALTER SESSION SET SQL_TRACE=TRUE;
EXEC prc_process_violations(2024, :cnt);
ALTER SESSION SET SQL_TRACE=FALSE;
-- Then on server: tkprof tracefile.trc tx1.txt explain=divine_admin/divine
-- tkprof tracefile2.trc tx2.txt explain=divine_admin/divine
-- Save both .txt as trace/tx1_tkprof.txt, trace/tx2_tkprof.txt

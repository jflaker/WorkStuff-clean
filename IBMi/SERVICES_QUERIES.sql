-- Read-only IBM i Services queries. Every statement is a SELECT.
-- Run in ACS Run SQL Scripts, or with RUNSQLSTM (see README).
-- Illustrative only. Column names are from IBM's published
-- documentation; confirm them on your IBM i release. These services
-- need a fairly current release and PTF level.

-- 1. Active jobs using the most CPU since the first call in this
--    connection. The first ACTIVE_JOB_INFO call sets the baseline,
--    so run it twice and read the second result.
SELECT JOB_NAME, JOB_TYPE, JOB_STATUS, SUBSYSTEM, ELAPSED_CPU_PERCENTAGE
  FROM TABLE(QSYS2.ACTIVE_JOB_INFO(JOB_NAME_FILTER => '*ALL')) A
 ORDER BY ELAPSED_CPU_PERCENTAGE DESC
 FETCH FIRST 20 ROWS ONLY;

-- 2. Active jobs in one subsystem.
SELECT JOB_NAME, JOB_STATUS, SUBSYSTEM
  FROM TABLE(QSYS2.ACTIVE_JOB_INFO(SUBSYSTEM_LIST_FILTER => 'QBATCH')) A
 ORDER BY JOB_NAME;

-- 3. Spooled files waiting in one output queue, newest first.
--    A WHERE clause on the queue name keeps this fast.
SELECT CREATE_TIMESTAMP, SPOOLED_FILE_NAME, USER_NAME, STATUS,
       TOTAL_PAGES, SIZE, JOB_NAME
  FROM QSYS2.OUTPUT_QUEUE_ENTRIES
 WHERE OUTPUT_QUEUE_LIBRARY_NAME = 'QUSRSYS'
   AND OUTPUT_QUEUE_NAME = 'QEZJOBLOG'
 ORDER BY CREATE_TIMESTAMP DESC
 FETCH FIRST 50 ROWS ONLY;

-- 4. Spooled page and size totals per user across all output queues.
--    This reads every queue and can be slow on a large system.
SELECT USER_NAME, COUNT(*) AS FILES, SUM(TOTAL_PAGES) AS PAGES,
       SUM(SIZE) AS SIZE_KB
  FROM QSYS2.OUTPUT_QUEUE_ENTRIES
 GROUP BY USER_NAME
 ORDER BY SIZE_KB DESC
 FETCH FIRST 20 ROWS ONLY;

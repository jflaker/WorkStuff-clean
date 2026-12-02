-- Creates the fake sample table the RPGLE example reads.
-- Run with RUNSQLSTM (see README). All names and amounts are made up.

CREATE SCHEMA SAMPLELIB;

CREATE TABLE SAMPLELIB.CUSTMAST (
  CUSTNO   CHAR(6)       NOT NULL PRIMARY KEY,
  CUSTNAME CHAR(30)      NOT NULL,
  CITY     CHAR(20)      NOT NULL DEFAULT '',
  STATE    CHAR(2)       NOT NULL DEFAULT '',
  BALANCE  DECIMAL(11,2) NOT NULL DEFAULT 0
);

INSERT INTO SAMPLELIB.CUSTMAST (CUSTNO, CUSTNAME, CITY, STATE, BALANCE) VALUES
  ('C00001', 'Example Hardware Co',   'Springfield', 'XX', 1250.00),
  ('C00002', 'Sample Supply Inc',     'Riverton',    'XX',  310.75),
  ('C00003', 'Test Paper Partners',   'Fairview',    'XX', 9800.10),
  ('C00004', 'Demo Foods LLC',        'Lakeside',    'XX',    0.00),
  ('C00005', 'Placeholder Tools',     'Greenville',  'XX', 4520.40);

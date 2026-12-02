**free
// ---------------------------------------------------------------
// CUSTRPT - Customer balance report (sample)
//
// Reads SAMPLELIB.CUSTMAST with embedded SQL and prints the ten
// largest balances at or above a minimum, plus a total line, using
// DSPLY. Illustrative only: fake library and file names, not tested
// on a live system.
//
// Source member type: SQLRPGLE
// Compile with:       CRTSQLRPGI (see README)
//
// Parameters:
//   pMinBal  (in)   Minimum balance to include, packed 15,5
//   pRetCode (out)  '0' = OK, '1' = SQL error
// ---------------------------------------------------------------
ctl-opt dftactgrp(*no) actgrp(*new) option(*srcstmt: *nodebugio);

dcl-pi *n;
  pMinBal  packed(15: 5);
  pRetCode char(1);
end-pi;

dcl-s custNo    char(6);
dcl-s custName  char(30);
dcl-s balance   packed(11: 2);
dcl-s totalCnt  int(10)      inz(0);
dcl-s totalBal  packed(15: 2) inz(0);
dcl-s line      char(52);

exec sql set option naming = *sql, commit = *none, closqlcsr = *endmod;

pRetCode = '0';

// Summary: how many customers match and what they owe in total.
exec sql
  select count(*), coalesce(sum(BALANCE), 0)
    into :totalCnt, :totalBal
    from SAMPLELIB.CUSTMAST
   where BALANCE >= :pMinBal;

if sqlcode < 0;
  pRetCode = '1';
  dsply ('SQL error on summary, SQLCODE ' + %char(sqlcode));
  return;
endif;

// Detail: the ten largest balances.
exec sql
  declare c1 cursor for
    select CUSTNO, CUSTNAME, BALANCE
      from SAMPLELIB.CUSTMAST
     where BALANCE >= :pMinBal
     order by BALANCE desc
     fetch first 10 rows only;

exec sql open c1;
if sqlcode < 0;
  pRetCode = '1';
  dsply ('SQL error on open, SQLCODE ' + %char(sqlcode));
  return;
endif;

dow '1';
  exec sql fetch next from c1 into :custNo, :custName, :balance;
  if sqlcode = 100;
    leave;                       // no more rows
  elseif sqlcode < 0;
    pRetCode = '1';
    dsply ('SQL error on fetch, SQLCODE ' + %char(sqlcode));
    leave;
  endif;

  line = custNo + ' ' + %trim(custName) + ' ' + %char(balance);
  dsply line;
enddo;

exec sql close c1;

dsply ('Matching customers: ' + %char(totalCnt) +
       '  Total: ' + %char(totalBal));

return;

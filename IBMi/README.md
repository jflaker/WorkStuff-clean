# IBMi

Small samples for IBM i: a free-form RPGLE program with embedded SQL, a CL program that wraps it, a CL admin job for library backup, and read-only SQL against IBM i Services.

**These samples are illustrative. They were written without access to an IBM i system and have not been compiled or run on a live system.** Expect to adjust them for your release. Read each source before you run it.

All names are fake: library `SAMPLELIB`, file `CUSTMAST`, and customer names that do not belong to anyone. There is no company data in this folder.

## Files

| File | Source type | What it does |
|---|---|---|
| `CREATE_CUSTMAST.sql` | SQL | Creates `SAMPLELIB.CUSTMAST` and inserts five made-up customers, so the RPG sample has something to read. |
| `CUSTRPT.SQLRPGLE` | SQLRPGLE (free-form) | Reads `CUSTMAST` with embedded SQL. Totals the customers at or above a minimum balance and shows the ten largest with `DSPLY`. Returns `'0'` or `'1'` in a second parameter. |
| `CUSTRPTC.CLLE` | CLLE | Wrapper for `CUSTRPT`. Checks that the file exists (`CHKOBJ`), calls the program, and reports with `SNDPGMMSG`. `MONMSG` sends unexpected errors to an error label that resends the message. |
| `SAVELIBC.CLLE` | CLLE | Admin sample. Saves a library to a save file in `QGPL` with `SAVLIB`: creates the save file if it is missing, clears it, saves, and sends a completion message. |
| `SERVICES_QUERIES.sql` | SQL | Read-only `SELECT` statements against `QSYS2.ACTIVE_JOB_INFO` and `QSYS2.OUTPUT_QUEUE_ENTRIES`. |

## Compile and run

Upload each source into a source physical file, for example `SAMPLELIB/QRPGLESRC` and `SAMPLELIB/QCLSRC`, or keep them in the IFS. Member names match the file names above.

Create the sample table (the script creates the `SAMPLELIB` schema as well):

```
RUNSQLSTM SRCSTMF('/home/you/IBMi/CREATE_CUSTMAST.sql') COMMIT(*NONE)
```

Compile the RPGLE program. It has embedded SQL, so it uses the SQL precompiler command, not `CRTBNDRPG`:

```
CRTSQLRPGI OBJ(SAMPLELIB/CUSTRPT) SRCFILE(SAMPLELIB/QRPGLESRC) SRCMBR(CUSTRPT) OBJTYPE(*PGM) COMMIT(*NONE)
```

Compile the CL programs:

```
CRTBNDCL PGM(SAMPLELIB/CUSTRPTC) SRCFILE(SAMPLELIB/QCLSRC) SRCMBR(CUSTRPTC)
CRTBNDCL PGM(SAMPLELIB/SAVELIBC) SRCFILE(SAMPLELIB/QCLSRC) SRCMBR(SAVELIBC)
```

`CRTBNDRPG` is the command for an RPGLE source that has no embedded SQL.

Run:

```
CALL PGM(SAMPLELIB/CUSTRPTC) PARM(1000)
CALL PGM(SAMPLELIB/SAVELIBC) PARM('SAMPLELIB' 'SAMPLESAV')
```

A numeric literal on `CALL` arrives as packed 15,5. `CUSTRPTC` and `CUSTRPT` declare the minimum balance that way for that reason.

Run the services queries from ACS Run SQL Scripts, or from a source stream file:

```
RUNSQLSTM SRCSTMF('/home/you/IBMi/SERVICES_QUERIES.sql') COMMIT(*NONE)
```

`RUNSQLSTM` does not show query results on screen, so Run SQL Scripts is the practical place for `SERVICES_QUERIES.sql`.

## Notes

- `CUSTRPT` uses `DSPLY`, so output is short and line-limited. A real report would use a printer file.
- `SAVELIBC` overwrites the save file each run. It never touches the library being saved.
- The IBM i Services queries need a release and PTF level that include those services. Column names come from IBM's documentation. Confirm them on your system.
- `ACTIVE_JOB_INFO` reports CPU percentages relative to a baseline set by the first call in a connection. Run it twice and read the second result.
- Replace `SAMPLELIB` and `CUSTMAST` with your own names. Keep real library, file, and customer names out of a public repository.

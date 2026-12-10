# CENAMEP database migrations

Re-runnable SQL scripts for CENAMEP-specific dictionary and database changes.
They are not part of the core iDempiere migration folder, so SyncDB does not run them.

Run each script, in name order, against the target database:

```
psql -h <host> -U adempiere -d <database> -1 -v ON_ERROR_STOP=1 -f cenamep/migration/postgresql/<script>.sql
```

Then run *Cache Reset* (System role) or restart the server.

| Script | What it does |
| --- | --- |
| 202612101700_CENAMEP_Performance_Fixes.sql | Rewrites virtual columns that the access parser could not read (C_Invoice.Amounts, CheckNos, DateAccts, C_Payment.C_Order_DocumentNos) and the slow C_Payment.AsignedAmt; adds foreign key indexes; removes unused joins from M_Requisition_View; points the budget dashboard charts at the current fiscal year; adds an inactive housekeeping job for T_ReportStatementCDS. |
| 202612101800_CENAMEP_Cleanup.sql | **Destructive.** Turns off role-level change log for the CENAMEP tenant, deletes change log rows older than 2 years for log tables, activates the T_ReportStatementCDS housekeeping and deletes its old rows, drops payment_temp, fact_reconciliationbackup and i_fixedassetbackup, and removes the 2020 test tables (Prueba_*, Test_Alfonso, TABLA_PRUEBA_HURLEY) with their windows, menus and references. Dump the affected tables first, and run `VACUUM (FULL, ANALYZE) adempiere.ad_changelog;` afterwards. |
| 202612101900_CENAMEP_RV_Fact_Acct_Day.sql | Restores the CENAMEP columns of RV_Fact_Acct_Day (AD_Table_ID, Record_ID, Description, Reference, TableName, OrderNo) that the core migration IDEMPIERE-6776 dropped when it recreated the view; the Libro Mayor and Libro Diario print formats need them. Keeps the new Release 13 core columns. |

-- CENAMEP cleanup approved by Anthony on 2026-12-10 (local databases).
-- DESTRUCTIVE: take a dump of the affected tables first (see cenamep/migration/README.md).
-- Re-runnable: running it again changes nothing.
-- Run with: psql -d <db> -1 -v ON_ERROR_STOP=1 -f 202612101800_CENAMEP_Cleanup.sql
-- Afterwards: VACUUM (FULL, ANALYZE) adempiere.ad_changelog; to give the disk space back, then Cache Reset.

SET search_path TO adempiere;

-- ---------------------------------------------------------------------------
-- 1. Role-level change log off for the CENAMEP tenant. With it on, every
--    table the role touches is logged, including workflow and process logs.
--    Tables with "Maintain Change Log" checked are still logged.
-- ---------------------------------------------------------------------------
UPDATE AD_Role SET IsChangeLog='N', Updated=statement_timestamp(), UpdatedBy=100
WHERE AD_Client_ID=1000000 AND IsChangeLog='Y';

-- ---------------------------------------------------------------------------
-- 2. Purge change log rows older than 2 years for log tables.
-- ---------------------------------------------------------------------------
DELETE FROM AD_ChangeLog
WHERE Created < now() - INTERVAL '2 years'
  AND AD_Table_ID IN (SELECT AD_Table_ID FROM AD_Table WHERE TableName IN
      ('AD_WF_EventAudit','AD_WF_Activity','AD_WF_Process','AD_PInstance','AD_PInstance_Para',
       'AD_PInstance_Log','AD_Issue','Fact_Acct'));

-- ---------------------------------------------------------------------------
-- 3. T_ReportStatementCDS: activate the housekeeping job from
--    202612101700_CENAMEP_Performance_Fixes.sql and remove the old rows now.
-- ---------------------------------------------------------------------------
UPDATE AD_Scheduler SET IsActive='Y', Updated=statement_timestamp(), UpdatedBy=100
WHERE AD_Scheduler_UU='c3e1a6a2-5c1b-4f2e-9a41-ce0000000002' AND IsActive='N';

DELETE FROM T_ReportStatementCDS
WHERE AD_PInstance_ID IN (SELECT AD_PInstance_ID FROM AD_PInstance WHERE Created <= now() - INTERVAL '7 days')
   OR AD_PInstance_ID NOT IN (SELECT AD_PInstance_ID FROM AD_PInstance);

-- ---------------------------------------------------------------------------
-- 4. Drop leftover tables that are not in the dictionary.
--    (m_product_bom_old is kept: the core view M_PackageLines_Avail_v uses it.)
--    (zz_local_smtp_backup is kept: it holds the original SMTP settings.)
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS payment_temp, fact_reconciliationbackup, i_fixedassetbackup;

-- ---------------------------------------------------------------------------
-- 5. Remove the 2020 test tables with their windows, menus and references.
-- ---------------------------------------------------------------------------
CREATE TEMP TABLE IF NOT EXISTS cen_t AS SELECT AD_Table_ID FROM AD_Table WHERE TableName IN ('Test_Alfonso','Prueba_Angel','Prueba_Javier','Prueba_Raul','TABLA_PRUEBA_HURLEY');
CREATE TEMP TABLE IF NOT EXISTS cen_tab AS SELECT AD_Tab_ID, AD_Window_ID FROM AD_Tab WHERE AD_Table_ID IN (SELECT AD_Table_ID FROM cen_t);
CREATE TEMP TABLE IF NOT EXISTS cen_w AS SELECT DISTINCT AD_Window_ID FROM cen_tab WHERE AD_Window_ID NOT IN (SELECT AD_Window_ID FROM AD_Tab WHERE AD_Table_ID NOT IN (SELECT AD_Table_ID FROM cen_t));
CREATE TEMP TABLE IF NOT EXISTS cen_m AS SELECT AD_Menu_ID FROM AD_Menu WHERE AD_Window_ID IN (SELECT AD_Window_ID FROM cen_w);
CREATE TEMP TABLE IF NOT EXISTS cen_r AS SELECT AD_Reference_ID FROM AD_Ref_Table WHERE AD_Table_ID IN (SELECT AD_Table_ID FROM cen_t);
CREATE TEMP TABLE IF NOT EXISTS cen_c AS SELECT AD_Column_ID FROM AD_Column WHERE AD_Table_ID IN (SELECT AD_Table_ID FROM cen_t);
-- Deletes rows of a table by id, first deleting (recursively) every row in
-- other tables that references them through a foreign key.
CREATE OR REPLACE FUNCTION pg_temp.cen_delete(p_table text, p_idcol text, p_ids numeric[]) RETURNS void AS $$
DECLARE r record; v_ids numeric[];
BEGIN
  IF p_ids IS NULL OR cardinality(p_ids)=0 THEN RETURN; END IF;
  FOR r IN
    SELECT c.conrelid::regclass::text AS reftable, a.attname AS refcol,
           (SELECT a2.attname FROM pg_attribute a2 JOIN pg_index i ON i.indrelid=c.conrelid AND i.indisprimary AND a2.attrelid=c.conrelid AND a2.attnum=i.indkey[0]) AS refpk,
           (SELECT array_length(i.indkey::int2[],1) FROM pg_index i WHERE i.indrelid=c.conrelid AND i.indisprimary) AS pklen
    FROM pg_constraint c
    JOIN pg_attribute a ON a.attrelid=c.conrelid AND a.attnum=c.conkey[1]
    JOIN pg_attribute fa ON fa.attrelid=c.confrelid AND fa.attnum=c.confkey[1]
    WHERE c.contype='f' AND c.confrelid=('adempiere.'||p_table)::regclass AND fa.attname=p_idcol
      AND array_length(c.conkey,1)=1 AND c.conrelid<>c.confrelid
  LOOP
    IF r.refpk IS NOT NULL AND r.pklen=1 THEN
      EXECUTE format('SELECT array_agg(%I) FROM %s WHERE %I = ANY($1)', r.refpk, r.reftable, r.refcol) INTO v_ids USING p_ids;
      PERFORM pg_temp.cen_delete(replace(r.reftable,'adempiere.',''), r.refpk, v_ids);
    ELSE
      EXECUTE format('DELETE FROM %s WHERE %I = ANY($1)', r.reftable, r.refcol) USING p_ids;
    END IF;
  END LOOP;
  -- self references
  FOR r IN SELECT a.attname AS refcol FROM pg_constraint c JOIN pg_attribute a ON a.attrelid=c.conrelid AND a.attnum=c.conkey[1]
           WHERE c.contype='f' AND c.conrelid=('adempiere.'||p_table)::regclass AND c.confrelid=c.conrelid
  LOOP
    EXECUTE format('UPDATE %I SET %I = NULL WHERE %I = ANY($1)', p_table, r.refcol, r.refcol) USING p_ids;
  END LOOP;
  EXECUTE format('DELETE FROM %I WHERE %I = ANY($1)', p_table, p_idcol) USING p_ids;
END $$ LANGUAGE plpgsql;

DELETE FROM AD_TreeNodeMM WHERE Node_ID IN (SELECT AD_Menu_ID FROM cen_m) AND AD_Tree_ID IN (SELECT AD_Tree_ID FROM AD_Tree WHERE TreeType='MM');
SELECT pg_temp.cen_delete('ad_menu',      'ad_menu_id',      (SELECT array_agg(AD_Menu_ID) FROM cen_m));
SELECT pg_temp.cen_delete('ad_window',    'ad_window_id',    (SELECT array_agg(AD_Window_ID) FROM cen_w));
SELECT pg_temp.cen_delete('ad_tab',       'ad_tab_id',       (SELECT array_agg(AD_Tab_ID) FROM cen_tab));
UPDATE AD_Column SET AD_Reference_Value_ID=NULL WHERE AD_Column_ID IN (SELECT AD_Column_ID FROM cen_c);
SELECT pg_temp.cen_delete('ad_reference', 'ad_reference_id', (SELECT array_agg(AD_Reference_ID) FROM cen_r));
SELECT pg_temp.cen_delete('ad_column',    'ad_column_id',    (SELECT array_agg(AD_Column_ID) FROM cen_c));
DELETE FROM AD_Sequence WHERE IsTableID='Y' AND Name IN ('Test_Alfonso','Prueba_Angel','Prueba_Javier','Prueba_Raul','TABLA_PRUEBA_HURLEY');
SELECT pg_temp.cen_delete('ad_table',     'ad_table_id',     (SELECT array_agg(AD_Table_ID) FROM cen_t));
DROP TABLE IF EXISTS test_alfonso, prueba_angel, prueba_javier, prueba_raul, tabla_prueba_hurley CASCADE;
DROP TABLE IF EXISTS cen_t, cen_tab, cen_w, cen_m, cen_r, cen_c;

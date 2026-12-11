-- Run on the CENAMEP database AFTER the core SyncDB to Release 13.
-- Re-runnable.
SET search_path = adempiere;

-- 202305231609_IDEMPIERE-5567 fills AD_RecentItem.Record_UU in one block. It fails
-- (and fills nothing) because the CENAMEP table observaciones_lims has duplicate
-- observaciones_lims_ID values. Same fill, taking the first match per ID.
DO $$
DECLARE
  cmd varchar(2000);
  r record;
  v_cnt numeric;
BEGIN
  FOR r IN
    SELECT DISTINCT t.TableName, ri.AD_Table_ID
      FROM AD_RecentItem ri
      JOIN AD_Table t ON (ri.AD_Table_ID=t.AD_Table_ID AND EXISTS (SELECT 1 FROM AD_Column WHERE ColumnName=t.TableName||'_ID'))
     WHERE ri.Record_UU IS NULL AND ri.Record_ID IS NOT NULL
  LOOP
    cmd := 'UPDATE AD_RecentItem SET Record_UU=(SELECT ' || r.TableName || '_UU FROM ' || r.TableName
      || ' WHERE ' || r.TableName || '_ID=AD_RecentItem.Record_ID LIMIT 1) WHERE AD_Table_ID=' || r.AD_Table_ID
      || ' AND Record_ID IS NOT NULL AND Record_UU IS NULL';
    BEGIN
      EXECUTE cmd;
      GET DIAGNOSTICS v_cnt = ROW_COUNT;
      RAISE NOTICE '% AD_RecentItem.Record_UU set in %', v_cnt, r.TableName;
    EXCEPTION WHEN OTHERS THEN
      RAISE NOTICE 'Skipped %: %', r.TableName, SQLERRM;
    END;
  END LOOP;
END;
$$;

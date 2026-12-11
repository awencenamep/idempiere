-- Run on the Release 10 CENAMEP database BEFORE the core SyncDB to Release 13.
-- Prevents two core migration scripts from failing on CENAMEP changes.
-- Re-runnable: each step only acts when its core script has not been applied yet.
SET search_path = adempiere;

DO $$
BEGIN
  -- 202512161553_IDEMPIERE-6776 recreates RV_Fact_Acct_Day with CREATE OR REPLACE,
  -- which fails because the CENAMEP view has extra columns in other positions.
  -- Drop it; the core script recreates it and 202612101900_CENAMEP_RV_Fact_Acct_Day.sql
  -- adds the CENAMEP columns back afterwards.
  IF NOT EXISTS (SELECT 1 FROM AD_MigrationScript WHERE Name='202512161553_IDEMPIERE-6776.sql') THEN
    DROP VIEW IF EXISTS RV_Fact_Acct_Day;
    RAISE NOTICE 'RV_Fact_Acct_Day dropped';

    -- The same script adds core parameter Attribute Set Instance (AD_Process_Para_ID 200501)
    -- at SeqNo 80 of process 253, where the CENAMEP Posting Type parameter (1000056) sits.
    -- Move the CENAMEP parameter to the free SeqNo 75.
    UPDATE AD_Process_Para SET SeqNo=75, Updated=now()
     WHERE AD_Process_Para_ID=1000056 AND AD_Process_ID=253 AND SeqNo=80
       AND NOT EXISTS (SELECT 1 FROM AD_Process_Para WHERE AD_Process_ID=253 AND SeqNo=75);
  END IF;
END;
$$;

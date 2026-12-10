-- CENAMEP performance fixes (local review, 2026-12-10)
-- Re-runnable: every statement checks the current state first.
-- Run with: psql -d <db> -v ON_ERROR_STOP=1 -f 202612101700_CENAMEP_Performance_Fixes.sql
-- After running, restart the server or run Cache Reset so the dictionary changes are picked up.

SET search_path TO adempiere;

-- ---------------------------------------------------------------------------
-- 1. Virtual columns: rewrite LEFT JOIN ... ON subqueries in comma style.
--    AccessSqlParser cannot strip "ON a = b" without parentheses and logs
--    "Could not remove ON ..." into AD_Issue on every window load.
--    The DocStatus='CO' filter already made the outer joins inner, and
--    STRING_AGG ignores NULLs, so the results are unchanged.
-- ---------------------------------------------------------------------------

-- C_Invoice.Amounts
UPDATE AD_Column SET ColumnSQL =
'(SELECT STRING_AGG(p.PayAmt::varchar(255), '', '' ORDER BY p.DateAcct, p.Created) FROM C_AllocationLine al, C_Payment p, C_AllocationHdr ahdr WHERE p.C_Payment_ID=al.C_Payment_ID AND ahdr.C_AllocationHdr_ID=al.C_AllocationHdr_ID AND al.C_Invoice_ID=C_Invoice.C_Invoice_ID AND ahdr.DocStatus=''CO'')',
  Updated=statement_timestamp(), UpdatedBy=100
WHERE AD_Column_ID=1002177 AND ColumnSQL ILIKE '%LEFT JOIN%';

-- C_Invoice.CheckNos
UPDATE AD_Column SET ColumnSQL =
'(SELECT STRING_AGG(COALESCE(p.CheckNo, p.DepositNo), '', '' ORDER BY p.DateAcct, p.Created) FROM C_AllocationLine al, C_Payment p, C_AllocationHdr ahdr WHERE p.C_Payment_ID=al.C_Payment_ID AND ahdr.C_AllocationHdr_ID=al.C_AllocationHdr_ID AND al.C_Invoice_ID=C_Invoice.C_Invoice_ID AND ahdr.DocStatus=''CO'')',
  Updated=statement_timestamp(), UpdatedBy=100
WHERE AD_Column_ID=1002176 AND ColumnSQL ILIKE '%LEFT JOIN%';

-- C_Invoice.DateAccts
UPDATE AD_Column SET ColumnSQL =
'(SELECT STRING_AGG(TO_CHAR(p.DateAcct, ''YYYY/MM/DD''), '', '' ORDER BY p.DateAcct, p.Created) FROM C_AllocationLine al, C_Payment p, C_AllocationHdr ahdr WHERE p.C_Payment_ID=al.C_Payment_ID AND ahdr.C_AllocationHdr_ID=al.C_AllocationHdr_ID AND al.C_Invoice_ID=C_Invoice.C_Invoice_ID AND ahdr.DocStatus=''CO'')',
  Updated=statement_timestamp(), UpdatedBy=100
WHERE AD_Column_ID=1002178 AND ColumnSQL ILIKE '%LEFT JOIN%';

-- C_Payment.C_Order_DocumentNos
UPDATE AD_Column SET ColumnSQL =
'(SELECT STRING_AGG(DISTINCT o.DocumentNo, '', '' ORDER BY o.DocumentNo) FROM C_AllocationLine al, C_AllocationHdr ah, C_InvoiceLine il, C_OrderLine ol, C_Order o WHERE al.C_Payment_ID=C_Payment.C_Payment_ID AND ah.C_AllocationHdr_ID=al.C_AllocationHdr_ID AND il.C_Invoice_ID=al.C_Invoice_ID AND ol.C_OrderLine_ID=il.C_OrderLine_ID AND o.C_Order_ID=ol.C_Order_ID AND ah.DocStatus=''CO'')',
  Updated=statement_timestamp(), UpdatedBy=100
WHERE AD_Column_ID=1002179 AND ColumnSQL ILIKE '%LEFT JOIN%';

-- ---------------------------------------------------------------------------
-- 2. C_Payment.AsignedAmt: the old subquery read all of C_Payment per row
--    (OR across a LEFT JOIN). Same result for every payment that does not
--    have both an invoice and allocate lines (0 such payments on 2026-12-10).
-- ---------------------------------------------------------------------------
UPDATE AD_Column SET ColumnSQL =
'((SELECT COALESCE(SUM(a.Amount),0) FROM C_PaymentAllocate a WHERE a.C_Payment_ID=C_Payment.C_Payment_ID) + COALESCE((SELECT f.GrandTotal FROM C_Invoice f WHERE f.C_Invoice_ID=C_Payment.C_Invoice_ID),0))',
  Updated=statement_timestamp(), UpdatedBy=100
WHERE AD_Column_ID=1001948 AND ColumnSQL ILIKE '%FROM C_Payment p%';

-- ---------------------------------------------------------------------------
-- 3. Indexes on foreign keys used by Cenamep views, columns and tabs.
-- ---------------------------------------------------------------------------
CREATE INDEX IF NOT EXISTS cen_wf_activity_tabrec    ON AD_WF_Activity (AD_Table_ID, Record_ID);
CREATE INDEX IF NOT EXISTS cen_gl_journalline_journal ON GL_JournalLine (GL_Journal_ID);
CREATE INDEX IF NOT EXISTS cen_allocationline_hdr    ON C_AllocationLine (C_AllocationHdr_ID);
CREATE INDEX IF NOT EXISTS cen_bankstmtline_payment  ON C_BankStatementLine (C_Payment_ID);
CREATE INDEX IF NOT EXISTS cen_requisitionline_req   ON M_RequisitionLine (M_Requisition_ID);
CREATE INDEX IF NOT EXISTS cen_requisitionline_ol    ON M_RequisitionLine (C_OrderLine_ID);
CREATE INDEX IF NOT EXISTS cen_paymentallocate_pay   ON C_PaymentAllocate (C_Payment_ID);
CREATE INDEX IF NOT EXISTS cen_t_reportstmtcds_pinst ON T_ReportStatementCDS (AD_PInstance_ID);

-- ---------------------------------------------------------------------------
-- 4. M_Requisition_View: drop two joins whose columns were never selected
--    (C_Activity ail, C_AllocationHdr ah; both on primary keys, so the rows
--    returned are the same).
-- ---------------------------------------------------------------------------
CREATE OR REPLACE VIEW M_Requisition_View AS
 SELECT mr.m_requisition_id,
    mr.ad_client_id,
    mr.ad_org_id,
    mr.isactive,
    mr.created,
    mr.createdby,
    mr.updated,
    mr.updatedby,
    mr.documentno,
    mr.description,
    mr.help,
    mr.ad_user_id,
    mr.m_pricelist_id,
    mr.m_warehouse_id,
    mr.isapproved,
    mr.priorityrule,
    mr.daterequired,
    mr.totallines,
    mr.docaction,
    mr.docstatus,
    mr.processing,
    mr.processed,
    mr.posted,
    mr.datedoc,
    mr.c_doctype_id,
    mr.processedon,
    mr.m_requisition_uu,
    mr.c_activity_id,
    mr.isapprovedlevel2,
    mr.isapprovedlevel3,
    mr.adjudicationtype,
    mr.msgtext,
    mr.internal_status_requisition,
    mr.assigned_to,
    mr.purchasetype,
    mr.paymenttype,
    mrl.line,
    mrl.qty,
    mrl.m_product_id,
    mrl.description AS descriptionline,
    mrl.priceactual,
    mrl.linenetamt,
    mrl.c_orderline_id,
    mrl.m_attributesetinstance_id,
    mrl.c_charge_id,
    mrla.c_activity_id AS mrl_c_activity_id,
    mrl.c_bpartner_id,
    mrl.c_uom_id,
    ol.qtyentered AS order_qtyentered,
    ol.priceentered AS order_priceentered,
    ol.description AS order_description,
    ol.linenetamt AS order_linenetamt,
    o.c_bpartner_id AS order_bpartner,
    re.name AS order_internalstatus,
    o.c_order_id,
    o.docstatus AS order_docstatus,
    o.totallines AS order_totallines,
    o.grandtotal AS order_grandtotal,
    ap1.name AS approval1,
    ap1.updated AS approvaldate1,
    ap2.name AS approval2,
    ap2.updated AS approvaldate2,
    i.c_invoice_id,
    i.documentno AS invoice_documentno,
    i.docstatus AS invoice_docstatus,
    i.dateacct AS invoice_dateacct,
    i.grandtotal AS invoice_grandtotal,
    il.line AS invoiceline_line,
    il.description AS invoiceline_description,
    il.qtyinvoiced AS invoiceline_qtyinvoiced,
    il.priceactual AS invoiceline_priceactual,
    il.taxamt AS invoiceline_taxamt,
    il.linetotalamt AS invoiceline_linetotalamt,
    il.c_activity_id AS invoiceline_c_activity_id,
    p.documentno AS payment_documentno,
    p.docstatus AS payment_docstatus,
    p.dateacct AS payment_dateacct,
    p.description AS payment_description,
    p.c_activity_id AS payment_c_activity_id,
    p.payamt AS payment_payamt,
    p.depositno AS payment_depositno,
    p.checkno AS payment_checkno,
    p.c_bpartner_id AS payment_c_bpartner_id,
    p.payto AS payment_payto,
    p.c_payment_id
   FROM m_requisition mr
     LEFT JOIN m_requisitionline mrl ON mr.m_requisition_id = mrl.m_requisition_id
     LEFT JOIN c_activity mrla ON mrla.c_activity_id = mrl.c_activity_id
     LEFT JOIN c_orderline ol ON mrl.c_orderline_id = ol.c_orderline_id
     LEFT JOIN c_order o ON o.c_order_id = ol.c_order_id
     LEFT JOIN ad_ref_list re ON o.internalstatus::text = re.value::text AND re.ad_reference_id = 1000002::numeric
     LEFT JOIN ( SELECT DISTINCT ON (wf.record_id) u.name,
            wf.updated,
            wf.record_id
           FROM ad_wf_activity wf
             JOIN ad_user u ON u.ad_user_id = wf.ad_user_id
          WHERE wf.ad_table_id = 702::numeric AND wf.processed = 'Y'::bpchar AND wf.textmsg::text ~~ '%=Y%'::text AND (wf.ad_wf_node_id = ANY (ARRAY[1000003::numeric, 1000004::numeric, 1000001::numeric, 1000002::numeric, 1000009::numeric]))
          ORDER BY wf.record_id, wf.updated DESC) ap1 ON ap1.record_id = mr.m_requisition_id
     LEFT JOIN ( SELECT DISTINCT ON (wf.record_id) u.name,
            wf.updated,
            wf.record_id
           FROM ad_wf_activity wf
             JOIN ad_user u ON u.ad_user_id = wf.ad_user_id
          WHERE wf.ad_table_id = 702::numeric AND wf.processed = 'Y'::bpchar AND wf.textmsg::text ~~ '%=Y%'::text AND (wf.ad_wf_node_id = ANY (ARRAY[1000002::numeric, 1000008::numeric, 1000007::numeric, 1000006::numeric]))
          ORDER BY wf.record_id, wf.updated DESC) ap2 ON ap2.record_id = mr.m_requisition_id
     LEFT JOIN c_invoiceline il ON il.c_orderline_id = ol.c_orderline_id
     LEFT JOIN c_invoice i ON i.c_invoice_id = il.c_invoice_id
     LEFT JOIN c_allocationline al ON al.c_invoice_id = i.c_invoice_id
     LEFT JOIN c_payment p ON p.c_payment_id = al.c_payment_id
;

-- ---------------------------------------------------------------------------
-- 5. Budget dashboard charts (Presupuestado Vs Gastado): use the current
--    fiscal year instead of C_Year_ID 1000002 (2019).
-- ---------------------------------------------------------------------------
UPDATE AD_ChartDatasource SET WhereClause = REPLACE(WhereClause, 'f.c_year_id = 1000002',
  'f.c_year_id = (SELECT y.C_Year_ID FROM C_Year y WHERE y.C_Calendar_ID=1000000 AND y.FiscalYear=TO_CHAR(now(),''YYYY''))'),
  Updated=statement_timestamp(), UpdatedBy=100
WHERE AD_Chart_ID IN (1000001,1000002) AND WhereClause LIKE '%f.c_year_id = 1000002%';

-- ---------------------------------------------------------------------------
-- 6. Housekeeping for T_ReportStatementCDS, copied from the core
--    T_ReportStatement one (keeps 7 days). The scheduler is created
--    INACTIVE: activating it deletes the old temporary rows.
-- ---------------------------------------------------------------------------
INSERT INTO AD_HouseKeeping (AD_HouseKeeping_ID, AD_Client_ID, AD_Org_ID, AD_Table_ID, Created, CreatedBy,
  IsActive, IsExportXMLBackup, IsSaveInHistoric, LastDeleted, Name, Processing, Updated, UpdatedBy,
  Value, WhereClause, AD_HouseKeeping_UU)
SELECT nextidfunc(53168,'N'), 0, 0, t.AD_Table_ID, statement_timestamp(), 100,
  'Y', 'N', 'N', 0, 'Delete T_ReportStatementCDS records preserving last week', 'N', statement_timestamp(), 100,
  'T_ReportStatementCDS', 'AD_PInstance_ID IN (SELECT AD_PInstance_ID FROM AD_PInstance WHERE Created <= SYSDATE - 7)',
  'c3e1a6a2-5c1b-4f2e-9a41-ce0000000001'
FROM AD_Table t
WHERE t.TableName='T_ReportStatementCDS'
  AND NOT EXISTS (SELECT 1 FROM AD_HouseKeeping WHERE AD_HouseKeeping_UU='c3e1a6a2-5c1b-4f2e-9a41-ce0000000001');

INSERT INTO AD_Scheduler (AD_Scheduler_ID, AD_Client_ID, AD_Org_ID, IsActive, Created, CreatedBy, Updated, UpdatedBy,
  Name, AD_Process_ID, Supervisor_ID, KeepLogDays, Processing, AD_Schedule_ID, AD_Scheduler_UU)
SELECT nextidfunc(863,'N'), 0, 0, 'N', statement_timestamp(), 100, statement_timestamp(), 100,
  'Housekeeping T_ReportStatementCDS', s.AD_Process_ID, s.Supervisor_ID, s.KeepLogDays, 'N', s.AD_Schedule_ID,
  'c3e1a6a2-5c1b-4f2e-9a41-ce0000000002'
FROM AD_Scheduler s
WHERE s.AD_Scheduler_ID=50005
  AND NOT EXISTS (SELECT 1 FROM AD_Scheduler WHERE AD_Scheduler_UU='c3e1a6a2-5c1b-4f2e-9a41-ce0000000002');

INSERT INTO AD_Scheduler_Para (AD_Scheduler_ID, AD_Process_Para_ID, AD_Client_ID, AD_Org_ID, IsActive,
  Created, CreatedBy, Updated, UpdatedBy, ParameterDefault, Description, AD_Scheduler_Para_UU)
SELECT s.AD_Scheduler_ID, p.AD_Process_Para_ID, 0, 0, 'Y', statement_timestamp(), 100, statement_timestamp(), 100,
  h.AD_HouseKeeping_ID::varchar, 'AD_HouseKeeping_ID=T_ReportStatementCDS', 'c3e1a6a2-5c1b-4f2e-9a41-ce0000000003'
FROM AD_Scheduler s, AD_Scheduler_Para p, AD_HouseKeeping h
WHERE s.AD_Scheduler_UU='c3e1a6a2-5c1b-4f2e-9a41-ce0000000002'
  AND p.AD_Scheduler_ID=50005
  AND h.AD_HouseKeeping_UU='c3e1a6a2-5c1b-4f2e-9a41-ce0000000001'
  AND NOT EXISTS (SELECT 1 FROM AD_Scheduler_Para WHERE AD_Scheduler_Para_UU='c3e1a6a2-5c1b-4f2e-9a41-ce0000000003');

ANALYZE AD_WF_Activity, GL_JournalLine, C_AllocationLine, C_BankStatementLine, M_RequisitionLine, C_PaymentAllocate, T_ReportStatementCDS;

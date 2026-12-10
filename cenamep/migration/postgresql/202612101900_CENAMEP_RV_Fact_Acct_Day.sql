-- Restores the CENAMEP columns of RV_Fact_Acct_Day that the core migration
-- 202512161553_IDEMPIERE-6776 dropped when it recreated the view.
-- Keeps the Release 13 core columns first, in core order, and appends the
-- Release 10 CENAMEP columns (AD_Table_ID, Record_ID, Description, Reference,
-- TableName, OrderNo) used by the Libro Mayor / Libro Diario print formats.
-- Same logic as the Release 10 view: one row per document (grouped by
-- AD_Table_ID, Record_ID) and table name from the es_PA translation.
-- CREATE OR REPLACE only appends columns, so it can be re-run safely.
SET search_path = adempiere;

CREATE OR REPLACE VIEW RV_Fact_Acct_Day AS
SELECT fact_acct.ad_client_id, fact_acct.ad_org_id, fact_acct.c_acctschema_id, fact_acct.account_id,
    firstof(fact_acct.dateacct, 'DD') AS dateacct,
    fact_acct.c_period_id, fact_acct.gl_category_id, fact_acct.gl_budget_id, fact_acct.c_tax_id, fact_acct.m_locator_id,
    fact_acct.postingtype, fact_acct.c_currency_id,
    sum(fact_acct.amtsourcedr) AS amtsourcedr, sum(fact_acct.amtsourcecr) AS amtsourcecr,
    sum(fact_acct.amtsourcedr - fact_acct.amtsourcecr) AS amtsource,
    sum(fact_acct.amtacctdr) AS amtacctdr, sum(fact_acct.amtacctcr) AS amtacctcr,
    sum(fact_acct.amtacctdr - fact_acct.amtacctcr) AS amtacct,
    CASE WHEN sum(fact_acct.amtsourcedr - fact_acct.amtsourcecr) = 0 THEN 0
         ELSE sum(fact_acct.amtacctdr - fact_acct.amtacctcr) / sum(fact_acct.amtsourcedr - fact_acct.amtsourcecr) END AS rate,
    fact_acct.m_product_id, fact_acct.c_bpartner_id, fact_acct.ad_orgtrx_id, fact_acct.c_locfrom_id, fact_acct.c_locto_id,
    fact_acct.c_salesregion_id, fact_acct.c_project_id, fact_acct.c_campaign_id, fact_acct.c_activity_id,
    fact_acct.user1_id, fact_acct.user2_id, fact_acct.a_asset_id,
    fact_acct.customfieldtext1, fact_acct.customfieldtext2, fact_acct.customfieldtext3, fact_acct.customfieldtext4,
    fact_acct.m_attributesetinstance_id, fact_acct.c_charge_id, fact_acct.c_costcenter_id, fact_acct.c_department_id,
    fact_acct.c_employee_id, fact_acct.m_warehouse_id,
    -- CENAMEP columns
    fact_acct.ad_table_id,
    fact_acct.record_id,
    max(fact_acct.description::text) AS description,
    max("left"(fact_acct.description::text, strpos(fact_acct.description::text, '(') - 1)) AS reference,
    t.name AS tablename,
    CASE WHEN fact_acct.ad_table_id = 259 THEN (SELECT c_order.documentno FROM c_order WHERE c_order.c_order_id = fact_acct.record_id)
    WHEN fact_acct.ad_table_id = 318 THEN (SELECT string_agg(DISTINCT o.documentno::text, ', ') FROM c_invoice i LEFT JOIN c_invoiceline il ON il.c_invoice_id = i.c_invoice_id LEFT JOIN c_orderline ol ON ol.c_orderline_id = il.c_orderline_id LEFT JOIN c_order o ON o.c_order_id = ol.c_order_id WHERE i.c_invoice_id = fact_acct.record_id)::varchar
    WHEN fact_acct.ad_table_id = 335 THEN (SELECT string_agg(DISTINCT o.documentno::text, ', ') FROM c_payment p LEFT JOIN c_allocationline al ON al.c_payment_id = p.c_payment_id LEFT JOIN c_invoice i ON i.c_invoice_id = al.c_invoice_id LEFT JOIN c_invoiceline il ON il.c_invoice_id = i.c_invoice_id LEFT JOIN c_orderline ol ON ol.c_orderline_id = il.c_orderline_id LEFT JOIN c_order o ON o.c_order_id = ol.c_order_id WHERE p.c_payment_id = fact_acct.record_id)::varchar
    WHEN fact_acct.ad_table_id = 702 THEN (SELECT string_agg(DISTINCT o.documentno::text, ', ') FROM m_requisition r LEFT JOIN m_requisitionline rl ON rl.m_requisition_id = r.m_requisition_id LEFT JOIN c_orderline ol ON ol.c_orderline_id = rl.c_orderline_id LEFT JOIN c_order o ON o.c_order_id = ol.c_order_id WHERE r.m_requisition_id = fact_acct.record_id)::varchar
    WHEN fact_acct.ad_table_id = 735 THEN (SELECT string_agg(DISTINCT o.documentno::text, ', ') FROM c_allocationhdr ah LEFT JOIN c_allocationline al ON al.c_allocationhdr_id = ah.c_allocationhdr_id LEFT JOIN c_invoice i ON i.c_invoice_id = al.c_invoice_id LEFT JOIN c_invoiceline il ON il.c_invoice_id = i.c_invoice_id LEFT JOIN c_orderline ol ON ol.c_orderline_id = il.c_orderline_id LEFT JOIN c_order o ON o.c_order_id = ol.c_order_id WHERE ah.c_allocationhdr_id = fact_acct.record_id)::varchar
    ELSE ''::varchar END AS orderno
FROM fact_acct
JOIN ad_table_trl t ON t.ad_table_id = fact_acct.ad_table_id AND t.ad_language = 'es_PA'
GROUP BY fact_acct.ad_client_id, fact_acct.ad_org_id, fact_acct.c_acctschema_id, fact_acct.account_id, firstof(fact_acct.dateacct, 'DD'), fact_acct.c_period_id, fact_acct.gl_category_id, fact_acct.gl_budget_id, fact_acct.c_tax_id, fact_acct.m_locator_id, fact_acct.postingtype, fact_acct.c_currency_id, fact_acct.m_product_id, fact_acct.c_bpartner_id, fact_acct.ad_orgtrx_id, fact_acct.c_locfrom_id, fact_acct.c_locto_id, fact_acct.c_salesregion_id, fact_acct.c_project_id, fact_acct.c_campaign_id, fact_acct.c_activity_id, fact_acct.user1_id, fact_acct.user2_id, fact_acct.a_asset_id, fact_acct.customfieldtext1, fact_acct.customfieldtext2, fact_acct.customfieldtext3, fact_acct.customfieldtext4, fact_acct.m_attributesetinstance_id, fact_acct.c_charge_id, fact_acct.c_costcenter_id, fact_acct.c_department_id, fact_acct.c_employee_id, fact_acct.m_warehouse_id,
    fact_acct.ad_table_id, fact_acct.record_id, t.name;

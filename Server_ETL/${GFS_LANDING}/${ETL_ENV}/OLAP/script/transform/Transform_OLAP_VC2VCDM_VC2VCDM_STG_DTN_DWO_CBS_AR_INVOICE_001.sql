/*#######################################################################
#  Script          :  Transform_OLAP_VC2VCDM_STG_DTN_DWO_CBS_AR_INVOICE_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VC2VCDM_STG_DTN_DWO_CBS_AR_INVOICE
#  Developer       :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  CLYMAPPO.VC2VCDM_STG_DTN_DWO_CBS_AR_INVOICE
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDWACS
#      ${DB_COMMON}   =  EDWACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Wattanachai P.          2025-03-10      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/   

 --STEP 1 DELETE BEFORE INSERT DATA TO TABLE--
SELECT DROP_PARTITIONS ('DTPVTT.VC2VCDM_STG_DTN_DWO_CBS_AR_INVOICE','${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE);

 --STEP 2 INSERT DATA TO TABLE--
INSERT INTO DTPVTT.VC2VCDM_STG_DTN_DWO_CBS_AR_INVOICE
(  file_id,
  file_name,
  invoice_id,
  invoice_no,
  file_date,
  execution_id,
  load_date,
  load_user,
  parent_invoice_id,
  trans_type,
  channel_id,
  acct_id,
  comp_cd,
  process_name,
  pri_identity,
  invoice_amt,
  open_amt,
  invoice_date,
  tax_amt,
  dispute_amt,
  dispute_tax_amt,
  pending_cr_amt,
  due_date,
  invoice_status,
  bill_cycle_id,
  trans_id,
  aod_status,
  close_date,
  reason_code,
  remark,
  oper_id,
  dept_id,
  last_update_date,
  entry_date,
  open_tax_amt,
  invoice_type,
  ext_property,
  whtinvoiceflag

)
SELECT 
  file_id,
  file_name,
  invoice_id,
  invoice_no,
  file_date,
  execution_id,
  load_date,
  load_user,
  parent_invoice_id,
  trans_type,
  channel_id,
  acct_id,
  comp_cd,
  process_name,
  VoltageSecureAccess(pri_identity USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf')  as  pri_identity,
  invoice_amt,
  open_amt,
  invoice_date,
  tax_amt,
  dispute_amt,
  dispute_tax_amt,
  pending_cr_amt,
  due_date,
  invoice_status,
  bill_cycle_id,
  trans_id,
  aod_status,
  close_date,
  reason_code,
  remark,
  oper_id,
  dept_id,
  last_update_date,
  entry_date,
  open_tax_amt,
  invoice_type,
  ext_property,
  whtinvoiceflag
FROM dtpvto.dwo_cbs_ar_invoice;

    where file_date = '${DATE_DATE}';
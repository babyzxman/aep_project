--*******************************************************************************
--   Script         : Transform_OLAP_PMT_DWR_CBS_AR_LOG_TRX_DETAIL_001.sql
--   Developer      : Nattpon Boonpetch
--   SA             : Gun Thep-injai
--   Create date    : 2020-08-09
--   Description    : Transaction Pospaid payment
--  
--   ------------------------------------------------------------------------------
--   DEPENDENTCY :
--     ${DB_BASE}   = DTPVTB
--     ${DB_STAGE}  = DTPVTT
--     ${DB_COMMON} = DTPVTC
--     ${DB_ODS}    = DTPVTO
--   ------------------------------------------------------------------------------
--    Version   Changed By            Dated            Descriptions
--    1.0       Gun.T                 2020-08-09       Initail Version
--   
-- *******************************************************************************
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
(
    log_id
    ,log_trx_detail_id
    ,comp_cd
    ,trans_type
    ,credit_id
    ,invoice_no
    ,invoice_id
    ,invoice_detail_id
    ,invoice_trans_type
    ,invoice_service_type
    ,trx_amt
    ,tax_amt
    ,entry_date
    ,src_trans_id
    ,pri_identity
    ,with_tax1
    ,with_tax3
    ,with_tax5
    ,file_name
    ,file_date
    ,dw_last_update_time
    ,EXECUTION_ID
)
select 
     log_id
    ,log_trx_detail_id
    ,comp_cd
    ,trans_type
    ,credit_id
    ,invoice_no
    ,invoice_id
    ,invoice_detail_id
    ,invoice_trans_type
    ,invoice_service_type
    ,trx_amt
    ,tax_amt
    ,entry_date
    ,src_trans_id
    ,pri_identity
    ,with_tax1
    ,with_tax3
    ,with_tax5
    ,file_name
    ,file_date
    ,CURRENT_TIMESTAMP(0) AS dw_last_update_time
    ,${EXECUTION_ID}
from ${DB_ODS}.DWO_CBS_AR_LOG_TRX_DETAIL
WHERE FILE_DATE = '${DATE_DATE}'::date;

--*******************************************************************************
--   Script         : Transform_OLAP_PMT_DWR_CBS_AR_LOG_TRX_001.sql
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
  ,acct_id       
  ,pri_identity  
  ,paid_flag     
  ,trans_id      
  ,trans_type    
  ,batch_no      
  ,channel_id    
  ,ext_trans_id  
  ,ext_trans_type
  ,trx_amt       
  ,tax_amt       
  ,unapplied_amt 
  ,open_amt      
  ,dispute_amt   
  ,writeoff_amt  
  ,pending_cr_amt
  ,ar_balance    
  ,receipt_no    
  ,src_trans_id  
  ,reason_code   
  ,remark        
  ,trans_date    
  ,entry_date    
  ,status        
  ,oper_id       
  ,dept_id       
  ,reservex      
  ,invoice_id    
  ,invoice_no    
  ,ext_property  
  ,comp_cd       
  ,file_date           
  ,dw_last_update_time
  ,execution_id  
)
select 
   log_id        
  ,acct_id       
  ,pri_identity  
  ,paid_flag     
  ,trans_id      
  ,trans_type    
  ,batch_no      
  ,channel_id    
  ,ext_trans_id  
  ,ext_trans_type
  ,trx_amt       
  ,tax_amt       
  ,unapplied_amt 
  ,open_amt      
  ,dispute_amt   
  ,writeoff_amt  
  ,pending_cr_amt
  ,ar_balance    
  ,receipt_no    
  ,src_trans_id  
  ,reason_code   
  ,remark        
  ,trans_date    
  ,entry_date    
  ,status        
  ,oper_id       
  ,dept_id       
  ,reservex      
  ,invoice_id    
  ,invoice_no    
  ,ext_property  
  ,comp_cd       
  ,file_date          
  ,CURRENT_TIMESTAMP(0) AS dw_last_update_time 
  ,${EXECUTION_ID}
from ${DB_ODS}.DWO_CBS_AR_LOG_TRX
WHERE FILE_DATE = '${DATE_DATE}'::date -- Business date




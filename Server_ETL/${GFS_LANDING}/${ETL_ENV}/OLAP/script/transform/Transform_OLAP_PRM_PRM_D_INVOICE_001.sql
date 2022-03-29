/*******************************************************************************
  Script     : Transform_OLAP_PRM_PRM_D_PARTNER_PROFILE_001.sql
  Developer  : Nut
  Create date: 9-JULY-2020
  Description:
*******************************************************************************/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
(
     INVOICE_ID
    ,INVOICE_NO
    ,PARENT_INVOICE_ID
    ,TRANS_TYPE
    ,CHANNEL_ID
    ,ACCT_ID
    ,PRI_IDENTITY
    ,INVOICE_AMT
    ,OPEN_AMT
    ,INVOICE_DATE
    ,DUE_DATE
    ,INVOICE_STATUS
    ,BILL_CYCLE_ID
    ,TRANS_ID
    ,TAX_AMT
    ,DISPUTE_AMT
    ,DISPUTE_TAX_AMT
    ,PENDING_CR_AMT
    ,AOD_STATUS
    ,CLOSE_DATE
    ,REASON_CODE
    ,REMARK
    ,OPER_ID
    ,DEPT_ID
    ,LAST_UPDATE_DATE
    ,ENTRY_DATE
    ,OPEN_TAX_AMT
    ,INVOICE_TYPE
    ,EXT_PROPERTY
    ,WHTINVOICEFLAG
    ,COMP_CD
    ,FILE_ID
    ,FILE_DATE
    ,EXECUTION_ID
)
select
    INVOICE_ID
    ,INVOICE_NO
    ,PARENT_INVOICE_ID
    ,TRANS_TYPE
    ,CHANNEL_ID
    ,ACCT_ID
    ,PRI_IDENTITY
    ,INVOICE_AMT
    ,OPEN_AMT
    ,INVOICE_DATE
    ,DUE_DATE
    ,INVOICE_STATUS
    ,BILL_CYCLE_ID
    ,TRANS_ID
    ,TAX_AMT
    ,DISPUTE_AMT
    ,DISPUTE_TAX_AMT
    ,PENDING_CR_AMT
    ,AOD_STATUS
    ,CLOSE_DATE
    ,REASON_CODE
    ,REMARK
    ,OPER_ID
    ,DEPT_ID
    ,LAST_UPDATE_DATE
    ,ENTRY_DATE
    ,OPEN_TAX_AMT
    ,INVOICE_TYPE
    ,EXT_PROPERTY
    ,WHTINVOICEFLAG
    ,COMP_CD
    ,FILE_ID
    ,FILE_DATE
    ,${EXECUTION_ID} as EXECUTION_ID
FROM ${DB_ODS}.DWO_CBS_AR_INVOICE AS INV
WHERE FILE_DATE = '${DATE_ID}'::date;


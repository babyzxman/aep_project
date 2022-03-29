/* #######################################################################
#  Script        :  Transform_OLAP_SCD1_SCD1_DWR_CBS_AR_INVOICE_DETAIL_EXTRNL_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  SCD1_DWR_CBS_AR_INVOICE_DETAIL_EXTRNL
#  Team          :  BI
#  Developer     :  Sunisa N.
#  SA            :  
#  Description   :  SQL Script for SCD1
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script for Mercury Project
#  Target Table  :  DTPVTB.DWR_CBS_AR_INVOICE_DETAIL_EXTRNL
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Sunisa N.        2021-11-26         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */


/* -------------------------------------------------------------
--TRUNCATE => DTPVTT.DWR_CBS_AR_INVOICE_DETAIL_EXTRNL_SCD1
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
--Insert/Update => DWR_CBS_AR_INVOICE_DETAIL_EXTRNL
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
       INVOICE_DETAIL_ID
      ,INVOICE_ID
      ,PARENT_INVOICE_DETAIL_ID
      ,ACCT_ID
      ,PRI_IDENTITY
      ,TRANS_TYPE
      ,BILL_CYCLE_ID
      ,CHARGE_CODE_TYPE
      ,SERVICE_TYPE
      ,CHARGE_AMT
      ,OPEN_AMT
      ,TAX_AMT
      ,DISPUTE_AMT
      ,DISPUTE_TAX_AMT
      ,PENDING_CR_AMT
      ,INVOICE_DETAIL_STATUS
      ,LAST_UPDATE_DATE
      ,ENTRY_DATE
      ,START_DT
      ,END_DT
      ,OPEN_TAX_AMT
      ,WITH_TAXRATE
      ,WITH_TAX1
      ,WITH_TAX3
      ,WITH_TAX5
      ,OPEN_WITH_TAX1
      ,OPEN_WITH_TAX3
      ,OPEN_WITH_TAX5
      ,FILE_NAME
      ,FILE_DATE
      ,BUSINESS_DATE
)
SELECT
       INV.INVOICE_DETAIL_ID
      ,INV.INVOICE_ID
      ,INV.PARENT_INVOICE_DETAIL_ID
      ,INV.ACCT_ID
      ,INV.PRI_IDENTITY
      ,INV.TRANS_TYPE
      ,INV.BILL_CYCLE_ID
      ,INV.CHARGE_CODE_TYPE
      ,INV.SERVICE_TYPE
      ,INV.CHARGE_AMT
      ,INV.OPEN_AMT
      ,INV.TAX_AMT
      ,INV.DISPUTE_AMT
      ,INV.DISPUTE_TAX_AMT
      ,INV.PENDING_CR_AMT
      ,INV.INVOICE_DETAIL_STATUS
      ,INV.LAST_UPDATE_DATE
      ,INV.ENTRY_DATE
      ,INV.START_DT
      ,INV.END_DT
      ,INV.OPEN_TAX_AMT
      ,INV.WITH_TAXRATE
      ,INV.WITH_TAX1
      ,INV.WITH_TAX3
      ,INV.WITH_TAX5
      ,INV.OPEN_WITH_TAX1
      ,INV.OPEN_WITH_TAX3
      ,INV.OPEN_WITH_TAX5
      ,INV.FILE_NAME
      ,INV.FILE_DATE
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM  ${DB_ODS}.DWO_CBS_AR_INVOICE_DETAIL AS INV
LEFT  JOIN ${DB_BASE}.DWR_CBS_AR_INVOICE_DETAIL_EXTRNL AS TGT
ON    INV.INVOICE_DETAIL_ID = TGT.INVOICE_DETAIL_ID
WHERE INV.FILE_DATE = '${NEXT_DATE_DATE}'::DATE
AND   INV.SERVICE_TYPE = '1826'
AND  (INV.LAST_UPDATE_DATE > TGT.LAST_UPDATE_DATE OR TGT.INVOICE_DETAIL_ID IS NULL);


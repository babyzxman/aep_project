/*#######################################################################
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD2_SCD2_DWR_INVOICE_BALANCE_HIST_001.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load SCD2
#
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DEVDB}    =  DTDVTT    ** TO READ FROM T2 TABLE              **
#      ${STGDB}    =  DTDVTT    ** STAGING WORK DB                    **
#      ${TEMPDB}   =  DTDVTT    ** TO CREATE TEMP TABLE               **
#      ${LOGDB}    =  DTDVTL    ** TO INSERT LOG TABLE                **
#      ${TGTDB}    =  DTDVTA    ** TO DELETE/INSERT/UPDATE T3         **
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Sasipin S.            2020-08-31      Initial Version
########################################################################*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
       BILL_INV_ID
      ,INVOICE_ID
      ,INVOICE_NO
      ,OPEN_AMT
      ,OPEN_TAX_AMT
      ,COMP_CD
      ,FILE_NAME
      ,FILE_DATE
      ,RCRD_STRT_DT
)
SELECT CASE WHEN EDW_INV.INV_ID IS NOT NULL THEN AR_INV.INVOICE_NO
            ELSE AR_INV.COMP_CD||'_'||AR_INV.INVOICE_NO END AS BILL_INV_ID
      ,AR_INV.INVOICE_ID
      ,AR_INV.INVOICE_NO
      ,AR_INV.OPEN_AMT/10000 AS OPEN_AMT
      ,AR_INV.OPEN_TAX_AMT/10000 AS OPEN_TAX_AMT
      ,AR_INV.COMP_CD
      ,AR_INV.FILE_NAME
      ,AR_INV.FILE_DATE
      ,'${DATE_DATE} 00:00:00' AS RCRD_STRT_DT
FROM  ${DB_ODS}.DWO_CBS_AR_INVOICE AS AR_INV

LEFT JOIN ${DB_BASE}.DEF_EDW_INVOICE AS EDW_INV
	ON AR_INV.INVOICE_NO = EDW_INV.INV_ID

WHERE AR_INV.FILE_DATE = DATE'${NEXT_DATE_DATE}' ;


/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD1_SCD1_DWR_CBS_AR_CUST_EXT_PRINT_SRC_001.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain daily master Sale Profile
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
#  1.0  Krailas s.            18-08-2020    Initial Version

########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => Staging Table 
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;


/*----------------------------------------------------------------
 --PREPARE ALL SOURCE "DWO_CBS_AR_CUST_EXT_PRINT_SRC" AND "DWO_CBS_AR_CUST_EXT_PRT_SRC_DOB"
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_AR_CUST_EXT_PRINT_SRC ON COMMIT PRESERVE ROWS AS
(SELECT *,'CBS' AS SRC_FLAG
FROM ${DB_ODS}.DWO_CBS_AR_CUST_EXT_PRINT_SRC
WHERE FILE_DATE = '${NEXT_DATE_DATE}'::DATE
        UNION ALL
SELECT *,'DOB' AS SRC_FLAG
FROM ${DB_ODS}.DWO_CBS_AR_CUST_EXT_PRT_SRC_DOB
WHERE FILE_DATE = '${DATE_DATE}'::DATE);

-----------DELETE FROM TARGET
DELETE FROM ${DB_BASE}.DWR_CBS_AR_CUST_EXT_PRINT_SRC
WHERE PRINT_REQ_SERIAL_NO||' '||COMP_CD IN (SELECT PRINT_REQ_SERIAL_NO||' '||COMP_CD FROM TEMP_AR_CUST_EXT_PRINT_SRC);


/* -------------------------------------------------------------
 --Insert/Update => Staging table
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 PRINT_REQ_SERIAL_NO,
 BATCH_NO,
 CHANNEL_ID,
 BILL_CYCLE_ID,
 TRANS_TYPE,
 PAYMENT_METHOD,
 INNER_SERIAL_NO,
 SRC_TRANS_DATE,
 SRC_TRANS_OPER_ID,
 SRC_TRANS_DEPT_ID,
 RECEIPT_NO,
 REQUEST_TYPE,
 CUST_ID,
 ACCT_ID,
 MSISDN,
 LANGUAGE_TYPE,
 CREATE_DATE,
 EXT_TRANS_TIME,
 STATUS,
 PRINT_STATUS,
 PRINT_COUNT,
 PRINT_FLAG,
 LAST_PRINT_DATE,
 CANCEL_FLAG,
 TRX_AMT,
 TAX_AMT,
 PRINT_OPER_ID,
 PRINT_DEPT_ID,
 DOCUMENT_TYPE,
 EXT_ATTR,
 COMPANY_CODE,
 PRINT_TYPE_ID,
 COMP_CD,
 SRC_FLAG,
 BUSINESS_DATE,
 FILE_DATE,
 FILE_NAME
)
SELECT
 PRINT_REQ_SERIAL_NO,
 BATCH_NO,
 CHANNEL_ID,
 BILL_CYCLE_ID,
 TRANS_TYPE,
 PAYMENT_METHOD,
 INNER_SERIAL_NO,
 SRC_TRANS_DATE,
 SRC_TRANS_OPER_ID,
 SRC_TRANS_DEPT_ID,
 RECEIPT_NO,
 REQUEST_TYPE,
 CUST_ID,
 ACCT_ID,
 MSISDN,
 LANGUAGE_TYPE,
 CREATE_DATE,
 EXT_TRANS_TIME,
 STATUS,
 PRINT_STATUS,
 PRINT_COUNT,
 PRINT_FLAG,
 LAST_PRINT_DATE,
 CANCEL_FLAG,
 TRX_AMT,
 TAX_AMT,
 PRINT_OPER_ID,
 PRINT_DEPT_ID,
 DOCUMENT_TYPE,
 EXT_ATTR,
 COMPANY_CODE,
 PRINT_TYPE_ID,
 COMP_CD,
 SRC_FLAG,
 '${DATE_DATE}'::DATE AS BUSINESS_DATE,
 FILE_DATE,
 FILE_NAME
FROM TEMP_AR_CUST_EXT_PRINT_SRC ;

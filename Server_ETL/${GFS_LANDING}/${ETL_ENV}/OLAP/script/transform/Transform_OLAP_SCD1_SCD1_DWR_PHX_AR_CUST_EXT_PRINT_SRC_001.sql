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
#  1.0  Varaporn L.            03-03-2025    	Initial Version
#  1.1 	Vorapoj P.			   02-04-2025		Rename ODS table
########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => Staging Table 
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;


/*----------------------------------------------------------------
 --PREPARE ALL SOURCE "DWO_PHX_CBS_AR_CUST_EXT_PRINT" AND "DWO_PHX_CBS_AR_CUST_EXT_PRINT_DOB"
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_AR_CUST_EXT_PRINT_SRC ON COMMIT PRESERVE ROWS AS
(SELECT *,'20' AS COMP_CD, 'REDAPPLE' AS SRC_FLAG
FROM ${DB_ODS}.dwo_phx_rabs_ar_cust_ext_print_src
WHERE FILE_DATE = '${DATE_DATE}'::DATE
        UNION ALL
SELECT *,'20' AS COMP_CD,'DOB' AS SRC_FLAG
FROM ${DB_ODS}.dwo_phx_dob_ar_cust_ext_print_src
WHERE FILE_DATE = '${DATE_DATE}'::DATE);

-----------DELETE FROM TARGET
DELETE FROM ${DB_BASE}.DWR_PHX_AR_CUST_EXT_PRINT_SRC
WHERE PRINT_REQ_SERIAL_NO||' '||COMP_CD IN (SELECT PRINT_REQ_SERIAL_NO||' '||COMP_CD FROM TEMP_AR_CUST_EXT_PRINT_SRC);


/* -------------------------------------------------------------
 --Insert/Update => Staging table
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 PRINT_REQ_SERIAL_NO,
 CHANNEL_ID,
 TRANS_TYPE,
 PAYMENT_METHOD,
 INNER_SERIAL_NO,
 SRC_TRANS_DATE,
 SRC_TRANS_OPER_ID,
 SRC_TRANS_DEPT_ID,
 RECEIPT_NO,
 ACCT_CODE,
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
 PRINT_TYPE_ID,
 COMP_CD,
 SRC_FLAG,
 BUSINESS_DATE,
 FILE_DATE,
 FILE_NAME
)
SELECT
 PRINT_REQ_SERIAL_NO,
 CHANNEL_ID,
 TRANS_TYPE,
 PAYMENT_METHOD,
 INNER_SERIAL_NO,
 SRC_TRANS_DATE,
 SRC_TRANS_OPER_ID,
 SRC_TRANS_DEPT_ID,
 RECEIPT_NO,
 ACCT_CODE,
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
 PRINT_TYPE_ID,
 COMP_CD,
 SRC_FLAG,
 '${DATE_DATE}'::DATE AS BUSINESS_DATE,
 FILE_DATE,
 FILE_NAME
FROM TEMP_AR_CUST_EXT_PRINT_SRC ;

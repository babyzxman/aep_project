/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_CBS_AR_CUST_ABB2COMP.sql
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
#  Version   	Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0  	Sasipin S.          09-09-2020  	Initial Version

########################################################################
***********************************************************************/


/* -------------------------------------------------------------
 --TRUNCATE => DWR_CBS_AR_CUST_ABB2COMP
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/*----------------------------------------------------------------
 --PREPARE ALL SOURCE "dim_cbs_ar_cust_abb2comp" AND "dwo_cbs_ar_cust_abb2comp_dob"
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_CBS_AR_CUST_ABB2COMP ON COMMIT PRESERVE ROWS AS
(SELECT *,'CBS' AS SRC_FLAG
FROM ${DB_ODS}.DIM_CBS_AR_CUST_ABB2COMP
WHERE FILE_DATE = '${NEXT_DATE_DATE}'::DATE
        UNION ALL
SELECT *,'DOB' AS SRC_FLAG
FROM ${DB_ODS}.DWO_CBS_AR_CUST_ABB2COMP_DOB
WHERE FILE_DATE = '${DATE_DATE}'::DATE);


/* -------------------------------------------------------------
 --Insert/Update => DWR_CBS_AR_CUST_ABB2COMP
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	REQUEST_ID,
	ORI_SERIAL_NO,
	NEW_SERIAL_NO,
	ORI_RECEIPT_NO,
	NEW_RECEIPT_NO,
	ORI_RECEIPT_TABLE,
	NEW_RECEIPT_TABLE,
	ORI_RECEIPT_DATE,
	NEW_RECEIPT_DATE,
	OPER_TYPE,
	ACCT_ID,
	ACCT_CODE,
	CUST_ID,
	SUB_ID,
	PRI_IDENTITY,
	PARTITION_ID,
	REQUEST_CHANNEL_ID,
	REQUEST_REASON_CODE,
	REQUEST_AMT,
	REQUEST_TAX_AMT,
	REQUEST_DATE,
	STATUS,
	ENTRY_DATE,
	OPER_ID,
	DEPT_ID,
	REMARK,
	COMP_CD,
	SRC_FLAG,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
)

SELECT
	REQUEST_ID,
	ORI_SERIAL_NO,
	NEW_SERIAL_NO,
	ORI_RECEIPT_NO,
	NEW_RECEIPT_NO,
	ORI_RECEIPT_TABLE,
	NEW_RECEIPT_TABLE,
	ORI_RECEIPT_DATE,
	NEW_RECEIPT_DATE,
	OPER_TYPE,
	ACCT_ID,
	ACCT_CODE,
	CUST_ID,
	SUB_ID,
	PRI_IDENTITY,
	PARTITION_ID,
	REQUEST_CHANNEL_ID,
	REQUEST_REASON_CODE,
	REQUEST_AMT,
	REQUEST_TAX_AMT,
	REQUEST_DATE,
	STATUS,
	ENTRY_DATE,
	OPER_ID,
	DEPT_ID,
	REMARK,
	COMP_CD,
	SRC_FLAG,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM TEMP_CBS_AR_CUST_ABB2COMP;



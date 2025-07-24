/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_PHX_CBS_AR_CUST_ABB2COMP.sql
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
#  1.0  	Rujipas P.          03-03-2025  	Initial Version
#  1.1		Vorapoj P.			02-04-2025		Rename ODS table
# 
########################################################################
***********************************************************************/


/* -------------------------------------------------------------
 --TRUNCATE => DWR_PHX_CBS_AR_CUST_ABB2COMP
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/*----------------------------------------------------------------
 --PREPARE ALL SOURCE "dwo_phx_cbs_ar_cust_abb2comp" AND "dwo_phx_cbs_ar_cust_abb2comp_dob"
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_CBS_AR_CUST_ABB2COMP ON COMMIT PRESERVE ROWS AS
(SELECT *
	,'REDAPPLE' AS SRC_FLAG
	,'20' AS COMP_CD
FROM ${DB_ODS}.dwo_phx_rabs_ar_cust_abb2comp
WHERE FILE_DATE = '${DATE_DATE}'::DATE
        UNION ALL
SELECT *
	,'DOB' AS SRC_FLAG
	,'20' AS COMP_CD
FROM ${DB_ODS}.dwo_phx_dob_ar_cust_abb2comp
WHERE FILE_DATE = '${DATE_DATE}'::DATE);


/* -------------------------------------------------------------
 --Insert/Update => DWR_PHX_CBS_AR_CUST_ABB2COMP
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
	ACCT_CODE,
	PRI_IDENTITY,
	REQUEST_CHANNEL_ID,
	REQUEST_AMT,
	REQUEST_TAX_AMT,
	ENTRY_DATE,
	OPER_ID,
	DEPT_ID,
	REMARK,
	SRC_FLAG,
	COMP_CD,		  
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
	ACCT_CODE,
	PRI_IDENTITY,
	REQUEST_CHANNEL_ID,
	REQUEST_AMT,
	REQUEST_TAX_AMT,
	ENTRY_DATE,
	OPER_ID,
	DEPT_ID,
	REMARK,
	SRC_FLAG,
	COMP_CD,		  
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM TEMP_CBS_AR_CUST_ABB2COMP;
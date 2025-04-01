/* #######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD1_SCD1_DWR_CCB_CS_PMPT_RWRD_001.sql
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
#  1.0  Sasipin  s.           	 21-08-2020    Initial Version
#  2.0    Kanokwan R.           2022-03-16      [Database Optimization]: change step Reduce update amount
######################################################################## */
/* -------------------------------------------------------------
 --TRUNCATE => DWR_DPDP_SUBSCRIPTION_PROFILE_REPORT
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_DPDP_SUBSCRIPTION_PROFILE_REPORT 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	MSISDN,
	SERVICE_ID,
	PRODUCT_ID,
	EFFECTIVE_DATETIME,
	EXPIRE_DATETIME,
	STATUS,
	PROMOTION,
	EXPIRE_REASON,
	COM_CODE,
    DPDP_SUBSCRIPTION_ID,
    PARTNER_NAME,
    LAST_UPDATE,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE 
	--,EXECUTION_ID,
    --PROCESS_NAME,
    --DW_LAST_UPDATE_TIME
)
/*
SELECT
    MSISDN,
	SERVICE_ID,
	PRODUCT_ID,
	EFFECTIVE_DATETIME,
	EXPIRE_DATETIME,
	STATUS,
	PROMOTION,
	EXPIRE_REASON,
	COM_CODE,
    FILE_NAME,
    FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
    --,PMPT.EXECUTION_ID AS EXECUTION_ID
    --,PMPT.PROCESS_NAME AS PROCESS_NAME
    --,PMPT.DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DIM_DPDP_SUBSCRIPTION_PROFILE_REPORT
WHERE FILE_DATE = '${DATE_DATE}'::date ;
*/ 

SELECT
        SRC.MSISDN,
        SRC.SERVICE_ID,
        SRC.PRODUCT_ID,
        SRC.EFFECTIVE_DATETIME,
        SRC.EXPIRE_DATETIME,
        SRC.STATUS,
        SRC.PROMOTION,
        SRC.EXPIRE_REASON,
        SRC.COM_CODE,
        SRC.DPDP_SUBSCRIPTION_ID,
        SRC.PARTNER_NAME,
        SRC.LAST_UPDATE,
        SRC.FILE_NAME,
        SRC.FILE_DATE,
        '${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM ${DB_ODS}.DIM_DPDP_SUBSCRIPTION_PROFILE_REPORT SRC
LEFT JOIN  ${DB_BASE}.DWR_DPDP_SUBSCRIPTION_PROFILE_REPORT TGT
ON    SRC.MSISDN = TGT.MSISDN
AND   SRC.SERVICE_ID = TGT.SERVICE_ID
AND   SRC.PRODUCT_ID = TGT.PRODUCT_ID
AND   SRC.EFFECTIVE_DATETIME = TGT.EFFECTIVE_DATETIME
AND   TGT.FILE_DATE = '${DATE_DATE}'::DATE -1  
WHERE SRC.FILE_DATE = '${DATE_DATE}'::DATE  
AND  ( TGT.MSISDN IS NULL
    OR COALESCE(SRC.EXPIRE_DATETIME,'1900-01-01 00:00:00') <> COALESCE(TGT.EXPIRE_DATETIME,'1900-01-01 00:00:00')
    OR COALESCE(SRC.STATUS,'-')            <> COALESCE(TGT.STATUS,'-')  
    OR COALESCE(SRC.PROMOTION,'-')         <> COALESCE(TGT.PROMOTION,'-')  
    OR COALESCE(SRC.EXPIRE_REASON,'-')     <> COALESCE(TGT.EXPIRE_REASON,'-')  
    OR COALESCE(SRC.COM_CODE,'-')          <> COALESCE(TGT.COM_CODE,'-')  
      );
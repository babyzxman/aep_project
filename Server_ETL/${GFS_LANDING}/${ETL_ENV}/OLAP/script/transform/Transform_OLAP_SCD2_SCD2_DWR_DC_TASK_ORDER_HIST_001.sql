/*#######################################################################
#  Script          :  Transform_OLAP_SCD2_SCD2_DWR_DC_TASK_ORDER_HIST_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SCD2_DWR_DC_TASK_ORDER_HIST.sql
#  Team            :  BI
#  Developer       :  Kanokwan R. 
#  SA              :  Piyawan Chanchotiyan
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTB.DWR_DC_TASK_ORDER_HIST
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
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0        Kanokwan R.        2020-11-03      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

/* -------------------------------------------------------------
 CREATE TABLE TEMP > TEMP_DWR_DC_TASK_ORDER_HIST_T1
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_DWR_DC_TASK_ORDER_HIST_T1 ON COMMIT PRESERVE ROWS AS 
SELECT 
	CAST(ODS.TASK_ORDER_ID AS INTEGER) 	AS TASK_ORDER_ID 
	,ODS.ACTION_CODE 
	,CAST(ODS.ACTUAL_DATE AS DATE) 		AS ACTUAL_DATE 
	,CAST(ODS.CANCEL_DATE AS DATE) 		AS CANCEL_DATE
	,CAST(ODS.PLAN_DATE AS DATE) 		AS PLAN_DATE 
	,CAST(ODS.CREATE_DATE AS DATE) 		AS CREATE_DATE
	,CAST(ACCOUNT.ACCOUNTCODE AS INTEGER)	AS ACCOUNTCODE
	,TRIM(ODS.MSISDN) 			AS MSISDN
	,ODS.GROUP_CODE
	,ODS.FILE_DATE
	,ODS.FILE_NAME
	,ODS.CREATE_DATE 			AS RCRD_STRT_DT
 FROM ${DB_ODS}.DWO_CBS_DC_TASK_ORDER 	ODS
 LEFT JOIN ${DB_BASE}.DWR_CBS_ACCOUNT	ACCOUNT
     ON ODS.ACCT_ID = ACCOUNT.ACCOUNTKEY
     AND ACCOUNT.APPLYTIME <= ODS.CREATE_DATE
     AND ODS.CREATE_DATE < ACCOUNT.EXPIRETIME
     AND ACCOUNT.COMP_CD ='20'
 WHERE ODS.FILE_DATE = '${NEXT_DATE_DATE}'::DATE;

---------FIND UPDATED RECORDS 
CREATE LOCAL TEMPORARY TABLE TEMP_DWR_DC_TASK_ORDER_HIST_T2 ON COMMIT PRESERVE ROWS AS
SELECT T1.* 
FROM TEMP_DWR_DC_TASK_ORDER_HIST_T1 AS T1 
INNER JOIN ${DB_BASE}.DWR_DC_TASK_ORDER_HIST AS HIST 
	ON T1.TASK_ORDER_ID = HIST.TASK_ORDER_ID
	AND T1.RCRD_STRT_DT = HIST.RCRD_STRT_DT
	AND HIST.RCRD_END_DT = '9999-12-31 23:59:59'::TIMESTAMP;

--------UPDATE RECORD 
UPDATE ${DB_BASE}.DWR_DC_TASK_ORDER_HIST
SET 	ACTION_CODE = UPD.ACTION_CODE
	,ACTUAL_DATE = UPD.ACTUAL_DATE
	,CANCEL_DATE = UPD.CANCEL_DATE
	,PLAN_DATE = UPD.PLAN_DATE
	,ACCOUNTCODE = UPD.ACCOUNTCODE
	,MSISDN = UPD.MSISDN
	,GROUP_CODE = UPD.GROUP_CODE
	,FILE_DATE = UPD.FILE_DATE
	,FILE_NAME = UPD.FILE_NAME
FROM TEMP_DWR_DC_TASK_ORDER_HIST_T2 AS UPD 
WHERE ${DB_BASE}.DWR_DC_TASK_ORDER_HIST.TASK_ORDER_ID <=> UPD.TASK_ORDER_ID
	AND ${DB_BASE}.DWR_DC_TASK_ORDER_HIST.RCRD_STRT_DT <=> UPD.RCRD_STRT_DT
	AND ${DB_BASE}.DWR_DC_TASK_ORDER_HIST.RCRD_END_DT = '9999-12-31 23:59:59'::TIMESTAMP;

/* -------------------------------------------------------------
 --Insert/Update => DWR_DC_TASK_ORDER_HIST
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
	TASK_ORDER_ID
	,ACTION_CODE
	,ACTUAL_DATE
	,CANCEL_DATE
	,PLAN_DATE
	,CREATE_DATE
	,ACCOUNTCODE
	,MSISDN
	,GROUP_CODE
	,FILE_DATE
	,FILE_NAME
	,RCRD_STRT_DT
)
SELECT 
	TASK_ORDER_ID
        ,ACTION_CODE
        ,ACTUAL_DATE
        ,CANCEL_DATE
        ,PLAN_DATE
        ,CREATE_DATE
        ,ACCOUNTCODE
        ,MSISDN
        ,GROUP_CODE
        ,FILE_DATE
	,FILE_NAME
        ,RCRD_STRT_DT
FROM TEMP_DWR_DC_TASK_ORDER_HIST_T1 ;

/*#######################################################################
#  Script          :  Transform_OLAP_SCD2_SCD2_DWR_TARGET_DATA_HIST_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DWR_TARGET_DATA_HIST.sql
#  Team            :  BI
#  Developer       :  Krailas S.
#  SA              :  
#  Description     :  Master for PREPAID DASHBOARD
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTB.DWR_TARGET_DATA_HIST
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
#  1.0       Krailas S.        	   2024-06-18      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/ 

/* -------------------------------------------------------------
 INSERT TO TARGET TABLE > DWR_TARGET_DATA_HIST
----------------------------------------------------------------*/
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME} (
	DATA_DATE
	,DATA_MONTH
	,DATA_YEAR
	,METRIC_CD
	,METRIC_NAME
	,METRIC_VALUES
	,COMP_CD
	,VERSION
	,AREA_CD
	,ARE_DESC
	,AREA_TYPE
	,FILE_NAME
	,FILE_DATE
	,BUSINESS_DATE
	,RCRD_STRT_DT 
)
SELECT   
	TO_DATE( DAY_ID, 'YYYY-MM-DD' ) AS DATA_DATE
	,DATA_MONTH
	,DATA_YEAR
	,METRIC_CD
	,METRIC_NAME
	,METRIC_VALUES
	,COMP_CD
	,VERSION
	,AREA_CD
	,ARE_DESC
	,AREA_TYPE
	,FILE_NAME
	,FILE_DATE
	,'${DATE_DATE}'::DATE as BUSINESS_DATE
	,'${DATE_DATE} 00:00:00' AS RCRD_STRT_DT  
FROM ${DB_ODS}.DIM_TARGET_DATA
WHERE FILE_DATE = '${DATE_DATE}'::DATE
;

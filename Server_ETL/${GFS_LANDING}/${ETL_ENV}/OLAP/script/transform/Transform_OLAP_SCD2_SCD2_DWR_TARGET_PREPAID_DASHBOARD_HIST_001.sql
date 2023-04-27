/*#######################################################################
#  Script          :  Transform_OLAP_SCD2_SCD2_DWR_TARGET_PREPAID_DASHBOARD_HIST_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DWR_TARGET_PREPAID_DASHBOARD_HIST.sql
#  Team            :  BI
#  Developer       :  Krailas S.
#  SA              :  
#  Description     :  Master for PREPAID DASHBOARD
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTB.DWR_TARGET_PREPAID_DASHBOARD_HIST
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
#  1.0       Krailas S.        	   2023-03-15      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/ 

/* -------------------------------------------------------------
 INSERT TO TARGET TABLE > DWR_TARGET_PREPAID_DASHBOARD_HIST
----------------------------------------------------------------*/
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME} (
	DAY_ID
	, PP_INFLOW_REV_M1
	, PP_INFLOW_REV_M2
	, PP_INFLOW_REV_M3
	, PP_INFLOW_REV_MX
	, TOURIST_REV
	, INFLOW_PO2PP_REV_M1
	, INFLOW_PO2PP_REV_M2
	, INFLOW_PO2PP_REV_M3
	, TOTAL_PP_REV
	,FILE_NAME
	,FILE_DATE
	,BUSINESS_DATE
	,RCRD_STRT_DT 
)
SELECT   
	DAY_ID::DATE as DAY_ID
	, PP_INFLOW_REV_M1
	, PP_INFLOW_REV_M2
	, PP_INFLOW_REV_M3
	, PP_INFLOW_REV_MX
	, TOURIST_REV
	, INFLOW_PO2PP_REV_M1
	, INFLOW_PO2PP_REV_M2
	, INFLOW_PO2PP_REV_M3
	, TOTAL_PP_REV
	,FILE_NAME
	,FILE_DATE
	,'${DATE_DATE}'::DATE as BUSINESS_DATE
	,'${DATE_DATE} 00:00:00' AS RCRD_STRT_DT  
FROM ${DB_ODS}.dwo_target_prepaid_dashboard
WHERE FILE_DATE = '${DATE_DATE}'::DATE
;

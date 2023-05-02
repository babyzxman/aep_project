/*#######################################################################
#  Script        :  Transform_OLAP_DASH_DASH_DAIL_PERF_PP_TGT_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  DASH_DAIL_PERF_PP_TGT
#  Team          :  BI
#  Developer     :  Krailas S.
#  SA            :  
#  Description   :  Dtac Prepaid Performance
#  ----------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3-DASH
#  Target Table  :  ${DB_AGG_DASH}.DAIL_PERF_PP_TGT
#  ----------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#      ${DB_AGG_DASH} =  DTPVTA_DASH
#  ----------------------------------------------------------------------
#  Change History:
#  Changed By       Date               Descriptions
#  ----------------------------------------------------------------------
#  Krailas S.      2023-03-14         Initial Version
#  ----------------------------------------------------------------------
########################################################################*/

DELETE FROM ${DB_AGG_DASH}.DAIL_PERF_PP_TGT
WHERE TARGET_DATE IN (
SELECT TO_DATE( DAY_ID, 'DD/MM/YYYY' ) AS TARGET_DATE
FROM ${DB_ODS}.dwo_target_prepaid_dashboard
WHERE FILE_DATE = '${DATE_DATE}'::DATE
);

/* -------------------------------------------------------------
 INSERT TO TARGET TABLE > DAIL_PERF_PP_TGT
----------------------------------------------------------------*/
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME} (
	TARGET_DATE
	,TARGET_AMNT
	,INFLOW_REVENUE
	,EXISTING_REVENUE
	,TOURIST_REVENUE
	,BUSINESS_DATE
)
SELECT   
	 TO_DATE( DAY_ID, 'DD/MM/YYYY' ) as TARGET_DATE
	,TOTAL_PP_REV as TARGET_AMNT 
	,(PP_INFLOW_REV_M1 + PP_INFLOW_REV_M2 + INFLOW_PO2PP_REV_M1 + INFLOW_PO2PP_REV_M2) as INFLOW_REVENUE
	,(PP_INFLOW_REV_M3 + PP_INFLOW_REV_MX + INFLOW_PO2PP_REV_M3) as EXISTING_REVENUE
	,TOURIST_REV as TOURIST_REVENUE
	,'${DATE_DATE}'::DATE as BUSINESS_DATE
FROM ${DB_ODS}.dwo_target_prepaid_dashboard
WHERE FILE_DATE = '${DATE_DATE}'::DATE
;

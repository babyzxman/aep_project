/*#######################################################################
#  Script          :  Transform_OLAP_DASH_DASH_03_DTAC_PREPAID_PERF_001.sql
#  Project         :  DTAC - DASHBOARD: Prepaid Daily Performance 01
#  Process name    :  DASH_03_DTAC_PREPAID_PERF
#  Team            :  BI
#  Developer       :  Sasipin S.
#  SA              :
#  Description     :  Prepaid Daily Performance 03
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  DTPVTA_DASH.CVM_PERF_PP_ACTV_DAIL
#                  :  DTPVTA_DASH.CVM_PERF_PP_RFLL_CHNL_DAIL
#  Ready to Target :  DTPVTT.CVM_PERF_PP_ACTV_DAIL_DASH
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_STAGE_CI} =  DTPVTT_CI
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#      ${DB_AGG_DASH} =  DTPVTA_DASH
#  ---------------------------------------------------------------------
#  Change History:
#  Version      Changed By              Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0          Sasipin S.              2021-09-01      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

------------------------------------------------------------------------------------------
--## PRE-VALIDATE ##
------------------------------------------------------------------------------------------


------------------------------------------------------------------------------------------
--## Version control ##
------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS MY_CALENDAR;
CREATE LOCAL TEMP TABLE MY_CALENDAR ON COMMIT PRESERVE ROWS AS (
SELECT
	TS::DATE CALENDAR_DATE
	,YEAR(TS::DATE) YEAR_OF_CALENDAR
	,MONTH(TS::DATE) MONTH_OF_YEAR
	,DAYOFWEEK(TS::DATE) DAY_OF_WEEK
	,DAYOFMONTH(TS::DATE) DAY_OF_MONTH
	,CAST(TO_CHAR(TS::DATE, 'YYYYMM') AS INT) AS MNTH_ID
FROM (
	SELECT CAST(ADD_MONTHS(TRUNC('${DATE_DATE}'::date + 1, 'YY'), -24) AS TIMESTAMP) AS TM -- Change -mm here
	UNION
	SELECT CAST(ADD_MONTHS(TRUNC('${DATE_DATE}'::date + 1, 'YY'), 24) - (1/24/60/60) AS TIMESTAMP) AS TM -- Change +mm here
	) AS T
	TIMESERIES TS AS '1 DAY' OVER (ORDER BY TM)
);

------------------------------------------------------------------------------------------
--## Running Date
------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS VOL_TEMP_RUN_DATE;
CREATE LOCAL TEMP TABLE VOL_TEMP_RUN_DATE ON COMMIT PRESERVE ROWS AS (
SELECT
	MNTH_ID
	,Cast(TO_CHAR(Add_Months(Cast(CALENDAR_DATE AS DATE), -1), 'YYYYMM') AS INT) AS PREV_M1_MNTH_ID
	,Cast(TO_CHAR(Add_Months(Cast(CALENDAR_DATE AS DATE), -2), 'YYYYMM') AS INT) AS PREV_M2_MNTH_ID
	,CALENDAR_DATE AS RUN_DATE
FROM MY_CALENDAR
WHERE CALENDAR_DATE BETWEEN  DATE'${DATE_DATE}' - 2 AND '${DATE_DATE}' )
;


------------------------------------------------------------------------------------------
-- ACTIVE
------------------------------------------------------------------------------------------
DELETE FROM DTPVTA_DASH.CVM_PERF_PP_ACTV_DAIL 
WHERE DAY_ID IN (SELECT RUN_DATE FROM VOL_TEMP_RUN_DATE);

INSERT INTO DTPVTT.CVM_PERF_PP_ACTV_DAIL_DASH
SELECT
	A.DAY_ID
	, CASE
		WHEN A.SIM_TYPE = 'Tourist' THEN 'Tourist SIM'
		WHEN A.SIM_TYPE IN ('Cambodia', 'Lao', 'Myanmar') THEN 'Migrant SIM'
		ELSE 'Mass SIM'
	END AS SIM_TYPE
	,A.REGION                        
	,A.PROVNC AS PROVINCE_EN
	,SUM(COALESCE(A.SALE_GROSSADD,0) +  COALESCE(A.PORTIN_GROSSADD,0) ) AS GROSSADD            
	,SUM(A.SALE_GROSSADD      ) AS SALE_GROSSADD              
	,SUM(A.PORTIN_GROSSADD    ) AS PORTIN_GROSSADD            
	,SUM(A.CHURN              ) AS CHURN
	,SUM(A.CLSE_CHURN_CNT     ) AS CLSE_CHURN_CNT
	,SUM(A.FRC_CHURN_CNT      ) AS FRC_CHURN_CNT
	,SUM(A.PORT_OUT_CNT       ) AS PORT_OUT_CNT
	,SUM(A.PO2PP_CNT          ) AS PO2PP_CNT
	,SUM(A.SLNT90D_CNT        ) AS SLNT90D_CNT
	,SUM(A.REJOINER_CNT       ) AS REJOINER_CNT
	,SUM(A.ACTL_DUR_MOU       ) AS ACTL_DUR_MOU
	,SUM(A.DATA_MB            ) AS DATA_MB
	,SUM(A.ACTV_TELENOR_NSUBR ) AS ACTV_TELENOR_NSUBR       
	,SUM(A.MTD_ACTIVE_CALLER  ) AS MTD_ACTIVE_CALLER    
	,SUM(A.ACTIVE_CALLER      ) AS ACTIVE_CALLER            
	,SUM(A.VOICE_CALLER       ) AS VOICE_CALLER             
	,SUM(A.DATA_CALLER        ) AS DATA_CALLER   
	,'${DATE_DATE}'::DATE AS BUSINESS_DATE 
FROM DTPVTA.CVM_PP_ALL_DAIL A
WHERE A.DAY_ID IN (SELECT RUN_DATE FROM VOL_TEMP_RUN_DATE)
GROUP BY 1, 2, 3, 4
;


------------------------------------------------------------------------------------------
-- PREPAID REFLL
------------------------------------------------------------------------------------------
DELETE FROM DTPVTA_DASH.CVM_PERF_PP_RFLL_CHNL_DAIL 
WHERE DAY_ID IN (SELECT RUN_DATE FROM VOL_TEMP_RUN_DATE);

INSERT INTO DTPVTA_DASH.CVM_PERF_PP_RFLL_CHNL_DAIL
SELECT
	A.DAY_ID
	,CASE 
		WHEN A.SIM_TYPE IN ('Cambodia', 'Myanmar') THEN 'Migrant SIM' 
		WHEN A.SIM_TYPE IN ('Tourist') THEN 'Tourist SIM' 
		ELSE 'Mass SIM' 
		END AS SIM_TYPE
	,A.CHANNEL
	,COALESCE(A.REGION ,'unknown') AS REGION_NM	
	,COALESCE(A.PROVNC , 'unknown') AS PROVINCE_EN
	,SUM(A.RFLL_AMNT)  AS RFLL_AMNT
	,SUM(A.RFLL_CNT)   AS RFLL_CNT
	,SUM(A.RFLL_NSUBR) AS RFLL_NSUBR        
	,DATE'${DATE_DATE}' AS BUSINESS_DATE
	,'${EXECUTION_ID}' AS EXECUTION_ID
	,'${PROCESS_NAME}' AS PROCESS_NAME
	,CURRENT_TIMESTAMP AS DW_LAST_UPDATE_TIME	
FROM DTPVTA.CVM_PP_RFLL_DAIL A
WHERE A.DAY_ID IN (SELECT RUN_DATE FROM VOL_TEMP_RUN_DATE)
GROUP BY 1, 2, 3, 4, 5
;


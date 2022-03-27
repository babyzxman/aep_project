/*#######################################################################
#  Script          :  Transform_OLAP_DASH_DASH_04_DTAC_PREPAID_PERF_001.sql
#  Project         :  DTAC - DASHBOARD: Prepaid Daily Performance 01
#  Process name    :  DASH_04_DTAC_PREPAID_PERF
#  Team            :  BI
#  Developer       :  Sasipin S.
#  SA              :
#  Description     :  Prepaid Daily Performance 04
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  DTPVTA_DASH.CVM_PERF_PP_REVN_MTD
#                  :  DTPVTA_DASH.CVM_PERF_PP_REVN_LAST_DATE
#                  :  DTPVTA_DASH.CVM_PERF_PP_ACTV_MTD
#                  :  DTPVTA_DASH.CVM_PERF_PP_GA_MTD
#                  :  DTPVTA_DASH.CVM_PERF_PP_RFLL_MTD
#                  :  DTPVTA_DASH.CVM_PERF_PP_TOPPING_MTD
#                  :  DTPVTA_DASH.CVM_PERF_PP_USAG_MTD
#                  :  DTPVTA_DASH.CVM_PERF_PP_MKTSHARE_MTD
#  Ready to Target :  DTPVTT.CVM_PERF_PP_REVN_MTD_DASH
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
-- RUN DATE
------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS VOL_BUSINESS_DATE;
DROP TABLE IF EXISTS VOL_TEMP_RUN_DATE;

CREATE LOCAL TEMP TABLE VOL_BUSINESS_DATE ON COMMIT PRESERVE ROWS AS (
SELECT
	Max(BUSINESS_DATE) AS BUSINESS_DATE
FROM( 	SELECT Max(DAY_ID) AS BUSINESS_DATE
		FROM DTPVTA_ADHOC.CVM_PERF_PP_GA_CHNL_DAIL
			UNION ALL
		SELECT Max(DAY_ID) AS BUSINESS_DATE
		FROM DTPVTA_ADHOC.CVM_PERF_PP_TOPPING_CHNL_DAIL
			UNION ALL
		SELECT Max(DAY_ID) AS BUSINESS_DATE
		FROM DTPVTA_ADHOC.CVM_PERF_PP_ACTV_DAIL
) AS DT
);

CREATE LOCAL TEMP TABLE VOL_TEMP_RUN_DATE ON COMMIT PRESERVE ROWS AS (
SELECT CALENDAR_DATE AS RUN_DATE
	,CASE WHEN Last_Day(CALENDAR_DATE) = CALENDAR_DATE THEN Last_Day(Add_Months(CALENDAR_DATE, -01)) ELSE Add_Months(CALENDAR_DATE, -01) END AS RUN_DATE_PREV_M1_MONTH
	,CASE WHEN Last_Day(CALENDAR_DATE) = CALENDAR_DATE THEN Last_Day(Add_Months(CALENDAR_DATE, -02)) ELSE Add_Months(CALENDAR_DATE, -02) END AS RUN_DATE_PREV_M2_MONTH
	,CASE WHEN Last_Day(CALENDAR_DATE) = CALENDAR_DATE THEN Last_Day(Add_Months(CALENDAR_DATE, -03)) ELSE Add_Months(CALENDAR_DATE, -03) END AS RUN_DATE_PREV_M3_MONTH
	,CASE WHEN Last_Day(CALENDAR_DATE) = CALENDAR_DATE THEN Last_Day(Add_Months(CALENDAR_DATE, -12)) ELSE Add_Months(CALENDAR_DATE, -12) END AS RUN_DATE_PREV_M0_YEAR
	,CASE WHEN Last_Day(CALENDAR_DATE) = CALENDAR_DATE THEN Last_Day(Add_Months(CALENDAR_DATE, -13)) ELSE Add_Months(CALENDAR_DATE, -13) END AS RUN_DATE_PREV_M1_YEAR
	,CASE WHEN Last_Day(CALENDAR_DATE) = CALENDAR_DATE THEN Last_Day(Add_Months(CALENDAR_DATE, -14)) ELSE Add_Months(CALENDAR_DATE, -14) END AS RUN_DATE_PREV_M2_YEAR
FROM MY_CALENDAR
WHERE CALENDAR_DATE = '${DATE_DATE}'::DATE 
);


------------------------------------------------------------------------------------------
-- EXPORT: MTD
------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS VOL_TEMP_RUN_DATE_LST_TMP;
CREATE LOCAL TEMP TABLE VOL_TEMP_RUN_DATE_LST_TMP ON COMMIT PRESERVE ROWS AS (
SELECT 
	Cast(TO_CHAR(RUN_DATE, 'YYYYMM') AS INT) AS MNTH_ID
	,Cast('MTD' AS VARCHAR(20))  MNTH_ID_TXT  
	,RUN_DATE AS MAX_RUN_DATE
FROM VOL_TEMP_RUN_DATE
);

INSERT INTO VOL_TEMP_RUN_DATE_LST_TMP
SELECT  
	Cast(TO_CHAR(RUN_DATE_PREV_M1_MONTH,'YYYYMM') AS INT) AS MNTH_ID
	,'LMTD' MNTH_ID_TXT  
	,RUN_DATE_PREV_M1_MONTH
FROM VOL_TEMP_RUN_DATE
;

INSERT INTO VOL_TEMP_RUN_DATE_LST_TMP
SELECT  
	Cast(TO_CHAR(RUN_DATE_PREV_M2_MONTH, 'YYYYMM') AS INT) AS MNTH_ID
	,'LMTD-1' MNTH_ID_TXT  
	,RUN_DATE_PREV_M2_MONTH
FROM VOL_TEMP_RUN_DATE
;

INSERT INTO VOL_TEMP_RUN_DATE_LST_TMP
SELECT  
	Cast(TO_CHAR(RUN_DATE_PREV_M0_YEAR, 'YYYYMM') AS INT) AS MNTH_ID
	,'LYMTD' MNTH_ID_TXT  
	,RUN_DATE_PREV_M0_YEAR
FROM VOL_TEMP_RUN_DATE
;

INSERT INTO VOL_TEMP_RUN_DATE_LST_TMP
SELECT  
	Cast(TO_CHAR(RUN_DATE_PREV_M1_YEAR, 'YYYYMM') AS INT) AS MNTH_ID
	,'LYMTD-1' MNTH_ID_TXT  
	,RUN_DATE_PREV_M1_YEAR
FROM VOL_TEMP_RUN_DATE
;

INSERT INTO VOL_TEMP_RUN_DATE_LST_TMP
SELECT  
	Cast(TO_CHAR(RUN_DATE_PREV_M3_MONTH, 'YYYYMM') AS INT) AS MNTH_ID
	,'LMTD-2' MNTH_ID_TXT  
	,RUN_DATE_PREV_M3_MONTH
FROM VOL_TEMP_RUN_DATE
;

INSERT INTO VOL_TEMP_RUN_DATE_LST_TMP
SELECT  
	Cast(TO_CHAR(RUN_DATE_PREV_M2_YEAR, 'YYYYMM') AS INT) AS MNTH_ID
	,'LYMTD-2' MNTH_ID_TXT  
	,RUN_DATE_PREV_M2_YEAR
FROM VOL_TEMP_RUN_DATE
;


--DROP TABLE VOL_TEMP_RUN_DATE_LST;
CREATE LOCAL TEMP TABLE VOL_TEMP_RUN_DATE_LST ON COMMIT PRESERVE ROWS AS (
SELECT 
	B.MNTH_ID AS MTD_MNTH_ID
	,B.MNTH_ID_TXT  
	,B.MAX_RUN_DATE AS MTD_DATE
	,A.CALENDAR_DATE AS RUN_DATE
FROM MY_CALENDAR AS A
INNER JOIN VOL_TEMP_RUN_DATE_LST_TMP AS B
	ON A.CALENDAR_DATE <= B.MAX_RUN_DATE
	AND A.MNTH_ID = Cast(TO_CHAR(MAX_RUN_DATE, 'YYYYMM') AS INT)
);



------------------------------------------------------------------------------------------
-- EXPORT
------------------------------------------------------------------------------------------
TRUNCATE TABLE DTPVTA_DASH.CVM_PERF_PP_REVN_MTD;

INSERT INTO DTPVTA_DASH.CVM_PERF_PP_REVN_MTD
SELECT 
	B.MNTH_ID_TXT
	,B.MTD_MNTH_ID                   
	,B.MTD_DATE     
	,'Prepaid' AS ACCT_TYPE
	,A.SIM_TYPE                      
	,A.SUBR_TYPE                     
	,A.REGION_NM
	,A.GA_CHNL         
	,SUM(REVN_AMNT_AFTER_SHARING) AS REVN_AMNT_AFTER_SHARING     
	,SUM(VC_USG_REVN_AMNT       ) AS VC_USG_REVN_AMNT            
	,SUM(DATA_USG_REVN_AMNT     ) AS DATA_USG_REVN_AMNT          
	,SUM(FEE_REVN_AMNT          ) AS FEE_REVN_AMNT               
	,SUM(CPA_DOB_REVN_AMNT      ) AS CPA_DOB_REVN_AMNT           
	,SUM(IRIDD_USG_REVN_AMNT    ) AS IRIDD_USG_REVN_AMNT         
	,SUM(TOURIST_SIM_REVN_AMNT  ) AS TOURIST_SIM_REVN_AMNT       
	,SUM(OTHER_SIM_REVN_AMNT    ) AS OTHER_SIM_REVN_AMNT         
	,SUM(REVN_FEE_JAIDEE_AMNT   ) AS REVN_FEE_JAIDEE_AMNT        
	,SUM(REVN_FEE_VC_AMNT       ) AS REVN_FEE_VC_AMNT            
	,SUM(REVN_FEE_DATA_AMNT     ) AS REVN_FEE_DATA_AMNT          
	,SUM(OTHER_REVN             ) AS OTHER_REVN 
FROM DTPVTA_DASH.CVM_PERF_PP_REVN_DAIL AS A
INNER JOIN VOL_TEMP_RUN_DATE_LST AS B
	ON A.DAY_ID = B.RUN_DATE
GROUP BY 1,2,3,4,5,6,7,8
);

INSERT INTO DTPVTA_DASH.CVM_PERF_PP_REVN_MTD
SELECT 
	B.MNTH_ID_TXT  
	,B.MNTH_ID AS MTD_MNTH_ID
	,B.MAX_RUN_DATE AS MTD_DATE 
	,'Prepaid' AS ACCT_TYPE
	,A.SIM_TYPE                      
	,A.SUBR_TYPE                     
	,A.REGION_NM                                      
	,A.GA_CHNL         
	,0 AS REVN_AMNT_AFTER_SHARING     
	,0 AS VC_USG_REVN_AMNT            
	,0 AS DATA_USG_REVN_AMNT          
	,0 AS FEE_REVN_AMNT               
	,0 AS CPA_DOB_REVN_AMNT           
	,0 AS IRIDD_USG_REVN_AMNT         
	,0 AS TOURIST_SIM_REVN_AMNT       
	,0 AS OTHER_SIM_REVN_AMNT         
	,0 AS REVN_FEE_JAIDEE_AMNT        
	,0 AS REVN_FEE_VC_AMNT            
	,0 AS REVN_FEE_DATA_AMNT          
	,0 AS OTHER_REVN     
        
FROM (
	SELECT 
		SIM_TYPE
		,SUBR_TYPE
		,REGION_NM
		,GA_CHNL
	FROM (  
			SELECT SIM_TYPE
			FROM DTPVTA_DASH.CVM_PERF_PP_REVN_DAIL 
			WHERE DAY_ID >= DATE '2020-01-01'
			AND SIM_TYPE IS NOT NULL
			GROUP BY 1 ) AS A
	CROSS JOIN (
			SELECT SUBR_TYPE
			FROM DTPVTA_DASH.CVM_PERF_PP_REVN_DAIL 
			WHERE DAY_ID >= DATE '2020-01-01'
			AND SUBR_TYPE IS NOT NULL
			GROUP BY 1 ) AS B
	CROSS JOIN (
			SELECT REGION_NM
			FROM DTPVTA_DASH.CVM_PERF_PP_REVN_DAIL 
			WHERE DAY_ID >= DATE '2020-01-01'
			AND REGION_NM IS NOT NULL
			GROUP BY 1 ) AS C
	CROSS JOIN (
			SELECT GA_CHNL
			FROM DTPVTA_DASH.CVM_PERF_PP_REVN_DAIL 
			WHERE DAY_ID >= DATE '2020-01-01'
			AND GA_CHNL IS NOT NULL
			GROUP BY 1 ) AS D
	) AS A
CROSS JOIN VOL_TEMP_RUN_DATE_LST_TMP AS B
;



------------------------------------------------------------------------------------------
-- EXPORT
------------------------------------------------------------------------------------------
TRUNCATE TABLE DTPVTA_DASH.CVM_PERF_PP_REVN_LAST_DATE;
INSERT INTO DTPVTA_DASH.CVM_PERF_PP_REVN_LAST_DATE
SELECT 
	B.MNTH_ID_TXT
	,B.MTD_MNTH_ID                   
	,B.MTD_DATE     
	,'Prepaid' AS ACCT_TYPE
	,A.SIM_TYPE                      
	,A.SUBR_TYPE                     
	,A.REGION_NM                                  
	,A.GA_CHNL         
	,SUM(REVN_AMNT_AFTER_SHARING) AS REVN_AMNT_AFTER_SHARING     
	,SUM(VC_USG_REVN_AMNT       ) AS VC_USG_REVN_AMNT            
	,SUM(DATA_USG_REVN_AMNT     ) AS DATA_USG_REVN_AMNT          
	,SUM(FEE_REVN_AMNT          ) AS FEE_REVN_AMNT               
	,SUM(CPA_DOB_REVN_AMNT      ) AS CPA_DOB_REVN_AMNT           
	,SUM(IRIDD_USG_REVN_AMNT    ) AS IRIDD_USG_REVN_AMNT         
	,SUM(TOURIST_SIM_REVN_AMNT  ) AS TOURIST_SIM_REVN_AMNT       
	,SUM(OTHER_SIM_REVN_AMNT    ) AS OTHER_SIM_REVN_AMNT         
	,SUM(REVN_FEE_JAIDEE_AMNT   ) AS REVN_FEE_JAIDEE_AMNT        
	,SUM(REVN_FEE_VC_AMNT       ) AS REVN_FEE_VC_AMNT            
	,SUM(REVN_FEE_DATA_AMNT     ) AS REVN_FEE_DATA_AMNT          
	,SUM(OTHER_REVN             ) AS OTHER_REVN     			 
FROM DTPVTA_DASH.CVM_PERF_PP_REVN_DAIL AS A
INNER JOIN VOL_TEMP_RUN_DATE_LST AS B
	ON A.DAY_ID = B.RUN_DATE
	AND B.MNTH_ID_TXT = 'MTD'
WHERE A.DAY_ID IN (SELECT Max(RUN_DATE) FROM VOL_TEMP_RUN_DATE_LST WHERE MNTH_ID_TXT = 'MTD')
GROUP BY 1,2,3,4,5,6,7,8

) --PRIMARY INDEX (MNTH_ID_TXT,MTD_MNTH_ID,MTD_DATE,ACCT_TYPE,SIM_TYPE,SUBR_TYPE,REGION_NM,GA_CHNL)
;

------------------------------------------------------------------------------------------
-- EXPORT Active & GROSSADD
------------------------------------------------------------------------------------------
TRUNCATE TABLE DTPVTA_DASH.CVM_PERF_PP_ACTV_MTD;
INSERT INTO DTPVTA_DASH.CVM_PERF_PP_ACTV_MTD
SELECT 
	B.MNTH_ID_TXT
	,B.MTD_MNTH_ID                   
	,B.MTD_DATE     
	,'Prepaid' AS ACCT_TYPE     
	,SIM_TYPE                      
	,A.REGION                    
	,SUM(Cast(GROSSADD           AS DECIMAL(25,0))) AS GROSSADD                    
	,SUM(Cast(SALE_GROSSADD      AS DECIMAL(25,0))) AS SALE_GROSSADD                
	,SUM(Cast(PORTIN_GROSSADD    AS DECIMAL(25,0))) AS PORTIN_GROSSADD              
	,SUM(Cast(CHURN              AS DECIMAL(25,0))) AS CHURN                        
	,SUM(Cast(CLSE_CHURN_CNT     AS DECIMAL(25,0))) AS CLSE_CHURN_CNT               
	,SUM(Cast(FRC_CHURN_CNT      AS DECIMAL(25,0))) AS FRC_CHURN_CNT                
	,SUM(Cast(PORT_OUT_CNT       AS DECIMAL(25,0))) AS PORT_OUT_CNT                 
	,SUM(Cast(PO2PP_CNT          AS DECIMAL(25,0))) AS PO2PP_CNT                    
	,SUM(Cast(SLNT90D_CNT        AS DECIMAL(25,0))) AS SLNT90D_CNT                  
	,SUM(Cast(REJOINER_CNT       AS DECIMAL(25,0))) AS REJOINER_CNT                 
	,SUM(Cast(ACTL_DUR_MOU       AS DECIMAL(25,0))) AS ACTL_DUR_MOU                 
	,SUM(Cast(DATA_MB            AS DECIMAL(25,0))) AS DATA_MB                      
	,SUM(Cast(ACTV_TELENOR_NSUBR AS DECIMAL(25,0))) AS ACTV_TELENOR_NSUBR           
	,SUM(Cast(MTD_ACTIVE_CALLER  AS DECIMAL(25,0))) AS MTD_ACTIVE_CALLER            
	,SUM(Cast(ACTIVE_CALLER      AS DECIMAL(25,0))) AS ACTIVE_CALLER                
	,SUM(Cast(VOICE_CALLER       AS DECIMAL(25,0))) AS VOICE_CALLER                 
	,SUM(Cast(DATA_CALLER        AS DECIMAL(25,0))) AS DATA_CALLER             
FROM DTPVTA_DASH.CVM_PERF_PP_ACTV_DAIL AS A
INNER JOIN VOL_TEMP_RUN_DATE_LST AS B 
	ON A.DAY_ID = B.RUN_DATE
GROUP BY 1,2,3,4,5,6
);

INSERT INTO DTPVTA_DASH.CVM_PERF_PP_ACTV_MTD
SELECT 
	B.MNTH_ID_TXT
	,B.MNTH_ID AS MTD_MNTH_ID                 
	,B.MAX_RUN_DATE AS MTD_DATE 
	,'Prepaid' AS ACCT_TYPE     
	,SIM_TYPE                      
	,REGION                        
	,0 AS GROSSADD                    
	,0 AS SALE_GROSSADD                
	,0 AS PORTIN_GROSSADD              
	,0 AS CHURN                        
	,0 AS CLSE_CHURN_CNT               
	,0 AS FRC_CHURN_CNT                
	,0 AS PORT_OUT_CNT                 
	,0 AS PO2PP_CNT                    
	,0 AS SLNT90D_CNT                  
	,0 AS REJOINER_CNT                 
	,0 AS ACTL_DUR_MOU                 
	,0 AS DATA_MB                      
	,0 AS ACTV_TELENOR_NSUBR           
	,0 AS MTD_ACTIVE_CALLER            
	,0 AS ACTIVE_CALLER                
	,0 AS VOICE_CALLER                 
	,0 AS DATA_CALLER   
FROM (
	SELECT SIM_TYPE                      
		,REGION
	FROM DTPVTA_DASH.CVM_PERF_PP_ACTV_DAIL 
	WHERE DAY_ID >= DATE '2020-01-01'
	GROUP BY 1,2
	) AS A
CROSS JOIN VOL_TEMP_RUN_DATE_LST_TMP AS B
;

------------------------------------------------------------------------------------------
-- EXPORT
------------------------------------------------------------------------------------------
TRUNCATE TABLE DTPVTA_DASH.CVM_PERF_PP_GA_MTD;
INSERT INTO DTPVTA_DASH.CVM_PERF_PP_GA_MTD
SELECT 
	B.MNTH_ID_TXT
	,B.MTD_MNTH_ID                   
	,B.MTD_DATE     
	,'Prepaid' AS ACCT_TYPE     
	,SIM_TYPE                      
	,CHANNEL                       
	,A.REGION_NM 
	,SUM(GROSSADD          ) AS GROSSADD
	,SUM(SALE_GROSSADD     ) AS SALE_GROSSADD
	,SUM(PORTIN_GROSSADD   ) AS PORTIN_GROSSADD
	,SUM(AP_GROSSADD       ) AS AP_GROSSADD
	,SUM(AP_SALE_GROSSADD  ) AS AP_SALE_GROSSADD
	,SUM(AP_PORTIN_GROSSADD) AS AP_PORTIN_GROSSADD
	--[20201030: AddNewcolumn]
	,SUM(AP1D_NEW_GA) AS AP1D_NEW_GA
	,SUM(AP1D_NEW_SALE_GA) AS AP1D_NEW_SALE_GA
	,SUM(AP1D_NEW_PORTIN_GA) AS AP1D_NEW_PORTIN_GA
	,SUM(AP1D50_NEW_GA) AS AP1D50_NEW_GA
	,SUM(AP1D50_NEW_SALE_GA) AS AP1D50_NEW_SALE_GA
	,SUM(AP1D05_NEW_PORTIN_GA) AS AP1D05_NEW_PORTIN_GA
	,SUM(AP30D_NEW_GA) AS AP30D_NEW_GA
	,SUM(AP30D_NEW_SALE_GA) AS AP30D_NEW_SALE_GA
	,SUM(AP30D_NEW_PORTIN_GA) AS AP30D_NEW_PORTIN_GA
FROM DTPVTA_DASH.CVM_PERF_PP_GA_CHNL_DAIL AS A
INNER JOIN VOL_TEMP_RUN_DATE_LST AS B
	ON A.DAY_ID = B.RUN_DATE
GROUP BY 1,2,3,4,5,6,7
);

INSERT INTO DTPVTA_DASH.CVM_PERF_PP_GA_MTD
SELECT 
	B.MNTH_ID_TXT
	,B.MNTH_ID AS MTD_MNTH_ID                 
	,B.MAX_RUN_DATE AS MTD_DATE 
	,'Prepaid' AS ACCT_TYPE     
	,SIM_TYPE                      
	,CHANNEL                       
	,REGION_NM    
	,0 AS GROSSADD                     
	,0 AS SALE_GROSSADD                
	,0 AS PORTIN_GROSSADD              
	,0 AS AP_GROSSADD                  
	,0 AS AP_SALE_GROSSADD             
	,0 AS AP_PORTIN_GROSSADD     
	--[20201030: AddNewcolumn]
	,0 AS AP1D_NEW_GA
	,0 AS AP1D_NEW_SALE_GA
	,0 AS AP1D_NEW_PORTIN_GA
	,0 AS AP1D50_NEW_GA
	,0 AS AP1D50_NEW_SALE_GA
	,0 AS AP1D05_NEW_PORTIN_GA
	,0 AS AP30D_NEW_GA
	,0 AS AP30D_NEW_SALE_GA
	,0 AS AP30D_NEW_PORTIN_GA
FROM (
	SELECT 
		SIM_TYPE                      
		,CHANNEL                       
		,REGION_NM               
	FROM DTPVTA_DASH.CVM_PERF_PP_GA_CHNL_DAIL
	WHERE DAY_ID >= DATE '2020-01-01'
	GROUP BY 1,2,3
	UNION 
	SELECT 
		SIM_TYPE                      
		,'Key Account' AS CHANNEL                       
		,REGION_NM
	FROM DTPVTA_DASH.CVM_PERF_PP_GA_CHNL_DAIL
	WHERE DAY_ID >= DATE '2020-01-01'
	GROUP BY 1,2,3
	) AS A
CROSS JOIN VOL_TEMP_RUN_DATE_LST_TMP AS B
;

------------------------------------------------------------------------------------------
-- EXPORT Refill
------------------------------------------------------------------------------------------
TRUNCATE TABLE DTPVTA_DASH.CVM_PERF_PP_RFLL_MTD;
INSERT INTO DTPVTA_DASH.CVM_PERF_PP_RFLL_MTD
SELECT 
	B.MNTH_ID_TXT
	,B.MTD_MNTH_ID                   
	,B.MTD_DATE     
	,'Prepaid' AS ACCT_TYPE     
	,SIM_TYPE                      
	,CHANNEL                       
	,A.REGION_NM
	,SUM(RFLL_AMNT ) AS RFLL_AMNT              
	,SUM(RFLL_CNT  ) AS RFLL_CNT               
	,SUM(RFLL_NSUBR) AS RFLL_NSUBR                          
FROM DTPVTA_DASH.CVM_PERF_PP_RFLL_CHNL_DAIL AS A
INNER JOIN VOL_TEMP_RUN_DATE_LST AS B 
	ON A.DAY_ID = B.RUN_DATE
GROUP BY 1,2,3,4,5,6,7
);

INSERT INTO DTPVTA_DASH.CVM_PERF_PP_RFLL_MTD
SELECT 
	B.MNTH_ID_TXT
	,B.MNTH_ID AS MTD_MNTH_ID                 
	,B.MAX_RUN_DATE AS MTD_DATE 
	,'Prepaid' AS ACCT_TYPE     
	,SIM_TYPE                      
	,CHANNEL                       
	,REGION_NM    
	,0 AS RFLL_AMNT              
	,0 AS RFLL_CNT               
	,0 AS RFLL_NSUBR      
FROM (
	SELECT 
		SIM_TYPE                      
		,CHANNEL                       
		,REGION_NM  
	FROM DTPVTA_DASH.CVM_PERF_PP_RFLL_CHNL_DAIL 
	WHERE DAY_ID >= DATE '2020-01-01'
	GROUP BY 1,2,3
	UNION 
	SELECT 
		SIM_TYPE                      
		,'Key Account' AS CHANNEL                       
		,REGION_NM
	FROM DTPVTA_DASH.CVM_PERF_PP_RFLL_CHNL_DAIL 
	WHERE DAY_ID >= DATE '2020-01-01'
	GROUP BY 1,2,3
) AS A
CROSS JOIN VOL_TEMP_RUN_DATE_LST_TMP AS B
;

------------------------------------------------------------------------------------------
-- EXPORT Topping
------------------------------------------------------------------------------------------
TRUNCATE TABLE DTPVTA_DASH.CVM_PERF_PP_TOPPING_MTD;
INSERT INTO DTPVTA_DASH.CVM_PERF_PP_TOPPING_MTD
SELECT 
	B.MNTH_ID_TXT
	,B.MTD_MNTH_ID                   
	,B.MTD_DATE     
	,'Prepaid' AS ACCT_TYPE     
	,SIM_TYPE                                        
	,A.REGION_NM
	,CHNL_GRP
	,CHNL_CAT
	,SUB_CHNL 
	,SUM(REVN_AMNT     ) AS REVN_AMNT                  
	,SUM(REVN_AFTR_AMNT) AS REVN_AFTR_AMNT             
	,SUM(TXN_CNT       ) AS TXN_CNT                                
FROM DTPVTA_DASH.CVM_PERF_PP_TOPPING_CHNL_DAIL AS A
INNER JOIN VOL_TEMP_RUN_DATE_LST AS B ON A.DAY_ID = B.RUN_DATE
GROUP BY 1,2,3,4,5,6,7,8,9
);

INSERT INTO DTPVTA_DASH.CVM_PERF_PP_TOPPING_MTD
SELECT 
	B.MNTH_ID_TXT
	,B.MNTH_ID AS MTD_MNTH_ID                 
	,B.MAX_RUN_DATE AS MTD_DATE 
	,'Prepaid' AS ACCT_TYPE     
	,SIM_TYPE                                        
	,REGION_NM    
	,CHNL_GRP                      
	,CHNL_CAT                      
	,SUB_CHNL 
	,0 AS REVN_AMNT                  
	,0 AS REVN_AFTR_AMNT             
	,0 AS TXN_CNT      
FROM (
	SELECT 
		SIM_TYPE                                        
		,REGION_NM 
		,CHNL_GRP                      
		,CHNL_CAT                      
		,SUB_CHNL 
	FROM DTPVTA_DASH.CVM_PERF_PP_TOPPING_CHNL_DAIL 
	WHERE DAY_ID >= DATE '2020-01-01'
	GROUP BY 1,2,3,4,5
) AS A
CROSS JOIN VOL_TEMP_RUN_DATE_LST_TMP AS B
;

------------------------------------------------------------------------------------------
-- EXPORT
------------------------------------------------------------------------------------------
TRUNCATE TABLE DTPVTA_DASH.CVM_PERF_PP_USAG_MTD;
INSERT INTO DTPVTA_DASH.CVM_PERF_PP_USAG_MTD AS 
SELECT 
	B.MNTH_ID_TXT
	,B.MTD_MNTH_ID                   
	,B.MTD_DATE     
	,'Prepaid' AS ACCT_TYPE     
	,SIM_TYPE                      
	,A.REGION_NM                                
	,CHRG_TYPE        
	,SUM(VC_USER  ) AS VC_USER               
	,SUM(DATA_USER) AS DATA_USER             
	,SUM(MOU      ) AS MOU                               
	,SUM(DATA_MB  ) AS DATA_MB  
FROM DTPVTA_DASH.CVM_PERF_PP_USAG_DAIL AS A
INNER JOIN VOL_TEMP_RUN_DATE_LST AS B 
	ON A.DAY_ID = B.RUN_DATE
GROUP BY 1,2,3,4,5,6,7
);

INSERT INTO DTPVTA_DASH.CVM_PERF_PP_USAG_MTD
SELECT 
	B.MNTH_ID_TXT
	,B.MNTH_ID AS MTD_MNTH_ID                 
	,B.MAX_RUN_DATE AS MTD_DATE 
	,'Prepaid' AS ACCT_TYPE     
	,SIM_TYPE                      
	,REGION_NM                                    
	,CHRG_TYPE        
	,0 AS VC_USER               
	,0 AS DATA_USER             
	,0 AS MOU                               
	,0 AS DATA_MB  
FROM (
	SELECT 
		SIM_TYPE                      
		,REGION_NM                              
		,CHRG_TYPE      
	FROM DTPVTA_DASH.CVM_PERF_PP_USAG_DAIL 
	WHERE DAY_ID >= DATE '2020-01-01'
	GROUP BY 1,2,3
) AS A
CROSS JOIN VOL_TEMP_RUN_DATE_LST_TMP AS B
;

DROP TABLE IF EXISTS TEMP_IC_CALLER_MAX_MTD_DATE;
CREATE LOCAL TEMP TABLE TEMP_IC_CALLER_MAX_MTD_DATE ON COMMIT PRESERVE ROWS AS (
SELECT
	B.MNTH_ID_TXT
	,B.MTD_MNTH_ID
	,B.MTD_DATE
	,Max(A.DAY_ID) AS MTD_RUN_DATE
FROM DTPVTA_DASH.CVM_PERF_PP_MKTSHARE_DAIL AS A
INNER JOIN VOL_TEMP_RUN_DATE_LST AS B 
	ON A.DAY_ID = B.RUN_DATE
WHERE B.MNTH_ID_TXT = 'MTD'
GROUP BY 1,2,3;

DROP TABLE IF EXISTS TEMP_IC_CALLER_DATE_LIST;
CREATE LOCAL TEMP TABLE TEMP_IC_CALLER_DATE_LIST ON COMMIT PRESERVE ROWS AS (
SELECT
	A.*
FROM VOL_TEMP_RUN_DATE_LST AS A
CROSS JOIN TEMP_IC_CALLER_MAX_MTD_DATE AS B
WHERE CAST(TO_CHAR(A.RUN_DATE,'dd') AS INT) <= (SELECT CAST(TO_CHAR(MTD_RUN_DATE,'dd') AS INT) FROM TEMP_IC_CALLER_MAX_MTD_DATE)
OR B.MTD_RUN_DATE = LAST_DAY(MTD_RUN_DATE)
);

TRUNCATE TABLE DTPVTA_DASH.CVM_PERF_PP_MKTSHARE_MTD;
INSERT INTO DTPVTA_DASH.CVM_PERF_PP_MKTSHARE_MTD 
SELECT 
	B.MNTH_ID_TXT
	,B.MTD_MNTH_ID                   
	,B.MTD_DATE     
	,'Prepaid' AS ACCT_TYPE     
	,A.MKTSHARE_FLG                      
	,A.REGION_NM                                 
	,SUM(DTAC_GA_NSUBR) AS DTAC_GA_NSUBR
	,SUM(AIS_GA_NSUBR ) AS AIS_GA_NSUBR
	,SUM(TM_GA_NSUBR  ) AS TM_GA_NSUBR
FROM DTPVTA_DASH.CVM_PERF_PP_MKTSHARE_DAIL AS A
INNER JOIN TEMP_IC_CALLER_DATE_LIST AS B 
	ON A.DAY_ID = B.RUN_DATE
GROUP BY 1,2,3,4,5,6
);

------------------------------------------------------------------------------------------
-- EXPORT QTD
------------------------------------------------------------------------------------------

------------------------------------------------------------------------------------------
-- Running Date
------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS VOL_TEMP_RUN_DATE;
CREATE LOCAL TEMP TABLE VOL_TEMP_RUN_DATE ON COMMIT PRESERVE ROWS AS (
SELECT 
	RUN_DATE
	,FRST_QTD_RUN_DATE
	,FRST_LQTD_RUN_DATE
	,CASE WHEN Last_Day(RUN_DATE) = RUN_DATE THEN Last_Day(Add_Months(FRST_LQTD_RUN_DATE,Cast(TRUNC(MONTHS_BETWEEN(RUN_DATE,FRST_QTD_RUN_DATE)) AS INT)))
		ELSE Add_Months(FRST_LQTD_RUN_DATE,Cast(TRUNC(MONTHS_BETWEEN(RUN_DATE,FRST_QTD_RUN_DATE)) AS INT)) - 1 + CAST(TO_CHAR(RUN_DATE,'DD') AS INT)
		END AS LAST_LQTD_RUN_DATE
FROM (
	SELECT
		CALENDAR_DATE
		,CALENDAR_DATE AS RUN_DATE
		,CAST(Trunc(Add_Months(CALENDAR_DATE,0),'Q') AS DATE) AS FRST_QTD_RUN_DATE
		,CAST(Trunc(Add_Months(CALENDAR_DATE,-3),'Q') AS DATE) AS FRST_LQTD_RUN_DATE
	FROM MY_CALENDAR
	WHERE CALENDAR_DATE = (SELECT BUSINESS_DATE FROM VOL_BUSINESS_DATE)
) AS A
);

DROP TABLE IF EXISTS VOL_TEMP_RUN_DATE_LST_TMP;
CREATE LOCAL TEMP TABLE VOL_TEMP_RUN_DATE_LST_TMP ON COMMIT PRESERVE ROWS AS (
SELECT 
	Cast(TO_CHAR(RUN_DATE,'YYYYMM') AS INT) AS MNTH_ID
	,Cast('QTD' AS VARCHAR(20)) AS MNTH_ID_TXT  
	,FRST_QTD_RUN_DATE
	,RUN_DATE AS LAST_QTD_RUN_DATE
FROM VOL_TEMP_RUN_DATE
);

INSERT INTO VOL_TEMP_RUN_DATE_LST_TMP
SELECT  
	Cast(TO_CHAR(LAST_LQTD_RUN_DATE,'YYYYMM') AS INT) AS MNTH_ID
	,'LQTD' MNTH_ID_TXT  
	,FRST_LQTD_RUN_DATE
	,LAST_LQTD_RUN_DATE
FROM VOL_TEMP_RUN_DATE
;

DROP TABLE IF EXISTS VOL_TEMP_RUN_DATE_LST;
CREATE LOCAL TEMP TABLE VOL_TEMP_RUN_DATE_LST ON COMMIT PRESERVE ROWS AS (
SELECT 
	B.MNTH_ID AS QTD_MNTH_ID
	,B.MNTH_ID_TXT  
	,B.LAST_QTD_RUN_DATE AS QTD_DATE
	,A.CALENDAR_DATE AS RUN_DATE
FROM MY_CALENDAR AS A
INNER JOIN VOL_TEMP_RUN_DATE_LST_TMP AS B
	ON A.CALENDAR_DATE BETWEEN FRST_QTD_RUN_DATE AND LAST_QTD_RUN_DATE
);

------------------------------------------------------------------------------------------
-- EXPORT
------------------------------------------------------------------------------------------
INSERT INTO DTPVTA_DASH.CVM_PERF_PP_REVN_MTD
SELECT 
	B.MNTH_ID_TXT
	,B.QTD_MNTH_ID                   
	,B.QTD_DATE     
	,'Prepaid' AS ACCT_TYPE
	,A.SIM_TYPE                      
	,A.SUBR_TYPE                     
	,A.REGION_NM                                   
	,A.GA_CHNL         
	,SUM(REVN_AMNT_AFTER_SHARING) AS REVN_AMNT_AFTER_SHARING     
	,SUM(VC_USG_REVN_AMNT       ) AS VC_USG_REVN_AMNT            
	,SUM(DATA_USG_REVN_AMNT     ) AS DATA_USG_REVN_AMNT          
	,SUM(FEE_REVN_AMNT          ) AS FEE_REVN_AMNT               
	,SUM(CPA_DOB_REVN_AMNT      ) AS CPA_DOB_REVN_AMNT           
	,SUM(IRIDD_USG_REVN_AMNT    ) AS IRIDD_USG_REVN_AMNT         
	,SUM(TOURIST_SIM_REVN_AMNT  ) AS TOURIST_SIM_REVN_AMNT       
	,SUM(OTHER_SIM_REVN_AMNT    ) AS OTHER_SIM_REVN_AMNT         
	,SUM(REVN_FEE_JAIDEE_AMNT   ) AS REVN_FEE_JAIDEE_AMNT        
	,SUM(REVN_FEE_VC_AMNT       ) AS REVN_FEE_VC_AMNT            
	,SUM(REVN_FEE_DATA_AMNT     ) AS REVN_FEE_DATA_AMNT          
	,SUM(OTHER_REVN             ) AS OTHER_REVN           
FROM DTPVTA_DASH.CVM_PERF_PP_REVN_DAIL AS A
INNER JOIN VOL_TEMP_RUN_DATE_LST AS B
	ON A.DAY_ID = B.RUN_DATE
GROUP BY 1,2,3,4,5,6,7,8
;

INSERT INTO DTPVTA_DASH.CVM_PERF_PP_REVN_MTD
SELECT 
	B.MNTH_ID_TXT  
	,B.MNTH_ID AS QTD_MNTH_ID
	,B.LAST_QTD_RUN_DATE AS QTD_DATE 
	,'Prepaid' AS ACCT_TYPE
	,A.SIM_TYPE                      
	,A.SUBR_TYPE                     
	,A.REGION_NM                                      
	,A.GA_CHNL         
	,0 AS REVN_AMNT_AFTER_SHARING     
	,0 AS VC_USG_REVN_AMNT            
	,0 AS DATA_USG_REVN_AMNT          
	,0 AS FEE_REVN_AMNT               
	,0 AS CPA_DOB_REVN_AMNT           
	,0 AS IRIDD_USG_REVN_AMNT         
	,0 AS TOURIST_SIM_REVN_AMNT       
	,0 AS OTHER_SIM_REVN_AMNT         
	,0 AS REVN_FEE_JAIDEE_AMNT        
	,0 AS REVN_FEE_VC_AMNT            
	,0 AS REVN_FEE_DATA_AMNT          
	,0 AS OTHER_REVN     
FROM (
	SELECT 
		SIM_TYPE
		,SUBR_TYPE
		,REGION_NM
		,GA_CHNL
	FROM (
		SELECT SIM_TYPE
		FROM DTPVTA_DASH.CVM_PERF_PP_REVN_DAIL 
		WHERE DAY_ID >= DATE '2020-01-01'
		AND SIM_TYPE IS NOT NULL
		GROUP BY 1 ) AS A
	CROSS JOIN (
		SELECT SUBR_TYPE
		FROM DTPVTA_DASH.CVM_PERF_PP_REVN_DAIL 
		WHERE DAY_ID >= DATE '2020-01-01'
		AND SUBR_TYPE IS NOT NULL
		GROUP BY 1 ) AS B
	CROSS JOIN (
		SELECT REGION_NM
		FROM DTPVTA_DASH.CVM_PERF_PP_REVN_DAIL 
		WHERE DAY_ID >= DATE '2020-01-01'
		AND REGION_NM IS NOT NULL
		GROUP BY 1 ) AS C
	CROSS JOIN (
		SELECT GA_CHNL
		FROM DTPVTA_DASH.CVM_PERF_PP_REVN_DAIL 
		WHERE DAY_ID >= DATE '2020-01-01'
		AND GA_CHNL IS NOT NULL
		GROUP BY 1) AS D
	) AS A
CROSS JOIN VOL_TEMP_RUN_DATE_LST_TMP AS B
;

------------------------------------------------------------------------------------------
-- EXPORT Active and GrossAdd
------------------------------------------------------------------------------------------
INSERT INTO DTPVTA_DASH.CVM_PERF_PP_ACTV_MTD
SELECT 
	B.MNTH_ID_TXT
	,B.QTD_MNTH_ID                   
	,B.QTD_DATE      
	,'Prepaid' AS ACCT_TYPE     
	,SIM_TYPE                      
	,A.REGION       
	,SUM(GROSSADD          ) AS GROSSADD                    
	,SUM(SALE_GROSSADD     ) AS SALE_GROSSADD                
	,SUM(PORTIN_GROSSADD   ) AS PORTIN_GROSSADD              
	,SUM(CHURN             ) AS CHURN                        
	,SUM(CLSE_CHURN_CNT    ) AS CLSE_CHURN_CNT               
	,SUM(FRC_CHURN_CNT     ) AS FRC_CHURN_CNT                
	,SUM(PORT_OUT_CNT      ) AS PORT_OUT_CNT                 
	,SUM(PO2PP_CNT         ) AS PO2PP_CNT                    
	,SUM(SLNT90D_CNT       ) AS SLNT90D_CNT                  
	,SUM(REJOINER_CNT      ) AS REJOINER_CNT                 
	,SUM(ACTL_DUR_MOU      ) AS ACTL_DUR_MOU                 
	,SUM(DATA_MB           ) AS DATA_MB                      
	,SUM(ACTV_TELENOR_NSUBR) AS ACTV_TELENOR_NSUBR           
	,SUM(MTD_ACTIVE_CALLER ) AS MTD_ACTIVE_CALLER            
	,SUM(ACTIVE_CALLER     ) AS ACTIVE_CALLER                
	,SUM(VOICE_CALLER      ) AS VOICE_CALLER                 
	,SUM(DATA_CALLER       ) AS DATA_CALLER                  
FROM DTPVTA_DASH.CVM_PERF_PP_ACTV_DAIL AS A
INNER JOIN VOL_TEMP_RUN_DATE_LST AS B 
	ON A.DAY_ID = B.RUN_DATE
GROUP BY 1,2,3,4,5,6
;

INSERT INTO DTPVTA_DASH.CVM_PERF_PP_ACTV_MTD
SELECT 
	B.MNTH_ID_TXT  
	,B.MNTH_ID AS QTD_MNTH_ID
	,B.LAST_QTD_RUN_DATE AS QTD_DATE 
	,'Prepaid' AS ACCT_TYPE     
	,SIM_TYPE                      
	,REGION                       
	,0 AS GROSSADD                    
	,0 AS SALE_GROSSADD                
	,0 AS PORTIN_GROSSADD              
	,0 AS CHURN                        
	,0 AS CLSE_CHURN_CNT               
	,0 AS FRC_CHURN_CNT                
	,0 AS PORT_OUT_CNT                 
	,0 AS PO2PP_CNT                    
	,0 AS SLNT90D_CNT                  
	,0 AS REJOINER_CNT                 
	,0 AS ACTL_DUR_MOU                 
	,0 AS DATA_MB                      
	,0 AS ACTV_TELENOR_NSUBR           
	,0 AS MTD_ACTIVE_CALLER            
	,0 AS ACTIVE_CALLER                
	,0 AS VOICE_CALLER                 
	,0 AS DATA_CALLER   
FROM (
	SELECT
		SIM_TYPE                      
		,REGION                    
	FROM DTPVTA_DASH.CVM_PERF_PP_ACTV_DAIL 
	WHERE DAY_ID >= DATE '2020-01-01'
	GROUP BY 1,2
	) AS A
CROSS JOIN VOL_TEMP_RUN_DATE_LST_TMP AS B
;


------------------------------------------------------------------------------------------
-- EXPORT
------------------------------------------------------------------------------------------
INSERT INTO DTPVTA_DASH.CVM_PERF_PP_GA_MTD
SELECT 
	B.MNTH_ID_TXT
	,B.QTD_MNTH_ID                   
	,B.QTD_DATE     
	,'Prepaid' AS ACCT_TYPE     
	,SIM_TYPE                      
	,CHANNEL                       
	,A.REGION_NM  
	,SUM(GROSSADD          ) AS GROSSADD                     
	,SUM(SALE_GROSSADD     ) AS SALE_GROSSADD                
	,SUM(PORTIN_GROSSADD   ) AS PORTIN_GROSSADD              
	,SUM(AP_GROSSADD       ) AS AP_GROSSADD                  
	,SUM(AP_SALE_GROSSADD  ) AS AP_SALE_GROSSADD             
	,SUM(AP_PORTIN_GROSSADD) AS AP_PORTIN_GROSSADD                    
	--[20201030: AddNewcolumn]
	,SUM(AP1D_NEW_GA) AS AP1D_NEW_GA
	,SUM(AP1D_NEW_SALE_GA) AS AP1D_NEW_SALE_GA
	,SUM(AP1D_NEW_PORTIN_GA) AS AP1D_NEW_PORTIN_GA
	,SUM(AP1D50_NEW_GA) AS AP1D50_NEW_GA
	,SUM(AP1D50_NEW_SALE_GA) AS AP1D50_NEW_SALE_GA
	,SUM(AP1D05_NEW_PORTIN_GA) AS AP1D05_NEW_PORTIN_GA
	,SUM(AP30D_NEW_GA) AS AP30D_NEW_GA
	,SUM(AP30D_NEW_SALE_GA) AS AP30D_NEW_SALE_GA
	,SUM(AP30D_NEW_PORTIN_GA) AS AP30D_NEW_PORTIN_GA
FROM DTPVTA_DASH.CVM_PERF_PP_GA_CHNL_DAIL AS A
INNER JOIN VOL_TEMP_RUN_DATE_LST AS B 
	ON A.DAY_ID = B.RUN_DATE
GROUP BY 1,2,3,4,5,6,7
;

INSERT INTO DTPVTA_DASH.CVM_PERF_PP_GA_MTD
SELECT 
	B.MNTH_ID_TXT  
	,B.MNTH_ID AS QTD_MNTH_ID
	,B.LAST_QTD_RUN_DATE AS QTD_DATE 
	,'Prepaid' AS ACCT_TYPE     
	,SIM_TYPE                      
	,CHANNEL                       
	,REGION_NM    
	,0 AS GROSSADD                     
	,0 AS SALE_GROSSADD                
	,0 AS PORTIN_GROSSADD              
	,0 AS AP_GROSSADD                  
	,0 AS AP_SALE_GROSSADD             
	,0 AS AP_PORTIN_GROSSADD
	--[20201030: AddNewcolumn]
	,0 AS AP1D_NEW_GA
	,0 AS AP1D_NEW_SALE_GA
	,0 AS AP1D_NEW_PORTIN_GA
	,0 AS AP1D50_NEW_GA
	,0 AS AP1D50_NEW_SALE_GA
	,0 AS AP1D05_NEW_PORTIN_GA
	,0 AS AP30D_NEW_GA
	,0 AS AP30D_NEW_SALE_GA
	,0 AS AP30D_NEW_PORTIN_GA
FROM (
	SELECT 
		SIM_TYPE                      
		,CHANNEL                       
		,REGION_NM
	FROM DTPVTA_DASH.CVM_PERF_PP_GA_CHNL_DAIL 
	WHERE DAY_ID >= DATE '2020-01-01'
	GROUP BY 1,2,3
	UNION 
	SELECT 
		SIM_TYPE                      
		,'Key Account' AS CHANNEL                       
		,REGION_NM
	FROM DTPVTA_DASH.CVM_PERF_PP_GA_CHNL_DAIL 
	WHERE DAY_ID >= DATE '2020-01-01'
	GROUP BY 1,2,3
	) AS A
CROSS JOIN VOL_TEMP_RUN_DATE_LST_TMP AS B
;


------------------------------------------------------------------------------------------
-- EXPORT Refill
------------------------------------------------------------------------------------------
INSERT INTO DTPVTA_DASH.CVM_PERF_PP_RFLL_MTD
SELECT 
	B.MNTH_ID_TXT
	,B.QTD_MNTH_ID                   
	,B.QTD_DATE      
	,'Prepaid' AS ACCT_TYPE     
	,SIM_TYPE                      
	,CHANNEL                       
	,A.REGION_NM
	,SUM(RFLL_AMNT ) AS RFLL_AMNT              
	,SUM(RFLL_CNT  ) AS RFLL_CNT               
	,SUM(RFLL_NSUBR) AS RFLL_NSUBR                          
FROM DTPVTA_DASH.CVM_PERF_PP_RFLL_CHNL_DAIL AS A
INNER JOIN VOL_TEMP_RUN_DATE_LST AS B 
	ON A.DAY_ID = B.RUN_DATE
GROUP BY 1,2,3,4,5,6,7
;

INSERT INTO DTPVTA_DASH.CVM_PERF_PP_RFLL_MTD
SELECT 
	B.MNTH_ID_TXT  
	,B.MNTH_ID AS QTD_MNTH_ID
	,B.LAST_QTD_RUN_DATE AS QTD_DATE 
	,'Prepaid' AS ACCT_TYPE     
	,SIM_TYPE                      
	,CHANNEL                       
	,REGION_NM    
	,0 AS RFLL_AMNT              
	,0 AS RFLL_CNT               
	,0 AS RFLL_NSUBR      
FROM (
	SELECT 
		SIM_TYPE                      
		,CHANNEL                       
		,REGION_NM
	FROM DTPVTA_DASH.CVM_PERF_PP_RFLL_CHNL_DAIL 
	WHERE DAY_ID >= DATE '2020-01-01'
	GROUP BY 1,2,3
	UNION 
	SELECT 
		SIM_TYPE                      
		,'Key Account' AS CHANNEL                       
		,REGION_NM  
	FROM DTPVTA_DASH.CVM_PERF_PP_RFLL_CHNL_DAIL 
	WHERE DAY_ID >= DATE '2020-01-01'
	GROUP BY 1,2,3
) AS A
CROSS JOIN VOL_TEMP_RUN_DATE_LST_TMP AS B
;


------------------------------------------------------------------------------------------
-- EXPORT: TOPPING
------------------------------------------------------------------------------------------

INSERT INTO DTPVTA_DASH.CVM_PERF_PP_TOPPING_MTD
SELECT 
	B.MNTH_ID_TXT
	,B.QTD_MNTH_ID                   
	,B.QTD_DATE   
	,'Prepaid' AS ACCT_TYPE     
	,SIM_TYPE                                        
	,A.REGION_NM 
	,CHNL_GRP                      
	,CHNL_CAT                      
	,SUB_CHNL 
	,SUM(REVN_AMNT     ) AS REVN_AMNT                  
	,SUM(REVN_AFTR_AMNT) AS REVN_AFTR_AMNT             
	,SUM(TXN_CNT       ) AS TXN_CNT                                
FROM DTPVTA_DASH.CVM_PERF_PP_TOPPING_CHNL_DAIL AS A
INNER JOIN VOL_TEMP_RUN_DATE_LST AS B 
	ON A.DAY_ID = B.RUN_DATE
GROUP BY 1,2,3,4,5,6,7,8,9
;


INSERT INTO DTPVTA_DASH.CVM_PERF_PP_TOPPING_MTD
SELECT 
	B.MNTH_ID_TXT  
	,B.MNTH_ID AS QTD_MNTH_ID
	,B.LAST_QTD_RUN_DATE AS QTD_DATE 
	,'Prepaid' AS ACCT_TYPE     
	,SIM_TYPE                                        
	,REGION_NM    
	,CHNL_GRP                      
	,CHNL_CAT                      
	,SUB_CHNL 
	,0 AS REVN_AMNT                  
	,0 AS REVN_AFTR_AMNT             
	,0 AS TXN_CNT      
FROM (
	SELECT 
		SIM_TYPE                                        
		,REGION_NM
		,CHNL_GRP                      
		,CHNL_CAT                      
		,SUB_CHNL 
	FROM DTPVTA_DASH.CVM_PERF_PP_TOPPING_CHNL_DAIL 
	WHERE DAY_ID >= DATE '2020-01-01'
	GROUP BY 1,2,3,4,5
) AS A
CROSS JOIN VOL_TEMP_RUN_DATE_LST_TMP AS B
;



------------------------------------------------------------------------------------------
-- EXPORT: Usage
------------------------------------------------------------------------------------------

INSERT INTO DTPVTA_DASH.CVM_PERF_PP_USAG_MTD
SELECT 
	B.MNTH_ID_TXT
	,B.QTD_MNTH_ID                   
	,B.QTD_DATE    
	,'Prepaid' AS ACCT_TYPE     
	,SIM_TYPE                      
	,A.REGION_NM                                 
	,CHRG_TYPE        
	,SUM(VC_USER  ) AS VC_USER               
	,SUM(DATA_USER) AS DATA_USER             
	,SUM(MOU      ) AS MOU                               
	,SUM(DATA_MB  ) AS DATA_MB  
FROM DTPVTA_DASH.CVM_PERF_PP_USAG_DAIL AS A
INNER JOIN VOL_TEMP_RUN_DATE_LST AS B 
	ON A.DAY_ID = B.RUN_DATE
GROUP BY 1,2,3,4,5,6,7
;

INSERT INTO DTPVTA_DASH.CVM_PERF_PP_USAG_MTD
SELECT 
	B.MNTH_ID_TXT  
	,B.MNTH_ID AS QTD_MNTH_ID
	,B.LAST_QTD_RUN_DATE AS QTD_DATE 
	,'Prepaid' AS ACCT_TYPE     
	,SIM_TYPE                      
	,REGION_NM                                    
	,CHRG_TYPE        
	,0 AS VC_USER               
	,0 AS DATA_USER             
	,0 AS MOU                               
	,0 AS DATA_MB  
FROM (
	SELECT 
		SIM_TYPE                      
		,REGION_NM                                 
		,CHRG_TYPE      
	FROM DTPVTA_DASH.CVM_PERF_PP_USAG_DAIL 
	WHERE DAY_ID >= DATE '2020-01-01'
	GROUP BY 1,2,3
	) AS A
CROSS JOIN VOL_TEMP_RUN_DATE_LST_TMP AS B
;


DROP TABLE IF EXISTS TEMP_IC_CALLER_MAX_QTD_DATE;
CREATE LOCAL TEMP TABLE TEMP_IC_CALLER_MAX_QTD_DATE ON COMMIT PRESERVE ROWS AS (
SELECT 
	B.MNTH_ID_TXT
	,B.QTD_MNTH_ID
	,B.QTD_DATE
	,Max(A.DAY_ID) AS QTD_RUN_DATE
FROM DTPVTA_DASH.CVM_PERF_PP_MKTSHARE_DAIL AS A
INNER JOIN VOL_TEMP_RUN_DATE_LST AS B 
	ON A.DAY_ID = B.RUN_DATE
WHERE B.MNTH_ID_TXT = 'QTD'
GROUP BY 1,2,3
);

DROP TABLE IF EXISTS TEMP_IC_CALLER_RUN_DATE_LIST;
CREATE LOCAL TEMP TABLE TEMP_IC_CALLER_RUN_DATE_LIST ON COMMIT PRESERVE ROWS AS (
SELECT
	A.MNTH_ID_TXT
	,A.QTD_MNTH_ID
	,MAX(A.RUN_DATE) AS MAX_QTD_DATE
FROM VOL_TEMP_RUN_DATE_LST A
CROSS JOIN TEMP_IC_CALLER_MAX_QTD_DATE AS B
WHERE CAST(TO_CHAR(A.RUN_DATE,'dd') AS INT) <= (SELECT CAST(TO_CHAR(QTD_RUN_DATE,'dd') AS INT) FROM TEMP_IC_CALLER_MAX_QTD_DATE)
OR B.QTD_RUN_DATE = LAST_DAY(B.QTD_RUN_DATE)
GROUP BY 1,2
);
	
DROP TABLE IF EXISTS TEMP_IC_CALLER_DATE_LIST;
CREATE LOCAL TEMP TABLE TEMP_IC_CALLER_DATE_LIST ON COMMIT PRESERVE ROWS AS (
SELECT
	A.*
FROM VOL_TEMP_RUN_DATE_LST AS A
INNER JOIN TEMP_IC_CALLER_RUN_DATE_LIST AS B ON (A.MNTH_ID_TXT = B.MNTH_ID_TXT
	AND A.QTD_MNTH_ID = B.QTD_MNTH_ID
	AND A.RUN_DATE <= B.MAX_QTD_DATE)
);

INSERT INTO DTPVTA_DASH.CVM_PERF_PP_MKTSHARE_MTD
SELECT
	B.MNTH_ID_TXT
	,B.QTD_MNTH_ID
	,B.QTD_DATE
	,'Prepaid' AS ACCT_TYPE
	,A.MKTSHARE_FLG
	,A.REGION_NM
	,SUM(DTAC_GA_NSUBR) AS DTAC_GA_NSUBR
	,SUM(AIS_GA_NSUBR ) AS AIS_GA_NSUBR
	,SUM(TM_GA_NSUBR  ) AS TM_GA_NSUBR
FROM DTPVTA_DASH.CVM_PERF_PP_MKTSHARE_DAIL AS A
INNER JOIN TEMP_IC_CALLER_DATE_LIST AS B ON A.DAY_ID = B.RUN_DATE
GROUP BY 1,2,3,4,5,6
;

------------------------------------------------------------------------------------------
-- EXPORT: YTD
------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS VOL_TEMP_RUN_DATE;
CREATE LOCAL TEMP TABLE VOL_TEMP_RUN_DATE ON COMMIT PRESERVE ROWS AS (	
SELECT 
	A.CALENDAR_DATE AS RUN_DATE
	,CASE WHEN Last_Day(CALENDAR_DATE) = CALENDAR_DATE THEN Last_Day(Add_Months(CALENDAR_DATE,-01)) ELSE Add_Months(CALENDAR_DATE,-01) END AS RUN_DATE_PREV_M1_MONTH
	,CASE WHEN Last_Day(CALENDAR_DATE) = CALENDAR_DATE THEN Last_Day(Add_Months(CALENDAR_DATE,-02)) ELSE Add_Months(CALENDAR_DATE,-02) END AS RUN_DATE_PREV_M2_MONTH
	,CASE WHEN Last_Day(CALENDAR_DATE) = CALENDAR_DATE THEN Last_Day(Add_Months(CALENDAR_DATE,-12)) ELSE Add_Months(CALENDAR_DATE,-12) END AS RUN_DATE_PREV_M0_YEAR
	,CASE WHEN Last_Day(CALENDAR_DATE) = CALENDAR_DATE THEN Last_Day(Add_Months(CALENDAR_DATE,-13)) ELSE Add_Months(CALENDAR_DATE,-13) END AS RUN_DATE_PREV_M1_YEAR   
FROM MY_CALENDAR AS A
WHERE CALENDAR_DATE = (SELECT BUSINESS_DATE FROM VOL_BUSINESS_DATE)
) ;

DROP TABLE IF EXISTS VOL_TEMP_RUN_DATE_LST_TMP;
CREATE LOCAL TEMP TABLE VOL_TEMP_RUN_DATE_LST_TMP ON COMMIT PRESERVE ROWS AS (
SELECT 
	Cast(TO_CHAR(RUN_DATE,'YYYYMM') AS INT) AS MNTH_ID
	,Cast('YTD' AS VARCHAR(20)) AS MNTH_ID_TXT  
	,RUN_DATE AS MAX_RUN_DATE
FROM VOL_TEMP_RUN_DATE
);

INSERT INTO VOL_TEMP_RUN_DATE_LST_TMP
SELECT  
	Cast(TO_CHAR(RUN_DATE_PREV_M0_YEAR,'YYYYMM') AS INT) AS MNTH_ID
	,'LYTD' MNTH_ID_TXT  
	,RUN_DATE_PREV_M0_YEAR
FROM VOL_TEMP_RUN_DATE
;

DROP TABLE IF EXISTS VOL_TEMP_RUN_DATE_LST;
CREATE LOCAL TEMP TABLE VOL_TEMP_RUN_DATE_LST ON COMMIT PRESERVE ROWS AS (
SELECT 
	B.MNTH_ID AS YTD_MNTH_ID
	,B.MNTH_ID_TXT  
	,B.MAX_RUN_DATE AS YTD_DATE
	,A.CALENDAR_DATE AS RUN_DATE
FROM MY_CALENDAR AS A
INNER JOIN VOL_TEMP_RUN_DATE_LST_TMP AS B	
	ON A.CALENDAR_DATE <= B.MAX_RUN_DATE
	AND Cast(TO_CHAR(A.CALENDAR_DATE,'YYYY') AS INT) = Cast(TO_CHAR(MAX_RUN_DATE,'YYYY') AS INT)
);

------------------------------------------------------------------------------------------
-- EXPORT: Revenue
------------------------------------------------------------------------------------------
INSERT INTO DTPVTA_DASH.CVM_PERF_PP_REVN_MTD
SELECT
	B.MNTH_ID_TXT
	,B.YTD_MNTH_ID                   
	,B.YTD_DATE     
	,'Prepaid' AS ACCT_TYPE
	,A.SIM_TYPE                      
	,A.SUBR_TYPE                     
	,A.REGION_NM                                  
	,A.GA_CHNL         
	,SUM(REVN_AMNT_AFTER_SHARING) AS REVN_AMNT_AFTER_SHARING     
	,SUM(VC_USG_REVN_AMNT       ) AS VC_USG_REVN_AMNT            
	,SUM(DATA_USG_REVN_AMNT     ) AS DATA_USG_REVN_AMNT          
	,SUM(FEE_REVN_AMNT          ) AS FEE_REVN_AMNT               
	,SUM(CPA_DOB_REVN_AMNT      ) AS CPA_DOB_REVN_AMNT           
	,SUM(IRIDD_USG_REVN_AMNT    ) AS IRIDD_USG_REVN_AMNT         
	,SUM(TOURIST_SIM_REVN_AMNT  ) AS TOURIST_SIM_REVN_AMNT       
	,SUM(OTHER_SIM_REVN_AMNT    ) AS OTHER_SIM_REVN_AMNT         
	,SUM(REVN_FEE_JAIDEE_AMNT   ) AS REVN_FEE_JAIDEE_AMNT        
	,SUM(REVN_FEE_VC_AMNT       ) AS REVN_FEE_VC_AMNT            
	,SUM(REVN_FEE_DATA_AMNT     ) AS REVN_FEE_DATA_AMNT          
	,SUM(OTHER_REVN             ) AS OTHER_REVN     
FROM DTPVTA_DASH.CVM_PERF_PP_REVN_DAIL AS A
INNER JOIN VOL_TEMP_RUN_DATE_LST AS B 
	ON A.DAY_ID = B.RUN_DATE
GROUP BY 1,2,3,4,5,6,7,8
;

INSERT INTO DTPVTA_DASH.CVM_PERF_PP_REVN_MTD
SELECT 
	B.MNTH_ID_TXT  
	,B.MNTH_ID AS YTD_MNTH_ID
	,B.MAX_RUN_DATE AS YTD_DATE
	,'Prepaid' AS ACCT_TYPE
	,A.SIM_TYPE                      
	,A.SUBR_TYPE                     
	,A.REGION_NM                                      
	,A.GA_CHNL         
	,0 AS REVN_AMNT_AFTER_SHARING     
	,0 AS VC_USG_REVN_AMNT            
	,0 AS DATA_USG_REVN_AMNT          
	,0 AS FEE_REVN_AMNT               
	,0 AS CPA_DOB_REVN_AMNT           
	,0 AS IRIDD_USG_REVN_AMNT         
	,0 AS TOURIST_SIM_REVN_AMNT       
	,0 AS OTHER_SIM_REVN_AMNT         
	,0 AS REVN_FEE_JAIDEE_AMNT        
	,0 AS REVN_FEE_VC_AMNT            
	,0 AS REVN_FEE_DATA_AMNT          
	,0 AS OTHER_REVN     
FROM (
	SELECT 
		SIM_TYPE
		,SUBR_TYPE
		,REGION_NM
		,GA_CHNL
	FROM (
		SELECT SIM_TYPE
		FROM DTPVTA_DASH.CVM_PERF_PP_REVN_DAIL 
		WHERE DAY_ID >= DATE '2020-01-01'
		AND SIM_TYPE IS NOT NULL
		GROUP BY 1 ) AS A
	CROSS JOIN (
		SELECT SUBR_TYPE
		FROM DTPVTA_DASH.CVM_PERF_PP_REVN_DAIL 
		WHERE DAY_ID >= DATE '2020-01-01'
		AND SUBR_TYPE IS NOT NULL
		GROUP BY 1 ) AS B
	CROSS JOIN (
		SELECT REGION_NM
		FROM DTPVTA_DASH.CVM_PERF_PP_REVN_DAIL 
		WHERE DAY_ID >= DATE '2020-01-01'
		AND REGION_NM IS NOT NULL
		GROUP BY 1 ) AS C
	CROSS JOIN (
		SELECT GA_CHNL
		FROM DTPVTA_DASH.CVM_PERF_PP_REVN_DAIL 
		WHERE DAY_ID >= DATE '2020-01-01'
		AND GA_CHNL IS NOT NULL
		GROUP BY 1 ) AS D
) AS A
CROSS JOIN VOL_TEMP_RUN_DATE_LST_TMP AS B
;

------------------------------------------------------------------------------------------
-- EXPORT: Active and GrossAdd
------------------------------------------------------------------------------------------
INSERT INTO DTPVTA_DASH.CVM_PERF_PP_ACTV_MTD
SELECT 
	B.MNTH_ID_TXT
	,B.YTD_MNTH_ID                   
	,B.YTD_DATE     
	,'Prepaid' AS ACCT_TYPE     
	,SIM_TYPE                      
	,A.REGION                  
	,SUM(Cast(GROSSADD           AS DECIMAL(25,0))) AS GROSSADD                    
	,SUM(Cast(SALE_GROSSADD      AS DECIMAL(25,0))) AS SALE_GROSSADD                
	,SUM(Cast(PORTIN_GROSSADD    AS DECIMAL(25,0))) AS PORTIN_GROSSADD              
	,SUM(Cast(CHURN              AS DECIMAL(25,0))) AS CHURN                        
	,SUM(Cast(CLSE_CHURN_CNT     AS DECIMAL(25,0))) AS CLSE_CHURN_CNT               
	,SUM(Cast(FRC_CHURN_CNT      AS DECIMAL(25,0))) AS FRC_CHURN_CNT                
	,SUM(Cast(PORT_OUT_CNT       AS DECIMAL(25,0))) AS PORT_OUT_CNT                 
	,SUM(Cast(PO2PP_CNT          AS DECIMAL(25,0))) AS PO2PP_CNT                    
	,SUM(Cast(SLNT90D_CNT        AS DECIMAL(25,0))) AS SLNT90D_CNT                  
	,SUM(Cast(REJOINER_CNT       AS DECIMAL(25,0))) AS REJOINER_CNT                 
	,SUM(Cast(ACTL_DUR_MOU       AS DECIMAL(25,0))) AS ACTL_DUR_MOU                 
	,SUM(Cast(DATA_MB            AS DECIMAL(25,0))) AS DATA_MB                      
	,SUM(Cast(ACTV_TELENOR_NSUBR AS DECIMAL(25,0))) AS ACTV_TELENOR_NSUBR           
	,SUM(Cast(MTD_ACTIVE_CALLER  AS DECIMAL(25,0))) AS MTD_ACTIVE_CALLER            
	,SUM(Cast(ACTIVE_CALLER      AS DECIMAL(25,0))) AS ACTIVE_CALLER                
	,SUM(Cast(VOICE_CALLER       AS DECIMAL(25,0))) AS VOICE_CALLER                 
	,SUM(Cast(DATA_CALLER        AS DECIMAL(25,0))) AS DATA_CALLER                  
FROM DTPVTA_DASH.CVM_PERF_PP_ACTV_DAIL AS A
INNER JOIN VOL_TEMP_RUN_DATE_LST AS B 
	ON A.DAY_ID = B.RUN_DATE
GROUP BY 1,2,3,4,5,6
;


INSERT INTO DTPVTA_DASH.CVM_PERF_PP_ACTV_MTD
SELECT 
	B.MNTH_ID_TXT  
	,B.MNTH_ID AS YTD_MNTH_ID
	,B.MAX_RUN_DATE AS YTD_DATE
	,'Prepaid' AS ACCT_TYPE     
	,SIM_TYPE                      
	,REGION                        
	,0 AS GROSSADD                    
	,0 AS SALE_GROSSADD                
	,0 AS PORTIN_GROSSADD              
	,0 AS CHURN                        
	,0 AS CLSE_CHURN_CNT               
	,0 AS FRC_CHURN_CNT                
	,0 AS PORT_OUT_CNT                 
	,0 AS PO2PP_CNT                    
	,0 AS SLNT90D_CNT                  
	,0 AS REJOINER_CNT                 
	,0 AS ACTL_DUR_MOU                 
	,0 AS DATA_MB                      
	,0 AS ACTV_TELENOR_NSUBR           
	,0 AS MTD_ACTIVE_CALLER            
	,0 AS ACTIVE_CALLER                
	,0 AS VOICE_CALLER                 
	,0 AS DATA_CALLER   
FROM (
	SELECT 
		SIM_TYPE                      
		,REGION                     
	FROM DTPVTA_DASH.CVM_PERF_PP_ACTV_DAIL 
	WHERE DAY_ID >= DATE '2020-01-01'
	GROUP BY 1,2
	) AS A
CROSS JOIN VOL_TEMP_RUN_DATE_LST_TMP AS B
;

------------------------------------------------------------------------------------------
-- EXPORT: Gross Add with AP
------------------------------------------------------------------------------------------
INSERT INTO DTPVTA_DASH.CVM_PERF_PP_GA_MTD
SELECT 
	B.MNTH_ID_TXT
	,B.YTD_MNTH_ID                   
	,B.YTD_DATE     
	,'Prepaid' AS ACCT_TYPE     
	,SIM_TYPE                      
	,CHANNEL                       
	,A.REGION_NM
	,SUM(GROSSADD          ) AS GROSSADD                     
	,SUM(SALE_GROSSADD     ) AS SALE_GROSSADD                
	,SUM(PORTIN_GROSSADD   ) AS PORTIN_GROSSADD              
	,SUM(AP_GROSSADD       ) AS AP_GROSSADD                  
	,SUM(AP_SALE_GROSSADD  ) AS AP_SALE_GROSSADD             
	,SUM(AP_PORTIN_GROSSADD) AS AP_PORTIN_GROSSADD                    
	--[20201030: AddNewcolumn]
	,SUM(AP1D_NEW_GA) AS AP1D_NEW_GA
	,SUM(AP1D_NEW_SALE_GA) AS AP1D_NEW_SALE_GA
	,SUM(AP1D_NEW_PORTIN_GA) AS AP1D_NEW_PORTIN_GA
	,SUM(AP1D50_NEW_GA) AS AP1D50_NEW_GA
	,SUM(AP1D50_NEW_SALE_GA) AS AP1D50_NEW_SALE_GA
	,SUM(AP1D05_NEW_PORTIN_GA) AS AP1D05_NEW_PORTIN_GA
	,SUM(AP30D_NEW_GA) AS AP30D_NEW_GA
	,SUM(AP30D_NEW_SALE_GA) AS AP30D_NEW_SALE_GA
	,SUM(AP30D_NEW_PORTIN_GA) AS AP30D_NEW_PORTIN_GA
FROM DTPVTA_DASH.CVM_PERF_PP_GA_CHNL_DAIL AS A
INNER JOIN VOL_TEMP_RUN_DATE_LST AS B
ON A.DAY_ID = B.RUN_DATE
GROUP BY 1,2,3,4,5,6,7
;

INSERT INTO DTPVTA_DASH.CVM_PERF_PP_GA_MTD
SELECT 
	B.MNTH_ID_TXT  
	,B.MNTH_ID AS YTD_MNTH_ID
	,B.MAX_RUN_DATE AS YTD_DATE
	,'Prepaid' AS ACCT_TYPE     
	,SIM_TYPE                      
	,CHANNEL                       
	,REGION_NM    
	,0 AS GROSSADD                     
	,0 AS SALE_GROSSADD                
	,0 AS PORTIN_GROSSADD              
	,0 AS AP_GROSSADD                  
	,0 AS AP_SALE_GROSSADD             
	,0 AS AP_PORTIN_GROSSADD     
	--[20201030: AddNewcolumn]
	,0 AS AP1D_NEW_GA
	,0 AS AP1D_NEW_SALE_GA
	,0 AS AP1D_NEW_PORTIN_GA
	,0 AS AP1D50_NEW_GA
	,0 AS AP1D50_NEW_SALE_GA
	,0 AS AP1D05_NEW_PORTIN_GA
	,0 AS AP30D_NEW_GA
	,0 AS AP30D_NEW_SALE_GA
	,0 AS AP30D_NEW_PORTIN_GA
FROM (
	SELECT 
		SIM_TYPE                      
		,CHANNEL                       
		,REGION_NM                
	FROM DTPVTA_DASH.CVM_PERF_PP_GA_CHNL_DAIL 
	WHERE DAY_ID >= DATE '2020-01-01'
	GROUP BY 1,2,3
	UNION 
	SELECT 
		SIM_TYPE                      
		,'Key Account' AS CHANNEL                       
		,REGION_NM  
	FROM DTPVTA_DASH.CVM_PERF_PP_GA_CHNL_DAIL 
	WHERE DAY_ID >= DATE '2020-01-01'
	GROUP BY 1,2,3
) AS A
CROSS JOIN VOL_TEMP_RUN_DATE_LST_TMP AS B
;

------------------------------------------------------------------------------------------
-- EXPORT: Refill
------------------------------------------------------------------------------------------
INSERT INTO DTPVTA_DASH.CVM_PERF_PP_RFLL_MTD
SELECT 
	B.MNTH_ID_TXT
	,B.YTD_MNTH_ID                   
	,B.YTD_DATE      
	,'Prepaid' AS ACCT_TYPE     
	,SIM_TYPE                      
	,CHANNEL                       
	,A.REGION_NM   
	,SUM(RFLL_AMNT ) AS RFLL_AMNT              
	,SUM(RFLL_CNT  ) AS RFLL_CNT               
	,SUM(RFLL_NSUBR) AS RFLL_NSUBR                          
FROM DTPVTA_DASH.CVM_PERF_PP_RFLL_CHNL_DAIL AS A
INNER JOIN VOL_TEMP_RUN_DATE_LST AS B
	ON A.DAY_ID = B.RUN_DATE
GROUP BY 1,2,3,4,5,6,7
;

INSERT INTO DTPVTA_DASH.CVM_PERF_PP_RFLL_MTD
SELECT 
	B.MNTH_ID_TXT  
	,B.MNTH_ID AS YTD_MNTH_ID
	,B.MAX_RUN_DATE AS YTD_DATE
	,'Prepaid' AS ACCT_TYPE     
	,SIM_TYPE                      
	,CHANNEL                       
	,REGION_NM    
	,0 AS RFLL_AMNT              
	,0 AS RFLL_CNT               
	,0 AS RFLL_NSUBR      
FROM (
	SELECT
		SIM_TYPE                      
		,CHANNEL                       
		,REGION_NM  
	FROM DTPVTA_DASH.CVM_PERF_PP_RFLL_CHNL_DAIL 
	WHERE DAY_ID >= DATE '2020-01-01'
	GROUP BY 1,2,3
	UNION 
	SELECT 
		SIM_TYPE                      
		,'Key Account' AS CHANNEL                       
		,REGION_NM   
	FROM DTPVTA_DASH.CVM_PERF_PP_RFLL_CHNL_DAIL 
	WHERE DAY_ID >= DATE '2020-01-01'
	GROUP BY 1,2,3
) AS A
CROSS JOIN VOL_TEMP_RUN_DATE_LST_TMP AS B
;

------------------------------------------------------------------------------------------
-- EXPORT: Topping
------------------------------------------------------------------------------------------
INSERT INTO DTPVTA_DASH.CVM_PERF_PP_TOPPING_MTD
SELECT 
	B.MNTH_ID_TXT
	,B.YTD_MNTH_ID                   
	,B.YTD_DATE     
	,'Prepaid' AS ACCT_TYPE     
	,SIM_TYPE                                        
	,A.REGION_NM
	,CHNL_GRP                      
	,CHNL_CAT                      
	,SUB_CHNL 
	,SUM(REVN_AMNT     ) AS REVN_AMNT                  
	,SUM(REVN_AFTR_AMNT) AS REVN_AFTR_AMNT             
	,SUM(TXN_CNT       ) AS TXN_CNT                                
FROM DTPVTA_DASH.CVM_PERF_PP_TOPPING_CHNL_DAIL AS A
INNER JOIN VOL_TEMP_RUN_DATE_LST AS B
	ON A.DAY_ID = B.RUN_DATE
GROUP BY 1,2,3,4,5,6,7,8,9
;

INSERT INTO DTPVTA_DASH.CVM_PERF_PP_TOPPING_MTD
SELECT 
	B.MNTH_ID_TXT  
	,B.MNTH_ID AS YTD_MNTH_ID
	,B.MAX_RUN_DATE AS YTD_DATE
	,'Prepaid' AS ACCT_TYPE     
	,SIM_TYPE                                        
	,REGION_NM    
	,CHNL_GRP                      
	,CHNL_CAT                      
	,SUB_CHNL 
	,0 AS REVN_AMNT                  
	,0 AS REVN_AFTR_AMNT             
	,0 AS TXN_CNT      
FROM (
	SELECT 
		SIM_TYPE                                        
		,REGION_NM 
		,CHNL_GRP                      
		,CHNL_CAT                      
		,SUB_CHNL 
	FROM DTPVTA_DASH.CVM_PERF_PP_TOPPING_CHNL_DAIL 
	WHERE DAY_ID >= DATE '2020-01-01'
	GROUP BY 1,2,3,4,5
) AS A
CROSS JOIN VOL_TEMP_RUN_DATE_LST_TMP AS B
;

------------------------------------------------------------------------------------------
-- EXPORT: Usage
------------------------------------------------------------------------------------------
INSERT INTO DTPVTA_DASH.CVM_PERF_PP_USAG_MTD
SELECT 
	B.MNTH_ID_TXT
	,B.YTD_MNTH_ID                   
	,B.YTD_DATE        
	,'Prepaid' AS ACCT_TYPE     
	,SIM_TYPE                      
	,A.REGION_NM                                  
	,CHRG_TYPE        
	,SUM(VC_USER  ) AS VC_USER               
	,SUM(DATA_USER) AS DATA_USER             
	,SUM(MOU      ) AS MOU                               
	,SUM(DATA_MB  ) AS DATA_MB  
FROM DTPVTA_DASH.CVM_PERF_PP_USAG_DAIL AS A
INNER JOIN VOL_TEMP_RUN_DATE_LST AS B
	ON A.DAY_ID = B.RUN_DATE
GROUP BY 1,2,3,4,5,6,7
;

INSERT INTO DTPVTA_DASH.CVM_PERF_PP_USAG_MTD
SELECT 
	B.MNTH_ID_TXT  
	,B.MNTH_ID AS YTD_MNTH_ID
	,B.MAX_RUN_DATE AS YTD_DATE
	,'Prepaid' AS ACCT_TYPE     
	,SIM_TYPE                      
	,REGION_NM                                    
	,CHRG_TYPE        
	,0 AS VC_USER               
	,0 AS DATA_USER             
	,0 AS MOU                               
	,0 AS DATA_MB  
FROM (
	SELECT 
		SIM_TYPE                      
		,REGION_NM                                 
		,CHRG_TYPE      
	FROM DTPVTA_DASH.CVM_PERF_PP_USAG_DAIL 
	WHERE DAY_ID >= DATE '2020-01-01'
	GROUP BY 1,2,3
) AS A
CROSS JOIN VOL_TEMP_RUN_DATE_LST_TMP AS B
;


DROP TABLE IF EXISTS TEMP_IC_CALLER_MAX_YTD_DATE;
CREATE LOCAL TEMP TABLE TEMP_IC_CALLER_MAX_YTD_DATE ON COMMIT PRESERVE ROWS AS (
SELECT 
	B.MNTH_ID_TXT
	,B.YTD_MNTH_ID
	,B.YTD_DATE
	,Max(A.DAY_ID) AS YTD_RUN_DATE
FROM DTPVTA_DASH.CVM_PERF_PP_MKTSHARE_DAIL AS A
INNER JOIN VOL_TEMP_RUN_DATE_LST AS B 
	ON A.DAY_ID = B.RUN_DATE
WHERE B.MNTH_ID_TXT = 'YTD'
GROUP BY 1,2,3
);

DROP TABLE IF EXISTS TEMP_IC_CALLER_RUN_DATE_LIST;
CREATE LOCAL TEMP TABLE TEMP_IC_CALLER_RUN_DATE_LIST ON COMMIT PRESERVE ROWS AS (
SELECT
	A.MNTH_ID_TXT
	,A.YTD_MNTH_ID
	,MAX(A.RUN_DATE) AS MAX_YTD_DATE
FROM VOL_TEMP_RUN_DATE_LST A
CROSS JOIN TEMP_IC_CALLER_MAX_YTD_DATE AS B
WHERE CAST(TO_CHAR(A.RUN_DATE,'dd') AS INT) <= (SELECT CAST(TO_CHAR(YTD_RUN_DATE,'dd') AS INT) FROM TEMP_IC_CALLER_MAX_YTD_DATE)
OR B.YTD_RUN_DATE = LAST_DAY(B.YTD_RUN_DATE)
GROUP BY 1,2
);


DROP TABLE IF EXISTS TEMP_IC_CALLER_DATE_LIST;
CREATE LOCAL TEMP TABLE TEMP_IC_CALLER_DATE_LIST ON COMMIT PRESERVE ROWS AS (
SELECT
	A.*
FROM VOL_TEMP_RUN_DATE_LST AS A
INNER JOIN TEMP_IC_CALLER_RUN_DATE_LIST AS B 
	ON (A.MNTH_ID_TXT = B.MNTH_ID_TXT
	AND A.YTD_MNTH_ID = B.YTD_MNTH_ID
	AND A.RUN_DATE <= B.MAX_YTD_DATE)
);

INSERT INTO DTPVTA_DASH.CVM_PERF_PP_MKTSHARE_MTD
SELECT 
	B.MNTH_ID_TXT
	,B.YTD_MNTH_ID
	,B.YTD_DATE
	,'Prepaid' AS ACCT_TYPE     
	,A.MKTSHARE_FLG                      
	,A.REGION_NM                               
	,SUM(DTAC_GA_NSUBR) AS DTAC_GA_NSUBR
	,SUM(AIS_GA_NSUBR ) AS AIS_GA_NSUBR
	,SUM(TM_GA_NSUBR  ) AS TM_GA_NSUBR
FROM DTPVTA_DASH.CVM_PERF_PP_MKTSHARE_DAIL AS A
INNER JOIN TEMP_IC_CALLER_DATE_LIST AS B ON A.DAY_ID = B.RUN_DATE
GROUP BY 1,2,3,4,5,6
;





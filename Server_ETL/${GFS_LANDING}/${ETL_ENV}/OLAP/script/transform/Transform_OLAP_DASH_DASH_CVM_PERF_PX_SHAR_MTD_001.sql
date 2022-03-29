/*#######################################################################
#  Script        :  Transform_OLAP_DASH_DASH_CVM_PERF_PX_SHAR_MTD_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  CVM_PERF_PX_SHAR_MTD
#  Team          :  BI
#  Developer     :  Krailas S.
#  SA            :  Tang
#  Description   :  PERFORMANCE POSTPAID Information Low DAILY
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3-DASH
#  Target Table  :  DTPVTA_DASH.CVM_PERF_PX_SHAR_MTD
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#      ${DB_DASH}     =  DTPVTA_DASH
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Krailas S.          2021-08-27         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
------------------------------------------------------------------------------------------
-- RUN DATE
------------------------------------------------------------------------------------------
--DROP TABLE VOL_TEMP_RUN_DATE;

 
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
DROP TABLE IF EXISTS VOL_TEMP_RUN_DATE;
CREATE LOCAL TEMP TABLE VOL_TEMP_RUN_DATE ON COMMIT PRESERVE ROWS AS (
SELECT
	MNTH_ID
	,Cast(TO_CHAR(Add_Months(Cast(CALENDAR_DATE AS DATE), -1), 'YYYYMM') AS INT) AS PREV_M1_MNTH_ID
	,Cast(TO_CHAR(Add_Months(Cast(CALENDAR_DATE AS DATE), -2), 'YYYYMM') AS INT) AS PREV_M2_MNTH_ID
	,CALENDAR_DATE AS RUN_DATE
FROM MY_CALENDAR
WHERE CALENDAR_DATE BETWEEN   DATE'${DATE_DATE}' - (${DATE_DAY} - 1) AND DATE'${DATE_DATE}')
;

SELECT *
FROM VOL_TEMP_RUN_DATE
ORDER BY RUN_DATE
;


--========================================================================================
--## MAIN ETL
--========================================================================================

------------------------------------------------------------------------------------------
-- SHARE
------------------------------------------------------------------------------------------

DELETE FROM  ${DB_STAGE}.${RTG_TABLE_NAME}  WHERE MTD_DATE IN  (SELECT MAX(RUN_DATE) AS MAX_RUN_DATE FROM VOL_TEMP_RUN_DATE) ;


INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME}

  SELECT 
   A.MTD_MNTH_ID
  ,A.MTD_DATE
  ,A.ZONE_EN
  ,SUM(A.DTAC_NSUBR) AS DTAC_IC_NSUBR   
  ,SUM(A.AIS_NSUBR ) AS AIS_IC_NSUBR  
  ,SUM(A.TM_NSUBR  ) AS TM_IC_NSUBR   
  
  ,SUM(B.DTAC_GA_NSUBR) AS DTAC_GA_NSUBR   
  ,SUM(B.AIS_GA_NSUBR ) AS AIS_GA_NSUBR  
  ,SUM(B.TM_GA_NSUBR  ) AS TM_GA_NSUBR   
  ,DATE'${DATE_DATE}' AS BUSINESS_DATE 
  FROM  (SELECT CAST(TO_CHAR(A.DAY_ID,'YYYYMM')AS NUMERIC) AS MTD_MNTH_ID
        ,AA.MAX_RUN_DATE AS MTD_DATE
        ,ZONE_EN
        ,SUM(DTAC_NSUBR) AS DTAC_NSUBR
        ,SUM(AIS_NSUBR) AS AIS_NSUBR
        ,SUM(TM_NSUBR) AS TM_NSUBR
        FROM DTPVTA_DASH.RPT_DAIL_IC_CALLER AS A
        CROSS JOIN (SELECT MAX(RUN_DATE) AS MAX_RUN_DATE FROM VOL_TEMP_RUN_DATE) AS AA
        WHERE A.DAY_ID IN (SELECT RUN_DATE FROM VOL_TEMP_RUN_DATE)
        AND A.PROVNC_NM <>'UNKNOWN'
        GROUP BY 1,2,3
        ) AS A 
        
  LEFT JOIN (
        SELECT CAST(TO_CHAR(A.DAY_ID,'YYYYMM')AS NUMERIC) AS MTD_MNTH_ID
        ,AA.MAX_RUN_DATE AS MTD_DATE
        ,ZONE_EN
        ,SUM(DTAC_GA_NSUBR) AS DTAC_GA_NSUBR
        ,SUM(AIS_GA_NSUBR) AS AIS_GA_NSUBR
        ,SUM(TM_GA_NSUBR) AS TM_GA_NSUBR
        FROM DTPVTA_DASH.RPT_DAIL_IC_CALLER_GA AS A
        CROSS JOIN (SELECT MAX(RUN_DATE) AS MAX_RUN_DATE FROM VOL_TEMP_RUN_DATE) AS AA
        WHERE A.DAY_ID IN (SELECT RUN_DATE FROM VOL_TEMP_RUN_DATE)
        AND A.PROVNC_NM <>'UNKNOWN'
        GROUP BY 1,2,3
        ) AS B
  ON A.MTD_MNTH_ID = B.MTD_MNTH_ID
  AND A.MTD_DATE = B.MTD_DATE
  AND A.ZONE_EN = B.ZONE_EN
  
  GROUP BY 1,2,3

;


--========================================================================================
--## POSTVALIDATE
--========================================================================================

SELECT CASE WHEN ZEROIFNULL(SUM(NVAR)) > 0 THEN 'NotPass' ELSE 'Pass' END AS VALIDATE_RESULT
	, ZEROIFNULL(SUM(NVAR))
	FROM ( 
          SELECT SUM(1) AS NVAR
          --SELECT *
           FROM (
			   SELECT
				MTD_DATE
				,SUM(DTAC_IC_NSUBR) AS NVAR
				FROM DTPVTA_DASH.CVM_PERF_PX_SHAR_MTD AS GA
				WHERE MTD_DATE IN (SELECT MAX(RUN_DATE) AS RUN_DATE FROM VOL_TEMP_RUN_DATE)
				GROUP BY 1) AS A
           LEFT JOIN DTPVTA_ADHOC.CVM_PROCESS_CONF AS CNF
           ON ( A.NVAR  < CNF.VAL_MIN 
              OR A.NVAR > CNF.VAL_MAX)
           WHERE CNF.REPORT_NM = 'Business_KPI_Summary'
           		AND CNF.OBJECT_NM =  'DTPVTA_DASH.CVM_PERF_PX_SHAR_MTD'
           		AND CNF.PROCESS_CLASS = 'CHECK THRESHOLD'
		        AND CNF.KEY_NM = 'DTAC_IC_NSUBR'
    ) AS TMP ;


SELECT CASE WHEN ZEROIFNULL(SUM(NVAR)) > 0 THEN 'NotPass' ELSE 'Pass' END AS VALIDATE_RESULT
	, ZEROIFNULL(SUM(NVAR))
	FROM ( 
          SELECT SUM(1) AS NVAR
          --SELECT *
           FROM (
			   SELECT
				MTD_DATE
				,SUM(AIS_IC_NSUBR) AS NVAR
				FROM DTPVTA_DASH.CVM_PERF_PX_SHAR_MTD AS GA
				WHERE MTD_DATE IN (SELECT MAX(RUN_DATE) AS RUN_DATE FROM VOL_TEMP_RUN_DATE)
				GROUP BY 1) AS A
           LEFT JOIN DTPVTA_ADHOC.CVM_PROCESS_CONF AS CNF
           ON ( A.NVAR  < CNF.VAL_MIN 
              OR A.NVAR > CNF.VAL_MAX)
           WHERE CNF.REPORT_NM = 'Business_KPI_Summary'
           		AND CNF.OBJECT_NM =  'DTPVTA_DASH.CVM_PERF_PX_SHAR_MTD'
           		AND CNF.PROCESS_CLASS = 'CHECK THRESHOLD'
		        AND CNF.KEY_NM = 'AIS_IC_NSUBR'
    ) AS TMP;



SELECT CASE WHEN ZEROIFNULL(SUM(NVAR)) > 0 THEN 'NotPass' ELSE 'Pass' END AS VALIDATE_RESULT
	, ZEROIFNULL(SUM(NVAR))
	FROM ( 
          SELECT SUM(1) AS NVAR
          --SELECT *
           FROM (
			   SELECT
				MTD_DATE
				,SUM(TM_IC_NSUBR) AS NVAR
				FROM DTPVTA_DASH.CVM_PERF_PX_SHAR_MTD AS GA
				WHERE MTD_DATE IN (SELECT MAX(RUN_DATE) AS RUN_DATE FROM VOL_TEMP_RUN_DATE)
				GROUP BY 1) AS A
           LEFT JOIN DTPVTA_ADHOC.CVM_PROCESS_CONF AS CNF
           ON ( A.NVAR  < CNF.VAL_MIN 
              OR A.NVAR > CNF.VAL_MAX)
           WHERE CNF.REPORT_NM = 'Business_KPI_Summary'
           		AND CNF.OBJECT_NM =  'DTPVTA_DASH.CVM_PERF_PX_SHAR_MTD'
           		AND CNF.PROCESS_CLASS = 'CHECK THRESHOLD'
		        AND CNF.KEY_NM = 'TM_IC_NSUBR'
    ) AS TMP;


SELECT CASE WHEN ZEROIFNULL(SUM(NVAR)) > 0 THEN 'NotPass' ELSE 'Pass' END AS VALIDATE_RESULT
	, ZEROIFNULL(SUM(NVAR))
	FROM ( 
          SELECT SUM(1) AS NVAR
          --SELECT *
           FROM (
			   SELECT
				MTD_DATE
				,SUM(DTAC_GA_NSUBR) AS NVAR
				FROM DTPVTA_DASH.CVM_PERF_PX_SHAR_MTD AS GA
				WHERE MTD_DATE IN (SELECT MAX(RUN_DATE) AS RUN_DATE FROM VOL_TEMP_RUN_DATE)
				GROUP BY 1) AS A
           LEFT JOIN DTPVTA_ADHOC.CVM_PROCESS_CONF AS CNF
           ON ( A.NVAR  < CNF.VAL_MIN 
              OR A.NVAR > CNF.VAL_MAX)
           WHERE CNF.REPORT_NM = 'Business_KPI_Summary'
           		AND CNF.OBJECT_NM =  'DTPVTA_DASH.CVM_PERF_PX_SHAR_MTD'
           		AND CNF.PROCESS_CLASS = 'CHECK THRESHOLD'
		        AND CNF.KEY_NM = 'DTAC_GA_NSUBR'
    ) AS TMP;


SELECT CASE WHEN ZEROIFNULL(SUM(NVAR)) > 0 THEN 'NotPass' ELSE 'Pass' END AS VALIDATE_RESULT
	, ZEROIFNULL(SUM(NVAR))
	FROM ( 
          SELECT SUM(1) AS NVAR
          --SELECT *
           FROM (
			   SELECT
				MTD_DATE
				,SUM(AIS_GA_NSUBR) AS NVAR
				FROM DTPVTA_DASH.CVM_PERF_PX_SHAR_MTD AS GA
				WHERE MTD_DATE IN (SELECT MAX(RUN_DATE) AS RUN_DATE FROM VOL_TEMP_RUN_DATE)
				GROUP BY 1) AS A
           LEFT JOIN DTPVTA_ADHOC.CVM_PROCESS_CONF AS CNF
           ON ( A.NVAR  < CNF.VAL_MIN 
              OR A.NVAR > CNF.VAL_MAX)
           WHERE CNF.REPORT_NM = 'Business_KPI_Summary'
           		AND CNF.OBJECT_NM =  'DTPVTA_DASH.CVM_PERF_PX_SHAR_MTD'
           		AND CNF.PROCESS_CLASS = 'CHECK THRESHOLD'
		        AND CNF.KEY_NM = 'AIS_GA_NSUBR'
    ) AS TMP;


SELECT CASE WHEN ZEROIFNULL(SUM(NVAR)) > 0 THEN 'NotPass' ELSE 'Pass' END AS VALIDATE_RESULT
	, ZEROIFNULL(SUM(NVAR))
	FROM ( 
          SELECT SUM(1) AS NVAR
          --SELECT *
           FROM (
			   SELECT
				MTD_DATE
				,SUM(TM_GA_NSUBR) AS NVAR
				FROM DTPVTA_DASH.CVM_PERF_PX_SHAR_MTD AS GA
				WHERE MTD_DATE IN (SELECT MAX(RUN_DATE) AS RUN_DATE FROM VOL_TEMP_RUN_DATE)
				GROUP BY 1) AS A
           LEFT JOIN DTPVTA_ADHOC.CVM_PROCESS_CONF AS CNF
           ON ( A.NVAR  < CNF.VAL_MIN 
              OR A.NVAR > CNF.VAL_MAX)
           WHERE CNF.REPORT_NM = 'Business_KPI_Summary'
           		AND CNF.OBJECT_NM =  'DTPVTA_DASH.CVM_PERF_PX_SHAR_MTD'
           		AND CNF.PROCESS_CLASS = 'CHECK THRESHOLD'
		        AND CNF.KEY_NM = 'TM_GA_NSUBR'
    ) AS TMP;




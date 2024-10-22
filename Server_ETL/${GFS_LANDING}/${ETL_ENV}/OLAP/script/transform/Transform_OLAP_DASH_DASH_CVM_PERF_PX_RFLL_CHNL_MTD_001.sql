/*#######################################################################
#  Script        :  Transform_OLAP_DASH_DASH_CVM_PERF_PX_RFLL_CHNL_MTD_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  CVM_PERF_PX_RFLL_CHNL_MTD
#  Team          :  BI
#  Developer     :  Krailas S.
#  SA            :  Tang
#  Description   :  PERFORMANCE POSTPAID Information Low DAILY
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3-DASH
#  Target Table  :  DTPVTA_DASH.CVM_PERF_PX_RFLL_CHNL_MTD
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
#  2.0       Nattawut K.         2024-10-24          TPM240500005 TMN Proserm Improvement ::add condition colunm CHANNEL
#  ---------------------------------------------------------------------
########################################################################*/


------------------------------------------------------------------------------
--TEMP DATE
------------------------------------------------------------------------------
CREATE LOCAL TEMP TABLE VOL_TEMP_DATE  ON COMMIT PRESERVE ROWS AS 
(

  SELECT CAST(((CURRENT_DATE - 2)) AS DATE)  AS RUN_DATE
 	
)
;
--============================================================================
--## DTPVTA.CLSTR_DAIL_PP_CSHCARD
--============================================================================
------------------------------------------------------------------------------
--CHECK DATA DATE
------------------------------------------------------------------------------

	
	SELECT CASE WHEN ZEROIFNULL(SUM(1)) > 0 THEN 'Pass' ELSE 'NotPass' END AS VALIDATE_RESULT
	FROM ( 
        	SELECT COUNT(DT) AS NDT
			,MAX(NDAY) AS MAX_NDAY
			FROM ( SELECT A.RFLL_DT AS DT
                   ,MAX(C.NO_DAY) AS NDAY
                   FROM DTPVTA.CLSTR_DAIL_PP_CSHCARD AS A
                   INNER JOIN VOL_TEMP_DATE AS B
                   ON A.RFLL_DT = B.RUN_DATE
	               CROSS JOIN (SELECT COUNT(*) NO_DAY FROM VOL_TEMP_DATE) AS C
                   GROUP BY 1
				)AS X
			HAVING COUNT(DT) = MAX(NDAY)   
    ) AS TMP

;


------------------------------------------------------------------------------
--CHECK THRESHOLD
------------------------------------------------------------------------------


	SELECT CASE WHEN ZEROIFNULL(SUM(1)) > 0 THEN 'Pass' ELSE 'NotPass' END AS VALIDATE_RESULT
	, ZEROIFNULL(SUM(1))
	FROM ( 
           SELECT COUNT(DT) AS NDT
           ,MAX(NDAY) AS MAX_NDAY
           --select *
           FROM (
                  SELECT A.RFLL_DT AS DT
                  ,MAX(C.NO_DAY) AS NDAY
                  ,SUM(RFLL_SALE_AMT)  AS NVAL
                  FROM DTPVTA.CLSTR_DAIL_PP_CSHCARD AS A
                  INNER JOIN VOL_TEMP_DATE AS B
                  ON A.RFLL_DT = B.RUN_DATE
	              CROSS JOIN (SELECT COUNT(*) NO_DAY FROM VOL_TEMP_DATE) AS C
                  GROUP BY 1
				) AS X
           INNER JOIN DTPVTA_DASH.CVM_PROCESS_CONF AS Y
           ON X.NVAL BETWEEN Y.VAL_MIN AND Y.VAL_MAX
           AND Y.REPORT_NM = 'Business_KPI_Summary'
           AND Y.PROCESS_CLASS = 'CHECK THRESHOLD'
           AND Y.OBJECT_NM = 'DTPVTA.CLSTR_DAIL_PP_CSHCARD'
           AND Y.KEY_NM = 'REFLL_AMNT'
           HAVING COUNT(DT) = MAX(NDAY)
    ) AS TMP	
	


;

--============================================================================--
--## DTPVTA.CLSTR_DAIL_PP_HOL
--============================================================================
------------------------------------------------------------------------------
--CHECK DATA DATE
------------------------------------------------------------------------------
	
	SELECT CASE WHEN ZEROIFNULL(SUM(1)) > 0 THEN 'Pass' ELSE 'NotPass' END AS VALIDATE_RESULT
	FROM ( 
        	SELECT COUNT(DT) AS NDT
			,MAX(NDAY) AS MAX_NDAY
			FROM ( SELECT A.RFLL_DT AS DT
                   ,MAX(C.NO_DAY) AS NDAY
                   FROM DTPVTA.CLSTR_DAIL_PP_HOL AS A
                   INNER JOIN VOL_TEMP_DATE AS B
                   ON A.RFLL_DT = B.RUN_DATE
	               CROSS JOIN (SELECT COUNT(*) NO_DAY FROM VOL_TEMP_DATE) AS C
                   GROUP BY 1
				)AS X
			HAVING COUNT(DT) = MAX(NDAY)   
    ) AS TMP

;


------------------------------------------------------------------------------
--CHECK THRESHOLD
------------------------------------------------------------------------------


	SELECT CASE WHEN ZEROIFNULL(SUM(1)) > 0 THEN 'Pass' ELSE 'NotPass' END AS VALIDATE_RESULT
	, ZEROIFNULL(SUM(1))
	FROM ( 
           SELECT COUNT(DT) AS NDT
           ,MAX(NDAY) AS MAX_NDAY
           --select *
           FROM (
                  SELECT A.RFLL_DT AS DT
                  ,MAX(C.NO_DAY) AS NDAY
                  ,SUM(RFLL_HOL_SALE_AMT)  AS NVAL
                  FROM DTPVTA.CLSTR_DAIL_PP_HOL AS A
                  INNER JOIN VOL_TEMP_DATE AS B
                  ON A.RFLL_DT = B.RUN_DATE
	              CROSS JOIN (SELECT COUNT(*) NO_DAY FROM VOL_TEMP_DATE) AS C
                  GROUP BY 1
				) AS X
           INNER JOIN DTPVTA_DASH.CVM_PROCESS_CONF AS Y
           ON X.NVAL BETWEEN Y.VAL_MIN AND Y.VAL_MAX
           AND Y.REPORT_NM = 'Business_KPI_Summary'
           AND Y.PROCESS_CLASS = 'CHECK THRESHOLD'
           AND Y.OBJECT_NM = 'DTPVTA.CLSTR_DAIL_PP_HOL'
           AND Y.KEY_NM = 'REFLL_AMNT'
           HAVING COUNT(DT) = MAX(NDAY)
    ) AS TMP	
	


;


--============================================================================
--## DTPVTA.CLSTR_DAIL_PP_OTH
--============================================================================
------------------------------------------------------------------------------
--CHECK DATA DATE
------------------------------------------------------------------------------
SELECT CASE WHEN ZEROIFNULL(SUM(1)) > 0 THEN 'Pass' ELSE 'NotPass' END AS VALIDATE_RESULT
	FROM ( 
        	SELECT COUNT(DT) AS NDT
			,MAX(NDAY) AS MAX_NDAY
			FROM ( SELECT A.RFLL_DT AS DT
                   ,MAX(C.NO_DAY) AS NDAY
                   FROM DTPVTA.CLSTR_DAIL_PP_OTH AS A
                   INNER JOIN VOL_TEMP_DATE AS B
                   ON A.RFLL_DT = B.RUN_DATE
	               CROSS JOIN (SELECT COUNT(*) NO_DAY FROM VOL_TEMP_DATE) AS C
                   GROUP BY 1
				)AS X
			HAVING COUNT(DT) = MAX(NDAY)   
    ) AS TMP

;


------------------------------------------------------------------------------
--CHECK THRESHOLD
------------------------------------------------------------------------------

SELECT CASE WHEN ZEROIFNULL(SUM(1)) > 0 THEN 'Pass' ELSE 'NotPass' END AS VALIDATE_RESULT
	, ZEROIFNULL(SUM(1))
	FROM ( 
           SELECT COUNT(DT) AS NDT
           ,MAX(NDAY) AS MAX_NDAY
           --select *
           FROM (
                  SELECT A.RFLL_DT AS DT
                  ,MAX(C.NO_DAY) AS NDAY
                  ,SUM(RFLL_OTH_SALE_AMT)  AS NVAL
                  FROM DTPVTA.CLSTR_DAIL_PP_OTH AS A
                  INNER JOIN VOL_TEMP_DATE AS B
                  ON A.RFLL_DT = B.RUN_DATE
	              CROSS JOIN (SELECT COUNT(*) NO_DAY FROM VOL_TEMP_DATE) AS C
                  GROUP BY 1
				) AS X
           INNER JOIN DTPVTA_DASH.CVM_PROCESS_CONF AS Y
           ON X.NVAL BETWEEN Y.VAL_MIN AND Y.VAL_MAX
           AND Y.REPORT_NM = 'Business_KPI_Summary'
           AND Y.PROCESS_CLASS = 'CHECK THRESHOLD'
           AND Y.OBJECT_NM = 'DTPVTA.CLSTR_DAIL_PP_OTH'
           AND Y.KEY_NM = 'REFLL_AMNT'
           HAVING COUNT(DT) = MAX(NDAY)
    ) AS TMP	
	


;


------------------------------------------------------------------------------------------
-- RUN DATE
------------------------------------------------------------------------------------------
--DROP TABLE VOL_TEMP_RUN_DATE;

--CREATE VOLATILE TABLE VOL_TEMP_RUN_DATE AS 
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
WHERE CALENDAR_DATE BETWEEN  DATE'${DATE_DATE}' - (${DATE_DAY} - 1) AND DATE'${DATE_DATE}')
;

SELECT *
FROM VOL_TEMP_RUN_DATE
ORDER BY RUN_DATE
;




--========================================================================================
--## MAIN ETL
--========================================================================================


------------------------------------------------------------------------------------------
-- MASTER
------------------------------------------------------------------------------------------
--DROP TABLE TEMP_CLSTR_MAST;

--CREATE VOLATILE TABLE TEMP_CLSTR_MAST AS 
CREATE LOCAL TEMP TABLE TEMP_CLSTR_MAST  ON COMMIT PRESERVE ROWS AS 
(

  SELECT *
  FROM DTPVTA.CLSTR_MAST

) 

;

--DROP TABLE TEMP_MAST_DMS_PRTNR_INFO;

--CREATE VOLATILE TABLE TEMP_MAST_DMS_PRTNR_INFO AS 
CREATE LOCAL TEMP TABLE TEMP_MAST_DMS_PRTNR_INFO  ON COMMIT PRESERVE ROWS AS 
(

SELECT A.*
FROM DTPVTA.MAST_DMS_PRTNR_INFO AS A

) 
--WITH DATA
--PRIMARY INDEX(PARTNER_ID) 
--ON COMMIT PRESERVE ROWS
;



--DROP TABLE TEMP_MAST_DMS_PRTNR_INFO_CHNL;

--CREATE VOLATILE TABLE TEMP_MAST_DMS_PRTNR_INFO_CHNL AS 
CREATE LOCAL TEMP TABLE TEMP_MAST_DMS_PRTNR_INFO_CHNL  ON COMMIT PRESERVE ROWS AS 
(

SELECT A.*
FROM DTPVTA.CLSTR_DMS_PRTNR_MAPP_CHANNEL AS A

) 
;

------------------------------------------------------------------------------------------
-- PROFILE
------------------------------------------------------------------------------------------
--CREATE VOLATILE SET TABLE TMP_SUBR_PROF AS 
CREATE LOCAL TEMP TABLE TMP_SUBR_PROF  ON COMMIT PRESERVE ROWS AS 
(

  SELECT MM.SUBR_ID
  
  , CASE 
      WHEN UPPER(AA.SIM_SPCL_TYPE_NM) LIKE '%TOUR%' OR UPPER(AA.SIM_SPCL_TYPE_NM) LIKE '%FOREIGN%' OR UPPER(AA.SIM_SPCL_TYPE_NM) LIKE '%HOLIDAY%' OR UPPER(AA.SIM_SPCL_TYPE_NM) like '%TOURGUIDE%'  THEN 'Tourist SIM'
      WHEN AA.SIM_SPCL_TYPE_NM LIKE '%MM%' OR UPPER(AA.SIM_SPCL_TYPE_NM) LIKE '%MYANMAR%'  OR UPPER(AA.SIM_SPCL_TYPE_NM) LIKE '%BURMESE%' OR AA.SIM_SPCL_TYPE_CD IN ('D21', 'D22', 'D23') THEN 'Migrant SIM'
      WHEN UPPER(AA.SIM_SPCL_TYPE_NM) LIKE '%LAO%' THEN 'Migrant SIM'
      WHEN AA.SIM_SPCL_TYPE_NM LIKE '%CM%' OR UPPER(AA.SIM_SPCL_TYPE_NM) LIKE '%CAMBODIA%' OR UPPER(AA.SIM_SPCL_TYPE_NM) LIKE '%KHMER%' THEN  'Migrant SIM'
      ELSE 'Mass SIM' 
    END AS SIM_TYPE
    
  FROM DTPVTA.DIM_SUBR_PROFL MM 
  LEFT OUTER JOIN DTPVTA.DIM_SIM_SPCL_TYPE AA 
  ON MM.SIM_SPCL_TYPE_CD = AA.SIM_SPCL_TYPE_CD

) 
;


------------------------------------------------------------------------------------------
-- RFLL
------------------------------------------------------------------------------------------
DELETE FROM ${DB_STAGE}.${RTG_TABLE_NAME} WHERE MTD_DATE = (SELECT MAX(RUN_DATE) AS MAX_RUN_DATE FROM VOL_TEMP_RUN_DATE);


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
  SELECT CAST(TO_CHAR(RFLL_DT,'YYYYMM')AS NUMERIC)  AS MTD_MNTH_ID
  , MAX_RUN_DATE AS MTD_DATE
  , 'Prepaid' AS ACCT_TYPE
  , COALESCE(AAA.SIM_TYPE ,'Mass SIM') AS SIM_TYPE
  , COALESCE(PP_ZONE_EN  ,'unknown') AS REGION_EN	
  , CASE 
      WHEN MAP_CHNL.HOL_CHNL IN ('Retail Sales', 'Direct Sales', 'Key Account', 'Whole Sales')  THEN MAP_CHNL.HOL_CHNL
      ELSE 'Other' 
    END AS CHANNEL
  
  , CAST('dtac Online' AS VARCHAR(20)) AS SRC
  
  , SUM(RFLL_HOL_SALE_AMT) AS RFLL_AMNT
  , SUM(RFLL_HOL_SALE_UNT) AS RFLL_CNT
  ,DATE'${DATE_DATE}' AS BUSINESS_DATE
  FROM DTPVTA.CLSTR_DAIL_PP_HOL A
  
  CROSS JOIN  (SELECT MAX(RUN_DATE) AS MAX_RUN_DATE FROM VOL_TEMP_RUN_DATE) AS AA
  
  LEFT OUTER JOIN TMP_SUBR_PROF AS AAA
  ON A.SUBR_ID = AAA.SUBR_ID
  
  LEFT JOIN TEMP_CLSTR_MAST BB
  ON BB.PROVINCE_CD = A.PROVNC_CD
  AND BB.AMPHUR_CD = A.AMPHUR_CD
  AND BB.TUMBON_CD = A.TMBN_CD 
  
  LEFT JOIN DTPVTA.MAST_RTR_PROF B
  ON A.RTR_ID = B.RTR_ID
  
  LEFT JOIN DTPVTA.MAST_DTR_PROF C
  ON B.DTR_ID = C.DTR_ID
  
  LEFT JOIN DTPVTA.ODS_DEF_MAPP_HOL_CHNL MAP_CHNL
  ON C.DTR_CD = MAP_CHNL.DTR_CD
  
  WHERE RFLL_DT IN (SELECT RUN_DATE FROM VOL_TEMP_RUN_DATE)
  GROUP BY 1, 2, 3, 4, 5, 6, 7
;


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
  SELECT CAST(TO_CHAR(RFLL_DT,'YYYYMM')AS NUMERIC)  AS MTD_MNTH_ID
  , MAX_RUN_DATE AS MTD_DATE
  , 'Prepaid' AS ACCT_TYPE
  , COALESCE(AAA.SIM_TYPE ,'Mass SIM') AS SIM_TYPE
  , COALESCE(PP_ZONE_EN  ,'unknown') AS REGION_EN	  
  , CASE 	 
       WHEN C.MAP_PRTNR_CHNL_TYPE = 'Retail'  THEN 'Retail Sales'
       WHEN C.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND C.MAP_PRTNR_CHNL_SUB_TYPE = 'Direct sales' THEN 'Direct Sales'
       WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' THEN 'Branded'
       WHEN C.MAP_PRTNR_CHNL_TYPE = 'Partner' AND C.MAP_PRTNR_CHNL_SUB_TYPE = 'Wholesales & Alternative' THEN 'Whole Sales'
       WHEN C.MAP_PRTNR_CHNL_TYPE = 'Partner' AND C.MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'Modern Trade'
       WHEN C.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND C.MAP_PRTNR_CHNL_SUB_TYPE = 'Event' THEN 'Key Account'
       WHEN C.MAP_PRTNR_CHNL_TYPE = 'Partner' AND C.MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'Key Account'
       ELSE 'Other' 
    END AS CHANNEL  
  , 'Cash Card' AS SRC  
  , SUM(RFLL_SALE_AMT) AS RFLL_AMNT
  , SUM(RFLL_SALE_UNT) AS RFLL_CNT
  ,DATE'${DATE_DATE}' AS BUSINESS_DATE
  FROM DTPVTA.CLSTR_DAIL_PP_CSHCARD A
  
  CROSS JOIN  (SELECT MAX(RUN_DATE) AS MAX_RUN_DATE FROM VOL_TEMP_RUN_DATE) AS AA
  
  LEFT OUTER JOIN TMP_SUBR_PROF AS AAA
  ON A.SUBR_ID = AAA.SUBR_ID
  
  LEFT JOIN TEMP_CLSTR_MAST BB
  ON BB.PROVINCE_CD = A.PROVNC_CD
  AND BB.AMPHUR_CD = A.AMPHUR_CD
  AND BB.TUMBON_CD = A.TMBN_CD 
  
  LEFT OUTER JOIN TEMP_MAST_DMS_PRTNR_INFO_CHNL C
  ON A.RTR_ID = C.PRTNR_ID
  LEFT OUTER JOIN TEMP_MAST_DMS_PRTNR_INFO D
  ON A.DTR_ID = D.PRTNR_ID
  
  WHERE RFLL_DT IN (SELECT RUN_DATE FROM VOL_TEMP_RUN_DATE)
  GROUP BY 1, 2, 3, 4, 5, 6, 7
;

------------------------------------------------------------------------------------------
-- REFILL #OTHER
------------------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}

  SELECT CAST(TO_CHAR(RFLL_DT,'YYYYMM')AS NUMERIC)  AS MTD_MNTH_ID
  , MAX_RUN_DATE AS MTD_DATE
  , 'Prepaid' AS ACCT_TYPE
  , COALESCE(AAA.SIM_TYPE ,'Mass SIM') AS SIM_TYPE
  , COALESCE(PP_ZONE_EN  ,'unknown') AS REGION_EN	  
  , CASE 
      WHEN COALESCE(( A.DTR_CHNL ),'#') = 'dtac Center' AND PROD.PROD_SRC_CD IN ('1707','3906') THEN 'Branded' /* TPM240500005 TMN Proserm Improvement */
      WHEN COALESCE(( A.DTR_CHNL ),'#') = 'Modern Trade' AND PROD.PROD_SRC_CD IN ('1707','3906') THEN 'Modern Trade' /* TPM240500005 TMN Proserm Improvement */
      WHEN COALESCE(( A.DTR_CHNL ),'#') = 'Whole Sales' AND PROD.PROD_SRC_CD = '1706' THEN 'Whole Sales'
      WHEN COALESCE(( A.DTR_CHNL ),'#') = 'Other' AND PROD.PROD_SRC_CD IN ('1707','3906') THEN 'Financial Service' /* TPM240500005 TMN Proserm Improvement */
      ELSE 'Other' 
    END AS CHANNEL  
  , 'E-Channel & Other' AS SRC    
  , SUM(RFLL_OTH_SALE_AMT) AS RFLL_AMNT
  , SUM(RFLL_OTH_SALE_UNT) AS RFLL_CNT
  ,DATE'${DATE_DATE}' AS BUSINESS_DATE
  FROM DTPVTA.CLSTR_DAIL_PP_OTH A
  
  CROSS JOIN (SELECT MAX(RUN_DATE) AS MAX_RUN_DATE FROM VOL_TEMP_RUN_DATE) AS AA
  
  LEFT OUTER JOIN TMP_SUBR_PROF AS AAA
  ON A.SUBR_ID = AAA.SUBR_ID
  
  LEFT JOIN DTPVTA.PROD AS PROD
  ON A.RFLL_PROD_ID = PROD.PROD_ID      
  
  LEFT JOIN TEMP_CLSTR_MAST BB
  ON BB.PROVINCE_CD = A.PROVNC_CD
  AND BB.AMPHUR_CD = A.AMPHUR_CD
  AND BB.TUMBON_CD = A.TMBN_CD 
  
  WHERE RFLL_DT IN (SELECT RUN_DATE FROM VOL_TEMP_RUN_DATE)
  GROUP BY 1, 2, 3, 4, 5, 6, 7
;

--========================================================================================
--## POSTVALIDATE
--========================================================================================

SELECT CASE WHEN ZEROIFNULL(SUM(NVAR)) > 0 THEN 'NotPass' ELSE 'Pass' END AS VALIDATE_RESULT
	, ZEROIFNULL(SUM(NVAR))
	FROM ( 
          SELECT SUM(1) AS NVAR
           FROM (
			   SELECT
				MTD_DATE
				,SUM(RFLL_AMNT) AS NVAR
				FROM DTPVTA_DASH.CVM_PERF_PX_RFLL_CHNL_MTD AS GA
				WHERE MTD_DATE IN (SELECT MAX(RUN_DATE) AS RUN_DATE FROM VOL_TEMP_RUN_DATE)
				GROUP BY 1) AS A
           LEFT JOIN DTPVTA_ADHOC.CVM_PROCESS_CONF AS CNF
           ON ( A.NVAR  < CNF.VAL_MIN 
              OR A.NVAR > CNF.VAL_MAX)
           WHERE CNF.REPORT_NM = 'Business_KPI_Summary'
           		AND CNF.OBJECT_NM =  'DTPVTA_DASH.CVM_PERF_PX_RFLL_CHNL_MTD'
           		AND CNF.PROCESS_CLASS = 'CHECK THRESHOLD'
		        AND CNF.KEY_NM = 'RFLL_AMNT'
    ) AS TMP;
/*#######################################################################
#  Script        :  Transform_OLAP_DASH_DASH_CVM_PERF_PX_USER_MTD_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  CVM_PERF_PX_USER_MTD
#  Team          :  BI
#  Developer     :  Krailas S.
#  SA            :  Tang
#  Description   :  PERFORMANCE POSTPAID Information Low DAILY
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3-DASH
#  Target Table  :  DTPVTA_DASH.CVM_PERF_PX_USER_MTD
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

------------------------------------------------------------------------------
--TEMP DATE
------------------------------------------------------------------------------
CREATE LOCAL TEMP TABLE VOL_TEMP_DATE  ON COMMIT PRESERVE ROWS AS 
(

  SELECT CAST(((CURRENT_DATE - 2)) AS DATE)  AS RUN_DATE
 	
)
;
--============================================================================
--## CLSTR_DAIL_NET_ADD
--============================================================================
------------------------------------------------------------------------------
--CHECK DATA DATE
------------------------------------------------------------------------------
			 
	
	SELECT CASE WHEN ZEROIFNULL(SUM(1)) > 0 THEN 'Pass' ELSE 'NotPass' END AS VALIDATE_RESULT
	FROM ( 
        	SELECT COUNT(DT) AS NDT
			,MAX(NDAY) AS MAX_NDAY
			FROM ( SELECT A.DAY_ID AS DT
                   ,MAX(C.NO_DAY) AS NDAY
                   FROM DTPVTA.CLSTR_DAIL_NET_ADD AS A
                   INNER JOIN VOL_TEMP_DATE AS B
                   ON A.DAY_ID = B.RUN_DATE
	               CROSS JOIN (SELECT COUNT(*) NO_DAY FROM VOL_TEMP_DATE) AS C
                   GROUP BY 1
				)AS X
			HAVING COUNT(DT) = MAX(NDAY)   
    ) AS TMP

;

------------------------------------------------------------------------------
--CHECK THRESHOLD
--GROSSADD_PO
------------------------------------------------------------------------------


	SELECT CASE WHEN ZEROIFNULL(SUM(1)) > 0 THEN 'Pass' ELSE 'NotPass' END AS VALIDATE_RESULT
	, ZEROIFNULL(SUM(1))
	FROM ( 
           SELECT COUNT(DT) AS NDT
           ,MAX(NDAY) AS MAX_NDAY
           --select *
           FROM (
                  SELECT A.DAY_ID AS DT
                  ,MAX(C.NO_DAY) AS NDAY
                  ,SUM(COALESCE((ACTVN),0) + COALESCE((PORT_IN),0) + COALESCE((PP2PO),0)) AS NVAL
                  FROM DTPVTA.CLSTR_DAIL_NET_ADD AS A
                  INNER JOIN VOL_TEMP_DATE AS B
                  ON A.DAY_ID = B.RUN_DATE
	              CROSS JOIN (SELECT COUNT(*) NO_DAY FROM VOL_TEMP_DATE) AS C
	              WHERE ACCT_TYPE_CD = 1  
                  GROUP BY 1
				) AS X
           INNER JOIN DTPVTA_DASH.CVM_PROCESS_CONF AS Y
           ON X.NVAL BETWEEN Y.VAL_MIN AND Y.VAL_MAX
           AND Y.REPORT_NM = 'Business_KPI_Summary'
           AND Y.PROCESS_CLASS = 'CHECK THRESHOLD'
           AND Y.OBJECT_NM = 'DTPVTA.CLSTR_DAIL_NET_ADD'
           AND Y.KEY_NM = 'GROSSADD_PO'
           HAVING COUNT(DT) = MAX(NDAY)
    ) AS TMP	
	


;


------------------------------------------------------------------------------
--CHECK THRESHOLD
--CHURN_PO
------------------------------------------------------------------------------



	SELECT CASE WHEN ZEROIFNULL(SUM(1)) > 0 THEN 'Pass' ELSE 'NotPass' END AS VALIDATE_RESULT
	, ZEROIFNULL(SUM(1))
	FROM ( 
           SELECT COUNT(DT) AS NDT
           ,MAX(NDAY) AS MAX_NDAY
           --select *
           FROM (
                  SELECT A.DAY_ID AS DT
                  ,MAX(C.NO_DAY) AS NDAY
                  ,SUM(COALESCE((PORT_OUT ),0) + COALESCE((PO2PP),0) + COALESCE((CLSE_CHURN),0) + COALESCE((FRC_CHURN),0)) AS NVAL
                  FROM DTPVTA.CLSTR_DAIL_NET_ADD AS A
                  INNER JOIN VOL_TEMP_DATE AS B
                  ON A.DAY_ID = B.RUN_DATE
	              CROSS JOIN (SELECT COUNT(*) NO_DAY FROM VOL_TEMP_DATE) AS C
	              WHERE ACCT_TYPE_CD = 1  
                  GROUP BY 1
				) AS X
           INNER JOIN DTPVTA_DASH.CVM_PROCESS_CONF AS Y
           ON X.NVAL BETWEEN Y.VAL_MIN AND Y.VAL_MAX
           AND Y.REPORT_NM = 'Business_KPI_Summary'
           AND Y.PROCESS_CLASS = 'CHECK THRESHOLD'
           AND Y.OBJECT_NM = 'DTPVTA.CLSTR_DAIL_NET_ADD'
           AND Y.KEY_NM = 'CHURN_PO'
           HAVING COUNT(DT) = MAX(NDAY)
    ) AS TMP	
	


;

------------------------------------------------------------------------------
--CHECK THRESHOLD
--GROSSADD_PP
------------------------------------------------------------------------------



	SELECT CASE WHEN ZEROIFNULL(SUM(1)) > 0 THEN 'Pass' ELSE 'NotPass' END AS VALIDATE_RESULT
	, ZEROIFNULL(SUM(1))
	FROM ( 
           SELECT COUNT(DT) AS NDT
           ,MAX(NDAY) AS MAX_NDAY
           --select *
           FROM (
                  SELECT A.DAY_ID AS DT
                  ,MAX(C.NO_DAY) AS NDAY
                  ,SUM(COALESCE(ACTVN,0) + COALESCE(PORT_IN,0))   AS NVAL
                  FROM DTPVTA.CLSTR_DAIL_NET_ADD AS A
                  INNER JOIN VOL_TEMP_DATE AS B
                  ON A.DAY_ID = B.RUN_DATE
	              CROSS JOIN (SELECT COUNT(*) NO_DAY FROM VOL_TEMP_DATE) AS C
	              WHERE ACCT_TYPE_CD = 0
                  GROUP BY 1
				) AS X
           INNER JOIN DTPVTA_DASH.CVM_PROCESS_CONF AS Y
           ON X.NVAL BETWEEN Y.VAL_MIN AND Y.VAL_MAX
           AND Y.REPORT_NM = 'Business_KPI_Summary'
           AND Y.PROCESS_CLASS = 'CHECK THRESHOLD'
           AND Y.OBJECT_NM = 'DTPVTA.CLSTR_DAIL_NET_ADD'
           AND Y.KEY_NM = 'GROSSADD_PP'
           HAVING COUNT(DT) = MAX(NDAY)
    ) AS TMP	
	


;


------------------------------------------------------------------------------
--CHECK THRESHOLD
--CHURN_PP
------------------------------------------------------------------------------



	SELECT CASE WHEN ZEROIFNULL(SUM(1)) > 0 THEN 'Pass' ELSE 'NotPass' END AS VALIDATE_RESULT
	, ZEROIFNULL(SUM(1))
	FROM ( 
           SELECT COUNT(DT) AS NDT
           ,MAX(NDAY) AS MAX_NDAY
           --select *
           FROM (
                  SELECT A.DAY_ID AS DT
                  ,MAX(C.NO_DAY) AS NDAY
                  ,SUM(COALESCE((INACT_SUB_PRE),0) + COALESCE((PORT_OUT ),0) + COALESCE((PP2PO),0) - COALESCE((REACT_PRE),0) + COALESCE((CLSE_CHURN),0) + COALESCE((FRC_CHURN),0) - COALESCE((INACT_OUT_PRE),0))  AS NVAL
                  FROM DTPVTA.CLSTR_DAIL_NET_ADD AS A
                  INNER JOIN VOL_TEMP_DATE AS B
                  ON A.DAY_ID = B.RUN_DATE
	              CROSS JOIN (SELECT COUNT(*) NO_DAY FROM VOL_TEMP_DATE) AS C
	              WHERE ACCT_TYPE_CD = 0  
                  GROUP BY 1
				) AS X
           INNER JOIN DTPVTA_DASH.CVM_PROCESS_CONF AS Y
           ON X.NVAL BETWEEN Y.VAL_MIN AND Y.VAL_MAX
           AND Y.REPORT_NM = 'Business_KPI_Summary'
           AND Y.PROCESS_CLASS = 'CHECK THRESHOLD'
           AND Y.OBJECT_NM = 'DTPVTA.CLSTR_DAIL_NET_ADD'
           AND Y.KEY_NM = 'CHURN_PP'
           HAVING COUNT(DT) = MAX(NDAY)
    ) AS TMP	
	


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


--============================================================================
--## DTPVTA.SNP_DAIL_SUBR_LOCN
--============================================================================
------------------------------------------------------------------------------
--CHECK DATA DATE
------------------------------------------------------------------------------
SELECT CASE WHEN ZEROIFNULL(SUM(1)) > 0 THEN 'Pass' ELSE 'NotPass' END AS VALIDATE_RESULT
	FROM ( 
        	SELECT COUNT(DT) AS NDT
			,MAX(NDAY) AS MAX_NDAY
			FROM ( SELECT A.DT AS DT
                   ,MAX(C.NO_DAY) AS NDAY
                   FROM DTPVTA.SNP_DAIL_SUBR_LOCN AS A
                   INNER JOIN VOL_TEMP_DATE AS B
                   ON A.DT = B.RUN_DATE
	               CROSS JOIN (SELECT COUNT(*) NO_DAY FROM VOL_TEMP_DATE) AS C
	               WHERE ACCT_TYPE = 'Postpaid'
                   GROUP BY 1
				)AS X
			HAVING COUNT(DT) = MAX(NDAY)   
    ) AS TMP

;




------------------------------------------------------------------------------
--CHECK THRESHOLD -- PO
------------------------------------------------------------------------------


	SELECT CASE WHEN ZEROIFNULL(SUM(1)) > 0 THEN 'Pass' ELSE 'NotPass' END AS VALIDATE_RESULT
	, ZEROIFNULL(SUM(1))
	FROM ( 
           SELECT COUNT(DT) AS NDT
           ,MAX(NDAY) AS MAX_NDAY
           --select *
           FROM (
                SELECT A.DT AS DT
                ,MAX(C.NO_DAY) AS NDAY
           	 ,SUM(CASE WHEN ACTV_TELENOR_FLG = 'Y'  THEN 1 ELSE 0 END) AS NVAL 
                FROM DTPVTA.SNP_DAIL_SUBR_PROFL AS A
                INNER JOIN VOL_TEMP_DATE AS B
                ON A.DT = B.RUN_DATE
           	 CROSS JOIN (SELECT COUNT(*) NO_DAY FROM VOL_TEMP_DATE) AS C
           	 WHERE ACCT_TYPE_CD = 1  
                GROUP BY 1
                )AS X
           INNER JOIN DTPVTA_DASH.CVM_PROCESS_CONF AS Y
           ON X.NVAL BETWEEN Y.VAL_MIN AND Y.VAL_MAX
           AND Y.REPORT_NM = 'Business_KPI_Summary'
           AND Y.PROCESS_CLASS = 'CHECK THRESHOLD'
           AND Y.OBJECT_NM = 'DTPVTA.SNP_DAIL_SUBR_PROFL'
           AND Y.KEY_NM = 'ACTV_TELENOR_FLG_PO' 
           HAVING COUNT(DT) = MAX(NDAY)
    ) AS TMP	
	


;

------------------------------------------------------------------------------
--CHECK THRESHOLD - PP
------------------------------------------------------------------------------


	SELECT CASE WHEN ZEROIFNULL(SUM(1)) > 0 THEN 'Pass' ELSE 'NotPass' END AS VALIDATE_RESULT
	, ZEROIFNULL(SUM(1))
	FROM ( 
           SELECT COUNT(DT) AS NDT
           ,MAX(NDAY) AS MAX_NDAY
           --select *
           FROM (
                SELECT A.DT AS DT
                ,MAX(C.NO_DAY) AS NDAY
           	 ,SUM(CASE WHEN ACTV_TELENOR_FLG = 'Y'  THEN 1 ELSE 0 END) AS NVAL 
                FROM DTPVTA.SNP_DAIL_SUBR_PROFL AS A
                INNER JOIN VOL_TEMP_DATE AS B
                ON A.DT = B.RUN_DATE
           	 CROSS JOIN (SELECT COUNT(*) NO_DAY FROM VOL_TEMP_DATE) AS C
           	 WHERE ACCT_TYPE_CD = 0 
                GROUP BY 1
                )AS X
           INNER JOIN DTPVTA_DASH.CVM_PROCESS_CONF AS Y
           ON X.NVAL BETWEEN Y.VAL_MIN AND Y.VAL_MAX
           AND Y.REPORT_NM = 'Business_KPI_Summary'
           AND Y.PROCESS_CLASS = 'CHECK THRESHOLD'
           AND Y.OBJECT_NM = 'DTPVTA.SNP_DAIL_SUBR_PROFL'
           AND Y.KEY_NM = 'ACTV_TELENOR_FLG_PP' 
           HAVING COUNT(DT) = MAX(NDAY)
    ) AS TMP	
	


;


------------------------------------------------------------------------------------------
-- RUN DATE
------------------------------------------------------------------------------------------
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
-- PROFILE
------------------------------------------------------------------------------------------
--DROP TABLE TMP_SUBR_PROF;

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

)ORDER BY SUBR_ID
SEGMENTED BY HASH(SUBR_ID) ALL NODES
;




--CREATE MULTISET VOLATILE TABLE TEMP_CORP_M2M AS
CREATE LOCAL TEMP TABLE TEMP_CORP_M2M  ON COMMIT PRESERVE ROWS AS 
(

  SELECT SUBR_ID
  FROM DTPVTA.SNP_DAIL_SUBR_PROFL AS A           
  INNER JOIN DTPVTA.DIM_OFFER AS B
  ON A.CURR_OFFER_ID = B.OFFER_ID
  INNER JOIN DTPVTA.ODS_DEF_MAST_SRVC_TYPE  AS C
  ON B.PKG_CD = C.PACK_CD
  WHERE  DT = (SELECT MAX(RUN_DATE) FROM VOL_TEMP_RUN_DATE)
  --AND C.SRVC_TYPE = 'M2M'
  AND C.SUB_SRVC_TYPE = 'M2M'
  AND ACCT_TYPE_CD = 1
  --## 20210730
  --AND ACCT_CLASS_CD = 'C'
  GROUP BY 1
 

)ORDER BY SUBR_ID
SEGMENTED BY HASH(SUBR_ID) ALL NODES
;



------------------------------------------------------------------------------------------
-- Master
------------------------------------------------------------------------------------------
--DROP TABLE TEMP_CLSTR_MAST;

--CREATE VOLATILE TABLE TEMP_CLSTR_MAST AS 
CREATE LOCAL TEMP TABLE TEMP_CLSTR_MAST  ON COMMIT PRESERVE ROWS AS 
(

  SELECT *
  FROM DTPVTA.CLSTR_MAST

)ORDER BY PROVINCE_CD ,AMPHUR_CD ,TUMBON_CD
SEGMENTED BY HASH(PROVINCE_CD ,AMPHUR_CD ,TUMBON_CD) ALL NODES
;




--## 20210618
--## NEW TABLE TEMP_SUBR_LOCN
CREATE LOCAL TEMP TABLE TEMP_SUBR_LOCN   ON COMMIT PRESERVE ROWS AS 
(

  SELECT A.SUBR_ID
  ,COALESCE(B1.PP_ZONE_EN  ,'unknown') AS REGION_EN
  
  FROM DTPVTA.SNP_DAIL_SUBR_LOCN AS A

  LEFT OUTER JOIN TEMP_CLSTR_MAST B1
  ON 
    CASE 
      WHEN CAST(TRIM(A.L4W_PROVNC_CD) AS INT) > 0 THEN A.L4W_PROVNC_CD
      WHEN A.SWON_LOCN_PRTNR_ID IS NOT NULL THEN A.SWON_PROVNC_CD
      WHEN COALESCE(A.SIM_PROVNC_CD,'-1') <> '-1' THEN A.SIM_PROVNC_CD
      ELSE COALESCE(A.L4W_PROVNC_CD ,'-1') 
    END = B1.PROVINCE_CD
  AND 
    CASE 
       WHEN CAST(TRIM(A.L4W_AMPHUR_CD) AS INT) > 0 THEN A.L4W_AMPHUR_CD
       WHEN A.SWON_LOCN_PRTNR_ID IS NOT NULL THEN A.SWON_AMPHUR_CD
       WHEN COALESCE(A.SIM_AMPHUR_CD,'-1') <> '-1' THEN A.SIM_AMPHUR_CD
       ELSE COALESCE(A.L4W_AMPHUR_CD,'-1') 
    END = B1.AMPHUR_CD
  AND 
    CASE 
       WHEN CAST(TRIM(A.L4W_TMBN_CD) AS INT) > 0 THEN A.L4W_TMBN_CD
       WHEN A.SWON_LOCN_PRTNR_ID IS NOT NULL THEN A.SWON_TMBN_CD
       WHEN COALESCE(A.SIM_TMBN_CD,'-1') <> '-1' THEN A.SIM_TMBN_CD
       ELSE COALESCE(A.L4W_TMBN_CD,'-1') 
    END = B1.TUMBON_CD
	
  WHERE A.DT = (SELECT MAX(RUN_DATE) FROM VOL_TEMP_RUN_DATE)
  
  
)ORDER BY SUBR_ID
SEGMENTED BY HASH(SUBR_ID) ALL NODES
;	
------------------------------------------------------------------------------------------
-- GA
------------------------------------------------------------------------------------------
--DROP TABLE TEMP_SUBR_GA;

--CREATE VOLATILE MULTISET TABLE TEMP_SUBR_GA AS 
CREATE LOCAL TEMP TABLE TEMP_SUBR_GA  ON COMMIT PRESERVE ROWS AS 
(
  SELECT CAST(TO_CHAR(DAY_ID,'YYYYMM') AS NUMERIC)  AS MTD_MNTH_ID
  , AA.MAX_RUN_DATE AS MTD_DATE
  , CASE WHEN A.ACCT_TYPE_CD = 0 THEN 'Prepaid' ELSE 'Postpaid' END AS ACCT_TYPE
  , CAST((CASE --## 20210730 
               WHEN C.SUBR_ID IS NOT NULL THEN 'M2M' 
               WHEN A.ACCT_CLASS_CD = 'S' THEN 'SME' 
			   --## 20210730 
  	           --WHEN A.ACCT_CLASS_CD = 'C' AND C.SUBR_ID IS NOT NULL THEN 'Corporate - M2M' 
               WHEN A.ACCT_CLASS_CD = 'C' THEN 'Corporate' 
  	   ELSE 'Individual' END) AS VARCHAR(20))  AS ACCT_CLASS_NM	   
  
  , COALESCE(AAA.SIM_TYPE ,'Mass SIM') AS SIM_TYPE
  , COALESCE(B.PP_ZONE_EN  ,'unknown') AS REGION_EN		 
  	 
  , SUM(CASE WHEN ACCT_TYPE_CD = 0 THEN 
      COALESCE((ACTVN),0) + COALESCE((PORT_IN),0) 
    ELSE 
      COALESCE((ACTVN),0) + COALESCE((PORT_IN),0) + COALESCE((PP2PO),0) 
    END) AS GROSSADD
	
  , --## 20210701
     SUM(CASE WHEN ACCT_TYPE_CD = 0 THEN COALESCE((PO2PP),0) END) AS GROSSADD_PO2PP
	
  FROM DTPVTA.CLSTR_DAIL_NET_ADD A
  
  CROSS JOIN
  (
  SELECT MAX(RUN_DATE) AS MAX_RUN_DATE FROM VOL_TEMP_RUN_DATE
  ) AS AA
  
  LEFT OUTER JOIN TMP_SUBR_PROF AS AAA
  ON A.SUBR_ID = AAA.SUBR_ID
  
  LEFT OUTER JOIN TEMP_CLSTR_MAST B
  ON A.PROVNC_CD = B.PROVINCE_CD
  AND A.AMPHUR_CD = B.AMPHUR_CD
  AND A.TMBN_CD = B.TUMBON_CD
  
  LEFT JOIN TEMP_CORP_M2M AS C
  ON A.SUBR_ID = C.SUBR_ID
  
  WHERE A.DAY_ID IN (SELECT RUN_DATE FROM VOL_TEMP_RUN_DATE)
  GROUP BY 1, 2, 3, 4, 5, 6

)ORDER BY MTD_MNTH_ID, MTD_DATE, ACCT_TYPE, ACCT_CLASS_NM, SIM_TYPE, REGION_EN
SEGMENTED BY HASH(MTD_MNTH_ID, MTD_DATE, ACCT_TYPE, ACCT_CLASS_NM, SIM_TYPE, REGION_EN) ALL NODES
;




   
------------------------------------------------------------------------------------------
-- CHURN
------------------------------------------------------------------------------------------
--DROP TABLE TEMP_SUBR_CHURN;

--CREATE VOLATILE TABLE TEMP_SUBR_CHURN AS 
CREATE LOCAL TEMP TABLE TEMP_SUBR_CHURN  ON COMMIT PRESERVE ROWS AS 
(
  SELECT CAST(TO_CHAR(DAY_ID,'YYYYMM') AS NUMERIC) AS MTD_MNTH_ID
         , AA.MAX_RUN_DATE AS MTD_DATE
         , CASE WHEN A.ACCT_TYPE_CD = 0 THEN 'Prepaid' ELSE 'Postpaid' END AS ACCT_TYPE
		   
			   
         , CAST((CASE --## 20210730 
                  WHEN C.SUBR_ID IS NOT NULL THEN 'M2M' 
                  WHEN A.ACCT_CLASS_CD = 'S' THEN 'SME' 
	  	     --## 20210730 
  	              --WHEN A.ACCT_CLASS_CD = 'C' AND C.SUBR_ID IS NOT NULL THEN 'Corporate - M2M' 
                  WHEN A.ACCT_CLASS_CD = 'C' THEN 'Corporate' 
  	      ELSE 'Individual' END) AS VARCHAR(20))  AS ACCT_CLASS_NM	   
         
         , COALESCE(AAA.SIM_TYPE ,'Mass SIM') AS SIM_TYPE
         , COALESCE(B.PP_ZONE_EN  ,'unknown') AS REGION_EN	
         
         , SUM(CASE WHEN ACCT_TYPE_CD = 0 THEN 
             COALESCE((INACT_SUB_PRE),0) + COALESCE((PORT_OUT ),0) + COALESCE((PP2PO),0) - COALESCE((REACT_PRE),0) + COALESCE((CLSE_CHURN),0) + COALESCE((FRC_CHURN),0) - COALESCE((INACT_OUT_PRE),0) 
           ELSE 
             COALESCE((PORT_OUT ),0) + COALESCE((PO2PP),0) + COALESCE((CLSE_CHURN),0) + COALESCE((FRC_CHURN),0) 
           END) AS CHURN
    
  FROM DTPVTA.CLSTR_DAIL_NET_ADD A
  
  CROSS JOIN
  (
  SELECT MAX(RUN_DATE) AS MAX_RUN_DATE FROM VOL_TEMP_RUN_DATE
  ) AS AA
  
  LEFT OUTER JOIN TEMP_CLSTR_MAST B
  ON A.PROVNC_CD = B.PROVINCE_CD
  AND A.AMPHUR_CD = B.AMPHUR_CD
  AND A.TMBN_CD = B.TUMBON_CD
  
  LEFT OUTER JOIN TMP_SUBR_PROF AS AAA
  ON A.SUBR_ID = AAA.SUBR_ID
  
  LEFT JOIN TEMP_CORP_M2M AS C
  ON A.SUBR_ID = C.SUBR_ID
  
  WHERE A.DAY_ID IN (SELECT RUN_DATE FROM VOL_TEMP_RUN_DATE)
  GROUP BY 1, 2, 3, 4, 5, 6

)ORDER BY MTD_MNTH_ID, MTD_DATE, ACCT_TYPE, ACCT_CLASS_NM, SIM_TYPE, REGION_EN
SEGMENTED BY HASH(MTD_MNTH_ID, MTD_DATE, ACCT_TYPE, ACCT_CLASS_NM, SIM_TYPE, REGION_EN) ALL NODES
;




------------------------------------------------------------------------------------------
-- RFLL
------------------------------------------------------------------------------------------
--DROP TABLE VOL_SUBR_RFILL_TMP;

--CREATE MULTISET VOLATILE TABLE VOL_SUBR_RFILL_TMP AS 
CREATE LOCAL TEMP TABLE VOL_SUBR_RFILL_TMP  ON COMMIT PRESERVE ROWS AS 
(

  SELECT SUBR_ID  
  , SUM(RFLL_HOL_SALE_AMT) AS RFLL_AMNT
  , SUM(RFLL_HOL_SALE_UNT) AS RFLL_CNT
  
  FROM DTPVTA.CLSTR_DAIL_PP_HOL A
  WHERE RFLL_DT IN (SELECT RUN_DATE FROM VOL_TEMP_RUN_DATE)
  GROUP BY 1

)ORDER BY SUBR_ID
SEGMENTED BY HASH(SUBR_ID) ALL NODES
;

--.if ERRORCODE <> 0 THEN .QUIT 13

INSERT INTO VOL_SUBR_RFILL_TMP
SELECT SUBR_ID

, SUM(RFLL_SALE_AMT) AS RFLL_AMNT
, SUM(RFLL_SALE_UNT) AS RFLL_CNT

FROM DTPVTA.CLSTR_DAIL_PP_CSHCARD A
WHERE RFLL_DT IN (SELECT RUN_DATE FROM VOL_TEMP_RUN_DATE)
GROUP BY 1
;



INSERT INTO VOL_SUBR_RFILL_TMP
SELECT SUBR_ID

, SUM(RFLL_OTH_SALE_AMT) AS RFLL_AMNT
, SUM(RFLL_OTH_SALE_UNT) AS RFLL_CNT

FROM DTPVTA.CLSTR_DAIL_PP_OTH A
WHERE RFLL_DT IN (SELECT RUN_DATE FROM VOL_TEMP_RUN_DATE)
GROUP BY 1
;


--CREATE VOLATILE TABLE VOL_SUBR_RFILL AS 
CREATE LOCAL TEMP TABLE VOL_SUBR_RFILL  ON COMMIT PRESERVE ROWS AS 
(

  SELECT AA.MNTH_ID AS MTD_MNTH_ID
  , AA.MAX_RUN_DATE AS MTD_DATE
  , 'Prepaid' AS ACCT_TYPE
  , CASE WHEN OO.ACCT_CLASS_CD = 'I' THEN 'Individual' WHEN OO.ACCT_CLASS_CD = 'C' THEN 'Corporate' ELSE 'SME' END AS ACCT_CLASS_NM
  , COALESCE(OO.SIM_TYPE ,'Mass SIM') AS SIM_TYPE
  , COALESCE(B1.REGION_EN  ,'unknown') AS REGION_EN
  , SUM(CASE WHEN A.RFLL_AMNT > 0 THEN 1 ELSE 0 END) AS RFLL_NSUBR
  , SUM(A.RFLL_AMNT) AS RFLL_AMNT
  , SUM(A.RFLL_CNT) AS RFLL_CNT
  
  FROM VOL_SUBR_RFILL_TMP AS A
   --## 20210608
  CROSS JOIN
  (
  SELECT MNTH_ID, MAX(RUN_DATE) AS MAX_RUN_DATE FROM VOL_TEMP_RUN_DATE GROUP BY 1
  ) AS AA
  

  
  INNER JOIN DTPVTA.SNP_DAIL_SUBR_PROFL AS OO
  ON A.SUBR_ID = OO.SUBR_ID

  
  LEFT JOIN TEMP_SUBR_LOCN AS B1
  ON A.SUBR_ID = B1.SUBR_ID
  
   --## 20210608
  WHERE OO.DT = (SELECT MAX(RUN_DATE) AS MAX_RUN_DATE FROM VOL_TEMP_RUN_DATE)
  
  GROUP BY 1, 2, 3, 4, 5, 6

)ORDER BY MTD_MNTH_ID, MTD_DATE, ACCT_TYPE, ACCT_CLASS_NM, SIM_TYPE, REGION_EN
SEGMENTED BY HASH(MTD_MNTH_ID, MTD_DATE, ACCT_TYPE, ACCT_CLASS_NM, SIM_TYPE, REGION_EN) ALL NODES
;



--CREATE VOLATILE TABLE VOL_TEMP_RUN_DATE_MAX AS 
CREATE LOCAL TEMP TABLE VOL_TEMP_RUN_DATE_MAX  ON COMMIT PRESERVE ROWS AS 
(

  SELECT A.*
  , MAX_RUN_DATE
  FROM VOL_TEMP_RUN_DATE AS A
  
  CROSS JOIN
  (
    SELECT MAX(RUN_DATE) AS MAX_RUN_DATE 
    FROM VOL_TEMP_RUN_DATE
  ) AS B

)ORDER BY RUN_DATE
SEGMENTED BY HASH(RUN_DATE) ALL NODES
;




CREATE LOCAL TEMP TABLE TEMP_SUBR_ACTV_AVG  ON COMMIT PRESERVE ROWS AS 
(

SELECT  CAST(TO_CHAR(MM.DT,'YYYYMM') AS NUMERIC)  AS MTD_MNTH_ID

       , BB.MAX_RUN_DATE AS MTD_DATE
       , CASE WHEN MM.ACCT_TYPE_CD = 0 THEN 'Prepaid' ELSE 'Postpaid' END AS ACCT_TYPE
       , CAST((CASE 

	             WHEN C.SUBR_ID IS NOT NULL THEN 'M2M' 
	             WHEN MM.ACCT_CLASS_CD = 'S' THEN 'SME' 
 
                 WHEN MM.ACCT_CLASS_CD = 'C' THEN 'Corporate' 
				 ELSE 'Individual' END) AS VARCHAR(20))  AS ACCT_CLASS_NM
				 
				 
				 
       , COALESCE(MM.SIM_TYPE ,'Mass SIM') AS SIM_TYPE
       , COALESCE(B1.REGION_EN  ,'unknown') AS REGION_EN	

    , SUM(CASE WHEN MM.DT = BB.MAX_RUN_DATE THEN (CASE WHEN ACTV_TELENOR_FLG = 'Y' THEN 1 ELSE 0 END)   ELSE 0 END) AS ACTV_TELENOR_NSUBR

       , (SUM(CASE WHEN OUTG_USR_FLG = 'Y'   THEN 1 ELSE 0 END)*1.0000)/(CAST(TO_CHAR(BB.MAX_RUN_DATE,'DD') AS INT)) AS AVG_ACTV_CALLER
       , (SUM(CASE WHEN DOM_VC_USR_FLG = 'Y' THEN 1 ELSE 0 END)*1.0000)/(CAST(TO_CHAR(BB.MAX_RUN_DATE,'DD') AS INT)) AS AVG_VC_ACTV_CALLER
       , (SUM(CASE WHEN DATA_USR_FLG = 'Y'   THEN 1 ELSE 0 END)*1.0000)/(CAST(TO_CHAR(BB.MAX_RUN_DATE,'DD') AS INT)) AS AVG_DATA_ACTV_CALLER


  FROM DTPVTA.SNP_DAIL_SUBR_PROFL AS MM

  
  CROSS JOIN
  (
  SELECT MAX(RUN_DATE) AS MAX_RUN_DATE FROM VOL_TEMP_RUN_DATE
  ) AS bb  

  --##20210628  
  LEFT JOIN TEMP_SUBR_LOCN AS B1
  ON MM.SUBR_ID = B1.SUBR_ID
  
  LEFT JOIN TEMP_CORP_M2M AS C
  ON MM.SUBR_ID = C.SUBR_ID
    
  WHERE MM.SBSCRPN_CLASS_CD NOT IN ('V', 'S')  
  AND MM.DT IN (SELECT RUN_DATE FROM VOL_TEMP_RUN_DATE_MAX )
  GROUP BY 1, 2, 3, 4, 5, 6


)ORDER BY MTD_MNTH_ID, MTD_DATE, ACCT_TYPE, ACCT_CLASS_NM, SIM_TYPE, REGION_EN
SEGMENTED BY HASH(MTD_MNTH_ID, MTD_DATE, ACCT_TYPE, ACCT_CLASS_NM, SIM_TYPE, REGION_EN) ALL NODES
;




--CREATE VOLATILE TABLE VOL_TEMP_SUBR_ACTV_MTD AS 
CREATE LOCAL TEMP TABLE VOL_TEMP_SUBR_ACTV_MTD  ON COMMIT PRESERVE ROWS AS 
(
  --EXPLAIN
  SELECT A.SUBR_ID  
       , MAX(CASE WHEN OUTG_USR_FLG = 'Y'   THEN 1 ELSE 0 END) AS MTD_ACTV_CALLER
       , MAX(CASE WHEN DOM_VC_USR_FLG = 'Y' THEN 1 ELSE 0 END) AS MTD_VC_CALLER
       , MAX(CASE WHEN DATA_USR_FLG = 'Y'   THEN 1 ELSE 0 END) AS MTD_DATA_CALLER  
  FROM DTPVTA.SNP_DAIL_SUBR_PROFL AS A
  WHERE A.DT IN (SELECT RUN_DATE FROM VOL_TEMP_RUN_DATE_MAX)
  AND A.SBSCRPN_CLASS_CD NOT IN ('V', 'S')  
  GROUP BY 1
  
)ORDER BY SUBR_ID
SEGMENTED BY HASH(SUBR_ID) ALL NODES
;





--CREATE VOLATILE TABLE TEMP_SUBR_ACTV_MTD AS 
CREATE LOCAL TEMP TABLE TEMP_SUBR_ACTV_MTD  ON COMMIT PRESERVE ROWS AS 
(

  SELECT CAST(TO_CHAR(MM.DT,'YYYYMM') AS NUMERIC)  AS MTD_MNTH_ID
       , AA.MAX_RUN_DATE AS MTD_DATE
       , CASE WHEN MM.ACCT_TYPE_CD = 0 THEN 'Prepaid' ELSE 'Postpaid' END AS ACCT_TYPE
	    ,CAST((CASE 
	             --## 20210730 
	             WHEN C.SUBR_ID IS NOT NULL THEN 'M2M' 
	             WHEN MM.ACCT_CLASS_CD = 'S' THEN 'SME' 
				 --## 20210730 
       	         --WHEN MM.ACCT_CLASS_CD = 'C' AND C.SUBR_ID IS NOT NULL THEN 'Corporate - M2M' 
                 WHEN MM.ACCT_CLASS_CD = 'C' THEN 'Corporate' 
				 ELSE 'Individual' END) AS VARCHAR(20))  AS ACCT_CLASS_NM
				 
       , COALESCE(MM.SIM_TYPE ,'Mass SIM') AS SIM_TYPE
       , COALESCE(B1.REGION_EN  ,'unknown') AS REGION_EN	
       , SUM(MTD_ACTV_CALLER) AS MTD_ACTV_CALLER
       , SUM(MTD_VC_CALLER  ) AS MTD_VC_CALLER
       , SUM(MTD_DATA_CALLER) AS MTD_DATA_CALLER
  
  FROM DTPVTA.SNP_DAIL_SUBR_PROFL AS MM
  CROSS JOIN
  (
  SELECT MAX(RUN_DATE) AS MAX_RUN_DATE FROM VOL_TEMP_RUN_DATE
  ) AS bb  
  
  INNER JOIN VOL_TEMP_RUN_DATE_MAX AS AA
  ON MM.DT = AA.RUN_DATE
  AND AA.RUN_DATE = BB.MAX_RUN_DATE --(SELECT MAX(RUN_DATE) FROM VOL_TEMP_RUN_DATE)
  
  
  INNER JOIN VOL_TEMP_SUBR_ACTV_MTD AS OO
  ON MM.SUBR_ID = OO.SUBR_ID
  
  --##20210628 
  LEFT JOIN TEMP_SUBR_LOCN AS B1
  ON MM.SUBR_ID = B1.SUBR_ID  
  
  LEFT JOIN TEMP_CORP_M2M AS C
  ON MM.SUBR_ID = C.SUBR_ID
    
  WHERE MM.SBSCRPN_CLASS_CD NOT IN ('V', 'S')    
  GROUP BY 1, 2, 3, 4, 5, 6


)ORDER BY MTD_MNTH_ID, MTD_DATE, ACCT_TYPE, ACCT_CLASS_NM, SIM_TYPE, REGION_EN
SEGMENTED BY HASH(MTD_MNTH_ID, MTD_DATE, ACCT_TYPE, ACCT_CLASS_NM, SIM_TYPE, REGION_EN) ALL NODES
;



------------------------------------------------------------------------------------------
-- MERGE
------------------------------------------------------------------------------------------
--
--DROP TABLE TEMP_SUBR_MERGE ;

--CREATE VOLATILE TABLE TEMP_SUBR_MERGE AS 
CREATE LOCAL TEMP TABLE TEMP_SUBR_MERGE  ON COMMIT PRESERVE ROWS AS 
(

  SELECT DISTINCT A.MTD_MNTH_ID
       , A.MTD_DATE
       , A.ACCT_TYPE
       , A.ACCT_CLASS_NM
       , A.SIM_TYPE
       , A.REGION_EN
  FROM TEMP_SUBR_GA AS A 

)ORDER BY MTD_MNTH_ID, MTD_DATE, ACCT_TYPE, ACCT_CLASS_NM, SIM_TYPE, REGION_EN
SEGMENTED BY HASH(MTD_MNTH_ID, MTD_DATE, ACCT_TYPE, ACCT_CLASS_NM, SIM_TYPE, REGION_EN) ALL NODES
;




INSERT INTO TEMP_SUBR_MERGE
SELECT DISTINCT A.MTD_MNTH_ID
     , A.MTD_DATE
     , A.ACCT_TYPE
     , A.ACCT_CLASS_NM
     , A.SIM_TYPE
     , A.REGION_EN
FROM TEMP_SUBR_CHURN AS A 
;



INSERT INTO TEMP_SUBR_MERGE
SELECT DISTINCT A.MTD_MNTH_ID
     , A.MTD_DATE
     , A.ACCT_TYPE
     , A.ACCT_CLASS_NM
     , A.SIM_TYPE
     , A.REGION_EN
FROM VOL_SUBR_RFILL AS A 
;



INSERT INTO TEMP_SUBR_MERGE
SELECT DISTINCT A.MTD_MNTH_ID
     , A.MTD_DATE
     , A.ACCT_TYPE
     , A.ACCT_CLASS_NM
     , A.SIM_TYPE
     , A.REGION_EN
FROM TEMP_SUBR_ACTV_AVG AS A 
;



INSERT INTO TEMP_SUBR_MERGE
SELECT DISTINCT A.MTD_MNTH_ID
     , A.MTD_DATE
     , A.ACCT_TYPE
     , A.ACCT_CLASS_NM
     , A.SIM_TYPE
     , A.REGION_EN
FROM TEMP_SUBR_ACTV_MTD AS A 
;

CREATE LOCAL TEMP TABLE TEMP_SUBR_MERGE2  ON COMMIT PRESERVE ROWS AS 
(

  SELECT A.MTD_MNTH_ID
       , A.MTD_DATE
       , A.ACCT_TYPE
       , A.ACCT_CLASS_NM
       , A.SIM_TYPE
       , A.REGION_EN
  FROM TEMP_SUBR_MERGE AS A 
  group by 1,2,3,4,5,6

)ORDER BY MTD_MNTH_ID, MTD_DATE, ACCT_TYPE, ACCT_CLASS_NM, SIM_TYPE, REGION_EN
SEGMENTED BY HASH(MTD_MNTH_ID, MTD_DATE, ACCT_TYPE, ACCT_CLASS_NM, SIM_TYPE, REGION_EN) ALL NODES
;

------------------------------------------------------------------------------------------
-- EXPORT
------------------------------------------------------------------------------------------
DELETE FROM ${DB_STAGE}.${RTG_TABLE_NAME}  WHERE MTD_DATE IN (SELECT MAX(RUN_DATE) AS MAX_RUN_DATE FROM VOL_TEMP_RUN_DATE);



INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
SELECT A.MTD_MNTH_ID
     , A.MTD_DATE
     , A.ACCT_TYPE
     , A.ACCT_CLASS_NM
     , A.SIM_TYPE
     , A.REGION_EN
     
     , SUM(ACTV_TELENOR_NSUBR) AS ACTV_TELENOR_NSUBR
     
     , SUM(MTD_ACTV_CALLER) AS MTD_ACTV_CALLER
     , SUM(MTD_VC_CALLER)   AS MTD_VC_CALLER
     , SUM(MTD_DATA_CALLER) AS MTD_DATA_CALLER
     
     , SUM(AVG_ACTV_CALLER)      AS AVG_DAILY_ACTV_CALLER
     , SUM(AVG_VC_ACTV_CALLER)   AS AVG_DAILY_VC_ACTV_CALLER
     , SUM(AVG_DATA_ACTV_CALLER) AS AVG_DAILY_DATA_ACTV_CALLER
     
     , SUM(GROSSADD)   AS GROSSADD 
     , SUM(CHURN) AS CHURN_NSUBR
     
     , SUM(RFLL_NSUBR) AS MTD_RFLL_NSUBR
     , SUM(RFLL_AMNT)  AS MTD_RFLL_AMNT
     , SUM(RFLL_CNT)   AS MTD_RFLL_CNT

      --## 20210701
     , SUM(GROSSADD_PO2PP) AS GROSSADD_PO2PP
     ,DATE'${DATE_DATE}' AS BUSINESS_DATE
FROM TEMP_SUBR_MERGE2 AS A

LEFT OUTER JOIN TEMP_SUBR_ACTV_AVG AS AA
ON A.MTD_MNTH_ID    = AA.MTD_MNTH_ID
AND A.MTD_DATE      = AA.MTD_DATE
AND A.ACCT_TYPE     = AA.ACCT_TYPE
AND A.ACCT_CLASS_NM = AA.ACCT_CLASS_NM
AND A.SIM_TYPE      = AA.SIM_TYPE
AND A.REGION_EN     = AA.REGION_EN

LEFT OUTER JOIN TEMP_SUBR_ACTV_MTD AS BB
ON A.MTD_MNTH_ID    = BB.MTD_MNTH_ID
AND A.MTD_DATE      = BB.MTD_DATE
AND A.ACCT_TYPE     = BB.ACCT_TYPE
AND A.ACCT_CLASS_NM = BB.ACCT_CLASS_NM
AND A.SIM_TYPE      = BB.SIM_TYPE
AND A.REGION_EN     = BB.REGION_EN

LEFT OUTER JOIN TEMP_SUBR_GA AS D
ON  A.MTD_MNTH_ID   = D.MTD_MNTH_ID
AND A.MTD_DATE      = D.MTD_DATE
AND A.ACCT_TYPE     = D.ACCT_TYPE
AND A.ACCT_CLASS_NM = D.ACCT_CLASS_NM
AND A.SIM_TYPE      = D.SIM_TYPE
AND A.REGION_EN     = D.REGION_EN

LEFT OUTER JOIN TEMP_SUBR_CHURN AS E
ON  A.MTD_MNTH_ID   = E.MTD_MNTH_ID
AND A.MTD_DATE      = E.MTD_DATE
AND A.ACCT_TYPE     = E.ACCT_TYPE
AND A.ACCT_CLASS_NM = E.ACCT_CLASS_NM
AND A.SIM_TYPE      = E.SIM_TYPE
AND A.REGION_EN     = E.REGION_EN

LEFT OUTER JOIN VOL_SUBR_RFILL AS F
ON  A.MTD_MNTH_ID   = F.MTD_MNTH_ID
AND A.MTD_DATE      = F.MTD_DATE
AND A.ACCT_TYPE     = F.ACCT_TYPE
AND A.ACCT_CLASS_NM = F.ACCT_CLASS_NM
AND A.SIM_TYPE      = F.SIM_TYPE
AND A.REGION_EN     = F.REGION_EN

GROUP BY 1, 2, 3, 4, 5, 6
;



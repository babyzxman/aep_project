/*#######################################################################
#  Script        :  Transform_OLAP_DASH_DASH_CVM_PERF_PX_TOPPING_MTD_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  CVM_PERF_PX_TOPPING_MTD
#  Team          :  BI
#  Developer     :  Krailas S.
#  SA            :  Tang
#  Description   :  PERFORMANCE POSTPAID Information Low DAILY
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3-DASH
#  Target Table  :  DTPVTA_DASH.CVM_PERF_PX_TOPPING_MTD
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
#  2.0       Kanokwan R.         2022-03-09         change table step delete :${DB_STAGE}.${RTG_TABLE_NAME} to DTPVTA_DASH.CVM_PERF_PX_TOPPING_MTD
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
--## PDUVROLP.FCT_DAIL_TOPPING
--============================================================================
------------------------------------------------------------------------------
--CHECK DATA DATE
------------------------------------------------------------------------------
				 

	SELECT CASE WHEN ZEROIFNULL(SUM(1)) > 0 THEN 'Pass' ELSE 'NotPass' END AS VALIDATE_RESULT
	FROM ( 
        	SELECT COUNT(DT) AS NDT
			,MAX(NDAY) AS MAX_NDAY
			FROM (     SELECT A.DT AS DT
                       ,MAX(C.NO_DAY) AS NDAY
                       FROM DTPVTA.FCT_DAIL_TOPPING AS A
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
--CHECK THRESHOLD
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
                 ,SUM(REVN_AMT) AS NVAL
                 FROM DTPVTA.FCT_DAIL_TOPPING AS A
                 INNER JOIN VOL_TEMP_DATE AS B
                 ON A.DT = B.RUN_DATE
            	 CROSS JOIN (SELECT COUNT(*) NO_DAY FROM VOL_TEMP_DATE) AS C
            	 WHERE ACCT_TYPE = 'Postpaid'
                 GROUP BY 1
                 )AS X
            INNER JOIN DTPVTA_DASH.CVM_PROCESS_CONF AS Y
            ON X.NVAL BETWEEN Y.VAL_MIN AND Y.VAL_MAX
            AND Y.REPORT_NM = 'Business_KPI_Summary'
            AND Y.PROCESS_CLASS = 'CHECK THRESHOLD'
            AND Y.OBJECT_NM = 'DTPVTA.FCT_DAIL_TOPPING'
            AND Y.KEY_NM = 'REVN_AMNT_PO'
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
                 SELECT A.DT AS DT
                 ,MAX(C.NO_DAY) AS NDAY
                 ,SUM(REVN_AMT) AS NVAL
                 FROM DTPVTA.FCT_DAIL_TOPPING AS A
                 INNER JOIN VOL_TEMP_DATE AS B
                 ON A.DT = B.RUN_DATE
            	 CROSS JOIN (SELECT COUNT(*) NO_DAY FROM VOL_TEMP_DATE) AS C
            	 WHERE ACCT_TYPE = 'Prepaid'
                 GROUP BY 1
                 )AS X
            INNER JOIN DTPVTA_DASH.CVM_PROCESS_CONF AS Y
            ON X.NVAL BETWEEN Y.VAL_MIN AND Y.VAL_MAX
            AND Y.REPORT_NM = 'Business_KPI_Summary'
            AND Y.PROCESS_CLASS = 'CHECK THRESHOLD'
            AND Y.OBJECT_NM = 'DTPVTA.FCT_DAIL_TOPPING'
            AND Y.KEY_NM = 'REVN_AMNT_PP'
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
-- PROFILE
------------------------------------------------------------------------------------------
--DROP TABLE TEMP_CLSTR_MAST;
--## 20210216

--CREATE VOLATILE TABLE TEMP_CLSTR_MAST AS 
CREATE LOCAL TEMP TABLE TEMP_CLSTR_MAST  ON COMMIT PRESERVE ROWS AS 
(

 SELECT 
 PP_CLSTR_NM
,PP_ZONE_CD
,CASE 
        WHEN PROVINCE_CD = -2 then 'BMA-East' 
        WHEN PROVINCE_CD = -6 then 'NE-1' 
        WHEN PROVINCE_CD = -8 then 'BMA-East' 
        WHEN PROVINCE_CD = -9 then 'BMA-West' 
        WHEN PROVINCE_CD = -11 then 'NE-2' 
  ELSE PP_ZONE_EN END AS PP_ZONE_EN
,PP_REGION_EN
,PO_CLSTR_CD
,PO_CLSTR_NM
,PO_ZONE_CD
,CASE 
        WHEN PROVINCE_CD = -2 then 'BMA-East' 
        WHEN PROVINCE_CD = -6 then 'NE-1' 
        WHEN PROVINCE_CD = -8 then 'BMA-East' 
        WHEN PROVINCE_CD = -9 then 'BMA-West' 
        WHEN PROVINCE_CD = -11 then 'NE-2' 
  ELSE PO_ZONE_EN END AS PO_ZONE_EN
,PO_REGION_EN
,PROVINCE_CD
,PROVINCE_EN
,PROVINCE_TH
,AMPHUR_CD
,AMPHUR_EN
,AMPHUR_TH
,TUMBON_CD
,TUMBON_EN
,TUMBON_TH

FROM DTPVTA.CLSTR_MAST
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18

) 
--WITH DATA
--PRIMARY INDEX ( PROVINCE_CD ,AMPHUR_CD ,TUMBON_CD )
--ON COMMIT PRESERVE ROWS
;




--DROP TABLE TEMP_CORP_M2M;

--CREATE MULTISET VOLATILE TABLE TEMP_CORP_M2M AS
CREATE LOCAL TEMP TABLE TEMP_CORP_M2M  ON COMMIT PRESERVE ROWS AS 
(

  SELECT SUBR_ID
  FROM DTPVTA.SNP_DAIL_SUBR_PROFL AS A           
  INNER JOIN DTPVTA.DIM_OFFER AS B
  ON A.CURR_OFFER_ID = B.OFFER_ID
  INNER JOIN DTPVTA.ODS_DEF_MAST_SRVC_TYPE  AS C
  ON B.PKG_CD = C.PACK_CD
  WHERE DT = (SELECT MAX(RUN_DATE) FROM VOL_TEMP_RUN_DATE)
  --AND C.SRVC_TYPE = 'M2M'
  AND C.SUB_SRVC_TYPE = 'M2M'
  AND ACCT_TYPE_CD = 1
  --## 20210730 
  --AND ACCT_CLASS_CD = 'C'
  GROUP BY 1
 
)
--WITH DATA
--PRIMARY INDEX (SUBR_ID)
--ON COMMIT PRESERVE ROWS
;


------------------------------------------------------------------------------------------
-- TOPPING
------------------------------------------------------------------------------------------

DELETE FROM DTPVTA_DASH.CVM_PERF_PX_TOPPING_MTD WHERE MTD_DATE IN (SELECT MAX(RUN_DATE) AS MAX_RUN_DATE FROM VOL_TEMP_RUN_DATE);



INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
  SELECT 
    CAST(TO_CHAR(A.DT,'YYYYMM')AS NUMERIC)  AS MTD_MNTH_ID
  , MAX_RUN_DATE AS MTD_DATE
  , ACCT_TYPE
  , CAST((CASE   
             --## 20210730 
  	         --WHEN ACCT_CLASS_CD = 'C' AND E.SUBR_ID IS NOT NULL THEN 'Corporate - M2M' 
			 WHEN E.SUBR_ID IS NOT NULL THEN 'M2M' 
			 
             WHEN ACCT_CLASS_CD = 'C' THEN 'Corporate' 
  	         WHEN ACCT_CLASS_CD = 'S' THEN 'SME' 
  	   ELSE 'Individual' END) AS VARCHAR(20))  AS ACCT_CLASS_NM		   
  , COALESCE(A.SIM_TYPE,'Mass SIM') AS SIM_TYPE
  , COALESCE(C.PP_ZONE_EN ,'unknown') AS REGION_NM	
  , A.CHNL_GRP
  , A.CHNL_CAT
  , A.PKG_GRP
  , A.VALIDITY   
  
  , SUM(
      CASE 
  	  WHEN ACCT_TYPE = 'Prepaid' THEN CAST((CAST(COALESCE(A.REVN_AMT,0) AS DECIMAL(20,4)) * (100.000000 - Cast(PP_SHARE.INDI_NON_CPA AS  DECIMAL(20,4))) / 100.000000) AS DECIMAL(20,4)) 
        WHEN ACCT_TYPE = 'Postpaid' AND COALESCE(ACCT_CLASS_CD ,'I' ) = 'I' THEN Cast((Cast(Coalesce(A.REVN_AMT,0) AS DECIMAL(20,4)) * (100.000000 - Cast(PO_SHARE.INDI_NON_CPA AS DECIMAL(20,4))) / 100.000000) AS DECIMAL(20,4)) 
  	  WHEN ACCT_TYPE = 'Postpaid' AND ACCT_CLASS_CD  = 'S' THEN CAST((CAST(COALESCE(A.REVN_AMT,0) AS DECIMAL(20,4)) * (100.000000 - Cast(PO_SHARE.SME_NON_CPA AS DECIMAL(20,4))) / 100.000000) AS DECIMAL(20,4)) 
  	  WHEN ACCT_TYPE = 'Postpaid' AND ACCT_CLASS_CD = 'C' THEN CAST((CAST(COALESCE(A.REVN_AMT,0) AS DECIMAL(20,4)) * (100.000000 - Cast(PO_SHARE.CORP_NON_CPA AS DECIMAL(20,4))) / 100.000000) AS DECIMAL(20,4)) 
      END
    ) AS REVN_AMNT
    
  , SUM(A.NO_TXN) AS TXN_CNT
  ,DATE'${DATE_DATE}' AS BUSINESS_DATE 
  FROM  DTPVTA.FCT_DAIL_TOPPING AS A
  
  CROSS JOIN (SELECT MAX(RUN_DATE) AS MAX_RUN_DATE FROM VOL_TEMP_RUN_DATE) AS AA
  
  LEFT JOIN TEMP_CLSTR_MAST AS C
  ON A.PROVNC_CD  =  C.PROVINCE_CD
  AND A.AMPHUR_CD = C.AMPHUR_CD
  AND A.TMBN_CD   = C.TUMBON_CD
  
  LEFT JOIN DTPVTA.MAPP_REV_PP_SHARE AS PP_SHARE
  ON A.DT BETWEEN PP_SHARE.START_DATE AND PP_SHARE.END_DATE
  
  LEFT JOIN DTPVTA.MAPP_REV_PO_SHARE AS PO_SHARE
  ON A.DT BETWEEN PO_SHARE.START_DATE AND PO_SHARE.END_DATE
  
  LEFT JOIN TEMP_CORP_M2M AS E
  ON A.SUBR_ID = E.SUBR_ID
  
  WHERE (UPPER(A.PKG_NM) NOT LIKE '%INSTALLMENT%' AND UPPER(A.PKG_NM) NOT LIKE '%DV_FINANCING%')
  AND A.REVN_AMT <> 0
  AND A.DT  IN (SELECT RUN_DATE FROM VOL_TEMP_RUN_DATE)
  GROUP BY 1, 2, 3, 4, 5, 6, 7, 8, 9, 10	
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
				,SUM(REVN_AMNT) AS NVAR
				FROM DTPVTA_DASH.CVM_PERF_PX_TOPPING_MTD AS GA
				WHERE MTD_DATE IN (SELECT MAX(RUN_DATE) AS RUN_DATE FROM VOL_TEMP_RUN_DATE)
				GROUP BY 1) AS A
           LEFT JOIN DTPVTA_ADHOC.CVM_PROCESS_CONF AS CNF
           ON ( A.NVAR  < CNF.VAL_MIN 
              OR A.NVAR > CNF.VAL_MAX)
           WHERE CNF.REPORT_NM = 'Business_KPI_Summary'
           		AND CNF.OBJECT_NM =  'DTPVTA_DASH.CVM_PERF_PX_TOPPING_MTD'
           		AND CNF.PROCESS_CLASS = 'CHECK THRESHOLD'
		        AND CNF.KEY_NM = 'TOPPING'
    ) AS TMP
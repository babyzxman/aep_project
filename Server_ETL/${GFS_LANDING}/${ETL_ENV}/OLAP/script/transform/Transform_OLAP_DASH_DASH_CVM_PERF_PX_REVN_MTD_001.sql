/*#######################################################################
#  Script        :  Transform_OLAP_DASH_DASH_CVM_PERF_PX_REVN_MTD_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  CVM_PERF_PX_REVN_MTD
#  Team          :  BI
#  Developer     :  Krailas S.
#  SA            :  Tang
#  Description   :  PERFORMANCE POSTPAID Information Low DAILY
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3-DASH
#  Target Table  :  DTPVTA_DASH.CVM_PERF_PX_REVN_MTD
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
#  2.0       Kanokwan R.         2022-03-09         change table step delete :${DB_STAGE}.${RTG_TABLE_NAME} to DTPVTA_DASH.CVM_PERF_PX_REVN_MTD
#  3.0       Surasak C.          2022-06-14         AEP: Vertica Optimization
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
--## DTPVTA.DAIL_POP_SUBR_REVN_CLT
--============================================================================
------------------------------------------------------------------------------
--CHECK DATA DATE
------------------------------------------------------------------------------

	
	SELECT CASE WHEN ZEROIFNULL(SUM(1)) > 0 THEN 'Pass' ELSE 'NotPass' END AS VALIDATE_RESULT
	FROM ( 
        	SELECT COUNT(DT) AS NDT
			,MAX(NDAY) AS MAX_NDAY
			FROM (      SELECT A.DAY_ID AS DT
                       ,MAX(C.NO_DAY) AS NDAY
                       FROM DTPVTA.DAIL_POP_SUBR_REVN_CLT AS A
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
            	 ,SUM(A.REVN) AS NVAL
                 FROM DTPVTA.DAIL_POP_SUBR_REVN_CLT AS A
                 INNER JOIN VOL_TEMP_DATE AS B
                 ON A.DAY_ID = B.RUN_DATE
            	 CROSS JOIN (SELECT COUNT(*) NO_DAY FROM VOL_TEMP_DATE) AS C
                 GROUP BY 1
                 )AS X
            INNER JOIN DTPVTA_DASH.CVM_PROCESS_CONF AS Y
            ON X.NVAL BETWEEN Y.VAL_MIN AND Y.VAL_MAX
            AND Y.REPORT_NM = 'Business_KPI_Summary'
            AND Y.PROCESS_CLASS = 'CHECK THRESHOLD'
            AND Y.OBJECT_NM = 'DTPVTA.DAIL_POP_SUBR_REVN_CLT'
            AND Y.KEY_NM = 'REVN'
           HAVING COUNT(DT) = MAX(NDAY)
    ) AS TMP	
;


--============================================================================
--## DTPVTA.CLSTR_DAIL_SUBR_PP_REVN
--============================================================================
------------------------------------------------------------------------------
--CHECK DATA DATE
------------------------------------------------------------------------------
SELECT CASE WHEN ZEROIFNULL(SUM(1)) > 0 THEN 'Pass' ELSE 'NotPass' END AS VALIDATE_RESULT
	FROM ( 
        	SELECT COUNT(DT) AS NDT
			,MAX(NDAY) AS MAX_NDAY
			FROM (      SELECT A.DAY_ID AS DT
                       ,MAX(C.NO_DAY) AS NDAY
                       FROM DTPVTA.CLSTR_DAIL_SUBR_PP_REVN AS A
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
            	 ,SUM(A.REVN) AS NVAL
                 FROM DTPVTA.CLSTR_DAIL_SUBR_PP_REVN AS A
                 INNER JOIN VOL_TEMP_DATE AS B
                 ON A.DAY_ID = B.RUN_DATE
            	 CROSS JOIN (SELECT COUNT(*) NO_DAY FROM VOL_TEMP_DATE) AS C
                 GROUP BY 1
                 )AS X
            INNER JOIN DTPVTA_DASH.CVM_PROCESS_CONF AS Y
            ON X.NVAL BETWEEN Y.VAL_MIN AND Y.VAL_MAX
            AND Y.REPORT_NM = 'Business_KPI_Summary'
            AND Y.PROCESS_CLASS = 'CHECK THRESHOLD'
            AND Y.OBJECT_NM = 'DTPVTA.CLSTR_DAIL_SUBR_PP_REVN'
            AND Y.KEY_NM = 'REVN'
           HAVING COUNT(DT) = MAX(NDAY)
    ) AS TMP	
	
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
GROUP BY 1,2

) 
;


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
;



------------------------------------------------------------------------------------------
-- Master
------------------------------------------------------------------------------------------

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
;

------------------------------------------------------------------------------------------
--##  Revenue Cluster - Prepaid
------------------------------------------------------------------------------------------

CREATE LOCAL TEMP TABLE TMP_REVN_SUM ON COMMIT PRESERVE ROWS AS 
( 
select CAST(TO_CHAR(DAY_ID,'YYYYMM') AS NUMERIC)  AS MTD_MNTH_ID
     , MAX_RUN_DATE AS MTD_DATE
	 , CAST('Prepaid' AS VARCHAR(10)) AS ACCT_TYPE
	 , CAST((CASE WHEN PP_REVN.ACCT_CLASS_CD = 'S' THEN 'SME' 
	              WHEN PP_REVN.ACCT_CLASS_CD = 'C' THEN 'Corporate' 
			  ELSE 'Individual'  END) AS VARCHAR(20)) AS ACCT_CLASS_NM	 
     , COALESCE(B.SIM_TYPE,'Mass SIM') AS SIM_TYPE
     , COALESCE(C.PP_ZONE_EN ,'unknown') AS REGION_NM
     --After Sharing
     ,SUM(Cast((Cast(Coalesce(PP_REVN.REVN,0) -(Coalesce(PP_REVN.CONTNT_USG_REVN,0) + Coalesce(PP_REVN.CARRIER_BILLING_REVN,0) + Coalesce(PP_REVN.CARRIER_BILLING_RFND,0) + Coalesce(PP_REVN.USG_RFND,0)) AS DECIMAL(20,4)) * (100.000000 - Cast(PP_SHARE.INDI_NON_CPA AS DECIMAL(20,4))) / 100.000000) + 
           (Cast(Coalesce(PP_REVN.CONTNT_USG_REVN,0) + Coalesce(PP_REVN.USG_RFND,0) AS DECIMAL(20,4)) * (100.000000 - Cast(PP_SHARE.INDI_CPA AS DECIMAL(20,4))) / 100.000000) + 
           (Cast(Coalesce(PP_REVN.CARRIER_BILLING_REVN,0) + Coalesce(PP_REVN.CARRIER_BILLING_RFND,0) AS DECIMAL(20,4)) * (100.000000 - Cast(PP_SHARE.INDI_CARRIER_BILLING AS DECIMAL(20,4))) / 100.000000) +
           (Cast(Coalesce(PP_REVN.TOURIST_SIM_SVC_REVN_AMT,0) AS DECIMAL(20,4))) + 
           (Cast(Coalesce(PP_REVN.OTHER_SIM_SVC_REVN_AMT,0) AS DECIMAL(20,4))) AS DECIMAL(20,4))) AS REVN
		   
     --Fee Revenue - exclude Sim Service revenue
     ,SUM(Cast((Cast(Coalesce(PP_REVN.FEE_REVN,0) AS DECIMAL(20,4)) * (100.000000 - Cast(PP_SHARE.INDI_NON_CPA AS DECIMAL(20,4))) / 100.000000) AS DECIMAL(20,4))) AS FEE_REVN		   
		   
     --Voice Usage Revenue
     ,SUM(Cast((Cast(Coalesce(PP_REVN.VC_USG_REVN,0) AS DECIMAL(20,4)) * (100.000000 - Cast(PP_SHARE.INDI_NON_CPA AS DECIMAL(20,4))) / 100.000000)AS DECIMAL(20,4))) AS VC_USG_REVN
			
     --DATA Usage Revenue
     ,SUM(Cast((Cast(Coalesce(PP_REVN.DATA_USG_REVN,0)AS DECIMAL(20,4)) * (100.000000 - Cast(PP_SHARE.INDI_NON_CPA AS DECIMAL(20,4))) / 100.000000) AS DECIMAL(20,4))) AS DATA_USG_REVN
	 
	 --Sim Revenue
     ,SUM(Cast((Cast(Coalesce(PP_REVN.TOURIST_SIM_SVC_REVN_AMT,0) AS DECIMAL(20,4))) + 
           (Cast(Coalesce(PP_REVN.OTHER_SIM_SVC_REVN_AMT,0) AS DECIMAL(20,4))) AS DECIMAL(20,4)) )AS SIM_SRVC_REVN	
from 

(select DAY_ID,SUBR_ID,PROVNC_CD,AMPHUR_CD,TMBN_CD,ACCT_CLASS_CD,REVN,CONTNT_USG_REVN,CARRIER_BILLING_REVN,CARRIER_BILLING_RFND,USG_RFND,
TOURIST_SIM_SVC_REVN_AMT,OTHER_SIM_SVC_REVN_AMT,FEE_REVN,VC_USG_REVN,DATA_USG_REVN  
FROM DTPVTA.CLSTR_DAIL_SUBR_PP_REVN WHERE exists (SELECT 1 FROM VOL_TEMP_RUN_DATE b where b.RUN_DATE = DAY_ID)) AS PP_REVN
CROSS JOIN (SELECT MAX(RUN_DATE) AS MAX_RUN_DATE FROM VOL_TEMP_RUN_DATE) AS AA

LEFT JOIN DTPVTA.MAPP_REV_PP_SHARE AS PP_SHARE
ON PP_REVN.DAY_ID BETWEEN PP_SHARE.START_DATE AND PP_SHARE.END_DATE

LEFT JOIN TMP_SUBR_PROF AS B
ON PP_REVN.SUBR_ID = B.SUBR_ID

LEFT JOIN TEMP_CLSTR_MAST AS C
ON  PP_REVN.PROVNC_CD  = C.PROVINCE_CD
AND PP_REVN.AMPHUR_CD  = C.AMPHUR_CD
AND PP_REVN.TMBN_CD    = C.TUMBON_CD

GROUP BY 1,2,3,4,5,6 
order by 1
)
segmented by hash(MTD_MNTH_ID) ALL NODES      
;


------------------------------------------------------------------------------------------
--##  Revenue Cluster - Postpaid
------------------------------------------------------------------------------------------
INSERT /*+direct*/ INTO TMP_REVN_SUM 
SELECT

	  CAST(TO_CHAR(PO_REVN.DAY_ID,'YYYYMM') AS NUMERIC)  AS MTD_MNTH_ID
     , MAX_RUN_DATE AS MTD_DATE
	 , CAST('Postpaid' AS VARCHAR(10)) AS ACCT_TYPE
	 , CASE 
	        --## 20210730	
	        WHEN D.SUBR_ID IS NOT NULL THEN 'M2M'		
	        WHEN PO_REVN.ACCT_CLASS_CD = 'S' THEN 'SME' 
			--## 20210730		
			--WHEN ACCT_CLASS_CD = 'C' AND D.SUBR_ID IS NOT NULL THEN 'Corporate - M2M' 
	        WHEN PO_REVN.ACCT_CLASS_CD = 'C' THEN 'Corporate' 
			ELSE 'Individual'  END AS ACCT_CLASS_NM	 
			
     , COALESCE(B.SIM_TYPE, 'Mass SIM') AS SIM_TYPE
     , COALESCE(C.PP_ZONE_EN, 'unknown') AS REGION_NM	
	 
     --After Sharing
     ,SUM(
	  CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'I'
           THEN (CAST(COALESCE(REVN,0) -(COALESCE(CONTNT_USG_AMNT,0) + COALESCE(CARRIER_BILLING_AMNT,0) ) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.INDI_NON_CPA) / 100)) + 
                (CAST(COALESCE(CONTNT_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.INDI_CPA) / 100)) + 
                (CAST(COALESCE(CARRIER_BILLING_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.INDI_CARRIER_BILLING) / 100))
           ELSE 0
      END 
	  
	  + 
	  
	  CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'S'
           THEN (CAST(COALESCE(REVN,0) -(COALESCE(CONTNT_USG_AMNT,0) + COALESCE(CARRIER_BILLING_AMNT,0) ) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.SME_NON_CPA) / 100)) + 
                (CAST(COALESCE(CONTNT_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.SME_CPA) / 100)) + 
                (CAST(COALESCE(CARRIER_BILLING_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.SME_CARRIER_BILLING) / 100))
           ELSE 0
      END
	  
	  +
	  
	  CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'C'
           THEN (CAST(COALESCE(REVN,0) -(COALESCE(CONTNT_USG_AMNT,0) + COALESCE(CARRIER_BILLING_AMNT,0) ) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.CORP_NON_CPA) / 100)) + 
                (CAST(COALESCE(CONTNT_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.CORP_CPA) / 100)) + 
                (CAST(COALESCE(CARRIER_BILLING_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.CORP_CARRIER_BILLING) / 100))
           ELSE 0
      END
	  )	  
	  AS REVN
	 
	 --V2 ADD OTHER FEE,CANCEL_FEE_AMNT
     --Fee Revenue
     ,SUM(
	  CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'I'
           THEN (CAST(COALESCE(ONETIME_FEE_AMNT,0) + COALESCE(RCUR_FEE_AMNT,0) + COALESCE(OTHER_FEE_AMNT,0) + COALESCE(CANCEL_FEE_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.INDI_NON_CPA) / 100))
           ELSE 0
      END 
	  
	  +
	  
	  CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'S'
           THEN (CAST(COALESCE(ONETIME_FEE_AMNT,0) + COALESCE(RCUR_FEE_AMNT,0) + COALESCE(OTHER_FEE_AMNT,0) + COALESCE(CANCEL_FEE_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.SME_NON_CPA) / 100))
           ELSE 0
      END
	  
	  +
	  
	  CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'C'
           THEN (CAST(COALESCE(ONETIME_FEE_AMNT,0) + COALESCE(RCUR_FEE_AMNT,0) + COALESCE(OTHER_FEE_AMNT,0) + COALESCE(CANCEL_FEE_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.CORP_NON_CPA) / 100))
           ELSE 0
      END 
	  ) AS FEE_REVN
	  
	 --VOICE Usage Revenue
     ,SUM(
	 
	  CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'I'
           THEN (CAST(COALESCE(VC_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.INDI_NON_CPA) / 100)) 
           ELSE 0
      END 
	  
	  +
	  
	  CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'S'
           THEN (CAST(COALESCE(VC_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.SME_NON_CPA) / 100)) 
           ELSE 0
      END
	  
	  +
	  
	  CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'C'
           THEN (CAST(COALESCE(VC_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.CORP_NON_CPA) / 100)) 
           ELSE 0
      END
	  ) AS VC_USG_REVN  
	    
	 --DATA Usage Revenue
     ,SUM(
	  CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'I'
           THEN (CAST(COALESCE(DATA_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.INDI_NON_CPA) / 100)) 
           ELSE 0
      END

      +	  
	  
	  CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'S'
           THEN (CAST(COALESCE(DATA_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.SME_NON_CPA) / 100)) 
           ELSE 0
      END
	  
	  +
	  
	  CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'C'
           THEN (CAST(COALESCE(DATA_USG_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_SHARE.CORP_NON_CPA) / 100)) 
           ELSE 0
      END
	  ) AS DATA_USG_REVN  
	  
	, 0 AS SIM_SRVC_REVN

FROM (select DAY_ID,SUBR_ID,PROVNC_CD,AMPHUR_CD,TMBN_CD,ACCT_CLASS_CD,REVN,CONTNT_USG_AMNT,CARRIER_BILLING_AMNT,ONETIME_FEE_AMNT,RCUR_FEE_AMNT,
             OTHER_FEE_AMNT,CANCEL_FEE_AMNT,VC_USG_AMNT,DATA_USG_AMNT 
      from DTPVTA.DAIL_POP_SUBR_REVN_CLT WHERE exists (SELECT 1 FROM VOL_TEMP_RUN_DATE b where b.RUN_DATE = DAY_ID)) AS PO_REVN 
CROSS JOIN (SELECT MAX(RUN_DATE) AS MAX_RUN_DATE FROM VOL_TEMP_RUN_DATE) AS AA

LEFT JOIN DTPVTA.MAPP_REV_PO_SHARE AS PO_SHARE
ON PO_REVN.DAY_ID BETWEEN PO_SHARE.START_DATE AND PO_SHARE.END_DATE

LEFT JOIN TMP_SUBR_PROF AS B
ON PO_REVN.SUBR_ID = B.SUBR_ID

LEFT JOIN TEMP_CLSTR_MAST AS C
ON  PO_REVN.PROVNC_CD  = C.PROVINCE_CD
AND PO_REVN.AMPHUR_CD  = C.AMPHUR_CD
AND PO_REVN.TMBN_CD    = C.TUMBON_CD

LEFT JOIN TEMP_CORP_M2M AS D
ON PO_REVN.SUBR_ID = D.SUBR_ID

GROUP BY /*+GBYTYPE(Pipe)*/ 1, 2, 3, 4, 5, 6 
ORDER BY 1, 2, 3, 4, 5, 6
;


------------------------------------------------------------------------------------------
--##  Topping
------------------------------------------------------------------------------------------
--DROP TABLE TMP_TOPPING_SUM ;	 

--CREATE VOLATILE MULTISET TABLE TMP_TOPPING_SUM AS 
CREATE LOCAL TEMP TABLE TMP_TOPPING_SUM  ON COMMIT PRESERVE ROWS AS 
(
    SELECT 
	  CAST(TO_CHAR(A.DT,'YYYYMM') AS NUMERIC)   AS MTD_MNTH_ID
     , MAX_RUN_DATE AS MTD_DATE
	 , ACCT_TYPE
	 , CASE 	        --## 20210730	
	        WHEN D.SUBR_ID IS NOT NULL THEN 'M2M'		
	        WHEN A.ACCT_CLASS_CD = 'S' THEN 'SME' 
			--## 20210730		
			--WHEN ACCT_CLASS_CD = 'C' AND D.SUBR_ID IS NOT NULL THEN 'Corporate - M2M' 
	        WHEN A.ACCT_CLASS_CD = 'C' THEN 'Corporate' 
			ELSE 'Individual'  END AS ACCT_CLASS_NM	 
			
			
     , COALESCE(A.SIM_TYPE,'Mass SIM') AS SIM_TYPE
     , COALESCE(C.PP_ZONE_EN ,'unknown') AS REGION_NM	
	 
	 , SUM(
	   CASE 
	     WHEN ACCT_TYPE = 'Prepaid' THEN CAST((CAST(COALESCE(A.REVN_AMT,0) AS DECIMAL(20,4)) * (100.000000 - Cast(PP_SHARE.INDI_NON_CPA AS  DECIMAL(20,4))) / 100.000000) AS DECIMAL(20,4)) 
	     WHEN ACCT_TYPE = 'Postpaid' AND COALESCE(ACCT_CLASS_CD ,'I' ) = 'I' THEN CAST((CAST(COALESCE(A.REVN_AMT,0) AS DECIMAL(20,4)) * (100.000000 - Cast(PO_SHARE.INDI_NON_CPA AS DECIMAL(20,4))) / 100.000000) AS DECIMAL(20,4)) 
		 WHEN ACCT_TYPE = 'Postpaid' AND ACCT_CLASS_CD  = 'S' THEN CAST((CAST(COALESCE(A.REVN_AMT,0) AS DECIMAL(20,4)) * (100.000000 - Cast(PO_SHARE.SME_NON_CPA AS DECIMAL(20,4))) / 100.000000) AS DECIMAL(20,4)) 
		 WHEN ACCT_TYPE = 'Postpaid' AND ACCT_CLASS_CD = 'C' THEN CAST((CAST(COALESCE(A.REVN_AMT,0) AS DECIMAL(20,4)) * (100.000000 - Cast(PO_SHARE.CORP_NON_CPA AS DECIMAL(20,4))) / 100.000000) AS DECIMAL(20,4)) 
       END
	   ) AS REVN_AMNT
	     
    FROM (select DT,SUBR_ID,ACCT_TYPE,PROVNC_CD,AMPHUR_CD,TMBN_CD,ACCT_CLASS_CD,SIM_TYPE,REVN_AMT 
	      from DTPVTA.FCT_DAIL_TOPPING 
	      WHERE (UPPER(PKG_NM) NOT LIKE '%INSTALLMENT%' OR UPPER(PKG_NM) NOT LIKE '%DV_FINANCING%')
          AND REVN_AMT <> 0 AND DT IN (SELECT RUN_DATE FROM VOL_TEMP_RUN_DATE)) AS A
	
	CROSS JOIN (SELECT MAX(RUN_DATE) AS MAX_RUN_DATE FROM VOL_TEMP_RUN_DATE) AS AA
	
	LEFT JOIN TEMP_CLSTR_MAST AS C
    ON A.PROVNC_CD =  C.PROVINCE_CD
    AND A.AMPHUR_CD = C.AMPHUR_CD
    AND A.TMBN_CD   = C.TUMBON_CD
	  
	LEFT JOIN DTPVTA.MAPP_REV_PP_SHARE AS PP_SHARE
    ON A.DT BETWEEN PP_SHARE.START_DATE AND PP_SHARE.END_DATE
	
	LEFT JOIN DTPVTA.MAPP_REV_PO_SHARE AS PO_SHARE
    ON A.DT BETWEEN PO_SHARE.START_DATE AND PO_SHARE.END_DATE
	
    LEFT JOIN TEMP_CORP_M2M AS D
    ON A.SUBR_ID = D.SUBR_ID
	
    GROUP BY 1,2,3,4,5,6 
	order by 1
	
) 
segmented by hash(MTD_MNTH_ID) ALL NODES      

;


------------------------------------------------------------------------------------------
--##  Topping
------------------------------------------------------------------------------------------
DELETE FROM DTPVTA_DASH.CVM_PERF_PX_REVN_MTD WHERE MTD_DATE IN (SELECT MAX(RUN_DATE) AS MAX_RUN_DATE FROM VOL_TEMP_RUN_DATE); 

--.IF ERRORCODE <> 0 THEN .QUIT 14

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
SELECT A.MTD_MNTH_ID     
, A.MTD_DATE   
, A.ACCT_TYPE                  
, A.ACCT_CLASS_NM                
, A.SIM_TYPE                      
, A.REGION_NM 
  
, SUM(A.REVN                       ) AS TOTL_REVN       
, SUM(A.FEE_REVN - ZEROIFNULL(B.REVN_AMNT)) AS MAIN_FEE_REVN   
, SUM(B.REVN_AMNT                  ) AS TOPPING_FEE_REVN
, SUM(A.VC_USG_REVN                ) AS VC_PAYGO        
, SUM(A.DATA_USG_REVN              ) AS DATA_PAYGO      
, SUM(A.SIM_SRVC_REVN              ) AS SIM_SRVC_REVN   
, SUM(A.REVN - (ZEROIFNULL(A.FEE_REVN) + ZEROIFNULL(A.VC_USG_REVN) + ZEROIFNULL(A.DATA_USG_REVN) + ZEROIFNULL(A.SIM_SRVC_REVN))) AS OTHR_REVN 	  
,DATE'${DATE_DATE}' AS BUSINESS_DATE 
FROM TMP_REVN_SUM AS A
LEFT JOIN TMP_TOPPING_SUM AS B
ON A.ACCT_CLASS_NM = B.ACCT_CLASS_NM
AND A.SIM_TYPE  = B.SIM_TYPE      
AND A.REGION_NM = B.REGION_NM
AND A.ACCT_TYPE = B.ACCT_TYPE
AND A.MTD_DATE  = B.MTD_DATE
GROUP BY /*+GBYTYPE(Pipe)*/ 1, 2, 3, 4, 5, 6 
ORDER BY 1, 2, 3, 4, 5, 6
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
				,SUM(TOTL_REVN) AS NVAR
				FROM DTPVTA_DASH.CVM_PERF_PX_REVN_MTD AS GA
				WHERE MTD_DATE IN (SELECT MAX(RUN_DATE) AS RUN_DATE FROM VOL_TEMP_RUN_DATE)
				GROUP BY 1) AS A
           LEFT JOIN (select VAL_MIN,VAL_MAX from DTPVTA_ADHOC.CVM_PROCESS_CONF 
		              WHERE REPORT_NM = 'Business_KPI_Summary'
           		      AND OBJECT_NM =  'DTPVTA_DASH.CVM_PERF_PX_REVN_MTD'
           		      AND PROCESS_CLASS = 'CHECK THRESHOLD'
		              AND KEY_NM = 'TOTL_REVN') AS CNF
           ON ( A.NVAR  < CNF.VAL_MIN 
              OR A.NVAR > CNF.VAL_MAX)
         ) AS TMP;


SELECT CASE WHEN ZEROIFNULL(SUM(NVAR)) > 0 THEN 'NotPass' ELSE 'Pass' END AS VALIDATE_RESULT
	, ZEROIFNULL(SUM(NVAR))
	FROM ( 
          SELECT SUM(1) AS NVAR
          --SELECT *
           FROM (
			   SELECT
				MTD_DATE
				,SUM(MAIN_FEE_REVN) AS NVAR
				FROM DTPVTA_DASH.CVM_PERF_PX_REVN_MTD AS GA
				WHERE MTD_DATE IN (SELECT MAX(RUN_DATE) AS RUN_DATE FROM VOL_TEMP_RUN_DATE)
				GROUP BY 1) AS A
           LEFT JOIN DTPVTA_ADHOC.CVM_PROCESS_CONF AS CNF
           ON ( A.NVAR  < CNF.VAL_MIN 
              OR A.NVAR > CNF.VAL_MAX)
           WHERE CNF.REPORT_NM = 'Business_KPI_Summary'
           		AND CNF.OBJECT_NM =  'DTPVTA_DASH.CVM_PERF_PX_REVN_MTD'
           		AND CNF.PROCESS_CLASS = 'CHECK THRESHOLD'
		        AND CNF.KEY_NM = 'MAIN_FEE_REVN'
    ) AS TMP;	

    SELECT CASE WHEN ZEROIFNULL(SUM(NVAR)) > 0 THEN 'NotPass' ELSE 'Pass' END AS VALIDATE_RESULT
	, ZEROIFNULL(SUM(NVAR))
	FROM ( 
          SELECT SUM(1) AS NVAR
          --SELECT *
           FROM (
			   SELECT
				MTD_DATE
				,SUM(TOPPING_FEE_REVN) AS NVAR
				FROM DTPVTA_DASH.CVM_PERF_PX_REVN_MTD AS GA
				WHERE MTD_DATE IN (SELECT MAX(RUN_DATE) AS RUN_DATE FROM VOL_TEMP_RUN_DATE)
				GROUP BY 1) AS A
           LEFT JOIN DTPVTA_ADHOC.CVM_PROCESS_CONF AS CNF
           ON ( A.NVAR  < CNF.VAL_MIN 
              OR A.NVAR > CNF.VAL_MAX)
           WHERE CNF.REPORT_NM = 'Business_KPI_Summary'
           		AND CNF.OBJECT_NM =  'DTPVTA_DASH.CVM_PERF_PX_REVN_MTD'
           		AND CNF.PROCESS_CLASS = 'CHECK THRESHOLD'
		        AND CNF.KEY_NM = 'TOPPING_FEE_REVN'
    ) AS TMP;


SELECT CASE WHEN ZEROIFNULL(SUM(NVAR)) > 0 THEN 'NotPass' ELSE 'Pass' END AS VALIDATE_RESULT
	, ZEROIFNULL(SUM(NVAR))
	FROM ( 
          SELECT SUM(1) AS NVAR
          --SELECT *
           FROM (
			   SELECT
				MTD_DATE
				,SUM(VC_PAYGO) AS NVAR
				FROM DTPVTA_DASH.CVM_PERF_PX_REVN_MTD AS GA
				WHERE MTD_DATE IN (SELECT MAX(RUN_DATE) AS RUN_DATE FROM VOL_TEMP_RUN_DATE)
				GROUP BY 1) AS A
           LEFT JOIN DTPVTA_ADHOC.CVM_PROCESS_CONF AS CNF
           ON ( A.NVAR  < CNF.VAL_MIN 
              OR A.NVAR > CNF.VAL_MAX)
           WHERE CNF.REPORT_NM = 'Business_KPI_Summary'
           		AND CNF.OBJECT_NM =  'DTPVTA_DASH.CVM_PERF_PX_REVN_MTD'
           		AND CNF.PROCESS_CLASS = 'CHECK THRESHOLD'
		        AND CNF.KEY_NM = 'VC_PAYGO'
    ) AS TMP;


SELECT CASE WHEN ZEROIFNULL(SUM(NVAR)) > 0 THEN 'NotPass' ELSE 'Pass' END AS VALIDATE_RESULT
	, ZEROIFNULL(SUM(NVAR))
	FROM ( 
          SELECT SUM(1) AS NVAR
          --SELECT *
           FROM (
			   SELECT
				MTD_DATE
				,SUM(DATA_PAYGO) AS NVAR
				FROM DTPVTA_DASH.CVM_PERF_PX_REVN_MTD AS GA
				WHERE MTD_DATE IN (SELECT MAX(RUN_DATE) AS RUN_DATE FROM VOL_TEMP_RUN_DATE)
				GROUP BY 1) AS A
           LEFT JOIN DTPVTA_ADHOC.CVM_PROCESS_CONF AS CNF
           ON ( A.NVAR  < CNF.VAL_MIN 
              OR A.NVAR > CNF.VAL_MAX)
           WHERE CNF.REPORT_NM = 'Business_KPI_Summary'
           		AND CNF.OBJECT_NM =  'DTPVTA_DASH.CVM_PERF_PX_REVN_MTD'
           		AND CNF.PROCESS_CLASS = 'CHECK THRESHOLD'
		        AND CNF.KEY_NM = 'DATA_PAYGO'
    ) AS TMP;



SELECT CASE WHEN ZEROIFNULL(SUM(NVAR)) > 0 THEN 'NotPass' ELSE 'Pass' END AS VALIDATE_RESULT
	, ZEROIFNULL(SUM(NVAR))
	FROM ( 
          SELECT SUM(1) AS NVAR
          --SELECT *
           FROM (
			   SELECT
				MTD_DATE
				,SUM(OTHR_REVN) AS NVAR
				FROM DTPVTA_DASH.CVM_PERF_PX_REVN_MTD AS GA
				WHERE MTD_DATE IN (SELECT MAX(RUN_DATE) AS RUN_DATE FROM VOL_TEMP_RUN_DATE)
				GROUP BY 1) AS A
           LEFT JOIN DTPVTA_ADHOC.CVM_PROCESS_CONF AS CNF
           ON ( A.NVAR  < CNF.VAL_MIN 
              OR A.NVAR > CNF.VAL_MAX)
           WHERE CNF.REPORT_NM = 'Business_KPI_Summary'
           		AND CNF.OBJECT_NM =  'DTPVTA_DASH.CVM_PERF_PX_REVN_MTD'
           		AND CNF.PROCESS_CLASS = 'CHECK THRESHOLD'
		        AND CNF.KEY_NM = 'OTHR_REVN'
    ) AS TMP;
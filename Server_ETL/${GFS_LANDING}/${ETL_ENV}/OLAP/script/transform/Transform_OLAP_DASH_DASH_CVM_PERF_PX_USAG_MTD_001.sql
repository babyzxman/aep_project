/*#######################################################################
#  Script        :  Transform_OLAP_DASH_DASH_CVM_PERF_PX_USAG_MTD_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  CVM_PERF_PX_USAG_MTD
#  Team          :  BI
#  Developer     :  Krailas S.
#  SA            :  Tang
#  Description   :  PERFORMANCE POSTPAID Information Low DAILY
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3-DASH
#  Target Table  :  DTPVTA_DASH.CVM_PERF_PX_USAG_MTD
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


--============================================================================
--## PDUVROLP.FCT_USG_DAIL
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
                       FROM DTPVTA.FCT_USG_DAIL AS A
                       INNER JOIN VOL_TEMP_DATE AS B
                       ON A.DT = B.RUN_DATE
	                   CROSS JOIN (SELECT COUNT(*) NO_DAY FROM VOL_TEMP_DATE) AS C
                       GROUP BY 1
				)AS X
			HAVING COUNT(DT) = MAX(NDAY)   
    ) AS TMP

;


------------------------------------------------------------------------------
--CHECK THRESHOLD - PO VOICE MOU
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
                 ,SUM(SUM_OF_MOU) AS NVAL
                 FROM DTPVTA.FCT_USG_DAIL AS A
                 INNER JOIN VOL_TEMP_DATE AS B
                 ON A.DT = B.RUN_DATE
            	 CROSS JOIN (SELECT COUNT(*) NO_DAY FROM VOL_TEMP_DATE) AS C
            	 INNER JOIN DTPVTA.DIM_CALL_TYPE AS D 
                 ON A.USG_SRVC_PROD_ID = D.USG_SRVC_PROD_ID
                 AND D.CALL_TYPE_GRP = 'Voice'
                 AND D.CALL_NATION = 'Domestic'                 
                 WHERE UPPER(INCMNG_OUTGNG_IND) = 'OUTGOING'
                 AND UPPER(USG_TYPE) NOT IN ('BONUS USAGE')
                 AND SRC = 'CDR'                 
                 AND SUBR_TYPE = 'Postpaid'                 
                 GROUP BY 1
				 
                )AS X
            INNER JOIN DTPVTA_DASH.CVM_PROCESS_CONF AS Y
            ON X.NVAL BETWEEN Y.VAL_MIN AND Y.VAL_MAX
            AND Y.REPORT_NM = 'Business_KPI_Summary'
            AND Y.PROCESS_CLASS = 'CHECK THRESHOLD'
            AND Y.OBJECT_NM = 'DTPVTA.FCT_USG_DAIL'
            AND Y.KEY_NM = 'VC_MOU_PO'
           HAVING COUNT(DT) = MAX(NDAY)
    ) AS TMP	

;

------------------------------------------------------------------------------
--CHECK THRESHOLD - PP VOICE MOU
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
                 ,SUM(SUM_OF_MOU) AS NVAL
                 FROM DTPVTA.FCT_USG_DAIL AS A
                 INNER JOIN VOL_TEMP_DATE AS B
                 ON A.DT = B.RUN_DATE
            	 CROSS JOIN (SELECT COUNT(*) NO_DAY FROM VOL_TEMP_DATE) AS C
            	 INNER JOIN DTPVTA.DIM_CALL_TYPE AS D 
                 ON A.USG_SRVC_PROD_ID = D.USG_SRVC_PROD_ID
                 AND D.CALL_TYPE_GRP = 'Voice'
                 AND D.CALL_NATION = 'Domestic'                 
                 WHERE UPPER(INCMNG_OUTGNG_IND) = 'OUTGOING'
                 AND UPPER(USG_TYPE) NOT IN ('BONUS USAGE')
                 AND SRC = 'CDR'                 
                 AND SUBR_TYPE = 'Prepaid'                 
                 GROUP BY 1
				 
                )AS X
            INNER JOIN DTPVTA_DASH.CVM_PROCESS_CONF AS Y
            ON X.NVAL BETWEEN Y.VAL_MIN AND Y.VAL_MAX
            AND Y.REPORT_NM = 'Business_KPI_Summary'
            AND Y.PROCESS_CLASS = 'CHECK THRESHOLD'
            AND Y.OBJECT_NM = 'DTPVTA.FCT_USG_DAIL'
            AND Y.KEY_NM = 'VC_MOU_PP'
           HAVING COUNT(DT) = MAX(NDAY)
    ) AS TMP	


;


------------------------------------------------------------------------------
--CHECK THRESHOLD - PO DATA MB
------------------------------------------------------------------------------
         --==XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX  
SELECT A.DT

, SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' THEN SUM_OF_MOU ELSE 0 END) AS VC_DOM_MOU
, SUM(CASE WHEN CALL_TYPE_GRP = 'DATA' THEN CAST(SUM_OF_ACTL_VOL AS DECIMAL(18,2))/1048576 ELSE 0 END) AS DATA_MB

FROM DTPVTA.FCT_USG_DAIL A

INNER JOIN DTPVTA.DIM_CALL_TYPE B 
ON A.USG_SRVC_PROD_ID = B.USG_SRVC_PROD_ID
AND CALL_TYPE_GRP IN ('Voice', 'DATA')
AND CALL_NATION IN ('Domestic')

WHERE UPPER(INCMNG_OUTGNG_IND) = 'OUTGOING'
AND UPPER(USG_TYPE) NOT IN ('BONUS USAGE')
AND SRC = 'CDR'
AND DT BETWEEN DATE '2021-03-01' AND DATE '2021-05-31'

AND SUBR_TYPE = 'Postpaid'
GROUP BY 1
;

        --==XXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX  

	SELECT CASE WHEN ZEROIFNULL(SUM(1)) > 0 THEN 'Pass' ELSE 'NotPass' END AS VALIDATE_RESULT
	, ZEROIFNULL(SUM(1))
	FROM ( 
           SELECT COUNT(DT) AS NDT
           ,MAX(NDAY) AS MAX_NDAY
           --select *
            FROM (
                 SELECT A.DT AS DT
                 ,MAX(C.NO_DAY) AS NDAY
                 ,SUM(CAST(SUM_OF_ACTL_VOL AS DECIMAL(34,2))/1048576) AS NVAL
                 FROM DTPVTA.FCT_USG_DAIL AS A
                 INNER JOIN VOL_TEMP_DATE AS B
                 ON A.DT = B.RUN_DATE
            	 CROSS JOIN (SELECT COUNT(*) NO_DAY FROM VOL_TEMP_DATE) AS C
            	 INNER JOIN DTPVTA.DIM_CALL_TYPE AS D 
                 ON A.USG_SRVC_PROD_ID = D.USG_SRVC_PROD_ID
                 AND D.CALL_TYPE_GRP = 'DATA'
                 AND D.CALL_NATION = 'Domestic'                 
                 WHERE UPPER(INCMNG_OUTGNG_IND) = 'OUTGOING'
                 AND UPPER(USG_TYPE) NOT IN ('BONUS USAGE')
                 AND SRC = 'CDR'                 
                 AND SUBR_TYPE = 'Postpaid'                 
                 GROUP BY 1
				 
                )AS X
            INNER JOIN DTPVTA_DASH.CVM_PROCESS_CONF AS Y
            ON X.NVAL BETWEEN Y.VAL_MIN AND Y.VAL_MAX
            AND Y.REPORT_NM = 'Business_KPI_Summary'
            AND Y.PROCESS_CLASS = 'CHECK THRESHOLD'
            AND Y.OBJECT_NM = 'DTPVTA.FCT_USG_DAIL'
            AND Y.KEY_NM = 'DATA_MB_PO'
           HAVING COUNT(DT) = MAX(NDAY)
    ) AS TMP	


;


------------------------------------------------------------------------------
--CHECK THRESHOLD - PP VOICE MOU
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
                 ,SUM(CAST(SUM_OF_ACTL_VOL AS DECIMAL(34,2))/1048576) AS NVAL
                 FROM DTPVTA.FCT_USG_DAIL AS A
                 INNER JOIN VOL_TEMP_DATE AS B
                 ON A.DT = B.RUN_DATE
            	 CROSS JOIN (SELECT COUNT(*) NO_DAY FROM VOL_TEMP_DATE) AS C
            	 INNER JOIN DTPVTA.DIM_CALL_TYPE AS D 
                 ON A.USG_SRVC_PROD_ID = D.USG_SRVC_PROD_ID
                 AND D.CALL_TYPE_GRP = 'DATA'
                 AND D.CALL_NATION = 'Domestic'                 
                 WHERE UPPER(INCMNG_OUTGNG_IND) = 'OUTGOING'
                 AND UPPER(USG_TYPE) NOT IN ('BONUS USAGE')
                 AND SRC = 'CDR'                 
                 AND SUBR_TYPE = 'Prepaid'                 
                 GROUP BY 1
				 
                )AS X
            INNER JOIN DTPVTA_DASH.CVM_PROCESS_CONF AS Y
            ON X.NVAL BETWEEN Y.VAL_MIN AND Y.VAL_MAX
            AND Y.REPORT_NM = 'Business_KPI_Summary'
            AND Y.PROCESS_CLASS = 'CHECK THRESHOLD'
            AND Y.OBJECT_NM = 'DTPVTA.FCT_USG_DAIL'
            AND Y.KEY_NM = 'DATA_MB_PP'
           HAVING COUNT(DT) = MAX(NDAY)
    ) AS TMP	


;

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
WHERE CALENDAR_DATE BETWEEN  DATE'${DATE_DATE}' - (${DATE_DAY} - 1) AND DATE'${DATE_DATE}')
;

--========================================================================================
--## MAIN ETL
--========================================================================================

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

)ORDER BY PROVINCE_CD ,AMPHUR_CD ,TUMBON_CD
SEGMENTED BY HASH(PROVINCE_CD ,AMPHUR_CD ,TUMBON_CD) ALL NODES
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
  AND C.SUB_SRVC_TYPE = 'M2M'
  AND ACCT_TYPE_CD = 1
  --## 20210730 
  --AND ACCT_CLASS_CD = 'C'
  GROUP BY 1
 
)ORDER BY SUBR_ID
SEGMENTED BY HASH(SUBR_ID) ALL NODES
;



--DROP TABLE TEMP_SUBR_LOCN;

--CREATE VOLATILE MULTISET TABLE TEMP_SUBR_LOCN AS 
CREATE LOCAL TEMP TABLE TEMP_SUBR_LOCN  ON COMMIT PRESERVE ROWS AS 
(

  SELECT CAST(TO_CHAR(LOCN.DT,'YYYYMM') AS NUMERIC)   AS MNTH_ID
  , LOCN.SUBR_ID
  , COALESCE(PP_ZONE_EN  ,'unknown') AS REGION_EN	
  , COALESCE(MM.SIM_TYPE ,'Mass SIM') AS SIM_TYPE
  , CAST((CASE 
             --## 20210730 
  	         --WHEN MM.ACCT_CLASS_CD = 'C' AND C.SUBR_ID IS NOT NULL THEN 'Corporate - M2M' 
			 WHEN C.SUBR_ID IS NOT NULL THEN 'M2M'
			 
             WHEN MM.ACCT_CLASS_CD = 'C' THEN 'Corporate' 
  	         WHEN MM.ACCT_CLASS_CD = 'S' THEN 'SME' 
  	   ELSE 'Individual' END) AS VARCHAR(20))  AS ACCT_CLASS_NM	
  	   
  , CASE WHEN MM.ACCT_TYPE_CD = 0 THEN 'Prepaid' ELSE 'Postpaid' END AS ACCT_TYPE
  
  FROM DTPVTA.SNP_DAIL_SUBR_LOCN AS LOCN
  
  INNER JOIN DTPVTA.SNP_DAIL_SUBR_PROFL AS MM
  ON LOCN.SUBR_ID = MM.SUBR_ID
  AND LOCN.DT = MM.DT
  
  LEFT OUTER JOIN TEMP_CLSTR_MAST B1
  ON 
    CASE 
      WHEN CAST(TRIM(LOCN.L4W_PROVNC_CD) AS INT) > 0 THEN LOCN.L4W_PROVNC_CD
      WHEN LOCN.SWON_LOCN_PRTNR_ID IS NOT NULL THEN LOCN.SWON_PROVNC_CD
      WHEN COALESCE(LOCN.SIM_PROVNC_CD,'-1') <> '-1' THEN LOCN.SIM_PROVNC_CD
      ELSE COALESCE(LOCN.L4W_PROVNC_CD ,'-1') 
    END = B1.PROVINCE_CD
  AND 
    CASE 
       WHEN CAST(TRIM(LOCN.L4W_AMPHUR_CD) AS INT) > 0 THEN LOCN.L4W_AMPHUR_CD
       WHEN LOCN.SWON_LOCN_PRTNR_ID IS NOT NULL THEN LOCN.SWON_AMPHUR_CD
       WHEN COALESCE(LOCN.SIM_AMPHUR_CD,'-1') <> '-1' THEN LOCN.SIM_AMPHUR_CD
       ELSE COALESCE(LOCN.L4W_AMPHUR_CD,'-1') 
    END = B1.AMPHUR_CD
  AND 
    CASE 
       WHEN CAST(TRIM(LOCN.L4W_TMBN_CD) AS INT) > 0 THEN LOCN.L4W_TMBN_CD
       WHEN LOCN.SWON_LOCN_PRTNR_ID IS NOT NULL THEN LOCN.SWON_TMBN_CD
       WHEN COALESCE(LOCN.SIM_TMBN_CD,'-1') <> '-1' THEN LOCN.SIM_TMBN_CD
       ELSE COALESCE(LOCN.L4W_TMBN_CD,'-1') 
    END = B1.TUMBON_CD

  LEFT JOIN TEMP_CORP_M2M AS C
  ON LOCN.SUBR_ID = C.SUBR_ID
  
  WHERE LOCN.DT IN (SELECT MAX(RUN_DATE) FROM VOL_TEMP_RUN_DATE)
  AND LOCN.SBSCRPN_CLASS_CD NOT IN ('V', 'S')

)ORDER BY SUBR_ID
SEGMENTED BY HASH(SUBR_ID) ALL NODES
;



------------------------------------------------------------------------------------------
-- USAGE
------------------------------------------------------------------------------------------
--CREATE VOLATILE MULTISET TABLE TEMP_USAGE AS 
CREATE LOCAL TEMP TABLE TEMP_USAGE  ON COMMIT PRESERVE ROWS AS 
(

SELECT A.DT
, A.SUBR_ID
--20211021
, A.SUBR_TYPE


--## 20211105
--, SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' THEN SUM_OF_MOU ELSE 0 END) AS VC_DOM_MOU
--, SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' AND PROD_ID = -1  AND USG_REV = 0 THEN SUM_OF_MOU ELSE 0 END) AS VC_DOM_MAIN_MOU
--, SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' AND PROD_ID <> -1 THEN SUM_OF_MOU ELSE 0 END) AS VC_DOM_TOPPING_MOU
--, SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' AND PROD_ID = -1 AND USG_REV <> 0 THEN SUM_OF_MOU ELSE 0 END) AS VC_DOM_PAYGO_MOU
--
--, SUM(CASE WHEN CALL_TYPE_GRP = 'DATA' THEN CAST(SUM_OF_ACTL_VOL AS DECIMAL(18,2))/1048576 ELSE 0 END) AS DATA_MB
--, SUM(CASE WHEN CALL_TYPE_GRP = 'DATA' AND PROD_ID = -1  AND USG_REV = 0 THEN CAST(SUM_OF_ACTL_VOL AS DECIMAL(18,2))/1048576 ELSE 0 END) AS DATA_MAIN_MB
--, SUM(CASE WHEN CALL_TYPE_GRP = 'DATA' AND PROD_ID <> -1 THEN CAST(SUM_OF_ACTL_VOL AS DECIMAL(18,2))/1048576 ELSE 0 END) AS DATA_TOPPING_MB
--, SUM(CASE WHEN CALL_TYPE_GRP = 'DATA' AND PROD_ID = -1 AND USG_REV <> 0 THEN CAST(SUM_OF_ACTL_VOL AS DECIMAL(18,2))/1048576 ELSE 0 END) AS DATA_PAYGO_MB


, SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' THEN SUM_OF_MOU ELSE 0 END) AS VC_DOM_MOU
, SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' AND PROD_ID = -1  AND USG_REV <= 0 THEN SUM_OF_MOU ELSE 0 END) AS VC_DOM_MAIN_MOU
, SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' AND PROD_ID <> -1 AND USG_REV <= 0 THEN SUM_OF_MOU ELSE 0 END) AS VC_DOM_TOPPING_MOU
, SUM(CASE WHEN CALL_TYPE_GRP = 'Voice' AND USG_REV > 0 THEN SUM_OF_MOU ELSE 0 END) AS VC_DOM_PAYGO_MOU

, SUM(CASE WHEN CALL_TYPE_GRP = 'DATA' THEN CAST(SUM_OF_ACTL_VOL AS DECIMAL(18,2))/1048576 ELSE 0 END) AS DATA_MB
, SUM(CASE WHEN CALL_TYPE_GRP = 'DATA' AND PROD_ID = -1  AND USG_REV <= 0 THEN CAST(SUM_OF_ACTL_VOL AS DECIMAL(18,2))/1048576 ELSE 0 END) AS DATA_MAIN_MB
, SUM(CASE WHEN CALL_TYPE_GRP = 'DATA' AND PROD_ID <> -1 AND USG_REV <= 0 THEN CAST(SUM_OF_ACTL_VOL AS DECIMAL(18,2))/1048576 ELSE 0 END) AS DATA_TOPPING_MB
, SUM(CASE WHEN CALL_TYPE_GRP = 'DATA' AND USG_REV > 0 THEN CAST(SUM_OF_ACTL_VOL AS DECIMAL(18,2))/1048576 ELSE 0 END) AS DATA_PAYGO_MB


FROM DTPVTA.FCT_USG_DAIL A

INNER JOIN DTPVTA.DIM_CALL_TYPE B 
ON A.USG_SRVC_PROD_ID = B.USG_SRVC_PROD_ID
AND CALL_TYPE_GRP IN ('Voice', 'DATA')
AND CALL_NATION IN ('Domestic')

WHERE UPPER(INCMNG_OUTGNG_IND) = 'OUTGOING'
AND A.DT IN (SELECT RUN_DATE FROM VOL_TEMP_RUN_DATE)

AND UPPER(USG_TYPE) NOT IN ('BONUS USAGE')

AND SRC = 'CDR'
GROUP BY 1, 2, 3

)ORDER BY DT,SUBR_ID
SEGMENTED BY HASH(DT,SUBR_ID) ALL NODES
;




DELETE FROM ${DB_STAGE}.${RTG_TABLE_NAME} WHERE MTD_DATE = (SELECT MAX(RUN_DATE) AS MAX_RUN_DATE FROM VOL_TEMP_RUN_DATE);


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
SELECT  CAST(TO_CHAR(A.DT ,'YYYYMM') AS NUMERIC) AS MTD_MNTH_ID
, MAX_RUN_DATE AS MTD_DATE
--## 20211021 
, A.SUBR_TYPE AS  ACCT_TYPE
, ACCT_CLASS_NM
, SIM_TYPE
, REGION_EN       

, SUM(VC_DOM_MOU) AS VC_DOM_MOU
, SUM(VC_DOM_MAIN_MOU) AS VC_DOM_MAIN_MOU
, SUM(VC_DOM_TOPPING_MOU) AS VC_DOM_TOPPING_MOU
, SUM(VC_DOM_PAYGO_MOU) AS VC_DOM_PAYGO_MOU

, SUM(DATA_MB) AS DATA_MB
, SUM(DATA_MAIN_MB) AS DATA_MAIN_MB
, SUM(DATA_TOPPING_MB) AS DATA_TOPPING_MB
, SUM(DATA_PAYGO_MB) AS DATA_PAYGO_MB
,DATE'${DATE_DATE}' AS BUSINESS_DATE
FROM TEMP_USAGE A
INNER JOIN
(
SELECT MAX(RUN_DATE) AS MAX_RUN_DATE FROM VOL_TEMP_RUN_DATE
) AS AA
ON A.DT <= AA.MAX_RUN_DATE

INNER JOIN TEMP_SUBR_LOCN AS BB
ON A.SUBR_ID = BB.SUBR_ID

GROUP BY 1, 2, 3, 4, 5, 6
;


------------------------------------------------------------------------------------------
-- UPDATE
------------------------------------------------------------------------------------------
UPDATE ${DB_STAGE}.${RTG_TABLE_NAME}
SET --## 20211105
--VC_DOM_PAYGO_MOU = VC_DOM_PAYGO_MOU + VC_DOM_MAIN_MOU
 DATA_PAYGO_MB = DATA_PAYGO_MB + DATA_MAIN_MB
WHERE ACCT_TYPE = 'Prepaid'
AND MTD_DATE = (SELECT MAX(RUN_DATE) AS MAX_RUN_DATE FROM VOL_TEMP_RUN_DATE)
;


UPDATE ${DB_STAGE}.${RTG_TABLE_NAME}
SET --## 20211105
--VC_DOM_PAYGO_MOU = VC_DOM_PAYGO_MOU + VC_DOM_MAIN_MOU
 DATA_MAIN_MB = 0
WHERE ACCT_TYPE = 'Prepaid'
AND MTD_DATE = (SELECT MAX(RUN_DATE) AS MAX_RUN_DATE FROM VOL_TEMP_RUN_DATE)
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
				,SUM(VC_DOM_MOU) AS NVAR
				FROM DTPVTA_DASH.CVM_PERF_PX_USAG_MTD AS GA
				WHERE MTD_DATE IN (SELECT MAX(RUN_DATE) AS RUN_DATE FROM VOL_TEMP_RUN_DATE)
				GROUP BY 1) AS A
           LEFT JOIN DTPVTA_ADHOC.CVM_PROCESS_CONF AS CNF
           ON ( A.NVAR  < CNF.VAL_MIN 
              OR A.NVAR > CNF.VAL_MAX)
           WHERE CNF.REPORT_NM = 'Business_KPI_Summary'
           		AND CNF.OBJECT_NM =  'DTPVTA_DASH.CVM_PERF_PX_USAG_MTD'
           		AND CNF.PROCESS_CLASS = 'CHECK THRESHOLD'
		        AND CNF.KEY_NM = 'VC_DOM_MOU'
    ) AS TMP ;

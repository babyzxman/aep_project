/*#######################################################################
#  Script        :  Transform_OLAP_DASH_DASH_CVM_PERF_PX_GA_CHNL_MTD_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  CVM_PERF_PX_GA_CHNL_MTD
#  Team          :  BI
#  Developer     :  Krailas S.
#  SA            :  Tang
#  Description   :  PERFORMANCE POSTPAID Information Low DAILY
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3-DASH
#  Target Table  :  DTPVTA_DASH.CVM_PERF_PX_GA_CHNL_MTD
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
# ADD :: WHEN MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND MAP_RTR_TYPE = 'Van' AND MAP_RTR_SUB_TYPE = 'Van' THEN 'f) Postpaid VAN'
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
-- Profile
------------------------------------------------------------------------------------------

--DROP TABLE TEMP_CORP_M2M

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
 
)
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

)
;




--DROP TABLE TEMP_MAST_DMS_PRTNR_INFO;

--CREATE VOLATILE TABLE TEMP_MAST_DMS_PRTNR_INFO AS 
CREATE LOCAL TEMP TABLE TEMP_MAST_DMS_PRTNR_INFO  ON COMMIT PRESERVE ROWS AS 
(

SELECT *
FROM DTPVTA.MAST_DMS_PRTNR_INFO

) 
;



--DROP TABLE TEMP_MAST_DMS_PRTNR_INFO_CHNL;

--CREATE VOLATILE TABLE TEMP_MAST_DMS_PRTNR_INFO_CHNL AS 
CREATE LOCAL TEMP TABLE TEMP_MAST_DMS_PRTNR_INFO_CHNL  ON COMMIT PRESERVE ROWS AS 
(

SELECT *
FROM DTPVTA.CLSTR_DMS_PRTNR_MAPP_CHANNEL

)
;


------------------------------------------------------------------------------------------
-- PREPAID GA
------------------------------------------------------------------------------------------
DELETE FROM ${DB_STAGE}.${RTG_TABLE_NAME} WHERE MTD_DATE = (SELECT MAX(RUN_DATE) AS MAX_RUN_DATE FROM VOL_TEMP_RUN_DATE);

--## 20210216
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}

	SELECT
     CAST(TO_CHAR(A.DAY_ID ,'YYYYMM') AS NUMERIC)  AS MTD_MNTH_ID
    , B.MAX_RUN_DATE AS MTD_DATE
    , 'Prepaid' AS ACCT_TYPE
	
	, CASE 
		WHEN AA.SIM_SPCL_TYPE_NM LIKE '%MM%' OR UPPER(AA.SIM_SPCL_TYPE_NM) LIKE '%MYANMAR%'  OR UPPER(AA.SIM_SPCL_TYPE_NM) LIKE '%BURMESE%' OR AA.SIM_SPCL_TYPE_CD IN ('D21', 'D22', 'D23') THEN 'Migrant SIM' --'Myanmar'
		WHEN AA.SIM_SPCL_TYPE_NM LIKE '%CM%' OR UPPER(AA.SIM_SPCL_TYPE_NM) LIKE '%CAMBODIA%' OR UPPER(AA.SIM_SPCL_TYPE_NM) LIKE '%KHMER%' THEN  'Migrant SIM' --'Cambodia'
		WHEN UPPER(AA.SIM_SPCL_TYPE_NM) LIKE '%TOUR%' OR UPPER(AA.SIM_SPCL_TYPE_NM) LIKE '%FOREIGN%' OR UPPER(AA.SIM_SPCL_TYPE_NM) LIKE '%HOLIDAY%' OR UPPER(AA.SIM_SPCL_TYPE_NM) like '%TOURGUIDE%'  THEN 'Tourist'
		    ELSE 'Mass SIM' 
	  END AS SIM_TYPE

    , COALESCE(B1.PP_ZONE_EN  ,'unknown') AS REGION_EN	
  
	, CASE 
		 WHEN RTR.PRTNR_NM LIKE '%Tesco Lotus (Hypermart)%' THEN 'Modern Trade'
		 WHEN C.MAP_PRTNR_CHNL_TYPE = 'Retail'  THEN 'Retail Sales'
		 WHEN C.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND C.MAP_PRTNR_CHNL_SUB_TYPE = 'Direct sales' THEN 'Direct Sales'
		 WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_TYPE = 'dtac center FOFO' THEN 'FOFO'
		 WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND (C.MAP_RTR_TYPE = 'dtac express' OR C.MAP_RTR_TYPE = 'dtac hall')  THEN 'dtac Hall'
		 WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_TYPE = 'dtac center COCO' THEN 'COCO'
		 WHEN C.MAP_PRTNR_CHNL_TYPE = 'Partner' AND C.MAP_PRTNR_CHNL_SUB_TYPE = 'Wholesales & Alternative' THEN 'Whole Sales'
		 WHEN C.MAP_PRTNR_CHNL_TYPE = 'Partner' AND C.MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'Modern Trade'
		 WHEN C.MAP_PRTNR_CHNL_TYPE = 'Partner' AND C.MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'Key Account'
		 ELSE 'Other' 
	  END AS CHANNEL

	, CASE WHEN ACTVN > 0 THEN 'Sale' WHEN PORT_IN > 0 THEN 'Port In' END AS SWON_TYPE
	
	, SUM(1) AS GROSSADD
	,DATE'${DATE_DATE}' AS BUSINESS_DATE
	FROM DTPVTA.CLSTR_DAIL_NET_ADD AS A
	
	LEFT OUTER JOIN DTPVTA.DIM_SUBR_PROFL MM 
	ON A.SUBR_ID = MM.SUBR_ID
	
	LEFT OUTER JOIN DTPVTA.DIM_SIM_SPCL_TYPE AA 
	ON MM.SIM_SPCL_TYPE_CD = AA.SIM_SPCL_TYPE_CD

	LEFT OUTER JOIN TEMP_MAST_DMS_PRTNR_INFO_CHNL AS C
	ON A.RTR_ID = C.PRTNR_ID

	LEFT OUTER JOIN TEMP_MAST_DMS_PRTNR_INFO AS RTR
	ON A.RTR_ID = RTR.PRTNR_ID
	LEFT OUTER JOIN TEMP_MAST_DMS_PRTNR_INFO AS DTR
	ON A.DTR_ID = DTR.PRTNR_ID

	LEFT OUTER JOIN TEMP_CLSTR_MAST B1
	ON A.PROVNC_CD = B1.PROVINCE_CD
	AND A.AMPHUR_CD = B1.AMPHUR_CD
	AND A.TMBN_CD = B1.TUMBON_CD

    CROSS JOIN  (SELECT MAX(RUN_DATE) AS MAX_RUN_DATE FROM VOL_TEMP_RUN_DATE) AS B

	WHERE A.DAY_ID IN (SELECT RUN_DATE FROM VOL_TEMP_RUN_DATE)
	AND ZEROIFNULL(ACTVN) + ZEROIFNULL(PORT_IN) > 0
	AND A.ACCT_TYPE_CD = 0	
	
    GROUP BY 1, 2, 3, 4, 5, 6, 7
;



INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}

  SELECT CAST(TO_CHAR(DAY_ID,'YYYYMM') AS NUMERIC)  AS MTD_MNTH_ID
  , AA.MAX_RUN_DATE AS MTD_DATE
  , CASE WHEN A.ACCT_TYPE_CD = 0 THEN 'Prepaid' ELSE 'Postpaid' END AS ACCT_TYPE
  , CAST((CASE 
             --## 20210730 
  	         --WHEN A.ACCT_CLASS_CD = 'C' AND E.SUBR_ID IS NOT NULL THEN 'Corporate - M2M' 
			 WHEN E.SUBR_ID IS NOT NULL THEN 'M2M' 
			 
             WHEN A.ACCT_CLASS_CD = 'C' THEN 'Corporate' 
  	         WHEN A.ACCT_CLASS_CD = 'S' THEN 'SME' 
  	   ELSE 'Individual' END) AS VARCHAR(20))  AS ACCT_CLASS_NM	
  , COALESCE(B.PP_ZONE_EN  ,'unknown') AS REGION_EN	
  
  , CASE 
      WHEN A.CHNL = 'Call center' THEN 'Call center'
      WHEN A.CHNL = 'SelfService' THEN 'SelfService'
      WHEN A.CHNL IN ('OnlineMedia','OnlineStore','Online') THEN 'Digital'
  
      WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_TYPE = 'dtac center FOFO'  THEN 'FOFO'
      WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_TYPE = 'dtac hall' AND C.MAP_RTR_SUB_TYPE <> 'Postpaid VAN' THEN 'dtac Hall'
      WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_TYPE = 'dtac center COCO' THEN 'COCO'
      WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_TYPE = 'dtac express' THEN 'dtac Express'
	  --##20210504 
      --WHEN C.MAP_PRTNR_CHNL_TYPE = 'Retail'  AND C.MAP_RTR_SUB_TYPE = 'Blue Shop' THEN 'Blue Shop'
      WHEN C.MAP_PRTNR_CHNL_TYPE = 'Retail'  AND ( UPPER(C.MAP_RTR_SUB_TYPE) LIKE '%BLUE SHOP%' OR UPPER(C.MAP_RTR_SUB_TYPE) in ('FIGHTBACK – BLUE SHOP','FIGHTBACK – SIM WHOLESALES','FIGHTBACK & WIN BACK -  BLUE SHOP','FIGHTBACK & WIN BACK -  SIM WHOLESALES','SIM WHOLESALES','WIN BACK -  BLUE SHOP')) THEN 'Blue Shop'
      WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_TYPE = 'dtac hall' AND C.MAP_RTR_SUB_TYPE = 'Postpaid VAN' THEN 'Postpaid VAN'
	  WHEN C.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND C.MAP_RTR_TYPE = 'Van' AND C.MAP_RTR_SUB_TYPE = 'Van' THEN 'Postpaid VAN'
      WHEN C.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND C.MAP_PRTNR_CHNL_SUB_TYPE = 'Event' THEN 'Key Account'
      WHEN C.MAP_PRTNR_CHNL_TYPE = 'Partner' AND C.MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'Key Account'
      WHEN C.MAP_PRTNR_CHNL_TYPE = 'Partner' AND C.MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'Modern Trade'
      WHEN C.MAP_PRTNR_CHNL_TYPE = 'SME' THEN 'SME'
      WHEN SGMT_CD = 3000 AND COALESCE(CORP_M2M,0) = 0 THEN 'SME'
      WHEN SGMT_CD = 1000 AND COALESCE(CORP_M2M,0) = 0 THEN 'Corp'
      WHEN (SGMT_CD = 3000 OR SGMT_CD = 1000) AND COALESCE(CORP_M2M,0) = 1 THEN 'Corp M2M'
      ELSE 'Other' 
    END AS CHANNEL 
  , CASE WHEN ACTVN > 0 THEN 'Sale' WHEN PORT_IN > 0 THEN 'Port In' WHEN PP2PO > 0 THEN 'Pre to Post' END AS SWON_TYPE
  
  , SUM(1) AS GROSSADD
  ,DATE'${DATE_DATE}' AS BUSINESS_DATE
  FROM DTPVTA.CLSTR_DAIL_NET_ADD A
  
  CROSS JOIN  (SELECT MAX(RUN_DATE) AS MAX_RUN_DATE FROM VOL_TEMP_RUN_DATE) AS AA
  
  LEFT OUTER JOIN TEMP_MAST_DMS_PRTNR_INFO_CHNL C
  ON A.RTR_ID = C.PRTNR_ID
  LEFT OUTER JOIN TEMP_MAST_DMS_PRTNR_INFO D
  ON A.RTR_ID = D.PRTNR_ID
  
  LEFT OUTER JOIN TEMP_CLSTR_MAST B
  ON A.PROVNC_CD = B.PROVINCE_CD
  AND A.AMPHUR_CD = B.AMPHUR_CD
  AND A.TMBN_CD = B.TUMBON_CD
  
  LEFT JOIN TEMP_CORP_M2M AS E
  ON A.SUBR_ID = E.SUBR_ID
  
  WHERE COALESCE(ACTVN,0) + COALESCE(PORT_IN,0) + COALESCE(PP2PO,0) > 0
  AND A.DAY_ID IN (SELECT RUN_DATE FROM VOL_TEMP_RUN_DATE)
  AND A.ACCT_TYPE_CD = 1 /* Postpaid */
  GROUP BY 1, 2, 3, 4, 5, 6, 7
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
				,SUM(GROSSADD) AS NVAR
				FROM DTPVTA_DASH.CVM_PERF_PX_GA_CHNL_MTD AS GA
				WHERE MTD_DATE IN (SELECT MAX(RUN_DATE) AS RUN_DATE FROM VOL_TEMP_RUN_DATE)
				GROUP BY 1) AS A
           LEFT JOIN DTPVTA_DASH.CVM_PROCESS_CONF AS CNF
           ON ( A.NVAR  < CNF.VAL_MIN 
              OR A.NVAR > CNF.VAL_MAX)
           WHERE CNF.REPORT_NM = 'Business_KPI_Summary'
           		AND CNF.OBJECT_NM =  'DTPVTA_DASH.CVM_PERF_PX_GA_CHNL_MTD'
           		AND CNF.PROCESS_CLASS = 'CHECK THRESHOLD'
		        AND CNF.KEY_NM = 'GROSSADD'
    ) AS TMP ;

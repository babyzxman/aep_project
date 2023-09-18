-- ======================================================================================================================
-- Script Name    : Transform_OLAP_FIN_FIN_DAIL_OB_CTRN_KPI_001.sql
-- Project        :
-- Area           : Campaign
-- Source table   : ${DB_AGG}.DAIL_CTRN_PP_REVN_TTL
--                : ${DB_AGG}.DAIL_CTRN_PX_ACTV
-- Target table   : ${DB_AGG}.DAIL_OB_CTRN_KPI
--
-- VARIABLE {DB_RUNNING} -> VERTICA
-- VARIABLE {DB_STAGE}   -> DTPVTT
-- VARIABLE {DB_ODS}     -> DTPVTO
-- VARIABLE ${DB_AGG}     -> DTPVTA
-- VARIABLE {DB_TRG}     -> DTPVTC
-- VARIABLE {DB_COMMON}  -> DTPVTC
-- VARIABLE {DB_BASE}    -> DTPVTB
--
-- Author         : Kanokwan R.
-- Change History :
-- Change Date  Changed By             Change Description
-- -----------  ---------------------  ---------------------------------------------------------------------------------
-- 17-02-2023   Kanokwan R.               Create Version 1.0
-- 01-06-2023   Kanokwan R.               Change condition
--                                        1 level Region change Area Code to use column T_ZONE_CD 
--                                        2 level province from 77 province to be sale cluster 
--                                          - AREA_CD  = T_HOP_CD 
--                                          - AREA DESC = T_HOP_NM  
-- 18-07-2023   Watcharin KO.             Change ACTV_CITRINE_NSUBR to ACTV_USAGE_NSUBR
-- =====================================================================================================================

/* -------------------------------------------------------------
 -- MTD CALENDAR
----------------------------------------------------------------*/
DROP TABLE IF EXISTS MTD_CALENDAR;
CREATE LOCAL TEMP TABLE MTD_CALENDAR 
(
    MNTH_ID INT,
    MNTH_ID_TXT VARCHAR(20),
    MAX_DAY_ID DATE,
    MIN_DAY_ID DATE
) ON COMMIT PRESERVE ROWS;

INSERT INTO MTD_CALENDAR 
SELECT CAST(TO_CHAR(DATE'${DATE_DATE}' ,'YYYYMM')AS INT) AS MNTH_ID 
      ,CAST('CURR-MTD' AS VARCHAR(20)) AS MNTH_ID_TXT 
      ,DATE'${DATE_DATE}' AS MAX_DAY_ID 
      ,CAST(NULL AS DATE) AS MIN_DAY_ID 
FROM DUAL;

INSERT INTO MTD_CALENDAR 
SELECT CAST(TO_CHAR(DATE'${DATE_DATE}' -10 ,'YYYYMM')AS INT) AS MNTH_ID 
      ,CAST('PREV-MTD' AS VARCHAR(20)) AS MNTH_ID_TXT 
      ,LAST_DAY((DATE'${DATE_DATE}' - 10)::DATE ) AS MAX_DAY_ID 
      ,DATE'${DATE_DATE}' - 10 AS MIN_DAY_ID 
FROM DUAL;

DELETE FROM MTD_CALENDAR
WHERE MNTH_ID_TXT = 'PREV-MTD'
AND MNTH_ID = (SELECT MNTH_ID FROM MTD_CALENDAR WHERE MNTH_ID_TXT = 'CURR-MTD' GROUP BY 1);

DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_MTD_CALENDAR_CTRN_KPI;

CREATE TABLE ${DB_STAGE}.TEMP_MTD_CALENDAR_CTRN_KPI AS 
(
SELECT B.MNTH_ID AS MTD_MNTH_ID
      ,B.MNTH_ID_TXT
      ,B.MAX_DAY_ID AS MTD_DATE
      ,A.GREG_DT_DT AS DAY_ID
	  
FROM ${DB_AGG}.GEOG_CLDR AS A
INNER JOIN MTD_CALENDAR AS B
ON A.GREG_DT_DT <= B.MAX_DAY_ID
AND CAST(TO_CHAR(A.GREG_DT_DT,'YYYYMM') AS INT) = CAST(TO_CHAR(B.MAX_DAY_ID,'YYYYMM') AS INT)
);

/*-------------------------------------------------------------
 --CREATE TEMPORARY TABLE => Find AREA
----------------------------------------------------------------*/
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_AREA_CTRN_KPI;
CREATE TABLE ${DB_STAGE}.TEMP_AREA_CTRN_KPI AS
SELECT * 
FROM (
--Nation wide
SELECT 'P' AS AREA_CD,
       'Nationwide' AS AREA_DESC,
       'P' AS AREA_TYPE,
	   'P' AS AREA_KEY

UNION

--Region
--Change to area code true
SELECT  /*CASE WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'BMA-EAST' THEN '1'
             WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'BMA-WEST' THEN '2'
             WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'CW'       THEN '3'
             WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'E'        THEN '4'
             WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'N'        THEN '5'
             WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'NE-1'     THEN '6'
             WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'NE-2'     THEN '7'
             WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'S'        THEN '8'
             ELSE '99'
        END AS AREA_CD*/
		T_ZONE_CD AS AREA_CD
       ,CASE WHEN PROVINCE_CD < '0' THEN 'unknown'
        	 WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'BMA-EAST' THEN 'BMA-East'
             WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'BMA-WEST' THEN 'BMA-West'
             WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'CW'       THEN 'CW'
             WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'E'        THEN 'E'
             WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'N'        THEN 'N'
             WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'NE-1'     THEN 'NE-1'
             WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'NE-2'     THEN 'NE-2'
             WHEN REPLACE(UPPER(ZONE_EN),' ','') = 'S'        THEN 'S'
        	 ELSE 'unknown' 
        END AS AREA_DESC
       ,'G' AS AREA_TYPE
	   ,'G' AS AREA_KEY

FROM ${DB_AGG}.ODS_DEF_CLSTR_MAST_POPP 
WHERE CAST(REC_END_DT AS DATE) = DATE'9999-12-31'
GROUP BY 1,2

UNION ALL

/*
SELECT PROVINCE_CD AS AREA_CD
      ,CASE WHEN PROVINCE_CD < '0' THEN 'unknown' ELSE PROVINCE_EN END AS AREA_DESC
      ,'H' AS AREA_TYPE

FROM ${DB_AGG}.ODS_DEF_CLSTR_MAST_POPP
WHERE CAST(REC_END_DT AS DATE) = DATE'9999-12-31'
GROUP BY 1,2

) AS A
ORDER BY AREA_TYPE,AREA_CD,AREA_DESC ;
*/

--Province
--Cluster : Change to area code and description true
SELECT T_HOP_CD AS AREA_CD
	,CASE WHEN PROVINCE_CD < '0' THEN 'unknown' ELSE T_HOP_NM END AS AREA_DESC
    ,'H' AS AREA_TYPE
	,PROVINCE_CD||AMPHUR_CD||TUMBON_CD AS AREA_KEY

FROM ${DB_AGG}.ODS_DEF_CLSTR_MAST_POPP
WHERE CAST(REC_END_DT AS DATE) = DATE'9999-12-31'
GROUP BY 1,2,3,4

) AS A
ORDER BY AREA_TYPE,AREA_CD,AREA_DESC ;

/*-------------------------------------------------------------
 --Clear data table amount
----------------------------------------------------------------*/
TRUNCATE TABLE ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION;

/*------------------- Nation wide ----------------------*/
 /* -------------------------------------------------------------
 --Insert data : Prepay Revenue
 ----------------------------------------------------------------*/ 
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
 ,METRIC_CD
 ,METRIC_NAME
 ,METRIC_VALUE
 ,COMP_CD
 ,VERSION
 ,AREA_CD
 ,AREA_DESC
 ,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
       ,'DB1R000100'	AS METRIC_CD
       ,'Prepay Revenue' AS METRIC_NAME
       ,SUM(IFNULL(TTL_REVN_AF_SHAR_AMNT,0))	AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
	   
FROM ${DB_AGG}.DAIL_CTRN_PP_REVN_TTL

WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Prepay New Revenue
 ----------------------------------------------------------------*/ 
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
 ,METRIC_CD
 ,METRIC_NAME
 ,METRIC_VALUE
 ,COMP_CD
 ,VERSION
 ,AREA_CD
 ,AREA_DESC
 ,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
       ,'DB1R000101'	AS METRIC_CD
       ,'Prepay New Revenue' AS METRIC_NAME
       ,SUM(IFNULL(TTL_REVN_AF_SHAR_AMNT,0))	AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
	   
FROM ${DB_AGG}.DAIL_CTRN_PP_REVN_TTL

WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND AOU_CTRN_SEG = 'InYear' 
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Prepay Existing Revenue
 ----------------------------------------------------------------*/ 
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
 ,METRIC_CD
 ,METRIC_NAME
 ,METRIC_VALUE
 ,COMP_CD
 ,VERSION
 ,AREA_CD
 ,AREA_DESC
 ,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
       ,'DB1R000102'	AS METRIC_CD
       ,'Prepay Existing Revenue' AS METRIC_NAME
       ,SUM(IFNULL(TTL_REVN_AF_SHAR_AMNT,0))	AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
	   
FROM ${DB_AGG}.DAIL_CTRN_PP_REVN_TTL

WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND AOU_CTRN_SEG = 'OverYear' 
GROUP BY 1,2,3,5,6,7,8,9
;

 /* -------------------------------------------------------------
 --Insert data : Prepay Topping
 ----------------------------------------------------------------*/ 
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
,METRIC_CD
,METRIC_NAME
,METRIC_VALUE
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
       ,'DB1R000200'	AS METRIC_CD
       ,'Prepay Topping' AS METRIC_NAME
       ,SUM(IFNULL(FEE_TOPPING_AF_SHAR_AMNT,0))	AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE

FROM ${DB_AGG}.DAIL_CTRN_PP_REVN_TTL

WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND   SUBR_TYPE = 'Prepaid'
GROUP BY 1,2,3,5,6,7,8,9
;

 /* -------------------------------------------------------------
 --Insert data : Prepay Pay per use
 ----------------------------------------------------------------*/ 
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
,METRIC_CD
,METRIC_NAME
,METRIC_VALUE
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
       ,'DB1R000300'	AS METRIC_CD
       ,'Prepay Pay per use' AS METRIC_NAME
       ,SUM(IFNULL(PAYGO_VC_DOM_AF_SHAR_AMNT,0) + IFNULL(PAYGO_SMS_DOM_AF_SHAR_AMNT,0) + IFNULL(PAYGO_MMS_DOM_AF_SHAR_AMNT,0) + IFNULL(PAYGO_DATA_DOM_AF_SHAR_AMNT,0) + IFNULL(PAYGO_VC_IDD_AF_SHAR_AMNT,0)
          + IFNULL(PAYGO_SMS_IDD_AF_SHAR_AMNT,0) + IFNULL(PAYGO_MMS_IDD_AF_SHAR_AMNT,0) + IFNULL(PAYGO_DATA_IDD_AF_SHAR_AMNT,0) + IFNULL(PAYGO_VC_IR_AF_SHAR_AMNT,0) + IFNULL(PAYGO_SMS_IR_AF_SHAR_AMNT,0)
          + IFNULL(PAYGO_MMS_IR_AF_SHAR_AMNT,0) + IFNULL(PAYGO_DATA_IR_AF_SHAR_AMNT,0) + IFNULL(PAYGO_CPA_AF_SHAR_AMNT,0) + IFNULL(PAYGO_CPA_PRTL_AF_SHAR_AMNT,0) + IFNULL(PAYGO_RBT_AF_SHAR_AMNT,0)
          + IFNULL(PAYGO_DOB_AF_SHAR_AMNT,0) + IFNULL(PAYGO_AUDIO_TEXT_AF_SHAR_AMNT,0) + IFNULL(PAYGO_VOICE_MAIL_AF_SHAR_AMNT,0) + IFNULL(PAYGO_OTHR_AF_SHAR_AMNT,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
	   
FROM ${DB_AGG}.DAIL_CTRN_PP_REVN_TTL

WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,5,6,7,8,9
;

 /* -------------------------------------------------------------
 --Insert data : Prepay Other Revenue
 ----------------------------------------------------------------*/ 
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
,METRIC_CD
,METRIC_NAME
,METRIC_VALUE
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
      ,'DB1R000400' AS METRIC_CD
      ,'Prepay Other Revenue'	AS METRIC_NAME
      ,SUM(COALESCE(FEE_CHNG_PKG_AF_SHAR_AMNT,0)
         + COALESCE(FEE_SOS_AF_SHAR_AMNT,0)
         + COALESCE(FEE_EXCH_AF_SHAR_AMNT,0)
         + COALESCE(FEE_BLNC_TNFR_AF_SHAR_AMNT,0)
         + COALESCE(OTHR_EXPR_BLNC_AF_SHAR_AMNT,0)
         + COALESCE(OTHR_BONS_PRELOAD_AF_SHAR_AMNT,0)
         + COALESCE(OTHR_BONS_IN_MAIN_AF_SHAR_AMNT,0)
         + COALESCE(OTHR_SIM_SRVC_AF_SHAR_AMNT,0)) AS METRIC_VALUE		 
      ,'DTAC' AS COMP_CD
      ,'A' AS VERSION
      ,'P' AS AREA_CD
      ,'Nationwide'  AS AREA_DESC
      ,'P' AS AREA_TYPE
	  
FROM ${DB_AGG}.DAIL_CTRN_PP_REVN_TTL

WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,5,6,7,8,9
;


 /* -------------------------------------------------------------
 --Insert data : Prepay Activation sub
 ----------------------------------------------------------------*/ 
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
,METRIC_CD
,METRIC_NAME
,METRIC_VALUE
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
      ,'DB1S000101'	AS METRIC_CD
      ,'Prepay Activation sub' AS METRIC_NAME
      ,SUM(IFNULL(PP_GA_SALE_NSUBR,0) + IFNULL(PP_GA_PORT_IN_NSUBR,0)) AS METRIC_VALUE
      ,'DTAC' AS COMP_CD
      ,'A' AS VERSION
      ,'P' AS AREA_CD
      ,'Nationwide'  AS AREA_DESC
      ,'P' AS AREA_TYPE
	  
FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV

WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,5,6,7,8,9
;

 /* -------------------------------------------------------------
 --Insert data : Prepay New sub
 ----------------------------------------------------------------*/ 
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
,METRIC_CD
,METRIC_NAME
,METRIC_VALUE
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
       ,'DB1S000100' AS METRIC_CD
       ,'Prepay New sub' AS METRIC_NAME
       ,SUM(IFNULL(PP_GA_SALE_NSUBR,0) + IFNULL(PP_GA_PORT_IN_NSUBR,0) + IFNULL(PP_GA_PO2PP_NSUBR,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
	   
FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV

WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,5,6,7,8,9
;

 /* -------------------------------------------------------------
 --Insert data : Prepay Churn sub
 ----------------------------------------------------------------*/ 
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
,METRIC_CD
,METRIC_NAME
,METRIC_VALUE
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
       ,'DB1S000200' AS METRIC_CD
       ,'Prepay Churn Sub'	AS METRIC_NAME
       ,SUM(IFNULL(PP_CHRN_CLSE_NSUBR,0) + IFNULL(PP_CHRN_FRCE_NSUBR,0) + IFNULL(PP_CHRN_PORT_OUT_NSUBR,0) + IFNULL(PP_CHRN_PP2PO_NSUBR,0) + IFNULL(PP_CHRN_SLNT90D_NSUBR,0) + IFNULL(PP_CHRN_REJOINER_NSUBR,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
	   
FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV

WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,5,6,7,8,9
;

 /* -------------------------------------------------------------
 --Insert data : Prepay Revenue Subs
 ----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
,METRIC_CD
,METRIC_NAME
,METRIC_VALUE
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
       ,'DB1S000600'	AS METRIC_CD
       ,'Prepay Revenue Subs'	AS METRIC_NAME
       ,CASE WHEN DAY_ID >= '2023-02-01'::DATE THEN SUM(IFNULL(ACTV_CALLER_NSUBR,0)) ELSE 0 END AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE

FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV

WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND SUBR_TYPE = 'Prepaid'
GROUP BY 1,2,3,5,6,7,8,9
;

 /* -------------------------------------------------------------
 --Insert data : Postpaid activation sub
 ----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
,METRIC_CD
,METRIC_NAME
,METRIC_VALUE
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
      ,'DB2S000100' AS METRIC_CD
      ,'Postpaid activation sub' AS METRIC_NAME
      ,SUM(IFNULL(PO_GA_SALE_NSUBR,0) + IFNULL(PO_GA_PORT_IN_NSUBR,0) + IFNULL(PO_GA_PP2PO_NSUBR,0)) AS METRIC_VALUE
      ,'DTAC' AS COMP_CD
      ,'A' AS VERSION
      ,'P' AS AREA_CD
      ,'Nationwide'  AS AREA_DESC
      ,'P' AS AREA_TYPE
	  
FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV

WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,5,6,7,8,9
;

 /* -------------------------------------------------------------
 --Insert data : Postpaid Churn Sub
 ----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
,METRIC_CD
,METRIC_NAME
,METRIC_VALUE
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
      ,'DB2S000200' AS METRIC_CD
      ,'Postpaid Churn Sub'	AS METRIC_NAME
      ,SUM(IFNULL(PO_CHRN_CLSE_NSUBR,0) + IFNULL(PO_CHRN_FRCE_NSUBR,0) + IFNULL(PO_CHRN_PORT_OUT_NSUBR,0) + IFNULL(PO_CHRN_PO2PP_NSUBR,0)) AS METRIC_VALUE
      ,'DTAC' AS COMP_CD
      ,'A' AS VERSION
      ,'P' AS AREA_CD
      ,'Nationwide'  AS AREA_DESC
      ,'P' AS AREA_TYPE

FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV

WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,5,6,7,8,9
;

 /* -------------------------------------------------------------
 --Insert data : Postpaid net add
 ----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
,METRIC_CD
,METRIC_NAME
,METRIC_VALUE
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
      ,'DB2S000400' AS METRIC_CD
      ,'Postpaid net add' AS METRIC_NAME
      ,SUM((IFNULL(PO_GA_SALE_NSUBR,0) + IFNULL(PO_GA_PORT_IN_NSUBR,0) + IFNULL(PO_GA_PP2PO_NSUBR,0)) - 
	       (IFNULL(PO_CHRN_CLSE_NSUBR,0) + IFNULL(PO_CHRN_FRCE_NSUBR,0) + IFNULL(PO_CHRN_PORT_OUT_NSUBR,0) + IFNULL(PO_CHRN_PO2PP_NSUBR,0))) AS METRIC_VALUE
      ,'DTAC' AS COMP_CD
      ,'A' AS VERSION
      ,'P' AS AREA_CD
      ,'Nationwide'  AS AREA_DESC
      ,'P' AS AREA_TYPE

FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV

WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,5,6,7,8,9
;

 /* -------------------------------------------------------------
 --Insert data : Postpaid Active Subs
 ----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
,METRIC_CD
,METRIC_NAME
,METRIC_VALUE
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
       ,'DB2S000500' AS METRIC_CD
       ,'Postpaid Active Subs'	AS METRIC_NAME
       ,CASE WHEN DAY_ID >= '2023-02-01'::DATE THEN SUM(IFNULL(ACTV_TELENOR_NSUBR,0)) ELSE 0 END AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
	   
FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV

WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND SUBR_TYPE = 'Postpaid'
GROUP BY 1,2,3,5,6,7,8,9
;

 /* -------------------------------------------------------------
 --Insert data : Postpaid activation sub B2C
 ----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
,METRIC_CD
,METRIC_NAME
,METRIC_VALUE
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
       ,'DB2S010100'	AS METRIC_CD
       ,'Postpaid activation sub B2C'	AS METRIC_NAME
       ,SUM(IFNULL(PO_GA_SALE_NSUBR,0) + IFNULL(PO_GA_PORT_IN_NSUBR,0) + IFNULL(PO_GA_PP2PO_NSUBR,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV

WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND ACCT_CLASS_CD = 'I'
GROUP BY 1,2,3,5,6,7,8,9
;

 /* -------------------------------------------------------------
 --Insert data : Postpaid Churn Sub B2C
 ----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
,METRIC_CD
,METRIC_NAME
,METRIC_VALUE
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
       ,'DB2S010200' AS METRIC_CD
       ,'Postpaid Churn Sub B2C' AS METRIC_NAME
       ,SUM(IFNULL(PO_CHRN_CLSE_NSUBR,0) + IFNULL(PO_CHRN_FRCE_NSUBR,0) + IFNULL(PO_CHRN_PORT_OUT_NSUBR,0) + IFNULL(PO_CHRN_PO2PP_NSUBR,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
	   
FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV

WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND ACCT_CLASS_CD = 'I'
GROUP BY 1,2,3,5,6,7,8,9
;

 /* -------------------------------------------------------------
 --Insert data : Postpaid Net Add B2C
 ----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
,METRIC_CD
,METRIC_NAME
,METRIC_VALUE
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
      ,'DB2S010400' AS METRIC_CD
      ,'Postpaid Net Add B2C'	AS METRIC_NAME
      ,SUM((IFNULL(PO_GA_SALE_NSUBR,0) + IFNULL(PO_GA_PORT_IN_NSUBR,0) + IFNULL(PO_GA_PP2PO_NSUBR,0)) 
         - (IFNULL(PO_CHRN_CLSE_NSUBR,0) + IFNULL(PO_CHRN_FRCE_NSUBR,0) + IFNULL(PO_CHRN_PORT_OUT_NSUBR,0) + IFNULL(PO_CHRN_PO2PP_NSUBR,0)))AS METRIC_VALUE
      ,'DTAC' AS COMP_CD
      ,'A' AS VERSION
      ,'P' AS AREA_CD
      ,'Nationwide'  AS AREA_DESC
      ,'P' AS AREA_TYPE
	  
FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV

WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND ACCT_CLASS_CD = 'I'
GROUP BY 1,2,3,5,6,7,8,9
;

 /* -------------------------------------------------------------
 --Insert data : Postpaid Active Subs B2C
 ----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
,METRIC_CD
,METRIC_NAME
,METRIC_VALUE
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
      ,'DB2S010500' AS METRIC_CD
      ,'Postpaid Active Subs B2C' AS METRIC_NAME
      ,CASE WHEN DAY_ID >= '2023-02-01'::DATE THEN SUM(IFNULL(ACTV_TELENOR_NSUBR,0)) ELSE 0 END AS METRIC_VALUE
      ,'DTAC' AS COMP_CD
      ,'A' AS VERSION
      ,'P' AS AREA_CD
      ,'Nationwide'  AS AREA_DESC
      ,'P' AS AREA_TYPE
FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV

WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND SUBR_TYPE = 'Postpaid'
AND ACCT_CLASS_CD = 'I'
GROUP BY 1,2,3,5,6,7,8,9
;

 /* -------------------------------------------------------------
 --Insert data : Postpaid activation sub B2B
 ----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
,METRIC_CD
,METRIC_NAME
,METRIC_VALUE
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
      ,'DB2S020100' AS METRIC_CD
      ,'Postpaid activation sub B2B'	AS METRIC_NAME
      ,SUM(IFNULL(PO_GA_SALE_NSUBR,0) + IFNULL(PO_GA_PORT_IN_NSUBR,0) + IFNULL(PO_GA_PP2PO_NSUBR,0)) AS METRIC_VALUE
      ,'DTAC' AS COMP_CD
      ,'A' AS VERSION
      ,'P' AS AREA_CD
      ,'Nationwide'  AS AREA_DESC
      ,'P' AS AREA_TYPE
	  
FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV

WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND ACCT_CLASS_CD IN ('S','C')
GROUP BY 1,2,3,5,6,7,8,9
;

 /* -------------------------------------------------------------
 --Insert data : Postpaid Churn Sub B2B
 ----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
,METRIC_CD
,METRIC_NAME
,METRIC_VALUE
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
       ,'DB2S020200'	AS METRIC_CD
       ,'Postpaid Churn Sub B2B'	AS METRIC_NAME
       ,SUM(IFNULL(PO_CHRN_CLSE_NSUBR,0) + IFNULL(PO_CHRN_FRCE_NSUBR,0) + IFNULL(PO_CHRN_PORT_OUT_NSUBR,0) + IFNULL(PO_CHRN_PO2PP_NSUBR,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV

WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND ACCT_CLASS_CD IN ('S','C')
GROUP BY 1,2,3,5,6,7,8,9
;

 /* -------------------------------------------------------------
 --Insert data : Postpaid Net Add B2B
 ----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
,METRIC_CD
,METRIC_NAME
,METRIC_VALUE
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
      ,'DB2S020300' AS METRIC_CD
      ,'Postpaid Net Add B2B' AS METRIC_NAME
      ,SUM((IFNULL(PO_GA_SALE_NSUBR,0) + IFNULL(PO_GA_PORT_IN_NSUBR,0) + IFNULL(PO_GA_PP2PO_NSUBR,0))
	     - (IFNULL(PO_CHRN_CLSE_NSUBR,0) + IFNULL(PO_CHRN_FRCE_NSUBR,0) + IFNULL(PO_CHRN_PORT_OUT_NSUBR,0) + IFNULL(PO_CHRN_PO2PP_NSUBR,0))) AS METRIC_VALUE
      ,'DTAC' AS COMP_CD
      ,'A' AS VERSION
      ,'P' AS AREA_CD
      ,'Nationwide'  AS AREA_DESC
      ,'P' AS AREA_TYPE
	  
FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV

WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND ACCT_CLASS_CD IN ('S','C')
GROUP BY 1,2,3,5,6,7,8,9
;

 /* -------------------------------------------------------------
 --Insert data : Postpaid Active Sub B2B
 ----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
,METRIC_CD
,METRIC_NAME
,METRIC_VALUE
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
       ,'DB2S020400'	AS METRIC_CD
       ,'Postpaid Active Sub B2B' AS METRIC_NAME
       ,CASE WHEN DAY_ID >= '2023-02-01'::DATE THEN SUM(IFNULL(ACTV_TELENOR_NSUBR,0)) ELSE 0 END AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
	   
FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV

WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND SUBR_TYPE = 'Postpaid'
AND ACCT_CLASS_CD IN ('S','C')
GROUP BY 1,2,3,5,6,7,8,9
;

 /* -------------------------------------------------------------
 --Insert data : Prepay Net Add
 ----------------------------------------------------------------*/ 
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
,METRIC_CD
,METRIC_NAME
,METRIC_VALUE
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
       ,'DB1S000401' AS METRIC_CD
       ,'Prepay Net Add'	AS METRIC_NAME
       ,SUM((IFNULL(PP_GA_SALE_NSUBR,0) + IFNULL(PP_GA_PORT_IN_NSUBR,0) + IFNULL(PP_GA_PO2PP_NSUBR,0))
	      - (IFNULL(PP_CHRN_CLSE_NSUBR,0) + IFNULL(PP_CHRN_FRCE_NSUBR,0) + IFNULL(PP_CHRN_PORT_OUT_NSUBR,0) 
	      + IFNULL(PP_CHRN_PP2PO_NSUBR,0) + IFNULL(PP_CHRN_SLNT90D_NSUBR,0) + IFNULL(PP_CHRN_REJOINER_NSUBR,0))) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
	   
FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV

WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,5,6,7,8,9
;
 
 /* -------------------------------------------------------------
 --Insert data : Prepay Usage Subs
 ----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
,METRIC_CD
,METRIC_NAME
,METRIC_VALUE
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
       ,'DB1S000500'	AS METRIC_CD
       ,'Prepay Usage Subs' AS METRIC_NAME
       ,CASE WHEN DAY_ID >= '2023-02-01'::DATE THEN SUM(IFNULL(ACTV_USAGE_NSUBR,0)) ELSE 0 END AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
	   
FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND SUBR_TYPE = 'Prepaid'
GROUP BY 1,2,3,5,6,7,8,9
;

 /* -------------------------------------------------------------
 --Insert data : Postpaid Revenue
 ----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
,METRIC_CD
,METRIC_NAME
,METRIC_VALUE
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
       ,'DB2R000100'	AS METRIC_CD
       ,'Postpaid Revenue' AS METRIC_NAME
       ,SUM(IFNULL(TTL_REVN_AF_SHAR_AMNT,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
	   
FROM ${DB_AGG}.DAIL_CTRN_PO_REVN_TTL
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,5,6,7,8,9
;

/*-------------------------------------------------------------
 --Insert data : Postpaid New Revenue
 ----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
,METRIC_CD
,METRIC_NAME
,METRIC_VALUE
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
       ,'DB2R000101'	AS METRIC_CD
       ,'Postpaid New Revenue' AS METRIC_NAME
       ,SUM(IFNULL(TTL_REVN_AF_SHAR_AMNT,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
	   
FROM ${DB_AGG}.DAIL_CTRN_PO_REVN_TTL
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND AOU_CTRN_SEG = 'InYear'
GROUP BY 1,2,3,5,6,7,8,9
;

 /* -------------------------------------------------------------
 --Insert data : Postpaid Existing Revenue
 ----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
,METRIC_CD
,METRIC_NAME
,METRIC_VALUE
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
       ,'DB2R000102'	AS METRIC_CD
       ,'Postpaid Existing Revenue' AS METRIC_NAME
       ,SUM(IFNULL(TTL_REVN_AF_SHAR_AMNT,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
	   
FROM ${DB_AGG}.DAIL_CTRN_PO_REVN_TTL
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND AOU_CTRN_SEG = 'OverYear'
GROUP BY 1,2,3,5,6,7,8,9
;

 /* -------------------------------------------------------------
 --Insert data : Postpaid Revenue B2C
 ----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
,METRIC_CD
,METRIC_NAME
,METRIC_VALUE
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
       ,'DB2R010100'	AS METRIC_CD
       ,'Postpaid Revenue B2C' AS METRIC_NAME
       ,SUM(IFNULL(TTL_REVN_AF_SHAR_AMNT,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
	   
FROM ${DB_AGG}.DAIL_CTRN_PO_REVN_TTL
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND ACCT_CLASS_CD = 'I'
GROUP BY 1,2,3,5,6,7,8,9
;

 /* -------------------------------------------------------------
 --Insert data : Postpaid Revenue B2B
 ----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
,METRIC_CD
,METRIC_NAME
,METRIC_VALUE
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
       ,'DB2R020100' AS METRIC_CD
       ,'Postpaid Revenue B2B' AS METRIC_NAME
       ,SUM(IFNULL(TTL_REVN_AF_SHAR_AMNT,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
	   
FROM ${DB_AGG}.DAIL_CTRN_PO_REVN_TTL
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND ACCT_CLASS_CD IN ('S','C')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 ----#CURRENT MONTH
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_CURRENT_MTD_NATION ON COMMIT PRESERVE ROWS AS
SELECT A.*
      ,B.PO_ACTV_TELENOR
	  ,B.INDI_PO_ACTV_TELENOR
	  ,B.PP_ACTV_TELENOR
      ,CASE WHEN (IFNULL(PO_ACTV_TELENOR,0) + IFNULL(MTD_PO_GA,0)) = 0 THEN 0 
            ELSE IFNULL(MTD_PO_CHURN,0)/(IFNULL(PO_ACTV_TELENOR,0) + IFNULL(MTD_PO_GA,0)) END AS Postpaid_Churn_Rate
      ,CASE WHEN (IFNULL(INDI_PO_ACTV_TELENOR,0) + IFNULL(MTD_INDI_PO_GA,0)) = 0 THEN 0 
            ELSE IFNULL(MTD_INDI_PO_CHURN,0)/(IFNULL(INDI_PO_ACTV_TELENOR,0) + IFNULL(MTD_INDI_PO_GA,0)) END AS Postpaid_Churn_Rate_B2C
      ,CASE WHEN (IFNULL(PP_ACTV_TELENOR,0) + IFNULL(MTD_PP_GA_EXCL_PO2PP,0)) = 0 THEN 0 
            ELSE IFNULL(MTD_PP_CHURN,0)/(IFNULL(PP_ACTV_TELENOR,0) + IFNULL(MTD_PP_GA_EXCL_PO2PP,0)) END AS Prepay_Churn_Rate

FROM ( SELECT DAY_ID,
              SUM(MTD_PO_GA) AS MTD_PO_GA ,
              SUM(MTD_PO_CHURN) AS MTD_PO_CHURN ,
              
              SUM(MTD_INDI_PO_GA) AS MTD_INDI_PO_GA ,
              SUM(MTD_INDI_PO_CHURN) AS MTD_INDI_PO_CHURN ,
              
              SUM(MTD_PP_GA_EXCL_PO2PP) AS MTD_PP_GA_EXCL_PO2PP,
              SUM(MTD_PP_CHURN) AS MTD_PP_CHURN
			  
       FROM ( SELECT DAY_ID,SUBR_TYPE,PO_CHURN,INDI_PO_GA,INDI_PO_CHURN,PO_GA,PP_GA_EXCL_PO2PP,PP_CHURN
                    ,SUM(PO_CHURN) OVER (PARTITION BY SUBR_TYPE ORDER BY DAY_ID ASC) AS MTD_PO_CHURN
                    ,SUM(PO_GA) OVER (PARTITION BY SUBR_TYPE ORDER BY DAY_ID ASC) AS MTD_PO_GA
                    
                    ,SUM(INDI_PO_GA) OVER (PARTITION BY SUBR_TYPE ORDER BY DAY_ID ASC) AS MTD_INDI_PO_GA
                    ,SUM(INDI_PO_CHURN) OVER (PARTITION BY SUBR_TYPE ORDER BY DAY_ID ASC) AS MTD_INDI_PO_CHURN
                    
                    ,SUM(PP_CHURN) OVER (PARTITION BY SUBR_TYPE ORDER BY DAY_ID ASC) AS MTD_PP_CHURN
                    ,SUM(PP_GA_EXCL_PO2PP) OVER (PARTITION BY SUBR_TYPE ORDER BY DAY_ID ASC) AS MTD_PP_GA_EXCL_PO2PP
              FROM ( SELECT DAY_ID
			               ,SUBR_TYPE
			               
                           ,SUM(PO_CHRN_CLSE_NSUBR+PO_CHRN_FRCE_NSUBR+PO_CHRN_PORT_OUT_NSUBR+PO_CHRN_PO2PP_NSUBR) AS PO_CHURN
                           ,SUM(PO_GA_SALE_NSUBR+PO_GA_PORT_IN_NSUBR+PO_GA_PP2PO_NSUBR) AS PO_GA
                           
                           ,SUM(CASE WHEN ACCT_CLASS_CD = 'I' THEN PO_CHRN_CLSE_NSUBR+PO_CHRN_FRCE_NSUBR+PO_CHRN_PORT_OUT_NSUBR+PO_CHRN_PO2PP_NSUBR ELSE 0 END ) AS INDI_PO_CHURN
                           ,SUM(CASE WHEN ACCT_CLASS_CD = 'I' THEN PO_GA_SALE_NSUBR+PO_GA_PORT_IN_NSUBR+PO_GA_PP2PO_NSUBR ELSE 0 END ) AS INDI_PO_GA
                           
                           ,SUM(PP_CHRN_CLSE_NSUBR+PP_CHRN_FRCE_NSUBR+PP_CHRN_PORT_OUT_NSUBR+PP_CHRN_PP2PO_NSUBR+PP_CHRN_SLNT90D_NSUBR+PP_CHRN_REJOINER_NSUBR) AS PP_CHURN
                           ,SUM(PP_GA_SALE_NSUBR+PP_GA_PORT_IN_NSUBR) AS PP_GA_EXCL_PO2PP
                      FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV 
					  WHERE DAY_ID IN (SELECT DAY_ID FROM ${DB_STAGE}.TEMP_MTD_CALENDAR_CTRN_KPI WHERE MNTH_ID_TXT = 'CURR-MTD' GROUP BY 1)
                      GROUP BY 1,2
                    ) A 
              GROUP BY DAY_ID,SUBR_TYPE,PO_GA,PO_CHURN,INDI_PO_GA,INDI_PO_CHURN,PP_CHURN,PP_GA_EXCL_PO2PP
            ) A
       GROUP BY 1
       ORDER BY 1 ) A
LEFT JOIN ( SELECT B.DAY_ID
                  ,A.PP_ACTV_TELENOR
                  ,A.PO_ACTV_TELENOR
                  ,A.INDI_PO_ACTV_TELENOR 
            FROM ( SELECT SUM(CASE WHEN ACTV.SUBR_TYPE = 'Prepaid'  THEN ACTV_TELENOR_NSUBR ELSE 0 END) PP_ACTV_TELENOR
                         ,SUM(CASE WHEN ACTV.SUBR_TYPE = 'Postpaid' THEN ACTV_TELENOR_NSUBR ELSE 0 END) PO_ACTV_TELENOR
                         ,SUM(CASE WHEN ACTV.SUBR_TYPE = 'Postpaid' AND ACCT_CLASS_CD = 'I' THEN ACTV_TELENOR_NSUBR ELSE 0 END) INDI_PO_ACTV_TELENOR
                    FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV ACTV WHERE DAY_ID IN (SELECT LAST_DAY(ADD_MONTHS(DAY_ID,-1))::DATE FROM ${DB_STAGE}.TEMP_MTD_CALENDAR_CTRN_KPI WHERE MNTH_ID_TXT = 'CURR-MTD' GROUP BY 1)
                 ) A
            CROSS JOIN ( SELECT DAY_ID FROM ${DB_STAGE}.TEMP_MTD_CALENDAR_CTRN_KPI WHERE MNTH_ID_TXT = 'CURR-MTD' GROUP BY 1) B
            ) B
ON  A.DAY_ID  = B.DAY_ID 
ORDER BY 1 ;



/* -------------------------------------------------------------
--#PREVIOUS MONTH
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_PREV_MTD_NATION ON COMMIT PRESERVE ROWS AS
SELECT A.*
      ,B.PO_ACTV_TELENOR
	  ,B.INDI_PO_ACTV_TELENOR
	  ,B.PP_ACTV_TELENOR
      ,CASE WHEN (IFNULL(PO_ACTV_TELENOR,0) + IFNULL(MTD_PO_GA,0)) = 0 THEN 0 
            ELSE IFNULL(MTD_PO_CHURN,0)/(IFNULL(PO_ACTV_TELENOR,0) + IFNULL(MTD_PO_GA,0)) END AS Postpaid_Churn_Rate
      ,CASE WHEN (IFNULL(INDI_PO_ACTV_TELENOR,0) + IFNULL(MTD_INDI_PO_GA,0)) = 0 THEN 0 
            ELSE IFNULL(MTD_INDI_PO_CHURN,0)/(IFNULL(INDI_PO_ACTV_TELENOR,0) + IFNULL(MTD_INDI_PO_GA,0)) END AS Postpaid_Churn_Rate_B2C
      ,CASE WHEN (IFNULL(PP_ACTV_TELENOR,0) + IFNULL(MTD_PP_GA_EXCL_PO2PP,0)) = 0 THEN 0 
            ELSE IFNULL(MTD_PP_CHURN,0)/(IFNULL(PP_ACTV_TELENOR,0) + IFNULL(MTD_PP_GA_EXCL_PO2PP,0)) END AS Prepay_Churn_Rate
FROM ( SELECT DAY_ID ,
              SUM(MTD_PO_GA) AS MTD_PO_GA ,
              SUM(MTD_PO_CHURN) AS MTD_PO_CHURN ,
              
              SUM(MTD_INDI_PO_GA) AS MTD_INDI_PO_GA ,
              SUM(MTD_INDI_PO_CHURN) AS MTD_INDI_PO_CHURN ,
              
              SUM(MTD_PP_GA_EXCL_PO2PP) AS MTD_PP_GA_EXCL_PO2PP,
              SUM(MTD_PP_CHURN) AS MTD_PP_CHURN 
              FROM ( SELECT DAY_ID,SUBR_TYPE,PO_CHURN,INDI_PO_GA,INDI_PO_CHURN,PO_GA,PP_GA_EXCL_PO2PP,PP_CHURN
                           ,SUM(PO_CHURN) OVER (PARTITION BY SUBR_TYPE ORDER BY DAY_ID ASC) AS MTD_PO_CHURN
                           ,SUM(PO_GA) OVER (PARTITION BY SUBR_TYPE ORDER BY DAY_ID ASC) AS MTD_PO_GA
                           
                           ,SUM(INDI_PO_GA) OVER (PARTITION BY SUBR_TYPE ORDER BY DAY_ID ASC) AS MTD_INDI_PO_GA
                           ,SUM(INDI_PO_CHURN) OVER (PARTITION BY SUBR_TYPE ORDER BY DAY_ID ASC) AS MTD_INDI_PO_CHURN
                           
                           ,SUM(PP_CHURN) OVER (PARTITION BY SUBR_TYPE ORDER BY DAY_ID ASC) AS MTD_PP_CHURN
                           ,SUM(PP_GA_EXCL_PO2PP) OVER (PARTITION BY SUBR_TYPE ORDER BY DAY_ID ASC) AS MTD_PP_GA_EXCL_PO2PP
                     FROM ( SELECT DAY_ID,SUBR_TYPE
                                  ,SUM(PO_CHRN_CLSE_NSUBR+PO_CHRN_FRCE_NSUBR+PO_CHRN_PORT_OUT_NSUBR+PO_CHRN_PO2PP_NSUBR) AS PO_CHURN
                                  ,SUM(PO_GA_SALE_NSUBR+PO_GA_PORT_IN_NSUBR+PO_GA_PP2PO_NSUBR) AS PO_GA
                                  
                                  ,SUM(CASE WHEN ACCT_CLASS_CD = 'I' THEN PO_CHRN_CLSE_NSUBR+PO_CHRN_FRCE_NSUBR+PO_CHRN_PORT_OUT_NSUBR+PO_CHRN_PO2PP_NSUBR ELSE 0 END ) AS INDI_PO_CHURN
                                  ,SUM(CASE WHEN ACCT_CLASS_CD = 'I' THEN PO_GA_SALE_NSUBR+PO_GA_PORT_IN_NSUBR+PO_GA_PP2PO_NSUBR ELSE 0 END ) AS INDI_PO_GA
                                  
                                  ,SUM(PP_CHRN_CLSE_NSUBR+PP_CHRN_FRCE_NSUBR+PP_CHRN_PORT_OUT_NSUBR+PP_CHRN_PP2PO_NSUBR+PP_CHRN_SLNT90D_NSUBR+PP_CHRN_REJOINER_NSUBR) AS PP_CHURN
                                  ,SUM(PP_GA_SALE_NSUBR+PP_GA_PORT_IN_NSUBR) AS PP_GA_EXCL_PO2PP
                             FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV WHERE day_id IN (SELECT DAY_ID FROM ${DB_STAGE}.TEMP_MTD_CALENDAR_CTRN_KPI WHERE MNTH_ID_TXT = 'PREV-MTD' GROUP BY 1)
                             GROUP BY 1,2
                          ) A 
              GROUP BY DAY_ID,SUBR_TYPE,PO_GA,PO_CHURN,INDI_PO_GA,INDI_PO_CHURN,PP_CHURN,PP_GA_EXCL_PO2PP
            ) A
       GROUP BY 1
       ORDER BY 1
) A
LEFT JOIN ( SELECT B.DAY_ID
                  ,A.PP_ACTV_TELENOR
                  ,A.PO_ACTV_TELENOR
                  ,A.INDI_PO_ACTV_TELENOR 
            FROM ( SELECT SUM(CASE WHEN ACTV.SUBR_TYPE = 'Prepaid'  THEN ACTV_TELENOR_NSUBR ELSE 0 END) PP_ACTV_TELENOR
                         ,SUM(CASE WHEN ACTV.SUBR_TYPE = 'Postpaid' THEN ACTV_TELENOR_NSUBR ELSE 0 END) PO_ACTV_TELENOR
                         ,SUM(CASE WHEN ACTV.SUBR_TYPE = 'Postpaid' AND ACCT_CLASS_CD = 'I' THEN ACTV_TELENOR_NSUBR ELSE 0 END) INDI_PO_ACTV_TELENOR
                    FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV ACTV 
					WHERE DAY_ID IN (SELECT LAST_DAY(ADD_MONTHS(DAY_ID,-1))::DATE FROM ${DB_STAGE}.TEMP_MTD_CALENDAR_CTRN_KPI WHERE MNTH_ID_TXT = 'PREV-MTD' GROUP BY 1)
                 ) A
            CROSS JOIN (SELECT DAY_ID FROM ${DB_STAGE}.TEMP_MTD_CALENDAR_CTRN_KPI WHERE MNTH_ID_TXT = 'PREV-MTD' GROUP BY 1) B
            ) B
ON  A.DAY_ID  = B.DAY_ID 
ORDER BY 1 ;

/* -------------------------------------------------------------
--#MERGE CURRENT AND PREVIOUS MONTH
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_MTD_NATION ON COMMIT PRESERVE ROWS AS
SELECT DAY_ID      
      ,Postpaid_Churn_Rate
      ,Postpaid_Churn_Rate_B2C
      ,Prepay_Churn_Rate
FROM TEMP_CURRENT_MTD_NATION

UNION
SELECT DAY_ID      
      ,Postpaid_Churn_Rate
      ,Postpaid_Churn_Rate_B2C
      ,Prepay_Churn_Rate
FROM TEMP_PREV_MTD_NATION;

 /* -------------------------------------------------------------
 --Insert data : Prepay Churn Rate
 ----------------------------------------------------------------*/ 
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
,METRIC_CD
,METRIC_NAME
,METRIC_VALUE
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
       ,'DB1S000300' AS METRIC_CD
       ,'Prepay Churn Rate' AS METRIC_NAME
       ,CASE WHEN DAY_ID >= '2023-02-01'::DATE THEN SUM(IFNULL(Prepay_Churn_Rate,0)) ELSE 0 END AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
	   
FROM TEMP_MTD_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,5,6,7,8,9
;


 /* -------------------------------------------------------------
 --Insert data : Prepay Churn Rate
 ----------------------------------------------------------------*/ 
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
,METRIC_CD
,METRIC_NAME
,METRIC_VALUE
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
       ,'DB2S000300' AS METRIC_CD
       ,'Postpaid Churn Rate' AS METRIC_NAME
       ,CASE WHEN DAY_ID >= '2023-02-01'::DATE THEN SUM(IFNULL(Postpaid_Churn_Rate,0)) ELSE 0 END AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
	   
FROM TEMP_MTD_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,5,6,7,8,9
;


 /* -------------------------------------------------------------
 --Insert data : Prepay Churn Rate
 ----------------------------------------------------------------*/ 
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION (
TM_KEY_DAY
,METRIC_CD
,METRIC_NAME
,METRIC_VALUE
,COMP_CD
,VERSION
,AREA_CD
,AREA_DESC
,AREA_TYPE
)
SELECT 	DAY_ID AS TM_KEY_DAY
       ,'DB2S010300' AS METRIC_CD
       ,'Postpaid Churn Rate B2C' AS METRIC_NAME
       ,CASE WHEN DAY_ID >= '2023-02-01'::DATE THEN SUM(IFNULL(Postpaid_Churn_Rate_B2C,0)) ELSE 0 END AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
	   
FROM TEMP_MTD_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,5,6,7,8,9
;

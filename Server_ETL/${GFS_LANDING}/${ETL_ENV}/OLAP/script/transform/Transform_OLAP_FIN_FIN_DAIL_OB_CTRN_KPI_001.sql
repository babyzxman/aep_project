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
--                                        1	level Region change Area Code to use column T_ZONE_CD 
--                                        2	level province from 77 province to be sale cluster 
--                                          -	AREA_CD  = T_HOP_CD 
--                                          -	AREA DESC = T_HOP_NM  
-- 18-07-2023   Watcharin KO.             Change ACTV_CITRINE_NSUBR to ACTV_USAGE_NSUBR
-- 26-09-2023   Kosin Y.                    - Add Step from Project v-insigth LOT#1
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
        	 WHEN REPLACE(UPPER(pp_zone_en),' ','') = 'BMA-EAST' THEN 'BMA-East'
             WHEN REPLACE(UPPER(pp_zone_en),' ','') = 'BMA-WEST' THEN 'BMA-West'
             WHEN REPLACE(UPPER(pp_zone_en),' ','') = 'CW'       THEN 'CW'
             WHEN REPLACE(UPPER(pp_zone_en),' ','') = 'E'        THEN 'E'
             WHEN REPLACE(UPPER(pp_zone_en),' ','') = 'N'        THEN 'N'
             WHEN REPLACE(UPPER(pp_zone_en),' ','') = 'NE-1'     THEN 'NE-1'
             WHEN REPLACE(UPPER(pp_zone_en),' ','') = 'NE-2'     THEN 'NE-2'
             WHEN REPLACE(UPPER(pp_zone_en),' ','') = 'S'        THEN 'S'
        	 ELSE 'unknown' 
        END AS AREA_DESC
       ,'G' AS AREA_TYPE
	   ,'G' AS AREA_KEY

FROM ${DB_ODS}.DIM_DEF_CLSTR_MAST   
GROUP BY 1,2

UNION ALL


/*
SELECT PROVINCE_CD AS AREA_CD
      ,CASE WHEN PROVINCE_CD < '0' THEN 'unknown' ELSE PROVINCE_EN END AS AREA_DESC
      ,'H' AS AREA_TYPE

FROM ${DB_ODS}.DIM_DEF_CLSTR_MAST  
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

FROM ${DB_ODS}.DIM_DEF_CLSTR_MAST 
GROUP BY 1,2,3,4

UNION ALL

SELECT t_clstr_cd AS AREA_CD
	,CASE WHEN PROVINCE_CD < '0' THEN 'unknown' 
       WHEN t_clstr_cd = '908003' THEN 'BKK : Bangkok Yai, Bangkok Noi, Bang Phlat'
       WHEN t_clstr_cd = '908005' THEN 'BKK : Taling Chan, Phasi Charoen, Thawi Watthana, Nong Khaem, Bang Khae'
       ELSE T_HOP_NM END AS AREA_DESC
    ,'HH' AS AREA_TYPE
	,PROVINCE_CD||AMPHUR_CD||TUMBON_CD AS AREA_KEY
FROM ${DB_ODS}.DIM_DEF_CLSTR_MAST  
GROUP BY 1,2,3,4

UNION ALL


SELECT PROVINCE_CD||AMPHUR_CD AS AREA_CD
	,CASE WHEN PROVINCE_CD < '0' THEN 'unknown' ELSE PROVINCE_EN||','||AMPHUR_EN END AS AREA_DESC
    ,'CCAA' AS AREA_TYPE
	,PROVINCE_CD||AMPHUR_CD||TUMBON_CD AS AREA_KEY

FROM ${DB_ODS}.DIM_DEF_CLSTR_MAST  
GROUP BY 1,2,3,4


UNION ALL


SELECT PROVINCE_CD||AMPHUR_CD||TUMBON_CD AS AREA_CD
	,CASE WHEN PROVINCE_CD < '0' THEN 'unknown' ELSE PROVINCE_EN||','||AMPHUR_EN||','||TUMBON_EN END AS AREA_DESC
    ,'CCAATT' AS AREA_TYPE
	,PROVINCE_CD||AMPHUR_CD||TUMBON_CD AS AREA_KEY

FROM ${DB_ODS}.DIM_DEF_CLSTR_MAST  
GROUP BY 1,2,3,4




) AS A
ORDER BY AREA_TYPE,AREA_CD,AREA_DESC ;

/*-------------------------------------------------------------
 --Clear data table amount
----------------------------------------------------------------*/
TRUNCATE TABLE ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION ;

/*------------------- Nation wide ----------------------*/
 /* -------------------------------------------------------------
 --Insert data : Prepay Revenue
 ----------------------------------------------------------------*/ 
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
	  ,IFNULL(PP_ACTV_TELENOR,0) + IFNULL(MTD_PP_GA_EXCL_PO2PP,0) AS Prepaid_Churn_Denominator
	  ,IFNULL(PO_ACTV_TELENOR,0) + IFNULL(MTD_PO_GA,0) AS Postpaid_Churn_Denominator
	  ,IFNULL(INDI_PO_ACTV_TELENOR,0) + IFNULL(MTD_INDI_PO_GA,0) AS Postpaid_Churn_Denominator_B2C 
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
	  ,IFNULL(PP_ACTV_TELENOR,0) + IFNULL(MTD_PP_GA_EXCL_PO2PP,0) AS Prepaid_Churn_Denominator
	  ,IFNULL(PO_ACTV_TELENOR,0) + IFNULL(MTD_PO_GA,0) AS Postpaid_Churn_Denominator
	  ,IFNULL(INDI_PO_ACTV_TELENOR,0) + IFNULL(MTD_INDI_PO_GA,0) AS Postpaid_Churn_Denominator_B2C 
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
	  ,Prepaid_Churn_Denominator
	  ,Postpaid_Churn_Denominator
	  ,Postpaid_Churn_Denominator_B2C
FROM TEMP_CURRENT_MTD_NATION

UNION
SELECT DAY_ID      
      ,Postpaid_Churn_Rate
      ,Postpaid_Churn_Rate_B2C
      ,Prepay_Churn_Rate
	  ,Prepaid_Churn_Denominator
	  ,Postpaid_Churn_Denominator
	  ,Postpaid_Churn_Denominator_B2C
FROM TEMP_PREV_MTD_NATION;

 /* -------------------------------------------------------------
 --Insert data : Prepay Churn Rate
 ----------------------------------------------------------------*/ 
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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


/* -------------------------------------------------------------
##				Add Step from Project v-insigth LOT#1
 ----------------------------------------------------------------*/
/* -------------------------------------------------------------
 --Insert data : Prepaid Inflow M1 : DTAC
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
SELECT 	REVN_DT AS TM_KEY_DAY
       ,'DB1R000900' AS METRIC_CD
       ,'Prepaid Inflow M1 : DTAC' AS METRIC_NAME
       ,SUM(IFNULL(REVN_AMNT_AFTER_SHARING,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
FROM ${DB_AGG_DASH}.DAIL_PP_SUBR_REVN
WHERE REVN_DT BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND SUBR_TYPE = 'GA M1'
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Prepaid Inflow M1 : DTAC : Branded Retail
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
SELECT 	REVN_DT AS TM_KEY_DAY
       ,'DB1R000900AC' AS METRIC_CD
       ,'Prepaid Inflow M1 : DTAC : Branded Retail' AS METRIC_NAME
       ,SUM(IFNULL(REVN_AMNT_AFTER_SHARING,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM ${DB_AGG_DASH}.DAIL_PP_SUBR_REVN
WHERE REVN_DT BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND SUBR_TYPE = 'GA M1' 
AND CHANNEL IN ('dtac Hall','COCO','FOFO')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Prepaid Inflow M1 : DTAC : Direct Sales
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
SELECT 	REVN_DT AS TM_KEY_DAY
       ,'DB1R000900AE' AS METRIC_CD
       ,'Prepaid Inflow M1 : DTAC : Direct Sales' AS METRIC_NAME
       ,SUM(IFNULL(REVN_AMNT_AFTER_SHARING,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
FROM ${DB_AGG_DASH}.DAIL_PP_SUBR_REVN
WHERE REVN_DT BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND SUBR_TYPE = 'GA M1' 
AND CHANNEL IN ('Direct Sales')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Prepaid Inflow M1 : DTAC : Key Account
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
SELECT 	REVN_DT AS TM_KEY_DAY
       ,'DB1R000900AF' AS METRIC_CD
       ,'Prepaid Inflow M1 : DTAC : Key Account' AS METRIC_NAME
       ,SUM(IFNULL(REVN_AMNT_AFTER_SHARING,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
FROM ${DB_AGG_DASH}.DAIL_PP_SUBR_REVN
WHERE REVN_DT BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND SUBR_TYPE = 'GA M1' 
AND CHANNEL IN ('Key Account')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Prepaid Inflow M1 : DTAC : Modern Trade
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
SELECT 	REVN_DT AS TM_KEY_DAY
       ,'DB1R000900AG' AS METRIC_CD
       ,'Prepaid Inflow M1 : DTAC : Modern Trade' AS METRIC_NAME
       ,SUM(IFNULL(REVN_AMNT_AFTER_SHARING,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
FROM ${DB_AGG_DASH}.DAIL_PP_SUBR_REVN
WHERE REVN_DT BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND SUBR_TYPE = 'GA M1' 
AND CHANNEL IN ('Modern Trade')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Prepaid Inflow M1 : DTAC : Others
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
SELECT 	REVN_DT AS TM_KEY_DAY
       ,'DB1R000900AH' AS METRIC_CD
       ,'Prepaid Inflow M1 : DTAC : Others' AS METRIC_NAME
       ,SUM(IFNULL(REVN_AMNT_AFTER_SHARING,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
FROM ${DB_AGG_DASH}.DAIL_PP_SUBR_REVN
WHERE REVN_DT BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND SUBR_TYPE = 'GA M1' 
AND CHANNEL IN ('Other')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Prepaid Inflow M1 : DTAC : Retail Sales
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
SELECT 	REVN_DT AS TM_KEY_DAY
       ,'DB1R000900AJ' AS METRIC_CD
       ,'Prepaid Inflow M1 : DTAC : Retail Sales' AS METRIC_NAME
       ,SUM(IFNULL(REVN_AMNT_AFTER_SHARING,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
FROM ${DB_AGG_DASH}.DAIL_PP_SUBR_REVN
WHERE REVN_DT BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND SUBR_TYPE = 'GA M1' 
AND CHANNEL IN ('Retail Sales')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Prepaid Inflow M1 : DTAC : Wholesales
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
SELECT 	REVN_DT AS TM_KEY_DAY
       ,'DB1R000900AK' AS METRIC_CD
       ,'Prepaid Inflow M1 : DTAC : Wholesales' AS METRIC_NAME
       ,SUM(IFNULL(REVN_AMNT_AFTER_SHARING,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
FROM ${DB_AGG_DASH}.DAIL_PP_SUBR_REVN
WHERE REVN_DT BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND SUBR_TYPE = 'GA M1' 
AND CHANNEL IN ('Whole Sales')
GROUP BY 1,2,3,5,6,7,8,9
;


/* -------------------------------------------------------------
 --Insert data : Prepaid Inflow M2 : DTAC
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
SELECT 	REVN_DT AS TM_KEY_DAY
       ,'DB1R001000' AS METRIC_CD
       ,'Prepaid Inflow M2 : DTAC' AS METRIC_NAME
       ,SUM(IFNULL(REVN_AMNT_AFTER_SHARING,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
FROM ${DB_AGG_DASH}.DAIL_PP_SUBR_REVN
WHERE REVN_DT BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND SUBR_TYPE = 'GA M2'
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Prepaid Inflow M2 : DTAC : Branded Retail
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
SELECT 	REVN_DT AS TM_KEY_DAY
       ,'DB1R001000AC' AS METRIC_CD
       ,'Prepaid Inflow M2 : DTAC : Branded Retail' AS METRIC_NAME
       ,SUM(IFNULL(REVN_AMNT_AFTER_SHARING,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM ${DB_AGG_DASH}.DAIL_PP_SUBR_REVN
WHERE REVN_DT BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND SUBR_TYPE = 'GA M2' 
AND CHANNEL IN ('dtac Hall','COCO','FOFO')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Prepaid Inflow M2 : DTAC : Direct Sales
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
SELECT 	REVN_DT AS TM_KEY_DAY
       ,'DB1R001000AE' AS METRIC_CD
       ,'Prepaid Inflow M2 : DTAC : Direct Sales' AS METRIC_NAME
       ,SUM(IFNULL(REVN_AMNT_AFTER_SHARING,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
FROM ${DB_AGG_DASH}.DAIL_PP_SUBR_REVN
WHERE REVN_DT BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND SUBR_TYPE = 'GA M2' 
AND CHANNEL IN ('Direct Sales')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Prepaid Inflow M2 : DTAC : Key Account
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
SELECT 	REVN_DT AS TM_KEY_DAY
       ,'DB1R001000AF' AS METRIC_CD
       ,'Prepaid Inflow M2 : DTAC : Key Account' AS METRIC_NAME
       ,SUM(IFNULL(REVN_AMNT_AFTER_SHARING,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
FROM ${DB_AGG_DASH}.DAIL_PP_SUBR_REVN
WHERE REVN_DT BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND SUBR_TYPE = 'GA M2' 
AND CHANNEL IN ('Key Account')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Prepaid Inflow M2 : DTAC : Modern Trade
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
SELECT 	REVN_DT AS TM_KEY_DAY
       ,'DB1R001000AG' AS METRIC_CD
       ,'Prepaid Inflow M2 : DTAC : Modern Trade' AS METRIC_NAME
       ,SUM(IFNULL(REVN_AMNT_AFTER_SHARING,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
FROM ${DB_AGG_DASH}.DAIL_PP_SUBR_REVN
WHERE REVN_DT BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND SUBR_TYPE = 'GA M2' 
AND CHANNEL IN ('Modern Trade')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Prepaid Inflow M2 : DTAC : Others
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
SELECT 	REVN_DT AS TM_KEY_DAY
       ,'DB1R001000AH' AS METRIC_CD
       ,'Prepaid Inflow M2 : DTAC : Others' AS METRIC_NAME
       ,SUM(IFNULL(REVN_AMNT_AFTER_SHARING,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
FROM ${DB_AGG_DASH}.DAIL_PP_SUBR_REVN
WHERE REVN_DT BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND SUBR_TYPE = 'GA M2' 
AND CHANNEL IN ('Other')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Prepaid Inflow M2 : DTAC : Retail Sales
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
SELECT 	REVN_DT AS TM_KEY_DAY
       ,'DB1R001000AJ' AS METRIC_CD
       ,'Prepaid Inflow M2 : DTAC : Retail Sales' AS METRIC_NAME
       ,SUM(IFNULL(REVN_AMNT_AFTER_SHARING,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
FROM ${DB_AGG_DASH}.DAIL_PP_SUBR_REVN
WHERE REVN_DT BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND SUBR_TYPE = 'GA M2' 
AND CHANNEL IN ('Retail Sales')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Prepaid Inflow M2 : DTAC : Wholesales
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
SELECT 	REVN_DT AS TM_KEY_DAY
       ,'DB1R001000AK' AS METRIC_CD
       ,'Prepaid Inflow M2 : DTAC : Wholesales' AS METRIC_NAME
       ,SUM(IFNULL(REVN_AMNT_AFTER_SHARING,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE
FROM ${DB_AGG_DASH}.DAIL_PP_SUBR_REVN
WHERE REVN_DT BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND SUBR_TYPE = 'GA M2' 
AND CHANNEL IN ('Whole Sales')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 -- Gross-Add By Channel
 ----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_CURRENT_PX_GA_CHNL_NATION ON COMMIT PRESERVE ROWS AS
SELECT 
	A.DAY_ID
	,CASE WHEN A.ACCT_TYPE_CD = 0 
		THEN 
			CASE WHEN B.MAP_PRTNR_CHNL_TYPE = 'Retail'  THEN 'Retail Sales'
			   WHEN B.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND B.MAP_PRTNR_CHNL_SUB_TYPE = 'Direct sales' THEN 'Direct Sales'
			   WHEN B.MAP_PRTNR_CHNL_TYPE = 'Branded' AND B.MAP_RTR_TYPE = 'dtac center FOFO' THEN 'FOFO'
			   WHEN B.MAP_PRTNR_CHNL_TYPE = 'Branded' AND B.MAP_RTR_TYPE = 'dtac hall'  THEN 'dtac Hall'
			   WHEN B.MAP_PRTNR_CHNL_TYPE = 'Branded' AND B.MAP_RTR_TYPE = 'dtac center COCO' THEN 'COCO' 
			   WHEN B.MAP_PRTNR_CHNL_TYPE = 'Partner' AND B.MAP_PRTNR_CHNL_SUB_TYPE = 'Wholesales & Alternative' THEN 'Whole Sales'
			   WHEN B.MAP_PRTNR_CHNL_TYPE = 'Partner' AND B.MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'Modern Trade'
			   WHEN B.MAP_PRTNR_CHNL_TYPE = 'Partner' AND B.MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'Key Account'
			   ELSE 'Other'
			END
		ELSE 
			CASE WHEN A.CHNL = 'Call center' THEN 'l) Call center'
				 WHEN A.CHNL = 'OnlineMedia' OR A.CHNL = 'OnlineStore' THEN 'm) Digital'
				 WHEN A.CHNL = 'Online' THEN 'm) Digital'
				 WHEN A.CHNL = 'SelfService' THEN 'n) SelfService'
				 WHEN B.MAP_PRTNR_CHNL_TYPE = 'Branded' AND B.MAP_RTR_TYPE = 'dtac center FOFO'  THEN 'a) FOFO'
				 WHEN B.MAP_PRTNR_CHNL_TYPE = 'Branded' AND B.MAP_RTR_TYPE = 'dtac hall' AND B.MAP_RTR_SUB_TYPE <> 'Postpaid VAN' THEN 'b) dtac Hall'
				 WHEN B.MAP_PRTNR_CHNL_TYPE = 'Branded' AND B.MAP_RTR_TYPE = 'dtac center COCO' THEN 'c) COCO'
				 WHEN B.MAP_PRTNR_CHNL_TYPE = 'Branded' AND B.MAP_RTR_TYPE = 'dtac express' THEN 'd) dtac Express'
                             WHEN B.MAP_PRTNR_CHNL_TYPE = 'Retail'  AND ( UPPER(B.MAP_RTR_SUB_TYPE) LIKE '%BLUE SHOP%' OR UPPER(B.MAP_RTR_SUB_TYPE) in ('FIGHTBACK – BLUE SHOP','FIGHTBACK – SIM WHOLESALES','FIGHTBACK & WIN BACK -  BLUE SHOP','FIGHTBACK & WIN BACK -  SIM WHOLESALES','SIM WHOLESALES','WIN BACK -  BLUE SHOP')) THEN 'e) Blue Shop'
				 WHEN B.MAP_PRTNR_CHNL_TYPE = 'Branded' AND B.MAP_RTR_TYPE = 'dtac hall' AND B.MAP_RTR_SUB_TYPE = 'Postpaid VAN' THEN 'f) Postpaid VAN'
                             WHEN B.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND B.MAP_RTR_TYPE = 'Van' AND B.MAP_RTR_SUB_TYPE = 'Van'  THEN 'f) Postpaid VAN'
				 WHEN B.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND B.MAP_PRTNR_CHNL_SUB_TYPE = 'Event' THEN 'g) Key Account'
				 WHEN B.MAP_PRTNR_CHNL_TYPE = 'Partner' AND B.MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'g) Key Account'
				 WHEN B.MAP_PRTNR_CHNL_TYPE = 'Partner' AND B.MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'h) Modern Trade'
				 WHEN B.MAP_PRTNR_CHNL_TYPE = 'SME' THEN 'i) SME'
				 WHEN A.SGMT_CD = '3000' THEN 'i) SME'
				 WHEN A.SGMT_CD = '1000' AND COALESCE(A.CORP_M2M,-1) = 0 THEN 'j) Corp'
				 WHEN A.SGMT_CD = '1000' AND COALESCE(A.CORP_M2M,-1) = 1 THEN 'k) Corp M2M'
				 ELSE 'o) Others' 
			END
	END AS CHANNEL
	,DVC_BUNDLED
	,SUM(CASE WHEN A.ACCT_TYPE_CD = 0 THEN ZEROIFNULL(A.ACTVN) + ZEROIFNULL(A.PORT_IN) ELSE 0 END) AS PP_GA
	,SUM(CASE WHEN A.ACCT_TYPE_CD = 1 THEN ZEROIFNULL(A.ACTVN) + ZEROIFNULL(A.PORT_IN) + ZEROIFNULL(A.PP2PO) ELSE 0 END) AS PO_GA 
	,SUM(CASE WHEN A.ACCT_TYPE_CD = 1 THEN ZEROIFNULL(A.PP2PO) ELSE 0 END) AS PO_PP2PO
	,SUM(CASE WHEN A.ACCT_TYPE_CD = 1 AND A.ACCT_CLASS_CD = 'I' THEN ZEROIFNULL(A.PP2PO) ELSE 0 END) AS B2C_PO_PP2PO 
	,SUM(CASE WHEN A.ACCT_TYPE_CD = 1 THEN ZEROIFNULL(A.PORT_IN) ELSE 0 END) AS PO_PORT_IN
	,SUM(CASE WHEN A.ACCT_TYPE_CD = 1 AND A.ACCT_CLASS_CD = 'I' THEN ZEROIFNULL(A.PORT_IN) ELSE 0 END) AS B2C_PO_PORT_IN
	,SUM(CASE WHEN A.ACCT_TYPE_CD = 1 AND COALESCE(A.DVC_BUNDLED,'1) SIM Only') = '1) SIM Only' THEN ZEROIFNULL(A.ACTVN) + ZEROIFNULL(A.PORT_IN) + ZEROIFNULL(A.PP2PO) ELSE 0 END) AS PO_SIM_ONLY
	,SUM(CASE WHEN A.ACCT_TYPE_CD = 1 AND COALESCE(A.DVC_BUNDLED,'1) SIM Only') = '2) Device Bundled' THEN ZEROIFNULL(A.ACTVN) + ZEROIFNULL(A.PORT_IN) + ZEROIFNULL(A.PP2PO) ELSE 0 END) AS PO_DEVICE_BNDL
	,SUM(CASE WHEN A.ACCT_TYPE_CD = 1 AND A.ACCT_CLASS_CD = 'I' AND COALESCE(A.DVC_BUNDLED,'1) SIM Only') = '1) SIM Only' THEN ZEROIFNULL(A.ACTVN) + ZEROIFNULL(A.PP2PO) ELSE 0 END) AS B2C_PO_SIM_ONLY
	,SUM(CASE WHEN A.ACCT_TYPE_CD = 1 AND A.ACCT_CLASS_CD = 'I' AND COALESCE(A.DVC_BUNDLED,'1) SIM Only') = '2) Device Bundled' THEN ZEROIFNULL(A.ACTVN) + ZEROIFNULL(A.PP2PO) ELSE 0 END) AS B2C_PO_DEVICE_BNDL
FROM ${DB_AGG}.CLSTR_DAIL_NET_ADD AS A
LEFT JOIN ${DB_AGG}.CLSTR_DMS_PRTNR_MAPP_CHANNEL AS B
	ON A.RTR_ID = B.PRTNR_ID
WHERE A.DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND ( ZEROIFNULL(A.ACTVN) + ZEROIFNULL(A.PORT_IN) + ZEROIFNULL(A.PP2PO) ) > 0
GROUP BY 1,2,3
;

/* -------------------------------------------------------------
 --Insert data : Prepaid Gross Add : DTAC : Branded Retail
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB1S000101AC' AS METRIC_CD
       ,'Prepaid Gross Add : DTAC : Branded Retail' AS METRIC_NAME
       ,SUM(IFNULL(PP_GA,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_CURRENT_PX_GA_CHNL_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('dtac Hall','COCO','FOFO')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Prepaid Gross Add : DTAC : Direct Sales
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB1S000101AE' AS METRIC_CD
       ,'Prepaid Gross Add : DTAC : Direct Sales' AS METRIC_NAME
       ,SUM(IFNULL(PP_GA,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_CURRENT_PX_GA_CHNL_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('Direct Sales')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Prepaid Gross Add : DTAC : Key Account
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB1S000101AF' AS METRIC_CD
       ,'Prepaid Gross Add : DTAC : Key Account' AS METRIC_NAME
       ,SUM(IFNULL(PP_GA,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_CURRENT_PX_GA_CHNL_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('Key Account')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Prepaid Gross Add : DTAC : Modern Trade
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB1S000101AG' AS METRIC_CD
       ,'Prepaid Gross Add : DTAC : Modern Trade' AS METRIC_NAME
       ,SUM(IFNULL(PP_GA,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_CURRENT_PX_GA_CHNL_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('Modern Trade')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Prepaid Gross Add : DTAC : Others
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB1S000101AH' AS METRIC_CD
       ,'Prepaid Gross Add : DTAC : Others' AS METRIC_NAME
       ,SUM(IFNULL(PP_GA,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_CURRENT_PX_GA_CHNL_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('Other')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Prepaid Gross Add : DTAC : Retail Sales
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB1S000101AJ' AS METRIC_CD
       ,'Prepaid Gross Add : DTAC : Retail Sales' AS METRIC_NAME
       ,SUM(IFNULL(PP_GA,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_CURRENT_PX_GA_CHNL_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('Retail Sales')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Prepaid Gross Add : DTAC : Wholesales
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB1S000101AK' AS METRIC_CD
       ,'Prepaid Gross Add : DTAC : Wholesales' AS METRIC_NAME
       ,SUM(IFNULL(PP_GA,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_CURRENT_PX_GA_CHNL_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('Whole Sales')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Postpaid Gross Add : DTAC : B2B
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2S000100AB' AS METRIC_CD
       ,'Postpaid Gross Add : DTAC : B2B' AS METRIC_NAME
       ,SUM(IFNULL(PO_GA,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_CURRENT_PX_GA_CHNL_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('i) SME', 'j) Corp','FOFO', 'k) Corp M2M')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Postpaid Gross Add : DTAC : Branded Retail
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2S000100AC' AS METRIC_CD
       ,'Postpaid Gross Add : DTAC : Branded Retail' AS METRIC_NAME
       ,SUM(IFNULL(PO_GA,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_CURRENT_PX_GA_CHNL_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('a) FOFO' , 'b) dtac Hall', 'c) COCO', 'd) dtac Express')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Postpaid Gross Add : DTAC : Contact Center
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2S000100AD' AS METRIC_CD
       ,'Postpaid Gross Add : DTAC : Contact Center' AS METRIC_NAME
       ,SUM(IFNULL(PO_GA,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_CURRENT_PX_GA_CHNL_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('l) Call center')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Postpaid Gross Add : DTAC : Direct Sales
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2S000100AE' AS METRIC_CD
       ,'Postpaid Gross Add : DTAC : Direct Sales' AS METRIC_NAME
       ,SUM(IFNULL(PO_GA,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_CURRENT_PX_GA_CHNL_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('f) Postpaid VAN')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Postpaid Gross Add : DTAC : Key Account
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2S000100AF' AS METRIC_CD
       ,'Postpaid Gross Add : DTAC : Key Account' AS METRIC_NAME
       ,SUM(IFNULL(PO_GA,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_CURRENT_PX_GA_CHNL_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('g) Key Account')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Postpaid Gross Add : DTAC : Modern Trade
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2S000100AG' AS METRIC_CD
       ,'Postpaid Gross Add : DTAC : Modern Trade' AS METRIC_NAME
       ,SUM(IFNULL(PO_GA,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_CURRENT_PX_GA_CHNL_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('h) Modern Trade')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Postpaid Gross Add : DTAC : Others
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2S000100AH' AS METRIC_CD
       ,'Postpaid Gross Add : DTAC : Others' AS METRIC_NAME
       ,SUM(IFNULL(PO_GA,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_CURRENT_PX_GA_CHNL_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('o) Others')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Postpaid Gross Add : DTAC : Own Digital
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2S000100AI' AS METRIC_CD
       ,'Postpaid Gross Add : DTAC : Own Digital' AS METRIC_NAME
       ,SUM(IFNULL(PO_GA,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_CURRENT_PX_GA_CHNL_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('m) Digital', 'n) SelfService')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Postpaid Gross Add : DTAC : Retail Sales
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2S000100AJ' AS METRIC_CD
       ,'Postpaid Gross Add : DTAC : Retail Sales' AS METRIC_NAME
       ,SUM(IFNULL(PO_GA,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_CURRENT_PX_GA_CHNL_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('e) Blue Shop')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Prepaid Activation Subs : Thai Mass : DTAC
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
      ,'DB1S000102'	AS METRIC_CD
      ,'Prepaid Activation Subs : Thai Mass : DTAC' AS METRIC_NAME
      ,SUM(IFNULL(PP_GA_SALE_NSUBR,0) + IFNULL(PP_GA_PORT_IN_NSUBR,0)) AS METRIC_VALUE
      ,'DTAC' AS COMP_CD
      ,'A' AS VERSION
      ,'P' AS AREA_CD
      ,'Nationwide'  AS AREA_DESC
      ,'P' AS AREA_TYPE 
FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND SIM_TYPE = 'Thai Mass'
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Prepaid Activation Subs : AEC/Migrants : DTAC
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
      ,'DB1S000103'	AS METRIC_CD
      ,'Prepaid Activation Subs : AEC/Migrants : DTAC' AS METRIC_NAME
      ,SUM(IFNULL(PP_GA_SALE_NSUBR,0) + IFNULL(PP_GA_PORT_IN_NSUBR,0)) AS METRIC_VALUE
      ,'DTAC' AS COMP_CD
      ,'A' AS VERSION
      ,'P' AS AREA_CD
      ,'Nationwide'  AS AREA_DESC
      ,'P' AS AREA_TYPE 
FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND SIM_TYPE = 'Migrants'
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Prepaid Activation Subs : Tourists (IN + OUT) : DTAC
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
      ,'DB1S000104'	AS METRIC_CD
      ,'Prepaid Activation Subs : Tourists (IN + OUT) : DTAC' AS METRIC_NAME
      ,SUM(IFNULL(PP_GA_SALE_NSUBR,0) + IFNULL(PP_GA_PORT_IN_NSUBR,0)) AS METRIC_VALUE
      ,'DTAC' AS COMP_CD
      ,'A' AS VERSION
      ,'P' AS AREA_CD
      ,'Nationwide'  AS AREA_DESC
      ,'P' AS AREA_TYPE 
FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND SIM_TYPE = 'Tourists'
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Total Monthly Fee (Main + Topping) : DTAC
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
      ,'DB2R000200'	AS METRIC_CD
      ,'Total Monthly Fee (Main + Topping) : DTAC' AS METRIC_NAME
      ,SUM(IFNULL(FEE_TOPPING_AF_SHAR_AMNT,0)) AS METRIC_VALUE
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
 --Insert data : Total Monthly Fee (Main + Topping) : DTAC
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
      ,'DB2R000200'	AS METRIC_CD
      ,'Total Monthly Fee (Main + Topping) : DTAC' AS METRIC_NAME
      ,SUM(IFNULL(FEE_MAIN_AF_SHAR_AMNT,0) + IFNULL(FEE_TOPPING_AF_SHAR_AMNT,0)) AS METRIC_VALUE
      ,'DTAC' AS COMP_CD
      ,'A' AS VERSION
      ,'P' AS AREA_CD
      ,'Nationwide'  AS AREA_DESC
      ,'P' AS AREA_TYPE 
FROM ${DB_AGG}.DAIL_CTRN_PO_REVN_TTL
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE 
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Total Monthly Fee (Main + Topping) : DTAC
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
      ,'DB2R010200'	AS METRIC_CD
      ,'Total Monthly Fee (Main + Topping) B2C : DTAC' AS METRIC_NAME
      ,SUM(IFNULL(FEE_TOPPING_AF_SHAR_AMNT,0)) AS METRIC_VALUE
      ,'DTAC' AS COMP_CD
      ,'A' AS VERSION
      ,'P' AS AREA_CD
      ,'Nationwide'  AS AREA_DESC
      ,'P' AS AREA_TYPE 
FROM ${DB_AGG}.DAIL_CTRN_PP_REVN_TTL
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND ACCT_CLASS_CD = 'I'
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Total Monthly Fee (Main + Topping) : DTAC
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
      ,'DB2R010200'	AS METRIC_CD
      ,'Total Monthly Fee (Main + Topping) B2C : DTAC' AS METRIC_NAME
       ,SUM(IFNULL(FEE_MAIN_AF_SHAR_AMNT,0) + IFNULL(FEE_TOPPING_AF_SHAR_AMNT,0)) AS METRIC_VALUE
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
 --Insert data : SIM Only (Incd MNP) : DTAC
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2S000101' AS METRIC_CD
       ,'SIM Only (Incd MNP) : DTAC' AS METRIC_NAME
       ,SUM(IFNULL(PO_SIM_ONLY,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_CURRENT_PX_GA_CHNL_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : With Device (Incd MNP) : DTAC
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2S000102' AS METRIC_CD
       ,'With Device (Incd MNP) : DTAC' AS METRIC_NAME
       ,SUM(IFNULL(PO_DEVICE_BNDL,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_CURRENT_PX_GA_CHNL_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Pre to Post : DTAC
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2S000103' AS METRIC_CD
       ,'Pre to Post : DTAC' AS METRIC_NAME
       ,SUM(IFNULL(PO_PP2PO,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_CURRENT_PX_GA_CHNL_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : MNP : DTAC
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2S000104' AS METRIC_CD
       ,'MNP : DTAC' AS METRIC_NAME
       ,SUM(IFNULL(PO_PORT_IN,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_CURRENT_PX_GA_CHNL_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : SIM Only (Excld MNP) B2C : DTAC
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2S010101' AS METRIC_CD
       ,'SIM Only (Excld MNP) B2C : DTAC' AS METRIC_NAME
       ,SUM(IFNULL(B2C_PO_SIM_ONLY,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_CURRENT_PX_GA_CHNL_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : With Device (Excld MNP) B2C : DTAC
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2S010102' AS METRIC_CD
       ,'With Device (Excld MNP) B2C : DTAC' AS METRIC_NAME
       ,SUM(IFNULL(B2C_PO_DEVICE_BNDL,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_CURRENT_PX_GA_CHNL_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Pre to Post B2C : DTAC
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2S010103' AS METRIC_CD
       ,'Pre to Post B2C : DTAC' AS METRIC_NAME
       ,SUM(IFNULL(B2C_PO_PP2PO,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_CURRENT_PX_GA_CHNL_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : MNP B2C : DTAC
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2S010104' AS METRIC_CD
       ,'MNP B2C : DTAC' AS METRIC_NAME
       ,SUM(IFNULL(B2C_PO_PORT_IN,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_CURRENT_PX_GA_CHNL_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,5,6,7,8,9
;


/* -------------------------------------------------------------
 -- Postpaid Inflow M1 - Revenue
 ----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_PO_M1_REVENUE_NATION ON COMMIT PRESERVE ROWS AS
SELECT 
	A.DAY_ID
	,CASE WHEN (A.SUBR_ID = -1 OR B.SUBR_ID IS NOT NULL) THEN 
		CASE WHEN B.CHNL = 'Call center' THEN 'l) Call center'
			 WHEN B.CHNL = 'OnlineMedia' OR B.CHNL = 'OnlineStore' THEN 'm) Digital'
			 WHEN B.CHNL = 'Online' THEN 'm) Digital'
			 WHEN B.CHNL = 'SelfService' THEN 'n) SelfService'
			 WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_TYPE = 'dtac center FOFO'  THEN 'a) FOFO'
			 WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_TYPE = 'dtac hall' AND C.MAP_RTR_SUB_TYPE <> 'Postpaid VAN' THEN 'b) dtac Hall'
			 WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_TYPE = 'dtac center COCO' THEN 'c) COCO'
			 WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_TYPE = 'dtac express' THEN 'd) dtac Express'
			 WHEN C.MAP_PRTNR_CHNL_TYPE = 'Retail'  AND ( UPPER(C.MAP_RTR_SUB_TYPE) LIKE '%BLUE SHOP%' OR UPPER(C.MAP_RTR_SUB_TYPE) in ('FIGHTBACK – BLUE SHOP','FIGHTBACK – SIM WHOLESALES','FIGHTBACK & WIN BACK -  BLUE SHOP','FIGHTBACK & WIN BACK -  SIM WHOLESALES','SIM WHOLESALES','WIN BACK -  BLUE SHOP')) THEN 'e) Blue Shop'
			 WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_TYPE = 'dtac hall' AND C.MAP_RTR_SUB_TYPE = 'Postpaid VAN' THEN 'f) Postpaid VAN'
                      WHEN C.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND C.MAP_RTR_TYPE = 'Van' AND C.MAP_RTR_SUB_TYPE = 'Van'  THEN 'f) Postpaid VAN'
			 WHEN C.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND C.MAP_PRTNR_CHNL_SUB_TYPE = 'Event' THEN 'g) Key Account'
			 WHEN C.MAP_PRTNR_CHNL_TYPE = 'Partner' AND C.MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'g) Key Account'
			 WHEN C.MAP_PRTNR_CHNL_TYPE = 'Partner' AND C.MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'h) Modern Trade'
			 WHEN C.MAP_PRTNR_CHNL_TYPE = 'SME' THEN 'i) SME'
			 WHEN B.SGMT_CD = '3000' THEN 'i) SME'
			 WHEN B.SGMT_CD = '1000' AND COALESCE(B.CORP_M2M,-1) = 0 THEN 'j) Corp'
			 WHEN B.SGMT_CD = '1000' AND COALESCE(B.CORP_M2M,-1) = 1 THEN 'k) Corp M2M'
			 ELSE 'o) Others' 
		END 
	END AS CHANNEL 
	,SUM(REVN_AF_SHAR_AMNT) AS REVN_AF_SHAR_AMNT
FROM ${DB_AGG}.DAIL_POP_SUBR_REVN_CLT_TTL AS A 
INNER JOIN ${DB_AGG}.CLSTR_DAIL_NET_ADD AS B
	ON A.SBSCRPN_ID = B.SBSCRPN_ID
	AND ZEROIFNULL(B.ACTVN) + ZEROIFNULL(B.PORT_IN) + ZEROIFNULL(B.PP2PO) > 0 
LEFT JOIN ${DB_AGG}.CLSTR_DMS_PRTNR_MAPP_CHANNEL AS C
	ON B.RTR_ID = C.PRTNR_ID
WHERE A.DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND A.DAY_ID BETWEEN B.DAY_ID AND LAST_DAY(B.DAY_ID)
AND B.ACCT_TYPE_CD = 1
GROUP BY 1,2 ;

/* -------------------------------------------------------------
 --Insert data : Postpaid Inflow M1 : DTAC
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2R000500' AS METRIC_CD
       ,'Postpaid Inflow M1 : DTAC' AS METRIC_NAME
       ,SUM(IFNULL(REVN_AF_SHAR_AMNT,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_PO_M1_REVENUE_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Postpaid Inflow M1 : DTAC : B2B
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2R000500AB' AS METRIC_CD
       ,'Postpaid Inflow M1 : DTAC : B2B' AS METRIC_NAME
       ,SUM(IFNULL(REVN_AF_SHAR_AMNT,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_PO_M1_REVENUE_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('i) SME' , 'j) Corp', 'k) Corp M2M')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Postpaid Inflow M1 : DTAC : Branded Retail
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2R000500AC' AS METRIC_CD
       ,'Postpaid Inflow M1 : DTAC : Branded Retail' AS METRIC_NAME
       ,SUM(IFNULL(REVN_AF_SHAR_AMNT,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_PO_M1_REVENUE_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('a) FOFO' , 'b) dtac Hall', 'c) COCO', 'd) dtac Express')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Postpaid Inflow M1 : DTAC : Contact Center
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2R000500AD' AS METRIC_CD
       ,'Postpaid Inflow M1 : DTAC : Contact Center' AS METRIC_NAME
       ,SUM(IFNULL(REVN_AF_SHAR_AMNT,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_PO_M1_REVENUE_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('l) Call center')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Postpaid Inflow M1 : DTAC : Direct Sales
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2R000500AE' AS METRIC_CD
       ,'Postpaid Inflow M1 : DTAC : Direct Sales' AS METRIC_NAME
       ,SUM(IFNULL(REVN_AF_SHAR_AMNT,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_PO_M1_REVENUE_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('f) Postpaid VAN')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Postpaid Inflow M1 : DTAC : Key Account
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2R000500AF' AS METRIC_CD
       ,'Postpaid Inflow M1 : DTAC : Key Account' AS METRIC_NAME
       ,SUM(IFNULL(REVN_AF_SHAR_AMNT,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_PO_M1_REVENUE_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('g) Key Account')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Postpaid Inflow M1 : DTAC : Modern Trade
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2R000500AG' AS METRIC_CD
       ,'Postpaid Inflow M1 : DTAC : Modern Trade' AS METRIC_NAME
       ,SUM(IFNULL(REVN_AF_SHAR_AMNT,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_PO_M1_REVENUE_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('h) Modern Trade')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Postpaid Inflow M1 : DTAC : Others
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2R000500AH' AS METRIC_CD
       ,'Postpaid Inflow M1 : DTAC : Others' AS METRIC_NAME
       ,SUM(IFNULL(REVN_AF_SHAR_AMNT,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_PO_M1_REVENUE_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('o) Others')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Postpaid Inflow M1 : DTAC : Own Digital
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2R000500AI' AS METRIC_CD
       ,'Postpaid Inflow M1 : DTAC : Own Digital' AS METRIC_NAME
       ,SUM(IFNULL(REVN_AF_SHAR_AMNT,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_PO_M1_REVENUE_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('m) Digital', 'n) SelfService')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Postpaid Inflow M1 : DTAC : Retail Sales
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2R000500AJ' AS METRIC_CD
       ,'Postpaid Inflow M1 : DTAC : Retail Sales' AS METRIC_NAME
       ,SUM(IFNULL(REVN_AF_SHAR_AMNT,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_PO_M1_REVENUE_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('e) Blue Shop')
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Prepaid Churn Denominator
 ----------------------------------------------------------------*/ 
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB1S000201' AS METRIC_CD
       ,'Prepaid Churn Denominator' AS METRIC_NAME
       ,SUM(IFNULL(Prepaid_Churn_Denominator,0)) AS METRIC_VALUE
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
 --Insert data : Postpaid Churn Subs Voluntary B2C : DTAC
 ----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2S010201' AS METRIC_CD
       ,'Postpaid Churn Subs Voluntary B2C : DTAC' AS METRIC_NAME
       ,SUM(IFNULL(PO_CHRN_CLSE_NSUBR,0) + IFNULL(PO_CHRN_PORT_OUT_NSUBR,0) + IFNULL(PO_CHRN_PO2PP_NSUBR,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE 
FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND COALESCE(ACCT_CLASS_CD) = 'I'
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Postpaid Churn Subs Voluntary B2B : DTAC
 ----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2S020201' AS METRIC_CD
       ,'Postpaid Churn Subs Voluntary B2B : DTAC' AS METRIC_NAME
       ,SUM(IFNULL(PO_CHRN_CLSE_NSUBR,0) + IFNULL(PO_CHRN_PORT_OUT_NSUBR,0) + IFNULL(PO_CHRN_PO2PP_NSUBR,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE 
FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND COALESCE(ACCT_CLASS_CD) <> 'I'
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Postpaid Churn Subs Involuntary B2C : DTAC
 ----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2S010202' AS METRIC_CD
       ,'Postpaid Churn Subs Involuntary B2C : DTAC' AS METRIC_NAME
       ,SUM(IFNULL(PO_CHRN_FRCE_NSUBR,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE 
FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND COALESCE(ACCT_CLASS_CD) = 'I'
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Postpaid Churn Subs Involuntary B2B : DTAC
 ----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2S020202' AS METRIC_CD
       ,'Postpaid Churn Subs Involuntary B2B : DTAC' AS METRIC_NAME
       ,SUM(IFNULL(PO_CHRN_FRCE_NSUBR,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE 
FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND COALESCE(ACCT_CLASS_CD) <> 'I'
GROUP BY 1,2,3,5,6,7,8,9
;

/* -------------------------------------------------------------
 --Insert data : Postpaid Churn Denominator : B2C : DTAC
 ----------------------------------------------------------------*/ 
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2S010203' AS METRIC_CD
       ,'Postpaid Churn Denominator : B2C : DTAC' AS METRIC_NAME
       ,SUM(IFNULL(Postpaid_Churn_Denominator_B2C,0)) AS METRIC_VALUE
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
 --Insert data : Postpaid Churn Denominator : B2B : DTAC
 ----------------------------------------------------------------*/ 
INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
       ,'DB2S020203' AS METRIC_CD
       ,'Postpaid Churn Denominator : B2B : DTAC' AS METRIC_NAME
       ,SUM(IFNULL(Postpaid_Churn_Denominator,0) - IFNULL(Postpaid_Churn_Denominator_B2C,0)) AS METRIC_VALUE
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
 --Insert data : Total Inflow M1 : DTAC
 ----------------------------------------------------------------*/
 INSERT INTO ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION  (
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
SELECT
	TM_KEY_DAY
   ,'DB0R00010001' AS METRIC_CD
   ,'Total Inflow M1 : DTAC' AS METRIC_NAME
   ,SUM(METRIC_VALUE) AS METRIC_VALUE
   ,COMP_CD
   ,VERSION
   ,AREA_CD
   ,AREA_DESC
   ,AREA_TYPE
FROM ${DB_STAGE}.TEMP_DAIL_OB_CTRN_KPI_NATION 
WHERE METRIC_NAME IN ('Prepaid Inflow M1 : DTAC' , 'Postpaid Inflow M1 : DTAC')
GROUP BY 1,2,3,5,6,7,8,9
;

/*--------------------
----- 60 DPD ------
-----------------*/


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
SELECT 	DT AS TM_KEY_DAY
      ,'DB2S010601' AS METRIC_CD
      ,'Postpaid 60DPD B2C : DTAC' AS METRIC_NAME
      ,COUNT(*) AS METRIC_VALUE
      ,'DTAC' AS COMP_CD
      ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM DTPVTA.SNP_DAIL_SUBR_PROFL AS A   
WHERE SBSCRPN_CLASS_CD NOT IN ('V', 'S')
AND A.CCB_STAT_CD IN ('A', 'S')
AND A.ACCT_TYPE_CD = 1     
AND A.ACCT_CLASS_CD = 'I'
AND A.ACTV_CITRINE_FLG = 'Y'
AND DT  BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,5,6,7,8,9
;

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
SELECT 	DT AS TM_KEY_DAY
      ,'DB2S020601' AS METRIC_CD
      ,'Postpaid 60DPD B2B : DTAC' AS METRIC_NAME
      ,COUNT(*) AS METRIC_VALUE
      ,'DTAC' AS COMP_CD
      ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM DTPVTA.SNP_DAIL_SUBR_PROFL AS A   
WHERE SBSCRPN_CLASS_CD NOT IN ('V', 'S')
AND A.CCB_STAT_CD IN ('A', 'S')
AND A.ACCT_TYPE_CD = 1     
AND A.ACCT_CLASS_CD IN ('S','C')
AND A.ACTV_CITRINE_FLG = 'Y'
AND DT  BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,5,6,7,8,9
;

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
SELECT 	DT AS TM_KEY_DAY
      ,'DB2S020602' AS METRIC_CD
      ,'Postpaid SubBase B2B : DTAC' AS METRIC_NAME
      ,COUNT(*) AS METRIC_VALUE
      ,'DTAC' AS COMP_CD
      ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM DTPVTA.SNP_DAIL_SUBR_PROFL AS A   
WHERE SBSCRPN_CLASS_CD NOT IN ('V', 'S')
AND A.CCB_STAT_CD IN ('A', 'S')
AND A.ACCT_TYPE_CD = 1     
AND A.ACCT_CLASS_CD IN ('S','C')
AND DT  BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,5,6,7,8,9
;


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
SELECT 	DT AS TM_KEY_DAY
      ,'DB2S020601X' AS METRIC_CD
      ,'Postpaid 60DPD (Exclude M2M) B2B : DTAC' AS METRIC_NAME
      ,COUNT(*) AS METRIC_VALUE
      ,'DTAC' AS COMP_CD
      ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM DTPVTA.SNP_DAIL_SUBR_PROFL AS A   
WHERE SBSCRPN_CLASS_CD NOT IN ('V', 'S')
AND A.CCB_STAT_CD IN ('A', 'S')
AND A.ACCT_TYPE_CD = 1     
AND A.ACCT_CLASS_CD IN ('S','C')
AND A.ACTV_CITRINE_FLG = 'Y'
AND A.M2M_FLAG = 'N'
AND DT  BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,5,6,7,8,9
;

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
SELECT 	DT AS TM_KEY_DAY
      ,'DB2S020602X' AS METRIC_CD
      ,'Postpaid SubBase (Exclude M2M) B2B : DTAC' AS METRIC_NAME
      ,COUNT(*) AS METRIC_VALUE
      ,'DTAC' AS COMP_CD
      ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM DTPVTA.SNP_DAIL_SUBR_PROFL AS A   
WHERE SBSCRPN_CLASS_CD NOT IN ('V', 'S')
AND A.CCB_STAT_CD IN ('A', 'S')
AND A.ACCT_TYPE_CD = 1     
AND A.ACCT_CLASS_CD IN ('S','C')
AND A.M2M_FLAG = 'N'
AND DT  BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,5,6,7,8,9
;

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
SELECT 	DT AS TM_KEY_DAY
      ,'DB2S010602' AS METRIC_CD
      ,'Postpaid SubBase B2C : DTAC' AS METRIC_NAME
      ,COUNT(*) AS METRIC_VALUE
      ,'DTAC' AS COMP_CD
      ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM DTPVTA.SNP_DAIL_SUBR_PROFL AS A   
WHERE SBSCRPN_CLASS_CD NOT IN ('V', 'S')
AND A.CCB_STAT_CD IN ('A', 'S')
AND A.ACCT_TYPE_CD = 1     
AND A.ACCT_CLASS_CD = 'I'
AND  DT  BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,5,6,7,8,9
;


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
       ,'DB2S020101' AS METRIC_CD
       ,'Postpaid Gross Add (Exclude M2M) B2B : DTAC' AS METRIC_NAME
       ,SUM(IFNULL(PO_GA,0)) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM TEMP_CURRENT_PX_GA_CHNL_NATION
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('i) SME', 'j) Corp','FOFO')
and CHANNEL NOT IN ('k) Corp M2M')
GROUP BY 1,2,3,5,6,7,8,9
;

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
      ,'DB2S020201X' AS METRIC_CD
      ,'Postpaid Churn (Exclude M2M) : DTAC'	AS METRIC_NAME
      ,SUM(IFNULL(PO_CHRN_CLSE_NSUBR,0) + IFNULL(PO_CHRN_FRCE_NSUBR,0) + IFNULL(PO_CHRN_PORT_OUT_NSUBR,0) + IFNULL(PO_CHRN_PO2PP_NSUBR,0)) AS METRIC_VALUE
      ,'DTAC' AS COMP_CD
      ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND M2M_FLAG = 'N'
GROUP BY 1,2,3,5,6,7,8,9
;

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
      ,'DB2S020301' AS METRIC_CD
      ,'Postpaid Net Add (Exclude M2M) B2B : DTAC' AS METRIC_NAME
      ,SUM((IFNULL(PO_GA_SALE_NSUBR,0) + IFNULL(PO_GA_PORT_IN_NSUBR,0) + IFNULL(PO_GA_PP2PO_NSUBR,0))
	     - (IFNULL(PO_CHRN_CLSE_NSUBR,0) + IFNULL(PO_CHRN_FRCE_NSUBR,0) + IFNULL(PO_CHRN_PORT_OUT_NSUBR,0) + IFNULL(PO_CHRN_PO2PP_NSUBR,0))) AS METRIC_VALUE
      ,'DTAC' AS COMP_CD
      ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYP
FROM ${DB_AGG}.DAIL_CTRN_PX_ACTV
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND ACCT_CLASS_CD IN ('S','C')
AND M2M_FLAG = 'N'
GROUP BY 1,2,3,5,6,7,8,9
;



/* -------------------------------------------------------------
 --Insert data : VAS AP 1D
 ----------------------------------------------------------------*/


 
CREATE LOCAL TEMPORARY TABLE TEMP_VAS_DATA ON COMMIT PRESERVE ROWS AS
SELECT CAST(TO_CHAR(A.SWON_DT, 'YYYYMM') AS INT) AS SWON_MNTH
, A.SWON_DT AS DAY_ID
, A.CHANNEL
, SUM(A.AP1D_ANYPRC_AMNT) AS AP1D_AMT
FROM DTPVTA_DASH.DAIL_PP_SUBR_GA AS A 
WHERE  A.SWON_DT BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND A.AP1D_AMNT_BAND NOT LIKE '0'
GROUP BY 1,2,3;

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
)SELECT DAY_ID AS TM_KEY_DAY
       ,'DB1S000109' AS METRIC_CD
       ,'Prepaid VAS Day1 / AP 1D : DTAC' AS METRIC_NAME
       ,SUM(AP1D_AMT) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE 
FROM TEMP_VAS_DATA A
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3,5,6,7,8,9;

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
)SELECT DAY_ID AS TM_KEY_DAY
       ,'DB1S000109AC' AS METRIC_CD
       ,'Prepaid VAS Day1 / AP 1D : DTAC : Branded Retail' AS METRIC_NAME
       ,SUM(AP1D_AMT) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE 
FROM TEMP_VAS_DATA A
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('dtac Hall','COCO','FOFO')
GROUP BY 1,2,3,5,6,7,8,9;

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
)SELECT DAY_ID AS TM_KEY_DAY
       ,'DB1S000109AE' AS METRIC_CD
       ,'Prepaid VAS Day1 / AP 1D : DTAC : Direct Sales' AS METRIC_NAME
       ,SUM(AP1D_AMT) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE 
FROM TEMP_VAS_DATA A
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('Direct Sales')
GROUP BY 1,2,3,5,6,7,8,9;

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
)SELECT DAY_ID AS TM_KEY_DAY
       ,'DB1S000109AF' AS METRIC_CD
       ,'Prepaid VAS Day1 / AP 1D : DTAC : Key Account' AS METRIC_NAME
       ,SUM(AP1D_AMT) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE 
FROM TEMP_VAS_DATA A
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('Key Account')
GROUP BY 1,2,3,5,6,7,8,9;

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
)SELECT DAY_ID AS TM_KEY_DAY
       ,'DB1S000109AG' AS METRIC_CD
       ,'Prepaid VAS Day1 / AP 1D : DTAC : Modern Trade' AS METRIC_NAME
       ,SUM(AP1D_AMT) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE 
FROM TEMP_VAS_DATA A
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('Modern Trade')
GROUP BY 1,2,3,5,6,7,8,9;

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
)SELECT DAY_ID AS TM_KEY_DAY
       ,'DB1S000109AH' AS METRIC_CD
       ,'Prepaid VAS Day1 / AP 1D : DTAC : Others' AS METRIC_NAME
       ,SUM(AP1D_AMT) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE 
FROM TEMP_VAS_DATA A
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('Other')
GROUP BY 1,2,3,5,6,7,8,9;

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
)SELECT DAY_ID AS TM_KEY_DAY
       ,'DB1S000109AJ' AS METRIC_CD
       ,'Prepaid VAS Day1 / AP 1D : DTAC : Retail Sales' AS METRIC_NAME
       ,SUM(AP1D_AMT) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE 
FROM TEMP_VAS_DATA A
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('Retail Sales')
GROUP BY 1,2,3,5,6,7,8,9;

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
)SELECT DAY_ID AS TM_KEY_DAY
       ,'DB1S000109AK' AS METRIC_CD
       ,'Prepaid VAS Day1 / AP 1D : DTAC : Wholesales' AS METRIC_NAME
       ,SUM(AP1D_AMT) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE 
FROM TEMP_VAS_DATA A
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND CHANNEL IN ('Whole Sales')
GROUP BY 1,2,3,5,6,7,8,9;

CREATE LOCAL TEMPORARY TABLE TEMP_VAS_DATA_REV_CLSTR ON COMMIT PRESERVE ROWS AS
SELECT CAST(TO_CHAR(A.SWON_DT, 'YYYYMM') AS INT) AS SWON_MNTH
, A.SWON_DT AS DAY_ID
,A.SIM_TYPE
,count(DISTINCT A.SUBR_ID) AS REV_SUB
FROM DTPVTA_DASH.DAIL_PP_SUBR_GA AS A 
WHERE A.SWON_DT BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
GROUP BY 1,2,3;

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
)SELECT DAY_ID AS TM_KEY_DAY
       ,'DB1S000601' AS METRIC_CD
       ,'Prepaid Revenue Subs : Thai Mass : DTAC' AS METRIC_NAME
       ,SUM(REV_SUB) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE 
FROM TEMP_VAS_DATA_REV_CLSTR A
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND SIM_TYPE NOT IN ('Cambodia', 'Myanmar','Lao','Tourist') 
GROUP BY 1,2,3,5,6,7,8,9;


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
)SELECT DAY_ID AS TM_KEY_DAY
       ,'DB1S000602' AS METRIC_CD
       ,'Prepaid Revenue Subs : AEC/Migrants : DTAC' AS METRIC_NAME
       ,SUM(REV_SUB) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE 
FROM TEMP_VAS_DATA_REV_CLSTR A
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND SIM_TYPE IN ('Cambodia', 'Myanmar','Lao') 
GROUP BY 1,2,3,5,6,7,8,9;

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
)SELECT DAY_ID AS TM_KEY_DAY
       ,'DB1S000603' AS METRIC_CD
       ,'Prepaid Revenue Subs : Tourists (IN + OUT) : DTAC' AS METRIC_NAME
       ,SUM(REV_SUB) AS METRIC_VALUE
       ,'DTAC' AS COMP_CD
       ,'A' AS VERSION
       ,'P' AS AREA_CD
       ,'Nationwide'  AS AREA_DESC
       ,'P' AS AREA_TYPE 
FROM TEMP_VAS_DATA_REV_CLSTR A
WHERE DAY_ID BETWEEN '${DATE_DATE}'::DATE -9 AND '${DATE_DATE}'::DATE
AND SIM_TYPE = 'Tourist'
GROUP BY 1,2,3,5,6,7,8,9;
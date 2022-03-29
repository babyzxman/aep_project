/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_BS_USG_CSITE_WEEK_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  USAGE_BS_USG_CSITE_WEEK
#  Team                 :  BI
#  Developer            :  Gun T.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 - summary usage postpaid daily.
#  Target Table         :  DTPVTC.BS_USG_CSITE_WEEK
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  IMPALA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0     Gun T.            2020-10-19         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

--**************************************************************************************--
-- GET POSTPAID USAG
--**************************************************************************************--
/*DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_BS_USG_CSITE_WEEK_T01;

CREATE TABLE ${DB_STAGE}.USAGE_BS_USG_CSITE_WEEK_T01
AS
(
  SELECT
       NARU.CHRGD_SBSCRPN_ID    AS CHRGD_SBSCRPN_ID
      ,NARU.CALL_TYPE_GRP       AS CALL_TYPE_GRP
      ,NARU.ORIGNG_CELL_SITE_ID AS CELL_SITE_ID
      ,NARU.PRE_PST_NOW_PMT_CD  AS PRE_PST_NOW_PMT_CD
      ,SUM(NCALL)               AS SUM_USG
      ,SUM(CASE WHEN NARU.DUR_UOM_CD = 'Second' THEN (
                            CASE WHEN NARU.DUR_MEAS % 60 = 0
                            THEN CAST(TRUNC(NARU.DUR_MEAS / 60) AS INTEGER)
                            ELSE CAST(TRUNC(NARU.DUR_MEAS / 60) AS INTEGER) + 1 END)
                WHEN NARU.DUR_UOM_CD = 'Items' THEN CAST(NARU.DUR_MEAS AS DECIMAL(38,6))
                            ELSE 0 END) AS SUM_MOU
      ,SUM(CASE WHEN NARU.DUR_UOM_CD = 'Second' THEN NARU.DUR_MEAS/60
                WHEN NARU.DUR_UOM_CD = 'Items' THEN CAST(NARU.DUR_MEAS AS DECIMAL(38,6))
                            ELSE 0 END) AS SUM_DURN
      ,SUM(CASE WHEN NARU.CALL_NATION = 'Domestic' THEN ZEROIFNULL(NARU.TTL_DATA_VOL_NUM) ELSE 0 END) AS SUM_VOL
      ,SUM(ZEROIFNULL(NARU.NTWK_ACTY_CHRG_AMT_MAIN))           AS SUM_REVENUE
  FROM  DTPVTC.USG_A_USAGE_DAILY     AS NARU
  WHERE NARU.CALL_NATION   IN ('Domestic', 'International')
    AND NARU.CALL_TYPE_GRP IN ('Voice', 'DATA')
    AND NARU.NTWK_ACTY_START_DT BETWEEN '${PREV_DATE_DATE[6]}' AND '${DATE_DATE}'
    AND NARU.DATA_DT            BETWEEN '${PREV_DATE_DATE[6]}' AND '${NEXT_DATE_DATE[1]}'
  GROUP BY 1,2,3,4
 );
*/

--**************************************************************************************--
-- GET PREPAID USAG
--**************************************************************************************--
/*INSERT INTO ${DB_STAGE}.USAGE_BS_USG_CSITE_WEEK_T01
 (
 CHRGD_SBSCRPN_ID,
 CALL_TYPE_GRP,
 CELL_SITE_ID,
 PRE_PST_NOW_PMT_CD,
 SUM_USG,
 SUM_MOU,
 SUM_DURN,
 SUM_VOL,
 SUM_REVENUE
)
 SELECT 
       NARU.CHRGD_SBSCRPN_ID    AS CHRGD_SBSCRPN_ID
      ,NARU.CALL_TYPE_GRP       AS CALL_TYPE_GRP
      ,NARU.ORIGNG_CELL_SITE_ID AS CELL_SITE_ID
      ,NARU.PRE_PST_NOW_PMT_CD  AS PRE_PST_NOW_PMT_CD
      ,SUM(NCALL)               AS SUM_USG
      ,SUM(CASE WHEN NARU.DUR_UOM_CD = 'Second' THEN (CASE WHEN NARU.DUR_MEAS % 60 = 0 THEN CAST(NARU.DUR_MEAS / 60 AS INTEGER) ELSE CAST(NARU.DUR_MEAS / 60 AS INTEGER) + 1 END) WHEN NARU.DUR_UOM_CD = 'Items' THEN CAST(NARU.DUR_MEAS AS DECIMAL(38,6)) ELSE 0 END) AS SUM_MOU
      ,SUM(CASE WHEN NARU.DUR_UOM_CD = 'Second' THEN NARU.DUR_MEAS/60 WHEN NARU.DUR_UOM_CD = 'Items' THEN CAST(NARU.DUR_MEAS AS DECIMAL(38,6)) ELSE 0 END) AS SUM_DURN
      ,SUM(CASE WHEN NARU.CALL_NATION = 'Domestic' THEN ZEROIFNULL(NARU.TTL_DATA_VOL_NUM) ELSE 0 END) AS SUM_VOL
      ,SUM(ZEROIFNULL(NARU.NTWK_ACTY_CHRG_AMT_MAIN))           AS SUM_REVENUE 
  FROM  DTPVTC.USG_A_USAGE_DAILY     AS NARU
  WHERE NARU.PRE_PST_NOW_PMT_CD = '0' -- 0: Pre-paid
    AND NARU.CALL_NATION   IN ('Domestic', 'International') 
    AND NARU.CALL_TYPE_GRP IN ('Voice', 'DATA')
    AND NARU.NTWK_ACTY_START_DT BETWEEN '${PREV_DATE_DATE[7]}' AND '${DATE_DATE}'
    AND NARU.DATA_DT            BETWEEN '${PREV_DATE_DATE[7]}' AND '${NEXT_DATE_DATE[4]}'
  GROUP BY 1,2,3,4

REFRESH ${DB_STAGE}.USAGE_BS_USG_CSITE_WEEK_T01;*/

--**************************************************************************************--
-- GET SUBR PROFILE
--**************************************************************************************--
DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_BS_USG_CSITE_WEEK_SUBR_PROFL;

CREATE TABLE ${DB_STAGE}.USAGE_BS_USG_CSITE_WEEK_SUBR_PROFL
AS (
 SELECT
       SDSP.SUBR_ID         AS ROOT_SBSCRPN_ID
      ,SDSP.CURR_SBSCRPN_ID AS CURR_SBSCRPN_ID
      ,SBLG.CURR_SBSCRPN_ID AS CHRGD_SBSCRPN_ID
      ,SDSP.DT              AS WEEK_DT
 FROM DTPVTA.SNP_DAIL_SUBR_PROFL   AS SDSP
 INNER JOIN DTPVTA.DIM_SUBR_PROFL  AS DSP
 ON SDSP.SUBR_ID = DSP.SUBR_ID
 INNER JOIN DTPVTA.SBSCRPN_LOGIC   AS SBLG
 ON SDSP.SUBR_ID = SBLG.SUBR_ID
 AND SBLG.SBSCRPN_END_DT   >= '${PREV_DATE_DATE[6]} 00:00:00'::TIMESTAMP
 AND SBLG.SBSCRPN_START_DT <= '${DATE_DATE} 23:59:59'::TIMESTAMP
 WHERE
 ((SDSP.IN_STAT_CD IN ('2', '3', '4', '5', '6') AND SDSP.ACCT_TYPE_CD = 0)
   OR SDSP.ACCT_TYPE_CD = 1 )
  AND SDSP.SBSCRPN_CLASS_CD NOT IN ('S','V')
  AND (COALESCE(DSP.SWTCH_OFF_DT, '9999-12-31 23:59:59'::TIMESTAMP) >= '${PREV_DATE_DATE[6]} 00:00:00'::TIMESTAMP)
  AND SDSP.DT = '${DATE_DATE}'::DATE
);

--**************************************************************************************--
-- Summary with profile.
--**************************************************************************************--
DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_BS_USG_CSITE_WEEK_SUM;

CREATE TABLE ${DB_STAGE}.USAGE_BS_USG_CSITE_WEEK_SUM
AS
(
SELECT 
     SBSP.ROOT_SBSCRPN_ID   AS ROOT_SBSCRPN_ID
    ,SBSP.CURR_SBSCRPN_ID   AS CURR_SBSCRPN_ID
    ,NARU.CALL_TYPE_GRP
    ,NARU.CELL_SITE_ID  
    ,SUM(NARU.SUM_USG)      AS SUM_USG
    ,SUM(NARU.SUM_MOU)      AS SUM_MOU
    ,SUM(NARU.SUM_DURN)     AS SUM_DURN
    ,SUM(NARU.SUM_VOL)      AS SUM_VOL
    ,SUM(NARU.SUM_REVENUE)  AS SUM_REVENUE
FROM ${DB_AGG}.BS_USG_CSITE_WEEK_USAGE             as NARU
INNER JOIN ${DB_STAGE}.USAGE_BS_USG_CSITE_WEEK_SUBR_PROFL as SBSP 
  ON SBSP.CHRGD_SBSCRPN_ID = NARU.CHRGD_SBSCRPN_ID
  and SBSP.CHRGD_SBSCRPN_ID is not null
WHERE NARU.BUSINESS_DATE = '${DATE_DATE}'
GROUP BY 1,2,3,4
);

--**************************************************************************************--
-- Get Cell_id.
--**************************************************************************************--
-- --------------------------------------------------
-- CREATE : Master CELL_SITE
DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_BS_USG_CSITE_WEEK_CELL_SITE;

CREATE TABLE ${DB_STAGE}.USAGE_BS_USG_CSITE_WEEK_CELL_SITE
AS 
(
 SELECT     
     MCS.CELL_ID
    ,MCS.SITE_ID
    ,MCS.SITE_NAME_EN
    ,MCS.AMPHUR_CD 
    ,MCS.AMPHUR_EN 
    ,MCS.PROVINCE_CD 
    ,MCS.PROVINCE_EN
  FROM DTPVTA.MAST_CELL_SITE MCS
  WHERE CELL_ID IS NOT NULL 
 );

/* INSERT INTO RTG_TABLE_NAME : ${DB_STAGE}.BS_USG_CSITE_WEEK_USAGE */
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
     ROOT_SBSCRPN_ID
    ,CURR_SBSCRPN_ID
    ,WEEK_DT
    ,CELL_SITE_ID
    ,CALL_TYPE_GRP
    ,NTWK_SITE_ID
    ,CELL_SITE_DESC
    ,AMPHUR_CD
    ,AMPHUR_NM
    ,PROVINCE_CD
    ,PROVINCE_NM
    ,SUM_USG
    ,SUM_MOU
    ,SUM_DURN
    ,SUM_VOL
    ,SUM_REVENUE
/* processing columns*/
    ,START_DATE
    ,END_DATE
    ,RECORD_DELETED_FLAG
    ,CTL_ID
    ,UPDATE_PROCESS_NAME
    ,UPDATE_PROCESS_ID
    ,BUSINESS_DATE
 )
SELECT 
     USG.ROOT_SBSCRPN_ID                      AS ROOT_SBSCRPN_ID
    ,USG.CURR_SBSCRPN_ID                      AS CURR_SBSCRPN_ID
    ,cast('${DATE_DATE}'    as DATE)   AS WEEK_DT
    ,cast(USG.CELL_SITE_ID  as varchar(20))   AS CELL_SITE_ID 
    ,cast(USG.CALL_TYPE_GRP as varchar(20))   AS CALL_TYPE_GRP
    ,cast(MCS.SITE_ID       as varchar(20))   AS NTWK_SITE_ID
    ,cast(MCS.SITE_NAME_EN  as varchar(100))  AS CELL_SITE_DESC
    ,cast(MCS.AMPHUR_CD     as varchar(10))   AS AMPHUR_CD
    ,cast(MCS.AMPHUR_EN     as varchar(100))  AS AMPHUR_EN 
    ,cast(MCS.PROVINCE_CD   as varchar(10))   AS PROVINCE_CD 
    ,cast(MCS.PROVINCE_EN   as varchar(100))  AS PROVINCE_NM
    ,cast(USG.SUM_USG       as int)        AS SUM_USG
    ,cast(USG.SUM_MOU       as decimal(18,4)) AS SUM_MOU
    ,cast(USG.SUM_DURN      as decimal(18,4)) AS SUM_DURN
    ,cast(USG.SUM_VOL       as decimal(18,0)) AS SUM_VOL
    ,cast(USG.SUM_REVENUE   as decimal(18,4)) AS SUM_REVENUE
  /* processing columns. */
    ,cast('${DATE_DATE}'    as date)   AS START_DATE
    ,cast('9999-12-31'      as date)   AS END_DATE
    ,cast('0'               as int)        AS RECORD_DELETED_FLAG
    ,cast('${EXECUTION_ID}' as varchar(10))   AS CTL_ID
    ,cast('${PROCESS_NAME}' as varchar(30))   AS UPDATE_PROCESS_NAME
    ,cast('0'               as int)        AS UPDATE_PROCESS_ID
    ,CAST('${DATE_DATE}' as DATE) AS BUSINESS_DATE
FROM ${DB_STAGE}.USAGE_BS_USG_CSITE_WEEK_SUM            AS USG
LEFT OUTER JOIN ${DB_STAGE}.USAGE_BS_USG_CSITE_WEEK_CELL_SITE AS MCS
       ON USG.CELL_SITE_ID = MCS.CELL_ID;

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_BS_USG_CSITE_WEEK_VALIDATE;

CREATE TABLE ${DB_STAGE}.USAGE_BS_USG_CSITE_WEEK_VALIDATE
AS 
(
 SELECT     
     *
 FROM ${DB_STAGE}.${RTG_TABLE_NAME}
 WHERE ROOT_SBSCRPN_ID IN (select distinct ROOT_SBSCRPN_ID FROM DTPVTA_MN.BS_USG_CSITE_WEEK WHERE WEEK_DT = '${DATE_DATE}')
);

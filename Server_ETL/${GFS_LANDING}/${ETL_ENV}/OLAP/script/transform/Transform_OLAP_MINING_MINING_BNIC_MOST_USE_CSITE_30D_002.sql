/*#######################################################################
#  Project       :  DTAC - AEP
#  Script        :  Transform_OLAP_MINING_MINING_BNIC_MOST_USE_CSITE_30D_002.sql
#  Team          :  BI
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  ${DB_STAGE}.BNIC_MOST_USE_CSITE_30D
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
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
#  1.0       Naruebej H.           2024-07-16        Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

--**************************************************************************************--
-- Summary with profile.
--**************************************************************************************--
DROP TABLE IF EXISTS ${DB_STAGE}.MINING_BNIC_USG_DAILY_RNK_PRFL;
CREATE TABLE ${DB_STAGE}.MINING_BNIC_USG_DAILY_RNK_PRFL
AS
(
SELECT
     SBSP.SUBR_ID   AS ROOT_SBSCRPN_ID
    ,SBSP.CURR_SBSCRPN_ID   AS CURR_SBSCRPN_ID
 --   ,NARU.CALL_TYPE_GRP
    ,NARU.CELL_SITE_ID
FROM ${DB_STAGE}.MINING_BNIC_USG_A_USAGE_DAILY_30D_RNK as NARU
INNER JOIN ${DB_AGG}.SBSCRPN_LOGIC as SBSP
  ON NARU.CHRGD_SBSCRPN_ID = SBSP.CURR_SBSCRPN_ID
where 1=1
)
SEGMENTED BY HASH(ROOT_SBSCRPN_ID, CELL_SITE_ID) ALL NODES;

select current_timestamp(0);

--**************************************************************************************--
-- Get Cell_id.
--**************************************************************************************--
-- --------------------------------------------------
-- CREATE : Master CELL_SITE
DROP TABLE IF EXISTS ${DB_STAGE}.MINING_BNIC_USG_CSITE_DAILY_CSITE;
CREATE TABLE ${DB_STAGE}.MINING_BNIC_USG_CSITE_DAILY_CSITE AS (
 SELECT  MCS.CELL_ID
    ,MCS.SITE_ID
    ,UPPER(MCS.SITE_NAME_EN) AS SITE_NAME_EN
    ,MCS.TUMBON_CD
    ,UPPER(MCS.TUMBON_EN) TUMBON_EN
    ,MCS.AMPHUR_CD
    ,UPPER(MCS.AMPHUR_EN) AMPHUR_EN
    ,MCS.PROVINCE_CD
    ,UPPER(MCS.PROVINCE_EN) PROVINCE_EN
    ,MCS.CCAATT_CD
    ,MCS.STD_SITE_NM
    ,MCS.STD_SITE_REF
  FROM ${DB_AGG}.MAST_CELL_SITE MCS
  WHERE CELL_ID IS NOT NULL
  LIMIT 1 OVER(PARTITION BY  MCS.CELL_ID, MCS.SITE_ID ORDER BY MCS.SITE_ID)
--) UNSEGMENTED ALL NODES;
)SEGMENTED BY HASH(CELL_ID) ALL NODES;
 
select current_timestamp(0);

DROP TABLE IF EXISTS ${DB_STAGE}.MINING_BNIC_USG_CSITE_DAILY_PRE;
CREATE TABLE ${DB_STAGE}.MINING_BNIC_USG_CSITE_DAILY_PRE
AS
(
SELECT USG.*
    ,CAST(MCS.SITE_ID       AS VARCHAR(20))   AS NTWK_SITE_ID
    ,CAST(MCS.SITE_NAME_EN  AS VARCHAR(200))  AS CELL_SITE_DESC
    ,CAST(MCS.TUMBON_CD     AS VARCHAR(10))   AS TUMBON_CD
    ,CAST(MCS.TUMBON_EN     AS VARCHAR(400))  AS TUMBON_EN
    ,CAST(MCS.AMPHUR_CD     AS VARCHAR(10))   AS AMPHUR_CD
    ,CAST(MCS.AMPHUR_EN     AS VARCHAR(400))  AS AMPHUR_EN
    ,CAST(MCS.PROVINCE_CD   AS VARCHAR(10))   AS PROVINCE_CD
    ,CAST(MCS.PROVINCE_EN   AS VARCHAR(400))  AS PROVINCE_EN
    ,CAST(MCS.CCAATT_CD     AS VARCHAR(10))   AS CCAATT_CD
    ,CAST(MCS.STD_SITE_NM   AS VARCHAR(100))   AS STD_SITE_NM
    ,CAST(MCS.STD_SITE_REF  AS VARCHAR(100))   AS STD_SITE_REF	
FROM ${DB_STAGE}.MINING_BNIC_USG_DAILY_RNK_PRFL AS USG
LEFT OUTER JOIN ${DB_STAGE}.MINING_BNIC_USG_CSITE_DAILY_CSITE AS MCS
       ON USG.CELL_SITE_ID = MCS.CELL_ID
)SEGMENTED BY HASH(ROOT_SBSCRPN_ID, CURR_SBSCRPN_ID) ALL NODES;

/*
--truncate table DTPVTA_MN.BNIC_BS_MOST_USG_CSITE_MNTH;
DELETE FROM ${DB_AGG}_MN.BNIC_MOST_USE_CSITE_30D
WHERE DAY_ID = '${DATE_DATE}'::date;
*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 ROOT_SBSCRPN_ID,
 CURR_SBSCRPN_ID,
 KEY_MNTH,
 DAY_ID,
 CELL_SITE_ID,
 NTWK_SITE_ID,
 CELL_SITE_DESC,
 STD_SITE_NM,
 STD_SITE_REF,
 PROVINCE_CD,
 PROVINCE_NM,
 AMPHUR_CD,
 AMPHUR_NM,
 TUMBON_CD,
 TUMBON_NM,
 BUSINESS_DATE
)
SELECT 
    ROOT_SBSCRPN_ID,
    CURR_SBSCRPN_ID,
    TO_CHAR('${DATE_DATE}'::DATE,'YYYYMM')::INT KEY_MNTH,
    '${DATE_DATE}'::DATE DAY_ID,
    CELL_SITE_ID,
    NTWK_SITE_ID,
    CELL_SITE_DESC,
    STD_SITE_NM,
    STD_SITE_REF,
    PROVINCE_CD,
    PROVINCE_EN,
    AMPHUR_CD,
    AMPHUR_EN,
    TUMBON_CD,
    TUMBON_EN,
    '${DATE_DATE}'::DATE BUSINESS_DATE
FROM ${DB_STAGE}.MINING_BNIC_USG_CSITE_DAILY_PRE
;

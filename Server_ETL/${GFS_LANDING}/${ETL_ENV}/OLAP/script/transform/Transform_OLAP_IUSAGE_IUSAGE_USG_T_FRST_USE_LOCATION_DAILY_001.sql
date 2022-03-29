/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_USG_T_FRST_USE_LOCATION_DAILY_001.sql
#  Project              :  DTAC - AEP
#  Process name             :  IUSAGE_USG_T_FRST_USE_LOCATION_DAILY.sql
#  Team                 :  BI
#  Developer            :  Thanyalak S.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPHTC.USG_T_FRST_USE_LOCATION_DAILY
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  IMPALA
#      ${DB_STAGE}    =  DTPHTT
#      ${DB_ODS}      =  DTPHTO
#      ${DB_AGG}      =  DTPHTA
#      ${DB_TRG}      =  DTPHTC
#      ${DB_COMMON}   =  DTPHTC
#      ${DB_BASE}     =  DTPHTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0     Thanyalak S.            2021-02-23         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

-----------------------------------------------------------
-- Get information about first usgage.
-----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.USG_T_FRST_USE_LOCATION_TRX;

CREATE TABLE ${DB_STAGE}.USG_T_FRST_USE_LOCATION_TRX
AS(
SELECT 
     chrgd_sbscrpn_id     as sbscrpn_id
    ,ntwk_acty_start_dttm as ntwk_acty_start_dttm
    ,ntwk_acty_start_dt   as business_date
    ,pre_pst_now_pmt_cd
    ,origng_cell_site_id  as cellsite_id
FROM  DTPHTC.USG_A_USAGE_DAILY
WHERE NTWK_ACTY_START_DT = '${DATE_DATE}' -- BD_DATE
  AND ORIGNG_CELL_SITE_ID IS NOT NULL
  AND CHRGD_SBSCRPN_ID IS NOT NULL 
--  AND ADJUSTMENT_FLAG = 0          -- Filter adjustment records.
--  AND NTWRK_ACTY_RERATED_IND = 0   -- Filter rerated records.
  AND DATA_DT >= '${DATE_DATE}'
  AND DATA_DT <= '${NEXT_DATE_DATE[10]}'
);

--
-- Prepare master cell_site
-- 
DROP TABLE IF EXISTS ${DB_STAGE}.USG_T_FRST_USE_LOCATION_CELL;

CREATE TABLE ${DB_STAGE}.USG_T_FRST_USE_LOCATION_CELL
AS(
SELECT  
     cell_id
    ,site_id
    ,sector_no
    ,tumbon_cd
    ,amphur_cd
    ,province_cd
    ,region_en
    ,service_loc
FROM DTPHTA.MAST_CELL_SITE
WHERE CELL_ID IS NOT NULL
 and UPPER(COALESCE(TRIM(SERVICE_LOC),'')) <> 'UNDEFINED'
);

-- 
-- Get First use location.
-- 
DROP TABLE IF EXISTS ${DB_STAGE}.USG_T_FRST_USE_LOCATION_MIN;

CREATE TABLE ${DB_STAGE}.USG_T_FRST_USE_LOCATION_MIN
AS (
SELECT 
     NARU.SBSCRPN_ID                  AS SBSCRPN_ID
    /*,MIN(CAST(NARU.NTWK_ACTY_START_DTTM AS VARCHAR(19))
          ||'|'||COALESCE(CS.TUMBON_CD,'XX')
          ||'|'||COALESCE(CS.AMPHUR_CD,'XX')
          ||'|'||COALESCE(CS.PROVINCE_CD,'XX')
          ||'|'||COALESCE(TRIM(CAST(CS.CELL_ID AS VARCHAR(20))),'XX')) 
    AS DUMMY*/
    ,MIN(concat(CAST(NARU.NTWK_ACTY_START_DTTM AS VARCHAR(19))
          ,'|',COALESCE(CS.TUMBON_CD,'XX')
          ,'|',COALESCE(CS.AMPHUR_CD,'XX')
          ,'|',COALESCE(CS.PROVINCE_CD,'XX')
          ,'|',COALESCE(TRIM(CAST(CS.CELL_ID AS VARCHAR(20))),'XX'))) 
    AS DUMMY
FROM ${DB_STAGE}.USG_T_FRST_USE_LOCATION_TRX        AS NARU
INNER JOIN ${DB_STAGE}.USG_T_FRST_USE_LOCATION_CELL AS CS
    ON NARU.CELLSITE_ID = CS.CELL_ID
GROUP BY 1
);

DROP TABLE IF EXISTS ${DB_STAGE}.USG_T_FRST_USE_LOCATION_MIN1;

CREATE TABLE ${DB_STAGE}.USG_T_FRST_USE_LOCATION_MIN1
AS (
 SELECT
     CAST(SBSCRPN_ID AS DECIMAL(38,4)) AS SBSCRPN_ID
    ,CAST(SPLIT_PART(DUMMY,'|',1) AS TIMESTAMP)   AS FRST_USG_DTTM
    ,CAST(NULLIF(SPLIT_PART(DUMMY,'|',2),'XX') AS VARCHAR(3))  AS FRST_USG_TMBN_CD
    ,CAST(NULLIF(SPLIT_PART(DUMMY,'|',3),'XX') AS VARCHAR(3))  AS FRST_USG_AMPHUR_CD
    ,CAST(NULLIF(SPLIT_PART(DUMMY,'|',4),'XX') AS VARCHAR(3))  AS FRST_USG_PROVNC_CD
    ,CAST(NULLIF(SPLIT_PART(DUMMY,'|',5),'XX') AS VARCHAR(20)) AS FRST_USG_CELL_SITE_ID
FROM ${DB_STAGE}.USG_T_FRST_USE_LOCATION_MIN
);

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
  SBSCRPN_ID
 ,FRST_USG_DTTM
 ,FRST_USG_TMBN_CD
 ,FRST_USG_AMPHUR_CD
 ,FRST_USG_PROVNC_CD
 ,FRST_USG_CELL_SITE_ID
 ,EXECUTION_ID
 ,BUSINESS_DATE
 ,PROCESS_NAME
 ,DW_LAST_UPDATE_TIME
)
SELECT 
     SBSCRPN_ID
    ,FRST_USG_DTTM
    ,FRST_USG_TMBN_CD
    ,FRST_USG_AMPHUR_CD
    ,FRST_USG_PROVNC_CD
    ,FRST_USG_CELL_SITE_ID
    ,CAST('${EXECUTION_ID}' AS BIGINT)            AS EXECUTION_ID
    ,CAST('${DATE_DATE}' AS VARCHAR(10))          AS BUSINESS_DATE
    ,cAST('${PROCESS_NAME}' AS VARCHAR(300)) as PROCESS_NAME
    ,current_timestamp() as DW_LAST_UPDATE_TIME
FROM ${DB_STAGE}.USG_T_FRST_USE_LOCATION_MIN1
;


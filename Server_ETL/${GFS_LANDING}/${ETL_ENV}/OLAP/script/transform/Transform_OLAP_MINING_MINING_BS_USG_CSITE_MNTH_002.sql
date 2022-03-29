/*#######################################################################
#  Script               :  Transform_OLAP_MINING_MINING_BS_USG_CSITE_MNTH_002.sql
#  Project              :  DTAC - AEP
#  Process name         :  MINING_BS_USG_CSITE_MNTH
#  Team                 :  BI
#  Developer            :  Khachornpop W.
#  SA                   :  Khachornpop W.
#  Description          :  MINING
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 - summary usage postpaid daily.
#  Target Table         :  DTPVTA_MN.BS_USG_CSITE_MNTH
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
-- GET SUBR PROFILE
--**************************************************************************************--
DROP TABLE IF EXISTS DTPVTT.MINING_BS_USG_CSITE_MNTH_SUBR_PROFL;
CREATE TABLE DTPVTT.MINING_BS_USG_CSITE_MNTH_SUBR_PROFL AS (
SELECT
  LOGIC.CURR_SBSCRPN_ID AS CHRGD_SBSCRPN_ID
 ,MAX(BSCUST.ROOT_SBSCRPN_ID) AS ROOT_SBSCRPN_ID
 ,MAX(BSCUST.CURR_SBSCRPN_ID) AS CURR_SBSCRPN_ID
 ,MAX(BSCUST.KEY_MNTH) AS KEY_MNTH
 ,MAX(BSCUST.FULL_MNTH_FLG) AS FULL_MNTH_FLG
FROM DTPVTA_MN.BS_CUST_MNTH AS BSCUST
INNER JOIN DTPVTA.SBSCRPN_LOGIC AS LOGIC
    ON BSCUST.ROOT_SBSCRPN_ID = LOGIC.SUBR_ID
    AND LOGIC.SBSCRPN_END_DT   >= '${MONTH_FDATE} 00:00:00'::TIMESTAMP
    AND LOGIC.SBSCRPN_START_DT <= '${MONTH_LDATE} 23:59:59'::TIMESTAMP
WHERE BSCUST.KEY_MNTH = ${MONTH_ID}
GROUP BY 1
) SEGMENTED BY HASH(CHRGD_SBSCRPN_ID) ALL NODES;

--**************************************************************************************--
-- Summary with profile.
--**************************************************************************************--
DROP TABLE IF EXISTS DTPVTT.MINING_BS_USG_CSITE_MNTH_SUM;
CREATE TABLE DTPVTT.MINING_BS_USG_CSITE_MNTH_SUM
AS
(
SELECT
     SBSP.ROOT_SBSCRPN_ID   AS ROOT_SBSCRPN_ID
    ,SBSP.CURR_SBSCRPN_ID   AS CURR_SBSCRPN_ID
    ,NARU.CALL_TYPE_GRP
    ,NARU.CELL_SITE_ID
    ,SBSP.FULL_MNTH_FLG
    ,SUM(NARU.SUM_USG)      AS SUM_USG
    ,SUM(NARU.SUM_MOU)      AS SUM_MOU
    ,SUM(NARU.SUM_DURN)     AS SUM_DURN
    ,SUM(NARU.SUM_VOL)      AS SUM_VOL
    ,SUM(NARU.NTWK_ACTY_CHRG_AMT_MAIN + NARU.NTWK_ACTY_CHRG_DEBT_AMT)  AS SUM_REVENUE
FROM DTPVTT.MINING_USG_A_USAGE_DAILY as NARU
INNER JOIN DTPVTT.MINING_BS_USG_CSITE_MNTH_SUBR_PROFL as SBSP
  ON NARU.CHRGD_SBSCRPN_ID = SBSP.CHRGD_SBSCRPN_ID
GROUP BY 1,2,3,4,5
)SEGMENTED BY HASH(ROOT_SBSCRPN_ID) ALL NODES;

--**************************************************************************************--
-- Get Cell_id.
--**************************************************************************************--
-- --------------------------------------------------
-- CREATE : Master CELL_SITE
DROP TABLE IF EXISTS DTPVTT.MINING_BS_USG_CSITE_MNTH_CELL_SITE;
CREATE TABLE DTPVTT.MINING_BS_USG_CSITE_MNTH_CELL_SITE AS (
 SELECT MCS.CELL_ID
    ,MCS.SITE_ID
    ,MCS.SITE_NAME_EN
    ,MCS.AMPHUR_CD
    ,MCS.AMPHUR_EN
    ,MCS.PROVINCE_CD
    ,MCS.PROVINCE_EN
  FROM DTPVTA.MAST_CELL_SITE MCS
  WHERE CELL_ID IS NOT NULL
)SEGMENTED BY HASH(CELL_ID) ALL NODES;

DROP TABLE IF EXISTS DTPVTT.MINING_BS_USG_CSITE_MNTH;
CREATE TABLE DTPVTT.MINING_BS_USG_CSITE_MNTH AS (
SELECT
     USG.ROOT_SBSCRPN_ID   AS ROOT_SBSCRPN_ID
    ,USG.CURR_SBSCRPN_ID   AS CURR_SBSCRPN_ID
    ,${MONTH_ID}           AS KEY_MNTH
    ,USG.FULL_MNTH_FLG
    ,cast(USG.CELL_SITE_ID  as varchar(20))   AS CELL_SITE_ID
    ,cast(USG.CALL_TYPE_GRP as varchar(20))   AS CALL_TYPE_GRP
    ,cast(MCS.SITE_ID       as varchar(20))   AS NTWK_SITE_ID
    ,cast(MCS.SITE_NAME_EN  as varchar(100))  AS CELL_SITE_DESC
    ,cast(MCS.AMPHUR_CD     as varchar(10))   AS AMPHUR_CD
    ,cast(MCS.AMPHUR_EN     as varchar(100))  AS AMPHUR_EN
    ,cast(MCS.PROVINCE_CD   as varchar(10))   AS PROVINCE_CD
    ,cast(MCS.PROVINCE_EN   as varchar(100))  AS PROVINCE_NM
    ,cast(USG.SUM_USG       as int)           AS SUM_USG
    ,cast(USG.SUM_MOU       as decimal(18,4)) AS SUM_MOU
    ,cast(USG.SUM_DURN      as decimal(18,4)) AS SUM_DURN
    ,cast(USG.SUM_VOL       as decimal(18,0)) AS SUM_VOL
    ,cast(USG.SUM_REVENUE   as decimal(18,4)) AS SUM_REVENUE
FROM DTPVTT.MINING_BS_USG_CSITE_MNTH_SUM AS USG
LEFT OUTER JOIN DTPVTT.MINING_BS_USG_CSITE_MNTH_CELL_SITE AS MCS
       ON USG.CELL_SITE_ID = MCS.CELL_ID
)SEGMENTED BY HASH(ROOT_SBSCRPN_ID) ALL NODES;

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
     ROOT_SBSCRPN_ID
    ,CURR_SBSCRPN_ID
    ,KEY_MNTH
    ,FULL_MNTH_FLG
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
    ,START_DATE
    ,END_DATE
    ,BUSINESS_DATE
 )
SELECT ROOT_SBSCRPN_ID
    ,CURR_SBSCRPN_ID
    ,KEY_MNTH
    ,FULL_MNTH_FLG
    ,CELL_SITE_ID
    ,CALL_TYPE_GRP
    ,NTWK_SITE_ID
    ,CELL_SITE_DESC
    ,AMPHUR_CD
    ,AMPHUR_EN
    ,PROVINCE_CD
    ,PROVINCE_NM
    ,SUM_USG
    ,SUM_MOU
    ,SUM_DURN
    ,SUM_VOL
    ,SUM_REVENUE
    ,'${DATE_DATE} 00:00:00'::TIMESTAMP AS START_DATE
    ,'9999-12-31 23:59:59' AS END_DATE
    ,DATE'${DATE_DATE}' BUSINESS_DATE
FROM DTPVTT.MINING_BS_USG_CSITE_MNTH AS USG

/*
  Schema   |       Table       |       Column        |     Type      | Size | Default | Not Null | Primary Key | Foreign Key
-----------+-------------------+---------------------+---------------+------+---------+----------+-------------+-------------
 DTPVTA_MN | BS_USG_CSITE_MNTH | ROOT_SBSCRPN_ID     | int           |    8 |         | f        | f           |
 DTPVTA_MN | BS_USG_CSITE_MNTH | CURR_SBSCRPN_ID     | int           |    8 |         | f        | f           |
 DTPVTA_MN | BS_USG_CSITE_MNTH | KEY_MNTH            | int           |    8 |         | t        | f           |
 DTPVTA_MN | BS_USG_CSITE_MNTH | FULL_MNTH_FLG       | int           |    8 |         | f        | f           |
 DTPVTA_MN | BS_USG_CSITE_MNTH | CELL_SITE_ID        | varchar(20)   |   20 |         | f        | f           |
 DTPVTA_MN | BS_USG_CSITE_MNTH | CALL_TYPE_GRP       | varchar(20)   |   20 |         | f        | f           |
 DTPVTA_MN | BS_USG_CSITE_MNTH | NTWK_SITE_ID        | varchar(20)   |   20 |         | f        | f           |
 DTPVTA_MN | BS_USG_CSITE_MNTH | CELL_SITE_DESC      | varchar(100)  |  100 |         | f        | f           |
 DTPVTA_MN | BS_USG_CSITE_MNTH | AMPHUR_CD           | varchar(10)   |   10 |         | f        | f           |
 DTPVTA_MN | BS_USG_CSITE_MNTH | AMPHUR_NM           | varchar(100)  |  100 |         | f        | f           |
 DTPVTA_MN | BS_USG_CSITE_MNTH | PROVINCE_CD         | varchar(10)   |   10 |         | f        | f           |
 DTPVTA_MN | BS_USG_CSITE_MNTH | PROVINCE_NM         | varchar(100)  |  100 |         | f        | f           |
 DTPVTA_MN | BS_USG_CSITE_MNTH | SUM_USG             | int           |    8 |         | f        | f           |
 DTPVTA_MN | BS_USG_CSITE_MNTH | SUM_MOU             | numeric(18,4) |    8 |         | f        | f           |
 DTPVTA_MN | BS_USG_CSITE_MNTH | SUM_DURN            | numeric(18,4) |    8 |         | f        | f           |
 DTPVTA_MN | BS_USG_CSITE_MNTH | SUM_VOL             | numeric(18,0) |    8 |         | f        | f           |
 DTPVTA_MN | BS_USG_CSITE_MNTH | SUM_REVENUE         | numeric(18,4) |    8 |         | f        | f           |
 DTPVTA_MN | BS_USG_CSITE_MNTH | EDW_CELL_SITE_ID    | int           |    8 |         | f        | f           |
 DTPVTA_MN | BS_USG_CSITE_MNTH | START_DATE          | date          |    8 |         | f        | f           |
 DTPVTA_MN | BS_USG_CSITE_MNTH | END_DATE            | date          |    8 |         | f        | f           |
 DTPVTA_MN | BS_USG_CSITE_MNTH | RECORD_DELETED_FLAG | int           |    8 |         | f        | f           |
 DTPVTA_MN | BS_USG_CSITE_MNTH | CTL_ID              | varchar(10)   |   10 |         | f        | f           |
 DTPVTA_MN | BS_USG_CSITE_MNTH | PROCESS_NAME        | varchar(30)   |   30 |         | f        | f           |
 DTPVTA_MN | BS_USG_CSITE_MNTH | PROCESS_ID          | int           |    8 |         | f        | f           |
 DTPVTA_MN | BS_USG_CSITE_MNTH | UPDATE_PROCESS_NAME | varchar(30)   |   30 |         | f        | f           |
 DTPVTA_MN | BS_USG_CSITE_MNTH | UPDATE_PROCESS_ID   | int           |    8 |         | f        | f           |
 DTPVTA_MN | BS_USG_CSITE_MNTH | START_TS            | timestamp(6)  |    8 |         | f        | f           |
 DTPVTA_MN | BS_USG_CSITE_MNTH | END_TS              | timestamp(6)  |    8 |         | f        | f           |

Database    => /gfs_landing1/dtac/OLAP/config/Ebiz_OLAP_MINING_Configuration.ksh
Transform   => /gfs_landing1/dtac/OLAP/config/Ebiz_OLAP_MINING_Transform.cfg
                MINING_BS_USG_CSITE_MNTH|MONTHLY_SUMMARY|DTPVTC|BS_USG_CSITE_MNTH
Loading     => /gfs_landing1/dtac/OLAP/config/Ebiz_OLAP_MINING_Loading.cfg
                MINING_BS_USG_CSITE_MNTH|MONTHLY_SUMMARY|DTPVTC|BS_USG_CSITE_MNTH|KEY_MNTH
SQL         => /gfs_landing1/dtac/OLAP/script/transform/Transform_OLAP_MINING_MINING_BS_USG_CSITE_MNTH_001.sql
Config      => /gfs_landing1/dtac/OLAP/config/MINING_BS_USG_CSITE_MNTH.cfg
Shell       => /gfs_landing1/dtac/OLAP/script/control/MINING_BS_USG_CSITE_MNTH.sh
Prevalidate => /gfs_landing1/dtac/OLAP/script/validate/PreValidate_OLAP_MINING_MINING_BS_USG_CSITE_MNTH_001.sh
log         => /gfs_landing1/dtac/OLAP/log/Screen_OLAP_MINING_ADS_SNA_SNM_ID_20201231_20210218_205038.log
*/



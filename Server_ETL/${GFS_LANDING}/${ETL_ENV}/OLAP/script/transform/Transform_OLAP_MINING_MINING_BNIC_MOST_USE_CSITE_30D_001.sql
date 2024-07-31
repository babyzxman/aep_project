/*#######################################################################
#  Project       :  DTAC - AEP
#  Script        :  Transform_OLAP_MINING_MINING_BNIC_MOST_USE_CSITE_30D_001.sql
#  Team          :  BI
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  ${DB_STAGE}.MINING_BNIC_USG_A_USAGE_DAILY_RNK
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

DROP TABLE IF EXISTS ${DB_STAGE}.VOL_H2V_BNIC_MINING_USG_A_USAGE_DAILY_RNK;

CREATE EXTERNAL TABLE ${DB_STAGE}.VOL_H2V_BNIC_MINING_USG_A_USAGE_DAILY_RNK (
CHRGD_SBSCRPN_ID  DECIMAL(38,4),
CELL_SITE_ID      VARCHAR(50),
CALL_NATION       VARCHAR(200),
SUM_USG           DECIMAL(38,6),
SUM_VC_MOU        DECIMAL(38,6),
SUM_VC_DURN       DECIMAL(38,6),
SUM_VC_MOU_OUTG   DECIMAL(38,6),
SUM_VC_DURN_OUTG  DECIMAL(38,6),
SUM_DATA_MOU      DECIMAL(38,6),
SUM_VOL_MB        DECIMAL(38,6),
CSITE_RANK        BIGINT
)
AS COPY FROM 'hdfs://dtacprodnamenode/user/hive/warehouse/dtphtt.db/mining_bnic_usg_a_usage_daily_30d_rnk/*.parq' PARQUET;

DROP TABLE IF EXISTS ${DB_STAGE}.MINING_BNIC_USG_A_USAGE_DAILY_30D_RNK;

CREATE TABLE ${DB_STAGE}.MINING_BNIC_USG_A_USAGE_DAILY_30D_RNK AS (
SELECT CHRGD_SBSCRPN_ID, CELL_SITE_ID
FROM ${DB_STAGE}.VOL_H2V_BNIC_MINING_USG_A_USAGE_DAILY_RNK
WHERE CSITE_RANK = 1
)SEGMENTED BY HASH(CHRGD_SBSCRPN_ID) ALL NODES;

DROP TABLE IF EXISTS ${DB_STAGE}.VOL_H2V_BNIC_MINING_USG_A_USAGE_DAILY_RNK;

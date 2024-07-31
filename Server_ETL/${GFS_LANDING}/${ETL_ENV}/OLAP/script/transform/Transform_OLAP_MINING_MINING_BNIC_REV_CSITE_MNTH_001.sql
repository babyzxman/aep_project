/*#######################################################################
#  Project       :  DTAC - AEP
#  Script        :  Transform_OLAP_MINING_MINING_BNIC_REV_CSITE_MNTH_001.sql
#  Team          :  BI
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  ${DB_STAGE}.BNIC_REV_CSITE_MNTH
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTA
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0       Naruebej H.           2024-07-16        Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS DTPVTT.VOL_H2V_BNIC_MINING_USG_A_USAGE_MNTH_RNK;

CREATE EXTERNAL TABLE DTPVTT.VOL_H2V_BNIC_MINING_USG_A_USAGE_MNTH_RNK (
CHRGD_SBSCRPN_ID  DECIMAL(38,4),
CELL_SITE_ID      VARCHAR(50),
CALL_NATION       VARCHAR(200),
SUM_USG           DECIMAL(38,6),
SUM_VC_USG        DECIMAL(38,6),
SUM_DATA_USG      DECIMAL(38,6),
SUM_VC_MOU        DECIMAL(38,6),
SUM_VC_DURN       DECIMAL(38,6),
SUM_VC_MOU_OUTG   DECIMAL(38,6),
SUM_VC_DURN_OUTG  DECIMAL(38,6),
SUM_DATA_MOU      DECIMAL(38,6),
SUM_DATA_DURN     DECIMAL(38,6),
SUM_VOL_MB        DECIMAL(38,6),
SUM_REVENUE       DECIMAL(38,6),
CSITE_RANK        BIGINT
)
AS COPY FROM 'hdfs://dtacprodnamenode/user/hive/warehouse/dtphtt.db/mining_bnic_usg_a_usage_mnth_rnk/*.parq' PARQUET;

DROP TABLE IF EXISTS DTPVTT.MINING_BNIC_USG_A_USAGE_MNTH_RNK;

CREATE TABLE DTPVTT.MINING_BNIC_USG_A_USAGE_MNTH_RNK AS (
    SELECT * FROM DTPVTT.VOL_H2V_BNIC_MINING_USG_A_USAGE_MNTH_RNK
)SEGMENTED BY HASH(CHRGD_SBSCRPN_ID) ALL NODES;

DROP TABLE IF EXISTS DTPVTT.VOL_H2V_BNIC_MINING_USG_A_USAGE_MNTH_RNK;


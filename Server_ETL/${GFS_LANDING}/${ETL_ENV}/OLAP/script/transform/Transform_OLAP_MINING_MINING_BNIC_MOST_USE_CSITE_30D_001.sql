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
#  2.0       Naruebej H.           2025-02-16        Add SUBR_LEVEL,MULTI_SUBR_FLG column for support single grid
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS ${DB_STAGE}.VOL_H2V_TMP_BNIC_USG_A_USAGE_DAILY_30D_RNK;

CREATE EXTERNAL TABLE ${DB_STAGE}.VOL_H2V_TMP_BNIC_USG_A_USAGE_DAILY_30D_RNK (
  subr_id int,
  curr_sbscrpn_id DECIMAL(38,4), 
  subr_level VARCHAR(50),
  multi_subr_flg VARCHAR(10),
  cell_site_id VARCHAR(50),
  cell_nm VARCHAR(100),
  site_id VARCHAR(100),
  site_name_en VARCHAR(200),
  std_site_nm VARCHAR(50),
  std_site_ref VARCHAR(50),
  province_cd VARCHAR(12),
  province_en VARCHAR(200),
  province_th VARCHAR(400),
  amphur_cd VARCHAR(12),
  amphur_en VARCHAR(200),
  amphur_th VARCHAR(400),
  tumbon_cd VARCHAR(12),
  tumbon_en VARCHAR(200),
  tumbon_th VARCHAR(400),
  ccaatt_cd VARCHAR(50)
)
AS COPY FROM 'hdfs://dtacprodnamenode/user/hive/warehouse/dtphtt.db/tmp_bnic_usg_a_usage_daily_30d_rnk/*.parq' PARQUET;

DROP TABLE IF EXISTS ${DB_STAGE}.TMP_BNIC_USG_A_USAGE_DAILY_30D_RNK;

CREATE TABLE ${DB_STAGE}.TMP_BNIC_USG_A_USAGE_DAILY_30D_RNK AS (
SELECT *
FROM ${DB_STAGE}.VOL_H2V_TMP_BNIC_USG_A_USAGE_DAILY_30D_RNK
)SEGMENTED BY HASH(SUBR_ID) ALL NODES;

DROP TABLE IF EXISTS ${DB_STAGE}.VOL_H2V_TMP_BNIC_USG_A_USAGE_DAILY_30D_RNK;

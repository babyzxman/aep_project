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
#  2.0       Naruebej H.           2025-02-16        Add SUBR_LEVEL,MULTI_SUBR_FLG columnfor support single grid
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS ${DB_STAGE}.VOL_H2V_MINING_BNIC_USG_MNTH_PRFL_INFO;

select current_timestamp(0);

CREATE EXTERNAL TABLE ${DB_STAGE}.VOL_H2V_MINING_BNIC_USG_MNTH_PRFL_INFO (
  ROOT_SBSCRPN_ID BIGINT,
  CURR_SBSCRPN_ID DECIMAL(38,4),
  ACCT_TYPE varchar(30),
  CELL_SITE_ID VARCHAR(50),
  CALL_NATION VARCHAR(200),
  SUBR_LEVEL VARCHAR(50),
  MULTI_SUBR_FLG VARCHAR(5),
  SUM_USG DECIMAL(38,6),
  SUM_VC_USG DECIMAL(38,6),
  SUM_ALC_SUM_VC_USG DECIMAL(38,6),
  SUM_DATA_USG DECIMAL(38,6),
  SUM_VC_MOU DECIMAL(38,6),
  SUM_VC_DURN DECIMAL(38,6),
  SUM_ALC_SUM_VC_DURN DECIMAL(38,6),
  SUM_VC_MOU_INCOM DECIMAL(38,6),
  SUM_VC_DURN_INCOM DECIMAL(38,6),
  SUM_VC_MOU_OUTG DECIMAL(38,6),
  SUM_VC_DURN_OUTG DECIMAL(38,6),
  SUM_ALC_VC_DURN_OUTG DECIMAL(38,6),
  SUM_DATA_MOU DECIMAL(38,6),
  SUM_DATA_DURN DECIMAL(38,6),
  SUM_ALC_DATA_DURN DECIMAL(38,6),				  
  SUM_VOL_MB DECIMAL(38,6),
  SUM_ALC_VOL_MB DECIMAL(38,6),
  SUM_VOL_BYTE DECIMAL(38,6),
  SUM_ALC_VOL_BYTE DECIMAL(38,6),
  SUM_REVENUE DECIMAL(38,6),
  SUM_ALC_REVENUE DECIMAL(38,6),
  ALC_TYPE VARCHAR(20),
  MIX_VC_DATA DECIMAL(38,24),
  CSITE_RANK BIGINT,
  PCT_SITE_ACCUM DECIMAL(38,24),
  NTWK_SITE_ID VARCHAR(20),
  CELL_SITE_DESC VARCHAR(200),
  CELL_NM VARCHAR(200),
  TUMBON_CD VARCHAR(10),
  TUMBON_EN VARCHAR(200),
  TUMBON_TH VARCHAR(400),
  AMPHUR_CD VARCHAR(10),
  AMPHUR_EN VARCHAR(200),
  AMPHUR_TH VARCHAR(400),
  PROVINCE_CD VARCHAR(10),
  PROVINCE_EN VARCHAR(200),
  PROVINCE_TH VARCHAR(400),
  CCAATT_CD VARCHAR(10),
  STD_SITE_NM VARCHAR(100),
  STD_SITE_REF VARCHAR(100),
  LATITUDE DECIMAL(25,20),
  LONGITUDE DECIMAL(25,20),
  MNTH_ID int
)
AS COPY FROM 'hdfs://dtacprodnamenode/user/hive/warehouse/dtphtt.db/mining_bnic_usg_mnth_prfl_info/*.parq' PARQUET;

DROP TABLE IF EXISTS ${DB_STAGE}.MINING_BNIC_USG_MNTH_PRFL_INFO;

select current_timestamp(0);

CREATE TABLE ${DB_STAGE}.MINING_BNIC_USG_MNTH_PRFL_INFO AS (
SELECT *
FROM ${DB_STAGE}.VOL_H2V_MINING_BNIC_USG_MNTH_PRFL_INFO
)SEGMENTED BY HASH(ROOT_SBSCRPN_ID) ALL NODES;

select current_timestamp(0);

DROP TABLE IF EXISTS ${DB_STAGE}.VOL_H2V_MINING_BNIC_USG_MNTH_PRFL_INFO;

SELECT CASE WHEN ${MONTH_ID}<>MNTH_ID
          THEN THROW_ERROR('Not found data on ${MONTH_ID} from Impala (mining_bnic_usg_mnth_prfl_info).') 
       END
FROM (SELECT  MNTH_ID
FROM ${DB_STAGE}.MINING_BNIC_USG_MNTH_PRFL_INFO 
WHERE MNTH_ID = ${MONTH_ID}
LIMIT 1
) X;

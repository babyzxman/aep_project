/*#######################################################################
#  Project              :  DTAC - AEP
#  Script               :  Transform_OLAP_IC_IC_MKS_SUBR_USG_DAILY_001.sql
#  Team                 :  BI
#  --------------------------------------------------------------------
#  Purpose             	:  SQL Script to load T3 
#  Target Table     	:  DTPVTC.IC_MKS_SUBR_USG_DAILY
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
#  1.0     Kanokwan R.            2023-05-22         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
--------------
-- dtac CDR --
--------------
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_MKS_D_IC_SUBR_USG_IMP;
CREATE EXTERNAL TABLE ${DB_STAGE}.TEMP_MKS_D_IC_SUBR_USG_IMP
(
  NTWK_ACTY_START_DT VARCHAR(10),
  MSISDN VARCHAR(20),
  OPTR_NM VARCHAR(8),
  CONTACT_MSISDN VARCHAR(20),
  CONTACT_OPTR_NM VARCHAR(8),
  VC_OUTG_NCALL BIGINT,
  VC_OUTG_DURN_SEC BIGINT,
  VC_INCM_NCALL BIGINT,
  VC_INCM_DURN_SEC BIGINT,
  SUBR_ID BIGINT,
  SBSCRPN_ID BIGINT,
  SBSCRPN_START_DT VARCHAR(19),
  SUBR_TYPE_NM VARCHAR(20)
) AS 
COPY FROM 'hdfs://dtacprodnamenode/user/hive/warehouse/dtphtt.db/temp_mks_d_ic_subr_usg/*.parq' PARQUET;

DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_MKS_D_IC_SUBR_USG;
CREATE TABLE ${DB_STAGE}.TEMP_MKS_D_IC_SUBR_USG AS (
SELECT *
FROM  ${DB_STAGE}.TEMP_MKS_D_IC_SUBR_USG_IMP
WHERE OPTR_NM = 'DTAC'
AND   CONTACT_OPTR_NM IN ('AIS','TM')
)
SEGMENTED BY HASH(SUBR_ID) ALL NODES KSAFE 1;

DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_MKS_D_IC_SUBR_USG_IMP;

DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_IC_SNP_DAIL_SUBR_LOCN;
CREATE TABLE ${DB_STAGE}.TEMP_IC_SNP_DAIL_SUBR_LOCN AS (
SELECT DT
      ,CAST(SUBR_ID AS INT) SUBR_ID
      ,COALESCE(CASE WHEN CAST(TRIM(LOCN.L4W_PROVNC_CD) AS INT) > 0 THEN LOCN.L4W_PROVNC_CD
                     WHEN LOCN.SWON_LOCN_PRTNR_ID IS NOT NULL THEN LOCN.SWON_PROVNC_CD
                     WHEN COALESCE(LOCN.SIM_PROVNC_CD,'-1') <> '-1' THEN LOCN.SIM_PROVNC_CD
                     ELSE LOCN.L4W_PROVNC_CD END,'-1') AS PROVNC_CD
      ,COALESCE(CASE WHEN CAST(TRIM(LOCN.L4W_AMPHUR_CD) AS INT) > 0 THEN LOCN.L4W_AMPHUR_CD
                     WHEN LOCN.SWON_LOCN_PRTNR_ID IS NOT NULL THEN LOCN.SWON_AMPHUR_CD
                     WHEN COALESCE(LOCN.SIM_AMPHUR_CD,'-1') <> '-1' THEN LOCN.SIM_AMPHUR_CD
                     ELSE LOCN.L4W_AMPHUR_CD END,'-1') AS AMPHUR_CD
      ,COALESCE(CASE WHEN CAST(TRIM(LOCN.L4W_TMBN_CD) AS INT) > 0 THEN LOCN.L4W_TMBN_CD
                     WHEN LOCN.SWON_LOCN_PRTNR_ID IS NOT NULL THEN LOCN.SWON_TMBN_CD
                     WHEN COALESCE(LOCN.SIM_TMBN_CD,'-1') <> '-1' THEN LOCN.SIM_TMBN_CD
                     ELSE LOCN.L4W_TMBN_CD END,'-1') AS TMBN_CD
FROM  ${DB_AGG}.SNP_DAIL_SUBR_LOCN AS LOCN
WHERE LOCN.DT = '${DATE_DATE}'::DATE
)
SEGMENTED BY HASH(SUBR_ID) ALL NODES KSAFE 1;

-- --------------------------------------------------
-- INSERT DATA INTO RTG_TABLE_NAME
-- --------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
DAY_ID
,MSISDN
,OPTR_NM
,CONTACT_MSISDN
,CONTACT_OPTR_NM
,PROVNC_CD
,AMPHUR_CD
,TMBN_CD
,VC_OUTG_DURN_SEC
,VC_OUTG_NCALL
,VC_INCM_DURN_SEC
,VC_INCM_NCALL
,SUBR_ID
,SBSCRPN_ID
,SBSCRPN_START_DT
,SUBR_TYPE_NM
,AOU30D_FLG
,SRC_FLG
,BUSINESS_DATE
)
SELECT TO_DATE(IC.NTWK_ACTY_START_DT,'YYYY-MM-DD') AS DAY_ID
      ,IC.MSISDN
      ,IC.OPTR_NM
      ,IC.CONTACT_MSISDN
      ,IC.CONTACT_OPTR_NM
      ,COALESCE(LOCN.PROVNC_CD,'-1') AS PROVNC_CD
      ,COALESCE(LOCN.AMPHUR_CD,'-1') AS AMPHUR_CD
      ,COALESCE(LOCN.TMBN_CD,'-1') AS TMBN_CD
      ,IC.VC_OUTG_DURN_SEC
      ,IC.VC_OUTG_NCALL
      ,IC.VC_INCM_DURN_SEC
      ,IC.VC_INCM_NCALL
      ,IC.SUBR_ID
      ,IC.SBSCRPN_ID
      ,IC.SBSCRPN_START_DT::TIMESTAMP AS SBSCRPN_START_DT
      ,IC.SUBR_TYPE_NM
      ,'${DATE_DATE}' - IC.SBSCRPN_START_DT + 1
      ,'D' AS SRC_FLG
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM  ${DB_STAGE}.TEMP_MKS_D_IC_SUBR_USG AS IC
LEFT  JOIN ${DB_STAGE}.TEMP_IC_SNP_DAIL_SUBR_LOCN AS LOCN
ON    IC.SUBR_ID = LOCN.SUBR_ID
;

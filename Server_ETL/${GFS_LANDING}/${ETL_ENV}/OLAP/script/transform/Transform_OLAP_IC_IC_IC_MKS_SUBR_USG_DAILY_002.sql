/*#######################################################################
#  Project              :  DTAC - AEP
#  Script               :  Transform_OLAP_IC_IC_MKS_SUBR_USG_DAILY_002.sql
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
#  1.0       Kanokwan R.           2023-06-02         Initial Version
#  2.0       Naruebej H.           2024-05-15         dash_fb_mktshare_locn Project
#  ---------------------------------------------------------------------
########################################################################*/
--------------
-- TRUE CDR --
--------------
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_MKS_T_IC_SUBR_USG_IMP;
CREATE EXTERNAL TABLE ${DB_STAGE}.TEMP_MKS_T_IC_SUBR_USG_IMP
(
  DAY_ID VARCHAR(10),
  MSISDN VARCHAR(60),
  FIRST_SWON_DATE VARCHAR(30),
  SUBR_TYPE_NM VARCHAR(20),
  CONTACT_MSISDN VARCHAR(60),
  CONTACT_OPTR_NM VARCHAR(50),
  prod_key INT,
  T_LOCN VARCHAR(2300),
  VC_OUTG_DURN_SEC BIGINT,
  VC_OUTG_NCALL BIGINT,
  VC_INCM_DURN_SEC BIGINT,
  VC_INCM_NCALL BIGINT
) AS 
COPY FROM 'hdfs://dtacprodnamenode/user/hive/warehouse/dtphtt.db/temp_mks_t_ic_subr_usg/*.parq' PARQUET
;

DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_MKS_T_IC_SUBR_USG;
CREATE TABLE ${DB_STAGE}.TEMP_MKS_T_IC_SUBR_USG AS (
SELECT TO_DATE(DAY_ID,'YYYYMMDD') AS DAY_ID
      ,MSISDN
      ,FIRST_SWON_DATE::TIMESTAMP AS FIRST_SWON_DATE
      ,SUBR_TYPE_NM
      ,CONTACT_MSISDN
      ,CONTACT_OPTR_NM
      ,T_LOCN
      ,VC_OUTG_DURN_SEC
      ,VC_OUTG_NCALL
      ,VC_INCM_DURN_SEC
      ,VC_INCM_NCALL
FROM  ${DB_STAGE}.TEMP_MKS_T_IC_SUBR_USG_IMP
)
SEGMENTED BY HASH(T_LOCN, MSISDN) ALL NODES KSAFE 1;

DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_MKS_T_IC_SUBR_USG_IMP;

CREATE LOCAL TEMPORARY TABLE TEMP_MAP_LOCN ON COMMIT PRESERVE ROWS AS (
SELECT DISTINCT T_KEY_COL
      ,D_PROVINCE_CD
      ,D_AMPHUR_CD
      ,D_TUMBON_CD
FROM  ${DB_BASE}.DWR_TRU_CCAATT_LOCN_HIST
WHERE RCRD_END_DT = '9999-12-31 23:59:59'
)
UNSEGMENTED ALL NODES;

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
,AOU_DAY
,SRC_FLG
,BUSINESS_DATE
)
SELECT IC.DAY_ID
      ,IC.MSISDN
      ,'TM' AS OPTR_NM
      ,IC.CONTACT_MSISDN
      ,IC.CONTACT_OPTR_NM
      ,COALESCE(LOCN.D_PROVINCE_CD,'-1') AS PROVNC_CD
      ,COALESCE(LOCN.D_AMPHUR_CD,'-1') AS AMPHUR_CD
      ,COALESCE(LOCN.D_TUMBON_CD,'-1') AS TMBN_CD
      ,IC.VC_OUTG_DURN_SEC
      ,IC.VC_OUTG_NCALL
      ,IC.VC_INCM_DURN_SEC
      ,IC.VC_INCM_NCALL
      ,NULL AS SUBR_ID
      ,NULL AS SBSCRPN_ID
      ,FIRST_SWON_DATE AS SBSCRPN_START_DT
      ,SUBR_TYPE_NM
      ,'${DATE_DATE}' - IC.FIRST_SWON_DATE::DATE + 1
      ,'T' AS SRC_FLG
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM  ${DB_STAGE}.TEMP_MKS_T_IC_SUBR_USG AS IC
LEFT  JOIN TEMP_MAP_LOCN AS LOCN
ON    IC.T_LOCN = LOCN.T_KEY_COL
;

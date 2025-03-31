/*#######################################################################
#  Project       :  DTAC - AEP
#  Script        :  Transform_OLAP_MINING_MINING_BNIC_REV_CSITE_MNTH_004.sql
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
#  2.0       Naruebej H.           2025-02-16        Add SBSCRPN_ID,ROOT_IND,SUBS_IND columnfor support single grid
#  ---------------------------------------------------------------------
########################################################################*/

select current_timestamp(0);

--insert into ${DB_AGG}_MN.BNIC_REV_CSITE_MNTH
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 ROOT_SBSCRPN_ID
,SBSCRPN_ID 
,ROOT_IND
,SUBS_IND
,IMSI_NUM
,ACCOUNT_TYPE
,ACCT_CLASS_CD
,ACCT_CLASS_NM
,SIM_SEGMENT_NM
,CUSTOMER_GRP_NM
,KEY_MNTH
--,FULL_MNTH_FLG
,CELL_SITE_ID
,NTWK_SITE_ID
,CELL_SITE_DESC
,CELL_NM
,STD_SITE_NM
,STD_SITE_REF
,CCAATT_CD
,PROVINCE_CD
,PROVINCE_NM_EN
,PROVINCE_NM_TH
,AMPHUR_CD
,AMPHUR_NM_EN
,AMPHUR_NM_TH
,TUMBON_CD
,TUMBON_NM_EN
,TUMBON_NM_TH
,LAT
,LONG
,USG
,VC_USG
,DATA_USG
,VC_MOU
,VC_DURN
,VC_MOU_INCOM
,VC_DURN_INCOM
,VC_MOU_OUTG
,VC_DURN_OUTG
,DATA_MOU
,DATA_DURN
,VOL_MB
--,MIX_DATA
--,MIX_VOICE
,MIX_VC_DATA
,REVN_AMT
,ALC_REVN_AMT
,ALC_TYPE
,CSITE_RANK
,PCT_SITE_ACCUM
,PCT80_FLG
,START_TS
,END_TS
,BUSINESS_DATE
)
SELECT ROOT_SBSCRPN_ID
    ,SBSCRPN_ID 
    ,ROOT_IND
    ,SUBS_IND
    ,IMSI_NUM
    ,ACCOUNT_TYPE
    ,ACCT_CLASS_CD
    ,ACCT_CLASS_NM
    ,SIM_SEGMENT_NM
    ,CUSTOMER_GRP_NM
    ,KEY_MNTH
   -- ,FULL_MNTH_FLG
    ,CELL_SITE_ID
    ,NTWK_SITE_ID
    ,CELL_SITE_DESC
    ,CELL_NM
    ,STD_SITE_NM
    ,STD_SITE_REF
    ,CCAATT_CD
    ,PROVINCE_CD
    ,PROVINCE_EN
    ,PROVINCE_TH
    ,AMPHUR_CD
    ,AMPHUR_EN
    ,AMPHUR_TH
    ,TUMBON_CD
    ,TUMBON_EN
    ,TUMBON_TH
    ,LATITUDE
    ,LONGITUDE
    ,COALESCE(SUM_USG         ,0)
    ,COALESCE(SUM_VC_USG      ,0)
    ,COALESCE(SUM_DATA_USG    ,0)
    ,COALESCE(SUM_VC_MOU      ,0)
    ,COALESCE(SUM_VC_DURN     ,0)
    ,COALESCE(SUM_VC_MOU_INCOM ,0)
    ,COALESCE(SUM_VC_DURN_INCOM,0)
    ,COALESCE(SUM_VC_MOU_OUTG ,0)
    ,COALESCE(SUM_VC_DURN_OUTG,0)
    ,COALESCE(SUM_DATA_MOU    ,0)
    ,COALESCE(SUM_DATA_DURN   ,0)
    ,COALESCE(SUM_VOL_MB      ,0)
  --,COALESCE(MIX_DATA        ,0)
  --,COALESCE(MIX_VOICE       ,0)
    ,COALESCE(MIX_VC_DATA*100 ,0)
    ,COALESCE(REVN_AMT        ,0)
    ,COALESCE(ALC_REVN        ,0)
    ,ALC_TYPE
    ,CSITE_RANK
    ,PCT_SITE_ACCUM
    ,PCT80_FLG
    ,START_DATE::TIMESTAMP(0)
    ,END_DATE::TIMESTAMP(0)
    ,BUSINESS_DATE
FROM ${DB_STAGE}.MINING_BNIC_REV_CSITE_MNTH
where 1=1;

select current_timestamp(0);

DROP TABLE IF EXISTS ${DB_STAGE}.MINING_BNIC_REV_CSITE_MNTH;

/*#######################################################################
#  Project       :  BNIC
#  Script        :  Transform_OLAP_VCDMNW_VCDM_NW_AGG_SUBS_REV_CELLSITE_M_001.sql
#  Team          :  BI
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  EDWACS.NW_AGG_SUBS_REV_CELLSITE_M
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
#  Version   Changed By              Date              Descriptions
#  ---------------------------------------------------------------------
#  1.0       Naruebej H.            2024-10-10         Initial Version
#  2.0       Naruebej H.            2025-03-01         Add 3 column: ROOT_PROD_KEY, ROOT_IND and SUBS_IND
#  ---------------------------------------------------------------------
########################################################################*/

------------------------------------------------------------------------
-- Load data to target table
-- Method: delete then insert
------------------------------------------------------------------------
--SELECT DROP_PARTITIONS('${DB_AGG}.NW_AGG_SUBS_REV_CELLSITE_M',CONCAT('20',${MONTH_ID})::INT,CONCAT('20',${MONTH_ID})::INT,'true');
SELECT DROP_PARTITIONS('${DB_AGG}.NW_AGG_SUBS_REV_CELLSITE_M',${MONTH_ID}::INT,${MONTH_ID}::INT,'true');

-- insert into EDWACS.AGG_REV_SUBS_CELLSITE_MTH
INSERT INTO ${DB_AGG}.NW_AGG_SUBS_REV_CELLSITE_M
( 
 CUSTOMER_OWNER
,KEY_MTH
,ROOT_PROD_KEY
,PROD_KEY
,ROOT_IND
,SUBS_IND
,IMSI
,CELL_ID
,CELL_NM
,STD_SITE_NM
,STD_SITE_REF
,CCAATT_CD
,LATITUDE
,LONGTITUDE
,PROVINCE_NM
,AMPHUR_NM
,TUMBON_NM
,PROD_CTGRY
,ACCT_CLASS_NM
,CUSTOMER_GRP
,REV_AMT
,ALLOC_REV_AMT
,VOICE_IN_MIN
,VOICE_OUT_MIN
,DATA_MB
,SITE_RANK
,ALLOC_TYPE
,PCT_ALLOC
,PCT_ACCUM
,PCT80_FLG
,SRC_LOAD_DT_TM
,LOAD_DT_TM
,PAR_KEY_MTH
,PROCESS_NAME
)
SELECT 'D'
,KEY_MNTH
,ROOT_SBSCRPN_ID
,SBSCRPN_ID 
,ROOT_IND
,SUBS_IND
,IMSI_NUM
,CELL_SITE_ID
,CELL_NM
,STD_SITE_NM
,STD_SITE_REF
,CCAATT_CD
,LAT
,LONG
,PROVINCE_NM_EN
,AMPHUR_NM_EN
,TUMBON_NM_EN
,ACCOUNT_TYPE
,CASE WHEN ACCOUNT_TYPE = 'Prepaid' THEN SPLIT_PART(SIM_SEGMENT_NM,' ',2)
      WHEN ACCOUNT_TYPE = 'Postpaid' THEN ACCT_CLASS_NM END ACCT_CLASS_NM
,CUSTOMER_GRP_NM
,REVN_AMT
,ALC_REVN_AMT
,VC_DURN_INCOM
,VC_DURN_OUTG
,VOL_MB
,CSITE_RANK
,ALC_TYPE
,MIX_VC_DATA
,PCT_SITE_ACCUM
,PCT80_FLG
,DW_LAST_UPDATE_TIME
,'${DATE_DATE}'
--,CONCAT('20',KEY_MNTH)::INT AS PAR_KEY_MTH
,KEY_MNTH AS PAR_KEY_MTH
,'VCDM_NW_AGG_SUBS_REV_CELLSITE_M'
FROM ${DB_ODS}.DTN_BNIC_REV_CSITE_MNTH
WHERE KEY_MNTH = ${MONTH_ID}
;

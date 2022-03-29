/*#######################################################################
#  Script          :  Transform_OLAP_DMS_DMS_ODS_DEF_CLSTR_MAST_POPP_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DMS_ODS_DEF_CLSTR_MAST_POPP
#  Team            :  BI
#  Developer       :  Kanokwan R.
#  SA              :  Jenjira Leacha
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.ODS_DEF_CLSTR_MAST_POPP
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
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0		Kanokwan R.          2020-10-28	   INITIAL VERSION
#  ---------------------------------------------------------------------
########################################################################*/

CREATE LOCAL TEMPORARY TABLE TEMP_ODS_DEF_CLSTR_MAST_POPP ON COMMIT PRESERVE ROWS AS 
SELECT 
       PP_CLSTR_CD  AS CLSTR_CD
      ,COALESCE(SPLIT_PART(PP_CLSTR_NM,'-',2),PP_CLSTR_NM) AS  CLSTR_NM
      ,SPLIT_PART(PP_CLSTR_NM,'-',1) AS TERRITORY_NM
      ,PP_ZONE_CD AS ZONE_CD
      ,PP_ZONE_EN AS ZONE_EN
      ,PP_REGION_EN AS REGION_EN
      ,PP_REGION_SRC_EN AS REGION_SRC_EN
      ,PROVINCE_CD
      ,PROVINCE_EN
      ,PROVINCE_TH
      ,AMPHUR_CD
      ,AMPHUR_EN
      ,AMPHUR_TH
      ,TUMBON_CD
      ,TUMBON_EN
      ,TUMBON_TH
      ,CAST( 0 AS INTEGER) AS ACCT_TYPE_CD    
      ,RCRD_STRT_DT AS REC_START_DT
      ,RCRD_END_DT AS REC_END_DT  

FROM ${DB_BASE}.DWR_DEF_CLSTR_MAST_HIST

UNION ALL

SELECT 
       PO_CLSTR_CD  AS CLSTR_CD
      ,PO_CLSTR_NM AS  CLSTR_NM
      ,CAST(NULL as VARCHAR(10)) AS TERRITORY_NM
      ,PO_ZONE_CD AS ZONE_CD
      ,PO_ZONE_EN AS ZONE_EN
      ,PO_REGION_EN AS REGION_EN
      ,PO_REGION_SRC_EN AS REGION_SRC_EN
      ,PROVINCE_CD
      ,PROVINCE_EN
      ,PROVINCE_TH
      ,AMPHUR_CD
      ,AMPHUR_EN
      ,AMPHUR_TH
      ,TUMBON_CD
      ,TUMBON_EN
      ,TUMBON_TH
      ,CAST( 1 AS INTEGER) AS ACCT_TYPE_CD
      ,RCRD_STRT_DT AS REC_START_DT
      ,RCRD_END_DT AS REC_END_DT
           
FROM ${DB_BASE}.DWR_DEF_CLSTR_MAST_HIST;

/* -------------------------------------------------------------
 --Insert/Update => ODS_DEF_CLSTR_MAST_POPP
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
CLSTR_CD
,CLSTR_NM
,TERRITORY_NM
,ZONE_CD
,ZONE_EN
,REGION_EN
,REGION_SRC_EN
,PROVINCE_CD
,PROVINCE_EN
,PROVINCE_TH
,AMPHUR_CD
,AMPHUR_EN
,AMPHUR_TH
,TUMBON_CD
,TUMBON_EN
,TUMBON_TH
,ACCT_TYPE_CD
,REC_START_DT
,REC_END_DT
,REC_DELETED_FLAG
,CTL_ID
,INS_PROC_NAME
,INS_TXF_BATCHID
,UPD_PROC_NAME
,UPD_TXF_BATCHID
,BUSINESS_DATE  
)
SELECT CLSTR_CD
      ,CLSTR_NM
      ,TERRITORY_NM
      ,ZONE_CD
      ,ZONE_EN
      ,REGION_EN
      ,REGION_SRC_EN
      ,PROVINCE_CD
      ,PROVINCE_EN
      ,PROVINCE_TH
      ,AMPHUR_CD
      ,AMPHUR_EN
      ,AMPHUR_TH
      ,TUMBON_CD
      ,TUMBON_EN
      ,TUMBON_TH
      ,ACCT_TYPE_CD
      ,REC_START_DT
      ,REC_END_DT
      ,'0' AS REC_DELETED_FLAG
      ,'0' AS CTL_ID
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE 

FROM TEMP_ODS_DEF_CLSTR_MAST_POPP ;
/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_MAST_CORP_GRP_CONTACT_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SUB_MAST_CORP_GRP_CONTACT
#  Team            :  BI
#  Developer       :  Kanokwan R.
#  SA              :  Piyawan C.
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.MAST_CORP_GRP_CONTACT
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
#  1.0		Kanokwan R.          2020-10-22	     INITIAL VERSION
#  ---------------------------------------------------------------------
########################################################################*/

/* -------------------------------------------------------------
 --Insert/Update => MAST_CORP_GRP_CONTACT
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
PARTY_ID
,CORP_GRP_PARTY_ID
,CORP_GRP_CD
,CORP_CNTACT_PREFX
,CORP_CNTACT_FM
,CORP_CNTACT_LM
,CORP_POSITION
,CORP_ADDR
,CORP_CNTRY_CD
,CORP_CNTRY_NAME
,CORP_POST_CD
,CORP_PROVNC_CD
,CORP_PROVNC_NAME
,CORP_AMPHUR_CD
,CORP_AMPHUR_NAME
,CORP_TUMBOL_CD
,CORP_TUMBOL_NAME
,CORP_OFFC_NO
,CORP_MOBILE_NO
,CORP_EMAIL_ADDR
,EDW_PARTY_ID
,EDW_CORP_GRP_PARTY_ID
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
SELECT CORP_CT.PARTY_ID             AS PARTY_ID
      ,CORP_CT.CORP_GRP_PARTY_ID    AS CORP_GRP_PARTY_ID
      ,CORP_CT.CORP_GRP_CD          AS CORP_GRP_CD
      ,CORP_CT.CORP_CNTACT_PREFX    AS CORP_CNTACT_PREFX
      ,CORP_CT.CORP_CNTACT_FM       AS CORP_CNTACT_FM
      ,CORP_CT.CORP_CNTACT_LM       AS CORP_CNTACT_LM
      ,CORP_CT.CORP_POSITION        AS CORP_POSITION
      ,CORP_CT.CORP_ADDR            AS CORP_ADDR
      ,CORP_CT.CORP_CNTRY_CD        AS CORP_CNTRY_CD
      ,CORP_CT.CORP_CNTRY_NAME      AS CORP_CNTRY_NAME
      ,CORP_CT.CORP_POST_CD         AS CORP_POST_CD
      ,CORP_CT.CORP_PROVNC_CD       AS CORP_PROVNC_CD
      ,CORP_CT.CORP_PROVNC_NAME     AS CORP_PROVNC_NAME
      ,CORP_CT.CORP_AMPHUR_CD       AS CORP_AMPHUR_CD
      ,CORP_CT.CORP_AMPHUR_NAME     AS CORP_AMPHUR_NAME
      ,CORP_CT.CORP_TUMBOL_CD       AS CORP_TUMBOL_CD
      ,CORP_CT.CORP_TUMBOL_NAME     AS CORP_TUMBOL_NAME
      ,CORP_CT.CORP_OFFC_NO         AS CORP_OFFC_NO
      ,CORP_CT.CORP_MOBILE_NO       AS CORP_MOBILE_NO
      ,CORP_CT.CORP_EMAIL_ADDR      AS CORP_EMAIL_ADDR
      ,NULL                         AS EDW_PARTY_ID
      ,NULL                         AS EDW_CORP_GRP_PARTY_ID
      ,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
      ,'9999-12-31 23:59:59'::TIMESTAMP AS REC_END_DT
      ,'0'                          AS REC_DELETED_FLAG
      ,'0'                          AS CTL_ID
      ,NULL                         AS INS_PROC_NAME
      ,NULL                         AS INS_TXF_BATCHID
      ,NULL                         AS UPD_PROC_NAME
      ,NULL                         AS UPD_TXF_BATCHID
      ,'${DATE_DATE}'::DATE         AS BUSINESS_DATE

FROM ${DB_COMMON}.CORP_D_MAST_CORP_GROUP_CONTACT CORP_CT
WHERE CORP_CT.BUSINESS_DATE = '${DATE_DATE}'::DATE
;
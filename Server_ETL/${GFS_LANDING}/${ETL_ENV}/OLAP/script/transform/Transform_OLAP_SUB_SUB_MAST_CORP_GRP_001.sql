/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_MAST_CORP_GRP_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SUB_MAST_CORP_GRP
#  Team            :  BI
#  Developer       :  Kanokwan R.
#  SA              :  Piyawan C.
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.MAST_CORP_GRP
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
#  1.0		Kanokwan R.           12-10-2020	   INITIAL VERSION
#  ---------------------------------------------------------------------
########################################################################*/

/* -------------------------------------------------------------
 --Insert/Update => MAST_CORP_GRP
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
PARTY_ID
,PARTY_START_DT
,CORP_GRP_CD
,ORG_NM
,CORP_CD
,CORP_NM
,SUB_BUS_TYPE_CD
,SUB_BUS_TYPE_NM
,BUS_TYPE_CD
,BUS_TYPE_NM
,CORP_SGMT
,CORP_SGMT_SRC_CD
,CORP_SGMT_NM
,CORP_CATG
,CORP_CATG_NM
,CORP_SUB_CATG
,CORP_SUB_CATG_NM
,CORP_CSTP
,CORP_CSTP_SRC_CD
,CORP_CSTP_NM
,CCS_AGENT
,CCS_AGENT_CD
,CCS_AGENT_NM
,CCS_CHIEF
,CCS_CHIEF_CD
,CCS_CHIEF_NM
,CREATED_BY
,CREATED_BY_USR_NM
,SLMN_ID
,SLMN_CD
,SLMN_NM
,SLTM_ID
,SLTM_CD
,SLTM_NM
,AMPS_ARREAR_PLAN_CODE
,AMPS_ARREAR_PLAN_NAME
,PCN_ARREAR_PLAN_CODE
,PCN_ARREAR_PLAN_NAME
,SNGL_ARREAR_PLAN_CODE
,SNGL_ARREAR_PLAN_NAME
,IEC_ARREAR_PLAN_CODE
,IEC_ARREAR_PLAN_NAME
,CONTRACT_NM
,CONTRACT_START_PERIOD
,CONTRACT_EXPIRE_PERIOD
,CONTRACT_START_DT
,CONTRACT_EXPIRE_DT
,CORP_DISC_CD
,CORP_DISC_DESC
,CONTRACT_DISC_STRT_PERIOD
,CONTRACT_DISC_EXPR_PERIOD
,CONTRACT_DISC_STRT_DT
,CONTRACT_DISC_EXPR_DT
,CORP_DISC_PCT
,CORP_EMP_DISC_CD
,CORP_EMP_DISC_DESC
,CONTRACT_EMP_DISC_STRT_PERIOD
,CONTRACT_EMP_DISC_EXPR_PERIOD
,CONTRACT_EMP_DISC_STRT_DT
,CONTRACT_EMP_DISC_EXPR_DT
,CORP_EMP_DISC_PCT
,CORP_DISC
,CORP_DISC_START_DT
,CORP_DISC_END_DT
,EMP_DISC
,EMP_DISC_START_DT
,EMP_DISC_END_DT
,EDW_CORP_SGMT
,EDW_CORP_CATG
,EDW_CORP_SUB_CATG
,EDW_CORP_CSTP
,EDW_CCS_AGENT
,EDW_CCS_CHIEF
,EDW_SLMN_ID
,EDW_SLTM_ID
,EDW_PARTY_ID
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
SELECT MAST_CORP.ORG_PARTY_ID                   AS PARTY_ID
      ,MAST_CORP.CORP_START_DTTM                AS PARTY_START_DT
      ,MAST_CORP.CORP_GRP_CD                    AS CORP_GRP_CD
      ,MAST_CORP.ORG_NM                         AS ORG_NM
      ,MAST_CORP.CORP_CD                        AS CORP_CD
      ,MAST_CORP.CORP_NM                        AS CORP_NM
      ,MAST_CORP.SUB_BUS_TYPE_CD                AS SUB_BUS_TYPE_CD
      ,MAST_CORP.SUB_BUS_TYPE_NM                AS SUB_BUS_TYPE_NM
      ,MAST_CORP.BUS_TYPE_CD                    AS BUS_TYPE_CD
      ,MAST_CORP.BUS_TYPE_NM                    AS BUS_TYPE_NM
      ,MAST_CORP.CORP_SGMT                      AS CORP_SGMT
      ,MAST_CORP.CORP_SGMT_SRC_CD               AS CORP_SGMT_SRC_CD
      ,MAST_CORP.CORP_SGMT_NM                   AS CORP_SGMT_NM
      ,MAST_CORP.CORP_CATG                      AS CORP_CATG
      ,MAST_CORP.CORP_CATG_NM                   AS CORP_CATG_NM
      ,MAST_CORP.CORP_SUB_CATG                  AS CORP_SUB_CATG
      ,MAST_CORP.CORP_SUB_CATG_NM               AS CORP_SUB_CATG_NM
      ,MAST_CORP.CORP_CSTP                      AS CORP_CSTP
      ,MAST_CORP.CORP_CSTP_SRC_CD               AS CORP_CSTP_SRC_CD
      ,MAST_CORP.CORP_CSTP_NM                   AS CORP_CSTP_NM
      ,MAST_CORP.CCS_AGENT                      AS CCS_AGENT
      ,MAST_CORP.CCS_AGENT_CD                   AS CCS_AGENT_CD
      ,MAST_CORP.CCS_AGENT_NM                   AS CCS_AGENT_NM
      ,MAST_CORP.CCS_CHIEF                      AS CCS_CHIEF
      ,MAST_CORP.CCS_CHIEF_CD                   AS CCS_CHIEF_CD
      ,MAST_CORP.CCS_CHIEF_NM                   AS CCS_CHIEF_NM
      ,MAST_CORP.CREATED_BY                     AS CREATED_BY
      ,MAST_CORP.CREATED_BY_USR_NM              AS CREATED_BY_USR_NM
      ,MAST_CORP.SLMN_ID                        AS SLMN_ID
      ,MAST_CORP.SLMN_CD                        AS SLMN_CD
      ,MAST_CORP.SLMN_NM                        AS SLMN_NM
      ,MAST_CORP.SLTM_ID                        AS SLTM_ID
      ,MAST_CORP.SLTM_CD                        AS SLTM_CD
      ,MAST_CORP.SLTM_NM                        AS SLTM_NM
      ,NULL                                     AS AMPS_ARREAR_PLAN_CODE
      ,NULL                                     AS AMPS_ARREAR_PLAN_NAME
      ,NULL                                     AS PCN_ARREAR_PLAN_CODE
      ,NULL                                     AS PCN_ARREAR_PLAN_NAME
      ,NULL                                     AS SNGL_ARREAR_PLAN_CODE
      ,NULL                                     AS SNGL_ARREAR_PLAN_NAME
      ,NULL                                     AS IEC_ARREAR_PLAN_CODE
      ,NULL                                     AS IEC_ARREAR_PLAN_NAME
      ,NULL                                     AS CONTRACT_NM
      ,NULL                                     AS CONTRACT_START_PERIOD
      ,NULL                                     AS CONTRACT_EXPIRE_PERIOD
      ,NULL                                     AS CONTRACT_START_DT
      ,NULL                                     AS CONTRACT_EXPIRE_DT
      ,MAST_CORP.CORP_DISC_CD                   AS CORP_DISC_CD
      ,MAST_CORP.CORP_DISC_DESC                 AS CORP_DISC_DESC
      ,MAST_CORP.CONTRACT_DISC_STRT_PERIOD      AS CONTRACT_DISC_STRT_PERIOD
      ,MAST_CORP.CONTRACT_DISC_EXPR_PERIOD      AS CONTRACT_DISC_EXPR_PERIOD
      ,MAST_CORP.CONTRACT_DISC_STRT_DT          AS CONTRACT_DISC_STRT_DT
      ,COALESCE(MAST_CORP.CONTRACT_DISC_EXPR_DT,'9999-12-31 23:59:59' ::TIMESTAMP(6)) AS CONTRACT_DISC_EXPR_DT
      ,NULL                                     AS CORP_DISC_PCT
      ,NULL                                     AS CORP_EMP_DISC_CD
      ,NULL                                     AS CORP_EMP_DISC_DESC
      ,NULL                                     AS CONTRACT_EMP_DISC_STRT_PERIOD
      ,NULL                                     AS CONTRACT_EMP_DISC_EXPR_PERIOD
      ,NULL                                     AS CONTRACT_EMP_DISC_STRT_DT
      ,NULL                                     AS CONTRACT_EMP_DISC_EXPR_DT
      ,NULL                                     AS CORP_EMP_DISC_PCT
      ,NULL                                     AS CORP_DISC
      ,NULL                                     AS CORP_DISC_START_DT
      ,NULL                                     AS CORP_DISC_END_DT
      ,NULL                                     AS EMP_DISC
      ,NULL                                     AS EMP_DISC_START_DT
      ,NULL                                     AS EMP_DISC_END_DT
      ,NULL                                     AS EDW_CORP_SGMT
      ,NULL                                     AS EDW_CORP_CATG
      ,NULL                                     AS EDW_CORP_SUB_CATG
      ,NULL                                     AS EDW_CORP_CSTP
      ,NULL                                     AS EDW_CCS_AGENT
      ,NULL                                     AS EDW_CCS_CHIEF
      ,NULL                                     AS EDW_SLMN_ID
      ,NULL                                     AS EDW_SLTM_ID
      ,NULL                                     AS EDW_PARTY_ID
      ,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
      ,'9999-12-31 23:59:59'::TIMESTAMP         AS REC_END_DT
      ,'0'                                      AS REC_DELETED_FLAG
      ,'0'                                      AS CTL_ID
      ,NULL                                     AS INS_PROC_NAME
      ,NULL                                     AS INS_TXF_BATCHID
      ,NULL                                     AS UPD_PROC_NAME
      ,NULL                                     AS UPD_TXF_BATCHID
      ,'${DATE_DATE}'::DATE                     AS BUSINESS_DATE 

FROM ${DB_COMMON}.CORP_D_MAST_CORP_GROUP MAST_CORP
WHERE MAST_CORP.BUSINESS_DATE = '${DATE_DATE}'::DATE
;

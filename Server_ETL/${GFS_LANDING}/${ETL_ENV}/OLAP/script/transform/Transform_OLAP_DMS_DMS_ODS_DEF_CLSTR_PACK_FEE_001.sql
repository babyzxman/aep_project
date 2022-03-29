/*#######################################################################
#  Script          :  Transform_OLAP_DMS_DMS_ODS_DEF_CLSTR_PACK_FEE_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DMS_ODS_DEF_CLSTR_PACK_FEE.sql
#  Team            :  BI
#  Developer       :  krailas S.
#  SA              :  Jenjira Leacha
#  Description     :  Subscription Profile Daily
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.ODS_DEF_CLSTR_PACK_FEE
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
#  1.0		Krailas S.	           12-01-2021	   Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

/* -------------------------------------------------------------
 --Insert/Update => DTPVTC.ODS_DEF_CLSTR_PACK_FEE
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
PKGP_CD
,PACK_NM
,PACK_FEE
 ,XFREEY_FLAG
 ,REC_START_DT
 ,REC_END_DT
 ,INS_PROC_NAME
 ,INS_TXF_BATCHID
 ,CTL_ID
 ,REC_DELETED_FLAG
 ,UPD_PROC_NAME
 ,UPD_TXF_BATCHID
,BUSINESS_DATE
)
SELECT PKGP_CD
	  ,PACK_NM
      ,PACK_FEE
      ,XFREEY_FLAG
	  ,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
      ,'9999-12-31 23:59:59'::TIMESTAMP AS REC_END_DT
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID
      ,'0' AS CTL_ID
      ,'0' AS REC_DELETED_FLAG
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE 

FROM DTPVTO.DIM_DEF_CLSTR_PACK_FEE FEE
WHERE FEE.file_date= '${DATE_DATE}'::date;
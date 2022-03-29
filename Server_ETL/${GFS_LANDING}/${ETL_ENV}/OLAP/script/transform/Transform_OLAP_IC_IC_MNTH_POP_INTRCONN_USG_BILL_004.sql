/*#######################################################################
# 
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_IC_MNTH_POP_INTRCONN_USG_BILL_004.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 

#  Target Table   :  DTPVTC.MNTH_POP_INTRCONN_USG_BILL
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
#  1.0        Chutima K.               14-10-2020       Initial Version
#  ---------------------------------------------------------------------

########################################################################*/
----------------------------------------------------------------------------------------------------

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
      NTWK_ACTY_ID,
      INV_MNTH,
      NTWK_ACTY_DIRCTN_CD,
      A_OPTR_CD,
      B_OPTR_CD,
      POI_OPTR_CD,
      SBSCRPN_ID,
      OFFER_ID,
      CALL_TYPE,
      CALL_PATH_TYPE,
      AIRTM_TYPE_CD,
      SRVC_TYPE_CD,
      NCALL,
      MMS_VOL,
      NDURN_SEC,
      NDURN_MIN,
      IC_OPTR_CD,
      IC_AMNT,
      CO_TYPE_CD,
      REC_START_DT,
      REC_END_DT,
      REC_DELETED_FLAG,
      CTL_ID,
      INS_PROC_NAME,
      INS_TXF_BATCHID,
      UPD_PROC_NAME,
      UPD_TXF_BATCHID,
	  BUSINESS_DATE
)
SELECT
      DTPVTA.MNTH_POP_INTRCONN_USG_BILL_SEQ.NEXTVAL,
      INV_MNTH,
      NTWK_ACTY_DIRCTN_CD,
      A_OPTR_CD,
      B_OPTR_CD,
      POI_OPTR_CD,
      SBSCRPN_ID,
      CONCAT('02',OFFER_ID),
      CALL_TYPE,
      CALL_PATH_TYPE,
      CAST(AIRTM_TYPE_CD AS INTEGER),
      SRVC_TYPE_CD,
      NCALL,
      MMS_VOL,
      NDURN_SEC,
      NDURN_MIN,
      IC_OPTR_CD,
      IC_AMNT,
      CO_TYPE_CD,
      CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT ,
      CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS REC_END_DT ,
      0 AS REC_DELETED_FLAG,
      0 AS CTL_ID,
      NULL AS INS_PROC_NAME,
      NULL AS INS_TXF_BATCHID ,
      NULL AS UPD_PROC_NAME,
      NULL AS UPD_TXF_BATCHID,
	  '${DATE_DATE}'::DATE AS BUSINESS_DATE 
FROM    ${DB_STAGE}.TEMP_MNTH_POP_INTRCONN_USG_BILL;




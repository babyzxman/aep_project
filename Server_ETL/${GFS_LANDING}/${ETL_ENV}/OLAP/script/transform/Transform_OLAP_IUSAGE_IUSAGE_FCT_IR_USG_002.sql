/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_FCT_IR_USG_002.sql
#  Project              :  DTAC - AEP
#  Process name         :  IUSAGE_FCT_IR_USG
#  Team                 :  BI
#  Developer            :  Aman M.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 .
#  Target Table         :  DTPHTA.FCT_IR_USG
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  IMPALA
#      ${DB_STAGE}    =  DTPHTT
#      ${DB_ODS}      =  DTPHTO
#      ${DB_AGG}      =  DTPHTA
#      ${DB_TRG}      =  DTPHTC
#      ${DB_COMMON}   =  DTPHTC
#      ${DB_BASE}     =  DTPHTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0     Aman M.            2020-11-13         Initial Version
#  2.0     Nattawut K.        2023-10-09         Add column IMSI_NUM
#  ---------------------------------------------------------------------
########################################################################*/
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
       DT
      ,SUBR_ID
      ,SUBR_TYPE
      ,RMNG_OPTR_ID
      ,RMNG_CNTRY_CD
      ,RMNG_CNTRY_NM
      ,INCMNG_OUTGNG_IND
      ,VAS_APPL_CD
      ,AIRTM_TYPE_CD
      ,USG_SRVC_PROD_ID
      ,CONTNT_ITEM_PROD_ID
      ,APN_ID_VAL
      ,OFFER_ID
      ,PROD_ID
      ,CONTNT_APP_CD
      ,COMP_CD
      ,COMP_SHRT_NM
      ,NO_OF_EVENTS
      ,SUM_OF_CHRG_DUR
      ,SUM_OF_ACTL_DUR
      ,SUM_OF_MOU
      ,SUM_OF_CHRG_VOL
      ,SUM_OF_ACTL_VOL
      ,USG_REV
      ,REC_START_DT
      ,REC_END_DT
      ,REC_DELETED_FLAG
      ,CTL_ID
      ,INS_PROC_NAME
      ,INS_TXF_BATCHID
      ,UPD_PROC_NAME
      ,UPD_TXF_BATCHID
      ,BUSINESS_DATE
	  ,IMSI_NUM
)
SELECT DT
      ,SUBR_ID
      ,SUBR_TYPE
      ,RMNG_OPTR_ID
      ,RMNG_CNTRY_CD
      ,RMNG_CNTRY_NM
      ,INCMNG_OUTGNG_IND
      ,VAS_APPL_CD
      ,AIRTM_TYPE_CD
      ,USG_SRVC_PROD_ID
      ,CONTNT_ITEM_PROD_ID
      ,APN_ID_VAL
      ,OFFER_ID
      ,PROD_ID
      ,CONTNT_APP_CD
      ,COMP_CD
      ,COMP_SHRT_NM
      ,NO_OF_EVENTS
      ,SUM_OF_CHRG_DUR
      ,SUM_OF_ACTL_DUR
      ,SUM_OF_MOU
      ,SUM_OF_CHRG_VOL
      ,SUM_OF_ACTL_VOL
      ,USG_REV
      ,REC_START_DT
      ,REC_END_DT
      ,REC_DELETED_FLAG
      ,CTL_ID
      ,INS_PROC_NAME
      ,INS_TXF_BATCHID
      ,UPD_PROC_NAME
      ,UPD_TXF_BATCHID
      ,BUSINESS_DATE
	  ,IMSI_NUM
FROM  ${DB_STAGE}.VOL_FCT_IR_USG;


/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_FCT_USG_MNTH_BILLED_CDR_002.sql
#  Project              :  DTAC - AEP
#  Process name         :  FCT_USG_MNTH
#  Team                 :  BI
#  Developer            :  Ugrite H.
#  SA                   :  Ugrite H.
#  Description          :  USAGE_FCT_USG_MNTH
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPVTA.FCT_USG_MNTH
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
#  1.0     Ugrite H.            2020-10-22         Initial Version
#  2.0     Wasin P.             2021-12-09         Add Columns USG_REV_MAIN_AMT, USG_REV_LOAN_AMT, USG_REV_DEBT_AMT, USG_REV_OTH_AMT,USG_REV_BONUS_HAPPY_NETCALL_AMT, USG_REV_BONUS_HAPPY_ONETCALL_AMT, USG_REV_BONUS_OTH_AMT
#  ---------------------------------------------------------------------
########################################################################*/

--# Insert SRC CDR into Ready to Target
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
       DT
      ,AIRTM_TYPE_CD
      ,SUBR_ID
      ,SUBR_TYPE
      ,ONNET_OFFNET_IND
      ,INCMNG_OUTGNG_IND
      ,CPA_FLG
      ,IMSI_CLASSF
      ,PEAK_OFF_PEAK_PERIOD
      ,NTWK_CONN
      ,CHRG_FLG
      ,NO_OF_EVENTS
      ,SUM_OF_CHRG_DUR
      ,SUM_OF_ACTL_DUR
      ,SUM_OF_MOU
      ,SUM_OF_CHRG_VOL
      ,SUM_OF_ACTL_VOL
      ,USG_REV
      ,OFFER_ID
      ,PROD_ID
      ,IMEI_RNG
      ,VAS_APPL_CD
      ,CONTNT_ITEM_PROD_ID
      ,APN_ID_VAL
      ,USG_SRVC_PROD_ID
      ,OPR_ID
      ,DROP_CALL_IND
      ,APN_NM
      ,CYCL
      ,SRC
      ,USG_TYPE
      ,CONTNT_APP_CD
      ,COMP_CD
      ,COMP_SHRT_NM
      ,BILL_CYCLE_MNTH
      ,EDW_PROD_ID
      ,EDW_CONTNT_ITEM_PROD_ID
      ,EDW_USG_SRVC_PROD_ID
      ,EDW_OPR_ID
	  ,USG_REV_MAIN_AMT
	  ,USG_REV_LOAN_AMT
	  ,USG_REV_DEBT_AMT
	  ,USG_REV_OTH_AMT
	  ,USG_REV_BONUS_HAPPY_NETCALL_AMT
	  ,USG_REV_BONUS_HAPPY_ONETCALL_AMT
	  ,USG_REV_BONUS_OTH_AMT
      ,REC_START_DT
      ,REC_END_DT
      ,REC_DELETED_FLAG
      ,CTL_ID
      ,INS_PROC_NAME
      ,INS_TXF_BATCHID
      ,UPD_PROC_NAME
      ,UPD_TXF_BATCHID
      ,EXECUTION_ID	
      ,PROCESS_NAME		  
      ,BUSINESS_DATE
)
SELECT 
       CAST('${MONTH_LDATE}' AS DATE) AS DT /* END OF MONTH */
      ,TRIM(AIRTM_TYPE_CD)
      ,SUBR_ID
      ,SUBR_TYPE
      ,ONNET_OFFNET_IND
      ,INCMNG_OUTGNG_IND
      ,CPA_FLG
      ,IMSI_CLASSF
      ,PEAK_OFF_PEAK_PERIOD
      ,NTWK_CONN
      ,CHRG_FLG
      ,NO_OF_EVENTS
      ,SUM_OF_CHRG_DUR
      ,SUM_OF_ACTL_DUR
      ,SUM_OF_MOU
      ,SUM_OF_CHRG_VOL
      ,SUM_OF_ACTL_VOL
      ,USG_REV
      ,OFFER_ID
      ,PROD_ID
      ,IMEI_RNG
      ,VAS_APPL_CD
      ,CONTNT_ITEM_PROD_ID
      ,APN_ID_VAL
      ,TRIM(USG_SRVC_PROD_ID)
      ,OPR_ID
      ,DROP_CALL_IND
      ,APN_NM
      ,CYCL
      ,SRC
      ,USG_TYPE
      ,CAST(CONTNT_APP_CD AS INT) AS CONTNT_APP_CD
      ,COMP_CD
      ,COMP_SHRT_NM
      ,BILL_CYCLE_MNTH
      ,NULL AS EDW_PROD_ID
      ,NULL AS EDW_CONTNT_ITEM_PROD_ID
      ,NULL AS EDW_USG_SRVC_PROD_ID
      ,NULL AS EDW_OPR_ID	  
	  ,USG_REV_MAIN_AMT
	  ,USG_REV_LOAN_AMT
	  ,USG_REV_DEBT_AMT
	  ,USG_REV_OTH_AMT
	  ,USG_REV_BONUS_HAPPY_NETCALL_AMT
	  ,USG_REV_BONUS_HAPPY_ONETCALL_AMT
	  ,USG_REV_BONUS_OTH_AMT
      ,CAST('${DATE_DATE} 00:00:00' AS TIMESTAMP) AS REC_START_DT
      ,CAST('9999-12-31 23:59:59'  AS TIMESTAMP) AS REC_END_DT
      ,CAST(0 as BIGINT) AS REC_DELETED_FLAG
      ,CAST('0' AS VARCHAR(10)) AS CTL_ID	
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
      ,CAST('${EXECUTION_ID}' AS BIGINT)       AS EXECUTION_ID	
      ,CAST('${PROCESS_NAME}' AS VARCHAR(600)) AS PROCESS_NAME	
      ,CAST('${DATE_DATE}' AS DATE)            AS BUSINESS_DATE
FROM ${DB_STAGE}.USAGE_FCT_USG_MNTH_SRC_CDR_T02
;


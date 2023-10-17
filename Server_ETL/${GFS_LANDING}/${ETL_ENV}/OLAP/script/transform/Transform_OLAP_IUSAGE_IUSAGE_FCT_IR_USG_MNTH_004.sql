/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_FCT_IR_USG_MNTH_004.sql
#  Project              :  DTAC - AEP
#  Process name         :  FCT_IR_USG_MNTH
#  Team                 :  BI
#  Developer            :  Thanyalak S.
#  SA                   :  Ugrite H.
#  Description          :  IUSAGE_FCT_IR_USG_MNTH
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPHTA.FCT_IR_USG_MNTH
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
#  1.0     Thanyalak S.            2020-11-10              Initial Version
#  2.0     Gun T.                  2021-02-17              Tuning - combine management month,calendar month. 
#  3.0     Nattawut K.             2023-10-09              Add column IMSI_NUM
#  ---------------------------------------------------------------------
########################################################################*/
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

-- BILL
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
    DT
   ,AIRTM_TYPE_CD
   ,SUBR_ID
   ,SUBR_TYPE
   ,COMP_CD
   ,COMP_SHRT_NM
   ,RMNG_OPTR_ID
   ,RMNG_CNTRY_CD
   ,RMNG_CNTRY_NM
   ,INCMNG_OUTGNG_IND
   ,VAS_APPL_CD
   ,USG_SRVC_PROD_ID
   ,CONTNT_ITEM_PROD_ID
   ,APN_ID_VAL
   ,OFFER_ID
   ,PROD_ID
   ,NO_OF_EVENTS
   ,SUM_OF_CHRG_DUR
   ,SUM_OF_ACTL_DUR
   ,SUM_OF_MOU
   ,SUM_OF_CHRG_VOL
   ,SUM_OF_ACTL_VOL
   ,USG_REV
   ,CYCL
   ,SRC
   ,CONTNT_APP_CD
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
   -- ,BUSINESS_DATE
   ,IMSI_NUM
)
SELECT
     DT
    ,AIRTM_TYPE_CD
    ,SUBR_ID
    ,SUBR_TYPE
    ,COMP_CD
    ,COMP_SHRT_NM
    ,RMNG_OPTR_ID
    ,RMNG_CNTRY_CD
    ,RMNG_CNTRY_NM
    ,INCMNG_OUTGNG_IND
    ,VAS_APPL_CD
    ,USG_SRVC_PROD_ID
    ,CONTNT_ITEM_PROD_ID
    ,APN_ID_VAL
    ,OFFER_ID
    ,PROD_ID
    ,NO_OF_EVENTS
    ,CAST(SUM_OF_CHRG_DUR AS DECIMAL(18,4)) AS SUM_OF_CHRG_DUR
    ,CAST(SUM_OF_ACTL_DUR AS DECIMAL(18,4)) AS SUM_OF_ACTL_DUR
    ,SUM_OF_MOU
    ,SUM_OF_CHRG_VOL
    ,SUM_OF_ACTL_VOL
    ,CAST(USG_REV AS DECIMAL(18,4)) AS USG_REV
    ,CYCL
    ,SRC
    ,CONTNT_APP_CD
    ,CAST('${MONTH_LDATE} 00:00:00' AS TIMESTAMP)   AS REC_START_DT
    ,CAST('9999-12-31 23:59:59' AS TIMESTAMP)   AS REC_END_DT
    ,0                                          AS REC_DELETED_FLAG
    ,CAST('0' AS VARCHAR(10))                   AS CTL_ID 
    ,CAST('${PROCESS_NAME}' AS VARCHAR(30))  AS INS_PROC_NAME 
    ,NULL AS INS_TXF_BATCHID 
    ,NULL AS UPD_PROC_NAME 
    ,NULL AS UPD_TXF_BATCHID
    ,${EXECUTION_ID}                                    AS EXECUTION_ID
    ,CAST('${PROCESS_NAME}' AS VARCHAR(300)) AS PROCESS_NAME
	-- ,CAST('${MONTH_LDATE}'  AS VARCHAR(10))  AS BUSINESS_DATE
	,IMSI_NUM
FROM ${DB_STAGE}.IUSAGE_FCT_IR_USG_MNTH_BILL;

-- FCT_IR_USG daily.
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
    DT
   ,AIRTM_TYPE_CD
   ,SUBR_ID
   ,SUBR_TYPE
   ,COMP_CD
   ,COMP_SHRT_NM
   ,RMNG_OPTR_ID
   ,RMNG_CNTRY_CD
   ,RMNG_CNTRY_NM
   ,INCMNG_OUTGNG_IND
   ,VAS_APPL_CD
   ,USG_SRVC_PROD_ID
   ,CONTNT_ITEM_PROD_ID
   ,APN_ID_VAL
   ,OFFER_ID
   ,PROD_ID
   ,NO_OF_EVENTS
   ,SUM_OF_CHRG_DUR
   ,SUM_OF_ACTL_DUR
   ,SUM_OF_MOU
   ,SUM_OF_CHRG_VOL
   ,SUM_OF_ACTL_VOL
   ,USG_REV
   ,CYCL
   ,SRC
   ,CONTNT_APP_CD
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
   -- ,BUSINESS_DATE
   ,IMSI_NUM
)
SELECT
     DT
    ,AIRTM_TYPE_CD
    ,CAST(SUBR_ID AS BIGINT) AS SUBR_ID
    ,SUBR_TYPE
    ,COMP_CD
    ,COMP_SHRT_NM
    ,RMNG_OPTR_ID
    ,RMNG_CNTRY_CD
    ,RMNG_CNTRY_NM
    ,INCMNG_OUTGNG_IND
    ,VAS_APPL_CD
    ,USG_SRVC_PROD_ID
    ,CONTNT_ITEM_PROD_ID
    ,APN_ID_VAL
    ,OFFER_ID
    ,PROD_ID
    ,NO_OF_EVENTS
    ,CAST(SUM_OF_CHRG_DUR AS DECIMAL(18,4)) AS SUM_OF_CHRG_DUR
    ,CAST(SUM_OF_ACTL_DUR AS DECIMAL(18,4)) AS SUM_OF_ACTL_DUR
    ,SUM_OF_MOU
    ,SUM_OF_CHRG_VOL
    ,SUM_OF_ACTL_VOL
    ,CAST(USG_REV AS DECIMAL(18,4)) AS USG_REV
    ,CYCL
    ,SRC
    ,CONTNT_APP_CD
    ,CAST('${MONTH_LDATE} 00:00:00' AS TIMESTAMP)   AS REC_START_DT
    ,CAST('9999-12-31 23:59:59' AS TIMESTAMP)   AS REC_END_DT
    ,0                                          AS REC_DELETED_FLAG
    ,CAST('0' AS VARCHAR(10))                   AS CTL_ID 
    ,CAST('${PROCESS_NAME}' AS VARCHAR(30))  AS INS_PROC_NAME 
    ,NULL AS INS_TXF_BATCHID 
    ,NULL AS UPD_PROC_NAME 
    ,NULL AS UPD_TXF_BATCHID
    ,${EXECUTION_ID}                                    AS EXECUTION_ID
    ,CAST('${PROCESS_NAME}' AS VARCHAR(300)) AS PROCESS_NAME
    -- ,CAST('${MONTH_LDATE}'  AS VARCHAR(10))  AS BUSINESS_DATE
	,IMSI_NUM
FROM ${DB_STAGE}.IUSAGE_FCT_IR_USG_MNTH_CDR;


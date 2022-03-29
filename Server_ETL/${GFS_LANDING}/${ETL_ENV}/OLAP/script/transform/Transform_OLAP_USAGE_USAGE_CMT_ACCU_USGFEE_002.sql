/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_CMT_ACCU_USGFEE_002.sql
#  Project              :  DTAC - AEP
#  Process name         :  CMT_ACCU_USGFEE
#  Team                 :  BI
#  Developer            :  Ugrite H.
#  SA                   :  Ugrite H.
#  Description          :  USAGE_CMT_ACCU_USGFEE
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPVTA.CMT_ACCU_USGFEE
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
#  1.0     Ugrite H.            2020-10-29         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} /* DTPVTT.CMT_ACCU_USGFEE_USAGE */
(
     DT
    ,SUBR_ID
    ,SBSCRPN_ID
    ,DATA_USG_AMT_7D
    ,DATA_USG_AMT_15D
    ,DATA_USG_AMT_30D
    ,DATA_USG_AMT_45D
    ,DATA_USG_AMT_60D
    ,DATA_USG_AMT_90D
    ,VC_USG_AMT_7D
    ,VC_USG_AMT_15D
    ,VC_USG_AMT_30D
    ,VC_USG_AMT_45D
    ,VC_USG_AMT_60D
    ,VC_USG_AMT_90D
    ,DATA_FEE_AMT_7D
    ,DATA_FEE_AMT_15D
    ,DATA_FEE_AMT_30D
    ,DATA_FEE_AMT_45D
    ,DATA_FEE_AMT_60D
    ,DATA_FEE_AMT_90D
    ,VC_FEE_AMT_7D
    ,VC_FEE_AMT_15D
    ,VC_FEE_AMT_30D
    ,VC_FEE_AMT_45D
    ,VC_FEE_AMT_60D
    ,VC_FEE_AMT_90D
    ,TOTAL_FEE_AMT_7D
    ,TOTAL_FEE_AMT_15D
    ,TOTAL_FEE_AMT_30D
    ,TOTAL_FEE_AMT_45D
    ,TOTAL_FEE_AMT_60D
    ,TOTAL_FEE_AMT_90D
    ,DATA_ACTV_DAY_7D
    ,DATA_ACTV_DAY_15D
    ,DATA_ACTV_DAY_30D
    ,DATA_ACTV_DAY_45D
    ,DATA_ACTV_DAY_60D
    ,DATA_ACTV_DAY_90D
    ,VC_ACTV_DAY_7D
    ,VC_ACTV_DAY_15D
    ,VC_ACTV_DAY_30D
    ,VC_ACTV_DAY_45D
    ,VC_ACTV_DAY_60D
    ,VC_ACTV_DAY_90D
    ,VC_ONET_ACTV_DAY_7D
    ,VC_ONET_ACTV_DAY_15D
    ,VC_ONET_ACTV_DAY_30D
    ,VC_ONET_ACTV_DAY_45D
    ,VC_ONET_ACTV_DAY_60D
    ,VC_ONET_ACTV_DAY_90D
    ,DATA_USG_MB_7D
    ,DATA_USG_MB_15D
    ,DATA_USG_MB_30D
    ,DATA_USG_MB_45D
    ,DATA_USG_MB_60D
    ,DATA_USG_MB_90D
    ,VC_OFNET_USG_AMT_7D
    ,VC_OFNET_USG_AMT_15D
    ,VC_OFNET_USG_AMT_30D
    ,VC_OFNET_USG_AMT_45D
    ,VC_OFNET_USG_AMT_60D
    ,VC_OFNET_USG_AMT_90D
    ,VC_OFNET_USG_DUR_7D
    ,VC_OFNET_USG_DUR_15D
    ,VC_OFNET_USG_DUR_30D
    ,VC_OFNET_USG_DUR_45D
    ,VC_OFNET_USG_DUR_60D
    ,VC_OFNET_USG_DUR_90D
    ,VC_OFNET_ACTV_DAY_7D
    ,VC_OFNET_ACTV_DAY_15D
    ,VC_OFNET_ACTV_DAY_30D
    ,VC_OFNET_ACTV_DAY_45D
    ,VC_OFNET_ACTV_DAY_60D
    ,VC_OFNET_ACTV_DAY_90D
    ,VC_ONET_USG_AMT_7D
    ,VC_ONET_USG_AMT_15D
    ,VC_ONET_USG_AMT_30D
    ,VC_ONET_USG_AMT_45D
    ,VC_ONET_USG_AMT_60D
    ,VC_ONET_USG_AMT_90D
    ,VC_ONET_USG_DUR_7D
    ,VC_ONET_USG_DUR_15D
    ,VC_ONET_USG_DUR_30D
    ,VC_ONET_USG_DUR_45D
    ,VC_ONET_USG_DUR_60D
    ,VC_ONET_USG_DUR_90D
    ,VC_DATA_ACTV_DAY_7D
    ,VC_DATA_ACTV_DAY_15D
    ,VC_DATA_ACTV_DAY_30D
    ,VC_DATA_ACTV_DAY_45D
    ,VC_DATA_ACTV_DAY_60D
    ,VC_DATA_ACTV_DAY_90D
    ,DATA_USG_DUR_7D
    ,DATA_USG_DUR_15D
    ,DATA_USG_DUR_30D
    ,DATA_USG_DUR_45D
    ,DATA_USG_DUR_60D
    ,DATA_USG_DUR_90D
    ,REC_START_DT
    ,REC_END_DT
    ,REC_DELETED_FLAG
    ,CTL_ID
    ,INS_PROC_NAME
    ,INS_TXF_BATCHID
    ,EXECUTION_ID
    ,PROCESS_NAME
    ,dw_last_update_time
    ,BUSINESS_DATE
)
SELECT
     DT
    ,SUBR_ID
    ,SBSCRPN_ID
    ,COALESCE(xDATA_USG_AMT_7D       ,0)
    ,COALESCE(xDATA_USG_AMT_15D      ,0)
    ,COALESCE(xDATA_USG_AMT_30D      ,0)
    ,COALESCE(xDATA_USG_AMT_45D      ,0)
    ,COALESCE(xDATA_USG_AMT_60D      ,0)
    ,COALESCE(xDATA_USG_AMT_90D      ,0)
    ,COALESCE(xVC_USG_AMT_7D         ,0)
    ,COALESCE(xVC_USG_AMT_15D        ,0)
    ,COALESCE(xVC_USG_AMT_30D        ,0)
    ,COALESCE(xVC_USG_AMT_45D        ,0)
    ,COALESCE(xVC_USG_AMT_60D        ,0)
    ,COALESCE(xVC_USG_AMT_90D        ,0)
    ,COALESCE(xDATA_FEE_AMT_7D       ,0)
    ,COALESCE(xDATA_FEE_AMT_15D      ,0)
    ,COALESCE(xDATA_FEE_AMT_30D      ,0)
    ,COALESCE(xDATA_FEE_AMT_45D      ,0)
    ,COALESCE(xDATA_FEE_AMT_60D      ,0)
    ,COALESCE(xDATA_FEE_AMT_90D      ,0)
    ,COALESCE(xVC_FEE_AMT_7D         ,0)
    ,COALESCE(xVC_FEE_AMT_15D        ,0)
    ,COALESCE(xVC_FEE_AMT_30D        ,0)
    ,COALESCE(xVC_FEE_AMT_45D        ,0)
    ,COALESCE(xVC_FEE_AMT_60D        ,0)
    ,COALESCE(xVC_FEE_AMT_90D        ,0)
    ,COALESCE(xTOTAL_FEE_AMT_7D      ,0)
    ,COALESCE(xTOTAL_FEE_AMT_15D     ,0)
    ,COALESCE(xTOTAL_FEE_AMT_30D     ,0)
    ,COALESCE(xTOTAL_FEE_AMT_45D     ,0)
    ,COALESCE(xTOTAL_FEE_AMT_60D     ,0)
    ,COALESCE(xTOTAL_FEE_AMT_90D     ,0)
    ,COALESCE(xDATA_ACTV_DAY_7D      ,0)
    ,COALESCE(xDATA_ACTV_DAY_15D     ,0)
    ,COALESCE(xDATA_ACTV_DAY_30D     ,0)
    ,COALESCE(xDATA_ACTV_DAY_45D     ,0)
    ,COALESCE(xDATA_ACTV_DAY_60D     ,0)
    ,COALESCE(xDATA_ACTV_DAY_90D     ,0)
    ,COALESCE(xVC_ACTV_DAY_7D        ,0)
    ,COALESCE(xVC_ACTV_DAY_15D       ,0)
    ,COALESCE(xVC_ACTV_DAY_30D       ,0)
    ,COALESCE(xVC_ACTV_DAY_45D       ,0)
    ,COALESCE(xVC_ACTV_DAY_60D       ,0)
    ,COALESCE(xVC_ACTV_DAY_90D       ,0)
    ,COALESCE(xVC_ONET_ACTV_DAY_7D   ,0)
    ,COALESCE(xVC_ONET_ACTV_DAY_15D  ,0)
    ,COALESCE(xVC_ONET_ACTV_DAY_30D  ,0)
    ,COALESCE(xVC_ONET_ACTV_DAY_45D  ,0)
    ,COALESCE(xVC_ONET_ACTV_DAY_60D  ,0)
    ,COALESCE(xVC_ONET_ACTV_DAY_90D  ,0)
    ,COALESCE(xDATA_USG_MB_7D        ,0)
    ,COALESCE(xDATA_USG_MB_15D       ,0)
    ,COALESCE(xDATA_USG_MB_30D       ,0)
    ,COALESCE(xDATA_USG_MB_45D       ,0)
    ,COALESCE(xDATA_USG_MB_60D       ,0)
    ,COALESCE(xDATA_USG_MB_90D       ,0)
    ,COALESCE(xVC_OFNET_USG_AMT_7D   ,0)
    ,COALESCE(xVC_OFNET_USG_AMT_15D  ,0)
    ,COALESCE(xVC_OFNET_USG_AMT_30D  ,0)
    ,COALESCE(xVC_OFNET_USG_AMT_45D  ,0)
    ,COALESCE(xVC_OFNET_USG_AMT_60D  ,0)
    ,COALESCE(xVC_OFNET_USG_AMT_90D  ,0)
    ,COALESCE(xVC_OFNET_USG_DUR_7D   ,0)
    ,COALESCE(xVC_OFNET_USG_DUR_15D  ,0)
    ,COALESCE(xVC_OFNET_USG_DUR_30D  ,0)
    ,COALESCE(xVC_OFNET_USG_DUR_45D  ,0)
    ,COALESCE(xVC_OFNET_USG_DUR_60D  ,0)
    ,COALESCE(xVC_OFNET_USG_DUR_90D  ,0)
    ,COALESCE(xVC_OFNET_ACTV_DAY_7D  ,0)
    ,COALESCE(xVC_OFNET_ACTV_DAY_15D ,0)
    ,COALESCE(xVC_OFNET_ACTV_DAY_30D ,0)
    ,COALESCE(xVC_OFNET_ACTV_DAY_45D ,0)
    ,COALESCE(xVC_OFNET_ACTV_DAY_60D ,0)
    ,COALESCE(xVC_OFNET_ACTV_DAY_90D ,0)
    ,COALESCE(xVC_ONET_USG_AMT_7D    ,0)
    ,COALESCE(xVC_ONET_USG_AMT_15D   ,0)
    ,COALESCE(xVC_ONET_USG_AMT_30D   ,0)
    ,COALESCE(xVC_ONET_USG_AMT_45D   ,0)
    ,COALESCE(xVC_ONET_USG_AMT_60D   ,0)
    ,COALESCE(xVC_ONET_USG_AMT_90D   ,0)
    ,COALESCE(xVC_ONET_USG_DUR_7D    ,0)
    ,COALESCE(xVC_ONET_USG_DUR_15D   ,0)
    ,COALESCE(xVC_ONET_USG_DUR_30D   ,0)
    ,COALESCE(xVC_ONET_USG_DUR_45D   ,0)
    ,COALESCE(xVC_ONET_USG_DUR_60D   ,0)
    ,COALESCE(xVC_ONET_USG_DUR_90D   ,0)
    ,COALESCE(xVC_DATA_ACTV_DAY_7D   ,0)
    ,COALESCE(xVC_DATA_ACTV_DAY_15D  ,0)
    ,COALESCE(xVC_DATA_ACTV_DAY_30D  ,0)
    ,COALESCE(xVC_DATA_ACTV_DAY_45D  ,0)
    ,COALESCE(xVC_DATA_ACTV_DAY_60D  ,0)
    ,COALESCE(xVC_DATA_ACTV_DAY_90D  ,0)
    ,COALESCE(xDATA_USG_DUR_7D       ,0)
    ,COALESCE(xDATA_USG_DUR_15D      ,0)
    ,COALESCE(xDATA_USG_DUR_30D      ,0)
    ,COALESCE(xDATA_USG_DUR_45D      ,0)
    ,COALESCE(xDATA_USG_DUR_60D      ,0)
    ,COALESCE(xDATA_USG_DUR_90D      ,0)
    ,'${DATE_DATE} 00:00:00'::timestamp(0)      AS REC_START_DT
    ,'9999-12-31 23:59:59'::timestamp(0)        AS REC_END_DT
    ,'0'                                        AS REC_DELETED_FLAG
    ,'0'                                        AS CTL_ID
    ,'${PROCESS_NAME}'                          AS INS_PROC_NAME
    ,0                                          AS INS_TXF_BATCHID
    ,'${EXECUTION_ID}'                          AS EXECUTION_ID
    ,'${PROCESS_NAME}'                          AS PROCESS_NAME
    ,CURRENT_TIMESTAMP(0)                       AS dw_last_update_time
    ,'${DATE_DATE}'::date			AS BUSINESS_DATE
FROM ${DB_STAGE}.USAGE_CMT_ACCU_USGFEE_T04
;


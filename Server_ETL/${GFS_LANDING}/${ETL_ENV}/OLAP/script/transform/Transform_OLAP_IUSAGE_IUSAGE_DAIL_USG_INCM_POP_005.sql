/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_DAIL_USG_INCM_POP_005.sql
#  Project              :  DTAC - AEP
#  Process name         :  DAIL_USG_INCM_POP
#  Team                 :  BI
#  Developer            :  Ugrite H.
#  SA                   :  Ugrite H.
#  Description          :  DAIL_USG_INCM_POP
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPVTA.DAIL_USG_INCM_POP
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
#  1.0     Ugrite H.            2020-11-04         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

ALTER TABLE DTPHTA.DAIL_USG_INCM_POP DROP IF EXISTS PARTITION(CALL_START_DT='${PREV_DATE_DATE[2]}');

--# Insert SRC CDR into Ready to Target

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
        CALL_START_DT
       ,PARTY_ID
       ,ACCT_ID
       ,SBSCRPN_ID
       ,ACCS_METH_ID
       ,ACCS_METH_VAL
       ,OFFER_ID
       ,DTAC_VC_CNT
       ,DTAC_VC_DURN
       ,DTAC_SMS_CNT
       ,DTAC_MMS_CNT
       ,DTAC_MMS_NBYTE
       ,TRINET_VC_CNT
       ,TRINET_VC_DURN
       ,TRINET_SMS_CNT
       ,TRINET_MMS_CNT
       ,TRINET_MMS_NBYTE
       ,AIS_VC_CNT
       ,AIS_VC_DURN
       ,AIS_SMS_CNT
       ,AIS_MMS_CNT
       ,AIS_MMS_NBYTE
       ,DPC_VC_CNT
       ,DPC_VC_DURN
       ,DPC_SMS_CNT
       ,DPC_MMS_CNT
       ,DPC_MMS_NBYTE
       ,DTN_VC_CNT
       ,DTN_VC_DURN
       ,DTN_SMS_CNT
       ,DTN_MMS_CNT
       ,DTN_MMS_NBYTE
       ,HUTCH_VC_CNT
       ,HUTCH_VC_DURN
       ,HUTCH_SMS_CNT
       ,HUTCH_MMS_CNT
       ,HUTCH_MMS_NBYTE
       ,TRUE_VC_CNT
       ,TRUE_VC_DURN
       ,TRUE_SMS_CNT
       ,TRUE_MMS_CNT
       ,TRUE_MMS_NBYTE
       ,TTT_VC_CNT
       ,TTT_VC_DURN
       ,OTH_VC_CNT
       ,OTH_VC_DURN
       ,OTH_SMS_CNT
       ,OTH_MMS_CNT
       ,OTH_MMS_NBYTE
       ,REC_START_DT
       ,REC_END_DT
       ,REC_DELETED_FLAG
       ,CTL_ID
       ,INS_PROC_NAME
       ,INS_TXF_BATCHID
       ,UPD_PROC_NAME
       ,UPD_TXF_BATCHID
       ,BUSINESS_DATE
       ,PROCESS_NAME
       ,EXECUTION_ID
    )
SELECT
        CAST(from_timestamp(CALL_START_DT,'yyyy-MM-dd') as varchar(10)) AS CALL_START_DT 
       ,NULL as PARTY_ID
       ,CAST(ACCT_ID as decimal(38,0)) as ACCT_ID
       ,CAST(SBSCRPN_ID as decimal(38,0)) as SBSCRPN_ID
       ,CAST(ACCS_METH_VAL as varchar(30)) as ACCS_METH_ID
       ,cast(ACCS_METH_VAL as varchar(30)) as ACCS_METH_VAL
       ,cast(OFFER_ID as varchar(10)) as OFFER_ID
       ,CAST(DTAC_VC_CNT as int) as DTAC_VC_CNT
       ,CAST(DTAC_VC_DURN as int) as DTAC_VC_DURN
       ,CAST(DTAC_SMS_CNT as int) as DTAC_SMS_CNT
       ,CAST(DTAC_MMS_CNT as int) as DTAC_MMS_CNT
       ,CAST(DTAC_MMS_NBYTE as decimal(38,4)) as DTAC_MMS_NBYTE
       ,CAST(TRINET_VC_CNT as int) as TRINET_VC_CNT
       ,CAST(TRINET_VC_DURN as int) as TRINET_VC_DURN
       ,CAST(TRINET_SMS_CNT as int) as TRINET_SMS_CNT
       ,CAST(TRINET_MMS_CNT as int) as TRINET_MMS_CNT
       ,CAST(TRINET_MMS_NBYTE as decimal(38,4)) as TRINET_MMS_NBYTE
       ,CAST(AIS_VC_CNT  as int) as AIS_VC_CNT
       ,CAST(AIS_VC_DURN as int) as AIS_VC_DURN
       ,CAST(AIS_SMS_CNT as int) as AIS_SMS_CNT
       ,CAST(AIS_MMS_CNT as int) as AIS_MMS_CNT
       ,CAST(AIS_MMS_NBYTE as decimal(38,4)) as AIS_MMS_NBYTE
       ,CAST(DPC_VC_CNT  as int) as DPC_VC_CNT
       ,CAST(DPC_VC_DURN as int) as DPC_VC_DURN
       ,CAST(DPC_SMS_CNT as int) as DPC_SMS_CNT
       ,CAST(DPC_MMS_CNT as int) as DPC_MMS_CNT
       ,CAST(DPC_MMS_NBYTE as decimal(38,4)) as DPC_MMS_NBYTE
       ,CAST(DTN_VC_CNT  as int) as DTN_VC_CNT
       ,CAST(DTN_VC_DURN as int) as DTN_VC_DURN
       ,CAST(DTN_SMS_CNT as int) as DTN_SMS_CNT
       ,CAST(DTN_MMS_CNT as int) as DTN_MMS_CNT
       ,CAST(DTN_MMS_NBYTE as decimal(38,4)) as DTN_MMS_NBYTE
       ,CAST(HUTCH_VC_CNT  as int) as HUTCH_VC_CNT
       ,CAST(HUTCH_VC_DURN as int) as HUTCH_VC_DURN
       ,CAST(HUTCH_SMS_CNT as int) as HUTCH_SMS_CNT
       ,CAST(HUTCH_MMS_CNT as int) as HUTCH_MMS_CNT
       ,CAST(HUTCH_MMS_NBYTE as decimal(38,4)) as HUTCH_MMS_NBYTE
       ,CAST(TRUE_VC_CNT  as int) as TRUE_VC_CNT
       ,CAST(TRUE_VC_DURN as int) as TRUE_VC_DURN
       ,CAST(TRUE_SMS_CNT as int) as TRUE_SMS_CNT
       ,CAST(TRUE_MMS_CNT as int) as TRUE_MMS_CNT
       ,CAST(TRUE_MMS_NBYTE as decimal(38,4)) as TRUE_MMS_NBYTE
       ,CAST(TTT_VC_CNT  as int) as TTT_VC_CNT
       ,CAST(TTT_VC_DURN as int) as TTT_VC_DURN
       ,CAST(OTH_VC_CNT  as int) as OTH_VC_CNT
       ,CAST(OTH_VC_DURN as int) as OTH_VC_DURN
       ,CAST(OTH_SMS_CNT as int) as OTH_SMS_CNT
       ,CAST(OTH_MMS_CNT as int) as OTH_MMS_CNT
       ,CAST(OTH_MMS_NBYTE as decimal(38,4)) as OTH_MMS_NBYTE
       ,CAST('2020-11-30 00:00:00' AS TIMESTAMP) AS REC_START_DT
       ,CAST('9999-12-31 23:59:59'  AS TIMESTAMP) AS REC_END_DT
       ,CAST(0 as INT) AS REC_DELETED_FLAG
       ,CAST('0' AS VARCHAR(10)) AS CTL_ID
       ,CAST('IUSAGE_DAIL_USG_INCM_POP' as varchar(30))       AS INS_PROC_NAME
       ,CAST(NULL as int)          AS INS_TXF_BATCHID
       ,CAST(NULL as varchar(30))       AS UPD_PROC_NAME
       ,CAST(NULL as int)          AS UPD_TXF_BATCHID
       ,CAST('${DATE_DATE}' as varchar(20)) AS BUSINESS_DATE
       ,CAST('IUSAGE_DAIL_USG_INCM_POP' as varchar(30)) AS PROCESS_NAME
       ,CAST('${EXECUTION_ID}' AS BIGINT) AS EXECUTION_ID
FROM   ${DB_STAGE}.IUSAGE_DAIL_USG_INCM_POP_INCM_MAPP00
WHERE  TELP_TYPE IN ('POST_PAID','UNKNOW')
;

REFRESH  ${DB_STAGE}.${RTG_TABLE_NAME};


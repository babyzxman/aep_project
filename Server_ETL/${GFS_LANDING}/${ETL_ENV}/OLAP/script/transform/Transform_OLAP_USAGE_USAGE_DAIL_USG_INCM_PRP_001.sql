/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_DAIL_USG_INCM_PRP_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  USAGE_DAIL_USG_INCM_PRP
#  Team                 :  BI
#  Developer            :  Chutima K.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPVTA.DAIL_USG_INCM_PRP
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
#  1.0     Ugrite H.            2021-02-02         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/


SELECT DROP_PARTITIONS ('DTPVTC.DAIL_USG_INCM_PRP', '${PREV_DATE_DATE[2]}', '${PREV_DATE_DATE[2]}', 'true');

INSERT INTO DTPVTC.DAIL_USG_INCM_PRP 
SELECT CALL_START_DT
, PARTY_ID
, ACCT_ID
, SBSCRPN_ID
, ACCS_METH_ID
, ACCS_METH_VAL
, OFFER_ID
, DTAC_VC_CNT
, DTAC_VC_DURN
, DTAC_SMS_CNT
, DTAC_MMS_CNT
, DTAC_MMS_NBYTE
, TRINET_VC_CNT
, TRINET_VC_DURN
, TRINET_SMS_CNT
, TRINET_MMS_CNT
, TRINET_MMS_NBYTE
, AIS_VC_CNT
, AIS_VC_DURN
, AIS_SMS_CNT
, AIS_MMS_CNT
, AIS_MMS_NBYTE
, DPC_VC_CNT
, DPC_VC_DURN
, DPC_SMS_CNT
, DPC_MMS_CNT
, DPC_MMS_NBYTE
, DTN_VC_CNT
, DTN_VC_DURN
, DTN_SMS_CNT
, DTN_MMS_CNT
, DTN_MMS_NBYTE
, HUTCH_VC_CNT
, HUTCH_VC_DURN
, HUTCH_SMS_CNT
, HUTCH_MMS_CNT
, HUTCH_MMS_NBYTE
, TRUE_VC_CNT
, TRUE_VC_DURN
, TRUE_SMS_CNT
, TRUE_MMS_CNT
, TRUE_MMS_NBYTE
, TTT_VC_CNT
, TTT_VC_DURN
, OTH_VC_CNT
, OTH_VC_DURN
, OTH_SMS_CNT
, OTH_MMS_CNT
, OTH_MMS_NBYTE
, COMP_CD
, COMP_SHRT_NM
, REC_START_DT
, REC_END_DT
, REC_DELETED_FLAG
, CTL_ID
, INS_PROC_NAME
, INS_TXF_BATCHID
, UPD_PROC_NAME
, UPD_TXF_BATCHID
, EXECUTION_ID
, PROCESS_NAME
, BUSINESS_DATE
FROM  ${DB_STAGE}.USAGE_DAIL_USG_INCM_PRP;

--TRUNCATE TABLE ${DB_STAGE}.USAGE_DAIL_USG_INCM_PRP;




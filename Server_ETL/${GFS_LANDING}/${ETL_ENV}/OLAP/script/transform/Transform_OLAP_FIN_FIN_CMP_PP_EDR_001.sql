/* #######################################################################
#  Script        :  Transform_OLAP_FIN_FIN_CMP_PP_EDR_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  FIN_CMP_PP_EDR 
#  Team          :  BI
#  Developer     :  Puvadee
#  SA            :  Kosin Yodped
#  Description   :  Campaign Rocket 
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to Vertica for Preparing T3
#  Target Table  :  DTPVTA.CMP_PP_EDR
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
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Puvade I.        2020-12-11         Initial Version
#  2.0       Nattawut K.      2024-10-24         TPM240500005 TMN Proserm Improvement::Add edit condition
#  ---------------------------------------------------------------------
######################################################################## */ 

-- Refill Recharge -- 
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
    ACCT_TXN_ID
    ,EVNT_DTTM
    ,SBSCRPN_ID
    ,SUBR_NUMB
    ,MAIN_AMOUNT
    ,BONUS_AMOUNT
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
SELECT 
	R.RECHRG_ID AS ACCT_TXN_ID
    ,R.RECHRG_DTTM AS EVNT_DTTM
    ,R.SBSCRPN_ID 
    ,R.MSISDN AS SUBR_NUMB
	,CASE WHEN R.USG_SRVC_TYPE <> 3911 THEN ZEROIFNULL(R.RECHRG_IN_MAIN_AMT) + ZEROIFNULL(R.BONUS_IN_MAIN_AMT) ELSE 0 END AS MAIN_AMOUNT
	,ZEROIFNULL(R.RECHRG_IN_BONUS_AMT) + ZEROIFNULL(R.BONUS_IN_BONUS_AMT)  AS BONUS_AMOUNT
    ,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
    ,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS REC_END_DT
    ,0 AS REC_DELETED_FLAG
    ,NULL AS CTL_ID
    ,NULL AS INS_PROC_NAME
    ,NULL AS INS_TXF_BATCHID
    ,NULL AS UPD_PROC_NAME
    ,NULL AS UPD_TXF_BATCHID
    ,DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM ${DB_COMMON}.REFILL_T_RECHARGE_DAILY R
WHERE 1=1
AND R.BUSINESS_DATE = DATE '${DATE_DATE}'
AND R.SBSCRPN_TYPE = 'Prepaid'
AND (
	R.USG_SRVC_TYPE IN (1704, 3940, 1708, 1707)
	OR ( R.USG_SRVC_TYPE IN (1706,1707,3906)  /* TPM240500005 TMN Proserm Improvement */
     AND R.RECHRG_VCHR_TYPE_DESC IN (
            'Other Voucher Card'
            ,'Cash Card'
            ,'Other E-CashCard'
            ,'Voucher Card Refill'
            ,'e-Cash Card'
            ,'Other CashCard'
            ,'Adjust Proserm' /* TPM240500005 TMN Proserm Improvement */
            ) 
        )
);

-- Refill Bonus -- 
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
    ACCT_TXN_ID
    ,EVNT_DTTM
    ,SBSCRPN_ID
    ,SUBR_NUMB
    ,MAIN_AMOUNT
    ,BONUS_AMOUNT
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
SELECT 
    B.BONUS_ID AS ACCT_TXN_ID
    ,B.BONUS_DTTM AS EVNT_DTTM
    ,B.SBSCRPN_ID 
    ,B.MSISDN AS SUBR_NUMB
	,CASE WHEN B.USG_SRVC_TYPE <> 3911 THEN B.BONUS_IN_MAIN_AMT ELSE 0 END AS MAIN_AMOUNT
	,B.BONUS_IN_BONUS_AMT  AS BONUS_AMOUNT
    ,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
    ,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS REC_END_DT
    ,0 AS REC_DELETED_FLAG
    ,NULL AS CTL_ID
    ,NULL AS INS_PROC_NAME
    ,NULL AS INS_TXF_BATCHID
    ,NULL AS UPD_PROC_NAME
    ,NULL AS UPD_TXF_BATCHID
    ,DATE '${DATE_DATE}' AS BUSINESS_DATE
FROM ${DB_COMMON}.REFILL_T_BONUS_DAILY B
WHERE 1=1
AND B.BUSINESS_DATE = DATE '${DATE_DATE}'
AND B.SBSCRPN_TYPE = 'Prepaid'
AND B.USG_SRVC_TYPE IN (1702,1704,1706,1707,1708,1799,3911,3940);

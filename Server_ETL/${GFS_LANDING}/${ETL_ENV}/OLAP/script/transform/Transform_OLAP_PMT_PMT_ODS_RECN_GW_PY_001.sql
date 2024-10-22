/* #######################################################################
#  Script        :  Transform_OLAP_PMT_PMT_ODS_RECN_GW_PY_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  PMT_ODS_RECN_GW_PY
#  Team          :  BI
#  Developer     :  Puvadee
#  SA            :  Kosin Yodped
#  Description   :  Transaction Payment
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script for load semantic table
#  Target Table  :  DTPVTC.ODS_RECN_GW_PY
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
#  1.0       Puvade I.       2021-02-10         Initial Version
#  2.0       Nattawut K.     2024-10-24         TPM240500005 TMN Proserm Improvement
#  ---------------------------------------------------------------------
######################################################################## */ 

CREATE LOCAL TEMPORARY TABLE T_BANKGW_PRTN_DETL ON COMMIT PRESERVE ROWS AS
(
SELECT B.* 
FROM ${DB_ODS}.DIM_BANKGW_PRTN_DETL B
INNER JOIN (SELECT DISTINCT PRTN_ID FROM ${DB_ODS}.DIM_BANKGW_PRTN_CUT_OFF WHERE FILE_DATE = '${DATE_DATE}') E
	ON  B.PRTN_ID = E.PRTN_ID
WHERE B.FILE_DATE = '${DATE_DATE}'
);

CREATE LOCAL TEMPORARY TABLE TMP_PY_00_ORGP ON COMMIT PRESERVE ROWS AS
(
SELECT 
	RRD.DAY_ID
	,(CASE WHEN BPD.PRTN_ID IS NOT NULL THEN RRC.PRTNR_ID ELSE NULL END)||'-'||TO_CHAR(RRD.DAY_ID,'YYYYMMDD')||'-'||TRIM(SPLIT_PART(RRD.RECHRG_ID,'_',3)) AS  RECN_PY_MO
	,(CASE WHEN BPD.PRTN_ID IS NOT NULL THEN RRC.PRTNR_ID ELSE NULL END)||'-'||TO_CHAR(RRD.DAY_ID,'YYYYMMDD')||'-'||TRIM(RRD.MSISDN)||'#'||TRIM(RRC.PMT_ID)||'#'||TRIM(TO_CHAR(((IFNULL(RRD.LOAN_AMT,0)*100)::INT),'000000')) AS RECN_PY_U
	,TRIM(SPLIT_PART(RRD.RECHRG_ID,'_',3))  AS REFN_NUMB
	,RRC.PMT_ID AS PMNT_CANL
	,RRD.MSISDN AS SUBR_NUMB
	,(CASE WHEN BPD.PRTN_ID IS NOT NULL  THEN RRC.PRTNR_ID ELSE NULL END) AS BANK_CODE
	,IFNULL(RRD.LOAN_AMT,0) AS PAID_AMNT
	,RRD.RECHRG_DTTM AS PMPT_DTTM
FROM ${DB_COMMON}.REFILL_T_RECHARGE_DAILY RRD
LEFT JOIN ${DB_COMMON}.REFILL_D_RECHARGE_CHANNEL RRC
ON RRD.TRADE_CHNL_ID = RRC.TRADE_CHNL_ID 
LEFT JOIN T_BANKGW_PRTN_DETL BPD
ON RRC.PRTNR_ID = BPD.PRTN_ID
AND BPD.FILE_DATE = DATE '${DATE_DATE}'
WHERE 1=1
AND RRD.BUSINESS_DATE = DATE '${DATE_DATE}'
AND ( RRD.USG_SRVC_TYPE = 1707
      OR (RRD.USG_SRVC_TYPE = 3906 AND RECHRG_TYPE_CD = '14') ) /* TPM240500005 TMN Proserm Improvement */
AND RRC.TRADE_CHNL_ID IS NOT NULL
)
SEGMENTED BY hash(REFN_NUMB) ALL NODES;


CREATE LOCAL TEMPORARY TABLE TMP_PY_ORGP ON COMMIT PRESERVE ROWS AS
(
SELECT 
	DAY_ID AS AS_OF_DT
	,ROW_NUMBER() OVER (PARTITION BY RECN_PY_MO ORDER BY PMPT_DTTM) AS SEQ_MO
    ,ROW_NUMBER() OVER (PARTITION BY RECN_PY_U  ORDER BY PMPT_DTTM) AS SEQ_U
	,RECN_PY_MO
	,RECN_PY_U
	,REFN_NUMB
	,PMNT_CANL
	,SUBR_NUMB
	,BANK_CODE
	,PAID_AMNT
	,PMPT_DTTM
FROM TMP_PY_00_ORGP T
)
SEGMENTED BY hash(REFN_NUMB) ALL NODES;


--INSERT INTO DTPVTC..ODS_RECN_GW_PY
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
    AS_OF_DT
    ,SEQ_MO
    ,SEQ_U
    ,RECN_PY_MO
    ,RECN_PY_U
    ,PMNT_CANL
    ,SUBR_NUMB
    ,REFN_NUMB
    ,BANK_CODE
    ,BANK_REFN_NUMB
    ,APRV_DTTM
    ,CRTD_DTTM
    ,PAID_AMNT
    ,PMPT_DTTM
    ,REMK1
    ,BUSINESS_DATE
)
SELECT  
    AS_OF_DT
    ,SEQ_MO
    ,SEQ_U
    ,RECN_PY_MO
    ,RECN_PY_U
    ,PMNT_CANL
    ,SUBR_NUMB
    ,REFN_NUMB
    ,BANK_CODE
    ,NULL AS BANK_REFN_NUMB
    ,NULL AS APRV_DTTM
    ,'${DATE_DATE} 00:00:00'::TIMESTAMP AS CRTD_DTTM
    ,PAID_AMNT
    ,PMPT_DTTM
    ,NULL AS REMK1
    ,DATE '${DATE_DATE}' BUSINESS_DATE
FROM TMP_PY_ORGP;
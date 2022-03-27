/*#######################################################################
#  Project         :  DTAC - AEP
#  Process name    :  SUB_REWARD_COIN_ADJUST_TRANS
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script for load semantic table REWARD_COIN_ADJUST_TRANS
#  --------------------------------------------------------------------
#  VARIABLE        : ${DATE_DATE} Date Of Source Data
#  
#  SOURCE TABLE    : ${DB_AGG}.SNP_DAIL_SUBR_PROFL
#                  : ${DB_AGG}.SNP_SBSCRPN_PRP
#                  : ${DB_AGG}.SNP_ACCOUNT_PRP
#                  : ${DB_AGG}.SNP_CUSTOMER
#                  : ${DB_AGG}.SNP_DAIL_SLNT
#                  : ${DB_AGG}.SNP_DAIL_SUBR_LOCN
#                  : ${DB_AGG}.DIM_DTAC_APP
#                  : ${DB_AGG}.CLSTR_MAST
#  --------------------------------------------------------------------
#  READY  TABLE    : ${DB_STAGE}.REWARD_COIN_ADJUST_TRANS
#       TO         
#  TARGET TABLE    : ${DB_OPR}.REWARD_COIN_ADJUST_TRANS
#  --------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#           DTPVTT     = ${DB_STAGE}
#           DTPVTO     = ${DB_ODS}
#           DTPVTA     = ${DB_AGG}
#           DTPVTT     = ${DB_TMP}
#           DTPVTB     = ${DB_BASE}
#           DTPVTC     = ${DB_COMMON}
#           DTPVTC     = ${DB_TRG}
#           DTPVTT_CI  = ${DB_STAGE_CI}
#           PDUVRCLT   = ${DB_CLT}
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Maytavee J.         2021-08-09      Initial Version for Support Denodo
########################################################################*/

CREATE LOCAL TEMP TABLE VOL_SNP_DAIL_SUBR_PROFL ON COMMIT PRESERVE ROWS AS
(
SELECT DT,
SUBR_ID ,
CURR_SBSCRPN_ID ,
CASE WHEN ACCT_TYPE_CD = 0 THEN 'Prepaid' ELSE 'Postpaid' END SUBSCRIBER_TYPE,
SIM_TYPE
FROM ${DB_AGG}.SNP_DAIL_SUBR_PROFL
WHERE DT = DATE'${DATE_DATE}'
GROUP BY 1,2,3,4,5
)SEGMENTED BY HASH(DT,SUBR_ID) ALL NODES ;


CREATE LOCAL TEMP TABLE VOL_DIM_SUBR_PROFL ON COMMIT PRESERVE ROWS AS
(
SELECT SUBR_ID ,
CURR_SBSCRPN_ID ,
CASE WHEN PREF_SMS_CNTC_LANG = 'T' THEN 'TH'
	WHEN PREF_SMS_CNTC_LANG = 'E' THEN 'EN'
	WHEN PREF_SMS_CNTC_LANG = '3' THEN 'MM'
	WHEN PREF_SMS_CNTC_LANG = '4' THEN 'CM'
	WHEN PREF_SMS_CNTC_LANG = '5' THEN 'CN'
	ELSE COALESCE(PREF_SMS_CNTC_LANG,'N/A') END AS PREF_SMS_CNTC_LANG
FROM ${DB_AGG}.DIM_SUBR_PROFL
--WHERE BUSINESS_DATE = DATE'${DATE_DATE}'
GROUP BY 1,2,3
)SEGMENTED BY HASH(SUBR_ID) ALL NODES ;






---------------------------------------------------------
---------------- DTAC_ADJUSTCOIN ------------------
---------------------------------------------------------

CREATE LOCAL TEMP TABLE VOL_DTAC_ADJUSTCOIN ON COMMIT PRESERVE ROWS AS
(
SELECT A.TIMESTAMP AS TIMESTAMP,
A.USERID,
A.DTACID,
CASE WHEN A.TELTYPE = 'T' THEN 'Postpaid' WHEN A.TELTYPE = 'P' THEN 'Prepaid' ELSE A.TELTYPE END AS TELTYPE ,
CASE WHEN A.Change:: INT > 0 THEN 'Add' ELSE 'Deduct' end AS ADJUST_TYPE ,
ABS(Change:: INT) AS COINS ,
A.REASON,
A.TYPE,
C.CUST_NUMB AS CUST_NUMB,
COALESCE(C.SUBR_NUMB,'N/A') AS SUBR_NUMB,
D.SUBR_ID AS SBSCRPN_ID,
COALESCE(D.SUBSCRIBER_TYPE,'N/A') AS SUBSCRIBER_TYPE,
COALESCE(D.SIM_TYPE,'N/A') AS SIM_TYPE,
CASE WHEN E.PREF_SMS_CNTC_LANG = 'T' THEN 'TH'
	WHEN E.PREF_SMS_CNTC_LANG = 'E' THEN 'EN'
	WHEN E.PREF_SMS_CNTC_LANG = '3' THEN 'MM'
	WHEN E.PREF_SMS_CNTC_LANG = '4' THEN 'CM'
	WHEN E.PREF_SMS_CNTC_LANG = '5' THEN 'CN'
	ELSE COALESCE(E.PREF_SMS_CNTC_LANG,'N/A') END AS PREFER_LANG	
FROM ${DB_ODS}.DWO_BZB_DTAC_ADJUSTCOIN A
LEFT JOIN ${DB_BASE}.DWR_MDD_DTAC_ID_DAILY_DATA C
ON A.DTACID = C.DTACID
LEFT JOIN VOL_SNP_DAIL_SUBR_PROFL D
ON C.SBSCRPN_ID = D.SUBR_ID 
LEFT JOIN VOL_DIM_SUBR_PROFL E
ON D.SUBR_ID = E.SUBR_ID 
WHERE A.FILE_DATE = DATE'${DATE_DATE}'
)SEGMENTED BY HASH(DTACID) ALL NODES ;




INSERT /*+ direct */ INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
TIMESTAMP,
USERID,
DTACID,
TELTYPE,
ADJUST_TYPE,
COINS,
REASON,
TYPE,
CUST_NUMB,
SUBR_NUMB,
SBSCRPN_ID,
SUBSCRIBER_TYPE,
SIM_TYPE,
PREFER_LANG,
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
SELECT TIMESTAMP,
USERID,
DTACID,
TELTYPE,
ADJUST_TYPE,
COINS,
REASON,
TYPE,
CUST_NUMB,
SUBR_NUMB,
SBSCRPN_ID,
SUBSCRIBER_TYPE,
SIM_TYPE,
PREFER_LANG,
CAST('${DATE_DATE}'||' 00:00:00' AS TIMESTAMP) 	AS REC_START_DT,
'9999-12-31 23:59:59'::timestamp as REC_END_DT,
'0' as REC_DELETED_FLAG,
'0' as CTL_ID,
'SUB_REWARD_COIN_ADJUST_TRANS' AS INS_PROC_NAME,
NULL AS INS_TXF_BATCHID,
NULL AS UPD_PROC_NAME,
NULL AS UPD_TXF_BATCHID,
'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM VOL_DTAC_ADJUSTCOIN ;

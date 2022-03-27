/*#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  SUB_AUTO_RETEN.sql
#  Team            :  BI
#
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.AUTO_RETEN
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
#  1.0        Kanokwan R.        22-01-2021       Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
/* -------------------------------------------------------------
 -- Check Validate
----------------------------------------------------------------*/
SELECT CASE WHEN NO_OF_DAY < 120 THEN THROW_ERROR('SNP_SBSCRPN_PRP_UPD as of '||'${DATE_DATE}'||'  not load') END
FROM
(
SELECT COUNT(DISTINCT FRST_USG_DT) AS NO_OF_DAY 
FROM ${DB_AGG}.SNP_SBSCRPN_PRP 
WHERE DAY_ID = '${DATE_DATE}'::DATE
LIMIT 1
) SNP_SBSCRPN_PRP ;


/* -------------------------------------------------------------
 --TEMPORARY TABLE => VOL_AUTO_RETEN
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE VOL_AUTO_RETEN ON COMMIT PRESERVE ROWS AS 
SELECT CAST('${DATE_DATE}' AS DATE) + 2 AS DAY_ID
      ,SBSCRPN.SBSCRPN_ID
      ,SBSCRPN.ACCT_ID
      ,SBSCRPN.PARTY_ID
      ,SBSCRPN.ACCS_METH_ID
      ,SBSCRPN.MSISDN
	  ,COALESCE(DATE'${DATE_DATE}' - CAST(SBSCRPN.FRST_USG_DT AS DATE) +3,0) AS AOU  --- Modify by : Q107739 Dr. Happy
      ,COALESCE(SBSCRPN.PREV_DTAC_SWON_DT,SBSCRPN.SWON_DT) AS SWON_DT
      ,SBSCRPN.SWON_RSN_CD
      ,SBSCRPN.SPCL_TYPE_CD
      ,CAST(CAST(SBSCRPN.SBSCRPN_IN_CE_DT AS TIMESTAMP) AS DATE ) - CAST('${DATE_DATE}' AS DATE )-1 AS CREDIT_EXPR
      ,SBSCRPN.SBSCRPN_IN_CE_DT
      ,SBSCRPN.CURR_PKG_CD
      ,ACCT.BAL_MAIN_AMT
      ,0 AS VC_AMT
      ,0 AS VC_CNT
      ,0 AS ARPU_7
      ,0 AS PRICE_SELL
      ,' ' AS TRMNT_TARG
      ,' ' AS TRMNT_RESP
      ,0 AS NO_OFSLNT_DAY
      ,ACCT.COMP_CD AS CO_TYPE_SRC_CD
      ,COALESCE(SBSCRPN.SMS_LANG_TYPE_CD,'T') AS SMS_LANG_TYPE_CD
	  
FROM ${DB_AGG}.SNP_SBSCRPN_PRP       AS SBSCRPN

INNER JOIN ${DB_AGG}.SNP_ACCOUNT_PRP AS ACCT
ON    SBSCRPN.DAY_ID  = ACCT.DAY_ID
AND   SBSCRPN.ACCT_ID = ACCT.ACCT_ID

WHERE SBSCRPN.DAY_ID  = '${DATE_DATE}'::DATE
AND   SBSCRPN.SBSCRPN_STAT_CD  IN ('A','S')
AND   COALESCE(SBSCRPN.BLCK_SMS,'N') <> 'Y'
;

/* -------------------------------------------------------------
 --Insert/Update => AUTO_RETEN
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(      DAY_ID
      ,SBSCRPN_ID
      ,ACCT_ID
      ,PARTY_ID
      ,ACCS_METH_ID
      ,MSISDN
      ,AOU
      ,SWON_DT
      ,SWON_RSN_CD
      ,SPCL_TYPE_CD
      ,CREDIT_EXPR
      ,SBSCRPN_IN_CE_DT
      ,CURR_PKG_CD
      ,BAL_MAIN_AMT
      ,VC_AMT
      ,VC_CNT
      ,ARPU_7
      ,PRICE_SELL
      ,TRMNT_TARG
      ,TRMNT_RESP
      ,NO_OFSLNT_DAY
	  ,EDW_ACCS_METH_ID
      ,CO_TYPE_SRC_CD
      ,SMS_LANG_TYPE_CD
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
SELECT AUTO_RETEN.DAY_ID	  		AS DAY_ID
      ,AUTO_RETEN.SBSCRPN_ID		AS SBSCRPN_ID
      ,AUTO_RETEN.ACCT_ID			AS ACCT_ID
      ,AUTO_RETEN.PARTY_ID			AS PARTY_ID
      ,AUTO_RETEN.ACCS_METH_ID		AS ACCS_METH_ID
      ,AUTO_RETEN.MSISDN			AS MSISDN
      ,AUTO_RETEN.AOU				AS AOU
      ,AUTO_RETEN.SWON_DT			AS SWON_DT
      ,AUTO_RETEN.SWON_RSN_CD		AS SWON_RSN_CD
      ,AUTO_RETEN.SPCL_TYPE_CD		AS SPCL_TYPE_CD
      ,AUTO_RETEN.CREDIT_EXPR	    AS CREDIT_EXPR
      ,AUTO_RETEN.SBSCRPN_IN_CE_DT	AS SBSCRPN_IN_CE_DT
      ,AUTO_RETEN.CURR_PKG_CD		AS CURR_PKG_CD
      ,AUTO_RETEN.BAL_MAIN_AMT		AS BAL_MAIN_AMT
      ,AUTO_RETEN.VC_AMT			AS VC_AMT
      ,AUTO_RETEN.VC_CNT			AS VC_CNT
      ,AUTO_RETEN.ARPU_7			AS ARPU_7
      ,AUTO_RETEN.PRICE_SELL		AS PRICE_SELL
      ,AUTO_RETEN.TRMNT_TARG		AS TRMNT_TARG
      ,AUTO_RETEN.TRMNT_RESP		AS TRMNT_RESP
      ,AUTO_RETEN.NO_OFSLNT_DAY		AS NO_OFSLNT_DAY
	  ,NULL AS EDW_ACCS_METH_ID
      ,AUTO_RETEN.CO_TYPE_SRC_CD	AS CO_TYPE_SRC_CD
      ,AUTO_RETEN.SMS_LANG_TYPE_CD	AS SMS_LANG_TYPE_CD
      ,CAST('${DATE_DATE}'||' '||'00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
      ,'9999-12-31 23:59:59' AS REC_END_DT
      ,0    AS REC_DELETED_FLAG
      ,0    AS CTL_ID
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	  
FROM  VOL_AUTO_RETEN AUTO_RETEN
;
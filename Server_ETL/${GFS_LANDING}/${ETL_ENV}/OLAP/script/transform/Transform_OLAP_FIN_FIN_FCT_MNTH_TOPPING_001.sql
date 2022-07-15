/* #######################################################################
#  Script        :  Transform_OLAP_FIN_FIN_FCT_MNTH_TOPPING_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  FIN_FCT_MNTH_TOPPING
#  Team          :  BI
#  Developer     :  Kanokwan R.
#  SA            :  
#  Description   :  Daily Subscription (Topping)
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to Vertica for Preparing T3
#  Target Table  :  DTPVTA.FCT_MNTH_TOPPING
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
#  1.0       Kanokwan R.        2021-01-04         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
     MNTH_ID
	,SUBR_ID
    ,SBSCRPN_ID
    ,ACCT_TYPE
    ,ACCT_ID
    ,MSISDN
    ,ACCT_CLASS_CD
    ,AOU_GRP
    ,SIM_TYPE
    ,PROVNC_CD
    ,AMPHUR_CD
    ,TMBN_CD
    ,PROD_ID
    ,PKG_CD
    ,PKG_SNRO_ID
    ,PKG_NM
    ,PKG_GRP
    ,VALIDITY
    ,SERV_TYPE
    ,FEE_RATE
    ,OFFER_CLASS_NM
    ,TOPPING_BY
    ,CHNL_GRP
    ,CHNL_CAT
    ,CHNL_TYPE
    ,CHNL_SYSTEM
    ,PRTNR_CD
    ,PRTNR_CHNL
    ,SALE_TYPE
    ,PERSONALIZE_FLG
    ,PERSONALIZE_CHNL
    ,USER_CHNL
    ,USER_CHNL_TYPE
    ,MDD_APP_ID
    ,CO_PARTY_ID
    ,AGENT_BRANCH_CD
    ,AGENT_BRANCH_NM_EN
    ,AGENT_BRANCH_NM_TH
    ,AGENT_REGION_CD
    ,AGENT_REGION_NM
    ,AGENT_PROVNC_CD
    ,AGENT_PROVNC_NM_EN
    ,AGENT_PROVNC_NM_TH
    ,M2M_FLAG
    ,NO_TXN
    ,REVN_AMT
    ,VAT_AMT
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
SELECT CAST('${MONTH_ID}' AS INTEGER) AS MNTH_ID
      ,SUBR_ID
      ,SBSCRPN_ID
      ,ACCT_TYPE
      ,ACCT_ID
      ,MSISDN
      ,ACCT_CLASS_CD
      ,AOU_GRP
      ,SIM_TYPE
      ,PROVNC_CD
      ,AMPHUR_CD
      ,TMBN_CD
      ,PROD_ID
      ,PKG_CD
      ,PKG_SNRO_ID
      ,PKG_NM
      ,PKG_GRP
      ,VALIDITY
      ,SERV_TYPE
      ,FEE_RATE
      ,OFFER_CLASS_NM
      ,TOPPING_BY
      ,CHNL_GRP
      ,CHNL_CAT
      ,CHNL_TYPE
      ,CHNL_SYSTEM
      ,PRTNR_CD
      ,PRTNR_CHNL
      ,SALE_TYPE
      ,PERSONALIZE_FLG
      ,PERSONALIZE_CHNL
      ,USER_CHNL
      ,USER_CHNL_TYPE
      ,MDD_APP_ID
      ,CO_PARTY_ID
      ,AGENT_BRANCH_CD
      ,AGENT_BRANCH_NM_EN
      ,AGENT_BRANCH_NM_TH
      ,AGENT_REGION_CD
      ,AGENT_REGION_NM
      ,AGENT_PROVNC_CD
      ,AGENT_PROVNC_NM_EN
      ,AGENT_PROVNC_NM_TH
      ,M2M_FLAG
      ,NO_TXN
      ,REVN_AMT
      ,VAT_AMT
      ,'${DATE_DATE} 00:00:00' AS REC_START_DT
      ,'9999-12-31 23:59:59' AS REC_END_DT
      ,0 AS REC_DELETED_FLAG
      ,NULL AS CTL_ID
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
      ,DATE '${DATE_DATE}' AS BUSINESS_DATE
	
FROM ${DB_AGG}.FCT_DAIL_TOPPING
WHERE DT BETWEEN DATE '${MONTH_FDATE}' AND DATE '${MONTH_LDATE}'
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32,33,34,35,36,37,38,39,40,41,42,43,44,45,46,47;


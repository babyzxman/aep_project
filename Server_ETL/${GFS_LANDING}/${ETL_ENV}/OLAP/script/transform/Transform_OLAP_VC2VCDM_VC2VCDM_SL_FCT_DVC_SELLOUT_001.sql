/*#######################################################################
#  Script          :  Transform_OLAP_VC2VCDM_DG_FCT_MAU_ALL_CHNL_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VC2VCDM_DG_FCT_MAU_ALL_CHNL
#  Team            :  BI
#  Developer       :  Ratthanan B.
#  SA              :
#  Description     :  Postpaid Revenue -1
#  --------------------------------------------------------------------
#  Purpose         :  Daily Load for Postpaid Revenue -1
#  Target Table    :  EDMTMP.VC2VCDM_DG_FCT_MAU_ALL_CHNL
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#
#  Source Tables
#  1. EDMACS.SL_FCT_DVC_SELLOUT
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0		Suebsakul A.           2025-01-27	   INITIAL VERSION
#  ---------------------------------------------------------------------
########################################################################*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} /* EDMTMP.VC2VCDM_SL_FCT_DVC_SELLOUT */
(
	    MTH_ID,
    DOCUMENT_DT,
    TRN_TYPE,
    CHNL_SUB_TYPE_DESC,
    CHNL_GRP,
    CMPGN_NM,
    STORE_NM,
    BRAND,
    MODEL_DESC,
    PROD_CD,
    PROD_NM,
    ACCT_ID,
    ACCT_CLASS_NM,
    ACCT_CLASS_CD,
    MSISDN,
    IMEI_NBR,
    SWON_DT,
    SWON_RSN_CD,
    SWON_RSN_GRP,
    SWON_RSN_TYPE,
    SWON_RSN_ANALYSIS,
    CUST_TYPE,
    PREV_PKG_TYPE_NM,
    PREV_MAIN_PKG_NM,
    PREV_MAIN_PKG_FEE,
    CUR_PKG_TYPE_NM,
    CUR_MAIN_PKG_NM,
    CUR_MAIN_PKG_FEE,
    NO_OF_DVC,
    RRP_PRICE_INCL_VAT,
    DISC_AMT_INCL_VAT,
    CUST_PRICE_INCL_VAT,
    DLR_PRICE_INCL_VAT,
    COST_INCL_VAT,
    INV_NO,
    SUBSCRIPTION_ID,
    SUBS_ID,
    IMEI_RNG,
    DVC_5G_FLAG,
    DVC_GRP,
    DVC_INSTALLMENT_FLAG,
    DVC_DEPOSIT_FLAG,
    DVC_PRESALE_FLAG,
    DVC_BNDL_PKG_CD,
    DVC_BNDL_PKG_NM,
    DVC_BNDL_PKG_START_DT,
    DVC_BNDL_PKG_END_DT,
    MNTH_CONTRACT,
    DTAC_REWARD_SEG,
    ADV_PKG_NM,
    ADV_PKG_FEE,
    STORE_ID,
    STORE_PROVINCE_TH,
    STORE_AMPHUR_TH,
    STORE_TUMBON_TH,
    STORE_REGION,
    NET_UPSELL_AMT,
    RRP_PRICE_EXC_VAT,
    DISC_AMT_EXC_VAT,
    CUST_PRICE_EXC_VAT,
    DLR_PRICE_EXCL_VAT,
    COST_EXCL_VAT,
    DVC_PRICE_INCL_VAT,
    DVC_PRICE_EXCL_VAT,
    SRC,
    BUSINESS_DATE,
    PROCESS_NAME,
    DW_LAST_UPDATE_TIME 
)
SELECT
	    MTH_ID,
    DOCUMENT_DT,
    TRN_TYPE,
    CHNL_SUB_TYPE_DESC,
    CHNL_GRP,
    CMPGN_NM,
    STORE_NM,
    BRAND,
    MODEL_DESC,
    PROD_CD,
    PROD_NM,
    ACCT_ID,
    ACCT_CLASS_NM,
    ACCT_CLASS_CD,
    MSISDN,
    IMEI_NBR,
    SWON_DT,
    SWON_RSN_CD,
    SWON_RSN_GRP,
    SWON_RSN_TYPE,
    SWON_RSN_ANALYSIS,
    CUST_TYPE,
    PREV_PKG_TYPE_NM,
    PREV_MAIN_PKG_NM,
    PREV_MAIN_PKG_FEE,
    CUR_PKG_TYPE_NM,
    CUR_MAIN_PKG_NM,
    CUR_MAIN_PKG_FEE,
    NO_OF_DVC,
    RRP_PRICE_INCL_VAT,
    DISC_AMT_INCL_VAT,
    CUST_PRICE_INCL_VAT,
    DLR_PRICE_INCL_VAT,
    COST_INCL_VAT,
    INV_NO,
    SUBSCRIPTION_ID,
    SUBS_ID,
    IMEI_RNG,
    DVC_5G_FLAG,
    DVC_GRP,
    DVC_INSTALLMENT_FLAG,
    DVC_DEPOSIT_FLAG,
    DVC_PRESALE_FLAG,
    DVC_BNDL_PKG_CD,
    DVC_BNDL_PKG_NM,
    DVC_BNDL_PKG_START_DT,
    DVC_BNDL_PKG_END_DT,
    MNTH_CONTRACT,
    DTAC_REWARD_SEG,
    ADV_PKG_NM,
    ADV_PKG_FEE,
    STORE_ID,
    STORE_PROVINCE_TH,
    STORE_AMPHUR_TH,
    STORE_TUMBON_TH,
    STORE_REGION,
    NET_UPSELL_AMT,
    RRP_PRICE_EXC_VAT,
    DISC_AMT_EXC_VAT,
    CUST_PRICE_EXC_VAT,
    DLR_PRICE_EXCL_VAT,
    COST_EXCL_VAT,
    DVC_PRICE_INCL_VAT,
    DVC_PRICE_EXCL_VAT,
    SRC,
    BUSINESS_DATE,
    PROCESS_NAME,
    DW_LAST_UPDATE_TIME 
FROM
	EDWOACSDEV.DTN_SL_FCT_DVC_SELLOUT
WHERE BUSINESS_DATE = '${DATE_DATE}'::date;

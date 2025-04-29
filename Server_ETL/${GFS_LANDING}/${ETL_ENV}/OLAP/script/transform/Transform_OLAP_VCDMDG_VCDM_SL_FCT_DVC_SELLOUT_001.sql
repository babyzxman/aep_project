/* #######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_SL_FCT_DVC_SELLOUT.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_SL_FCT_DVC_SELLOUT
#  Developer       :  KasemV
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDWACS.SL_FCT_DVC_SELLOUT
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDWACS
#      ${DB_COMMON}   =  EDWACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Suebsakul          2025-03-18      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/   
 --STEP 1 DELETE BEFORE INSERT DATA TO TABLE--
SELECT DROP_PARTITIONS ('${DB_TRG}.SL_FCT_DVC_SELLOUT','${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE);

 --STEP 2 DELETE BEFORE INSERT DATA TO TABLE--
INSERT INTO ${DB_TRG}.SL_FCT_DVC_SELLOUT 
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
    BUSINESS_DATE as VC_DATA_DT,
    CURRENT_TIMESTAMP as VC_LOAD_DT 
FROM
        EDWOACSDEV.DTN_SL_FCT_DVC_SELLOUT
WHERE BUSINESS_DATE = '${DATE_DATE}'::date;

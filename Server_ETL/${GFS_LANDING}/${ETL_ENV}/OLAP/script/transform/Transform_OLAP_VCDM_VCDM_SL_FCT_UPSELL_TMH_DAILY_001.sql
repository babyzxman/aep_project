/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_SL_FCT_UPSELL_TMH_DAILY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_SL_FCT_UPSELL_TMH_DAILY
#  Developer       :  Sasipin S.
#  --------------------------------------------------------------------
#  Purpose         : SQL Script to load T3
#  Target Table    : EDMACS.SL_FCT_UPSELL_TMH
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDMACS
#      ${DB_COMMON}   =  EDMACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Sasipin S.            2024-11-18      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/   

--STEP 1 TRUNCATE BEFORE INSERT DATA TO TABLE--
DELETE FROM EDMACS.SL_FCT_UPSELL_TMH;

--STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDMACS.SL_FCT_UPSELL_TMH
(
     ORDER_NBR
    ,CUR_PROMO_EFF_NBR
    ,PREV_PROMO_EFF_NBR
    ,BSNS_INTRACN_KEY
    ,ORDER_DT
    ,COMPLETE_DT
    ,CUST_ORDER_INTRACN_KEY
    ,PCHSE_ORDER_NBR
    ,ORDER_TYPE
    ,ORDER_DESC
    ,CLM_CMPGN_CD
    ,CLM_TRAN_ID
    ,CMPGN_CHNL
    ,CLM_CD
    ,SL_CMPGN_NM
    ,SL_CMPGN_DESC
    ,LEAD_SL_ID
    ,PROD_KEY
    ,REF_PROD_NBR
    ,PROD_LINE
    ,PROD_CTGRY
    ,RESOURCE_NBR
    ,PREV_PROMO
    ,PREV_PROMO_DESC
    ,PREV_PROMO_EFF_DT
    ,PREV_DISC
    ,PREV_PCT_DISC
    ,PREV_BAHT_DISC
    ,PREV_PKG_PRICE
    ,PREV_REV_SHRE_PRICE
    ,CUR_PROMO
    ,CUR_PROMO_DESC
    ,CUR_PROMO_EFF_DT
    ,CUR_DISC
    ,CUR_PCT_DISC
    ,CUR_BAHT_DISC
    ,CUR_PKG_PRICE
    ,CUR_REV_SHRE_PRICE
    ,RC_DIFF
    ,INSTALL_DT
    ,CUR_PROMO_AGING
    ,DT_DIFF
    ,DWH_PROD_STAT_DESC
    ,DWH_PROD_CCAATT_CD
    ,DLR_PARTNER_CD
    ,DLR_PARTNER_NM
    ,DLR_PARTNER_TYPE
    ,DLR_TDS_CHNL
    ,DLR_TDS_SUB_CHNL
    ,DLR_OUTLET_CD
    ,DLR_OUTLET_NM
    ,SL_PARTNER_CD
    ,SL_PARTNER_NM
    ,SL_PARTNER_TYPE
    ,SL_TDS_CHNL
    ,SL_TDS_SUB_CHNL
    ,SL_OUTLET_CD
    ,SL_OUTLET_NM
    ,TDS_PRVNC_KEY
    ,TDS_PRVNC
    ,TDS_CLUSTER
    ,TDS_SUB_CLUSTER
    ,PRVNC_NM
    ,REGION_NM
    ,TDS_GMD
    ,HOP_HINT
    ,CVG_FLAG
    ,TOL_MKTG_CD
    ,TMH_SHRE_PRICE
    ,HD_LOADDATE 
    ,SOURCE 
    ,PAR_KEY 
    ,VC_PAR_KEY 
    ,VC_SYN_DATE 
)
SELECT  
     ORDER_NBR
    ,CUR_PROMO_EFF_NBR
    ,PREV_PROMO_EFF_NBR
    ,BSNS_INTRACN_KEY
    ,ORDER_DT
    ,COMPLETE_DT
    ,CUST_ORDER_INTRACN_KEY
    ,PCHSE_ORDER_NBR
    ,ORDER_TYPE
    ,ORDER_DESC
    ,CLM_CMPGN_CD
    ,CLM_TRAN_ID
    ,CMPGN_CHNL
    ,CLM_CD
    ,SL_CMPGN_NM
    ,SL_CMPGN_DESC
    ,LEAD_SL_ID
    ,PROD_KEY
    ,REF_PROD_NBR
    ,PROD_LINE
    ,PROD_CTGRY
    ,RESOURCE_NBR
    ,PREV_PROMO
    ,PREV_PROMO_DESC
    ,PREV_PROMO_EFF_DT
    ,PREV_DISC
    ,PREV_PCT_DISC
    ,PREV_BAHT_DISC
    ,PREV_PKG_PRICE
    ,PREV_REV_SHRE_PRICE
    ,CUR_PROMO
    ,CUR_PROMO_DESC
    ,CUR_PROMO_EFF_DT
    ,CUR_DISC
    ,CUR_PCT_DISC
    ,CUR_BAHT_DISC
    ,CUR_PKG_PRICE
    ,CUR_REV_SHRE_PRICE
    ,RC_DIFF
    ,INSTALL_DT
    ,CUR_PROMO_AGING
    ,DT_DIFF
    ,DWH_PROD_STAT_DESC
    ,DWH_PROD_CCAATT_CD
    ,DLR_PARTNER_CD
    ,DLR_PARTNER_NM
    ,DLR_PARTNER_TYPE
    ,DLR_TDS_CHNL
    ,DLR_TDS_SUB_CHNL
    ,DLR_OUTLET_CD
    ,DLR_OUTLET_NM
    ,SL_PARTNER_CD
    ,SL_PARTNER_NM
    ,SL_PARTNER_TYPE
    ,SL_TDS_CHNL
    ,SL_TDS_SUB_CHNL
    ,SL_OUTLET_CD
    ,SL_OUTLET_NM
    ,TDS_PRVNC_KEY
    ,TDS_PRVNC
    ,TDS_CLUSTER
    ,TDS_SUB_CLUSTER
    ,PRVNC_NM
    ,REGION_NM
    ,TDS_GMD
    ,HOP_HINT
    ,CVG_FLAG
    ,TOL_MKTG_CD
    ,TMH_SHRE_PRICE
    ,HD_LOADDATE 
    ,'TRUE' AS SOURCE
    ,PAR_KEY
    ,'${DATE_DATE}'::DATE AS VC_PAR_KEY
    ,CURRENT_TIMESTAMP AS VC_SYN_DATE 
FROM EDWOACS.TRU_SL_FCT_UPSELL_TMH
WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE;







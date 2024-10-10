/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_SL_FCT_TELE_SL_BOOST_ACTIVITY_DAILY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_SL_FCT_TELE_SL_BOOST_ACTIVITY_DAILY
#  Developer       :  Sasipin S.
#  --------------------------------------------------------------------
#  Purpose         : SQL Script to load T3
#  Target Table    : EDWACS.SL_FCT_TELE_SL_BOOST_ACTIVITY
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDWACS
#      ${DB_COMMON}   =  EDWACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
(
#  ---------------------------------------------------------------------
#  1.0       Sasipin S.            2024-09-24      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/   

--STEP 1 TRUNCATE BEFORE INSERT DATA TO TABLE--
DELETE FROM EDWACS.SL_FCT_TELE_SL_BOOST_ACTIVITY;

--STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDWACS.SL_FCT_TELE_SL_BOOST_ACTIVITY
(
    src 
    ,clm_trn_id 
    ,pchse_order_nbr 
    ,trn_dt 
    ,actvtn_order_nbr 
    ,resource_nbr 
    ,ref_prod_id 
    ,prod_ctgry 
    ,item_stat 
    ,ref_offer_id 
    ,material_cd 
    ,material_desc 
    ,ref_ccbs_proposition 
    ,actv_prod_type 
    ,actv_sub double, 
    ,actv_rev double, 
    ,HD_LOADDATE 
    ,SOURCE 
    ,PAR_KEY 
    ,VC_PAR_KEY 
    ,VC_SYN_DATE 
)
SELECT    
    src 
    ,clm_trn_id 
    ,pchse_order_nbr 
    ,trn_dt 
    ,actvtn_order_nbr 
    ,resource_nbr 
    ,ref_prod_id 
    ,prod_ctgry 
    ,item_stat 
    ,ref_offer_id 
    ,material_cd 
    ,material_desc 
    ,ref_ccbs_proposition 
    ,actv_prod_type 
    ,actv_sub double, 
    ,actv_rev double, 
    ,HD_LOADDATE 
    ,'TRUE' AS SOURCE
    ,PAR_KEY
    ,'${DATE_DATE}'::DATE AS VC_PAR_KEY
    ,CURRENT_TIMESTAMP AS VC_SYN_DATE 
FROM EDWOACS.TRU_SL_FCT_TELE_SL_BOOST_ACTIVITY
WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE;







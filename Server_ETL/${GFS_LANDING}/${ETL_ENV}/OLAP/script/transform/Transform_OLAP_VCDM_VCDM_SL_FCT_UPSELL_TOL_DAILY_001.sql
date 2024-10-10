/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_SL_FCT_UPSELL_TOL_DAILY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_SL_FCT_UPSELL_TOL_DAILY
#  Developer       :  Sasipin S.
#  --------------------------------------------------------------------
#  Purpose         : SQL Script to load T3
#  Target Table    : EDWACS.SL_FCT_UPSELL_TOL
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
DELETE FROM EDWACS.SL_FCT_UPSELL_TOL;

--STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDWACS.SL_FCT_UPSELL_TOL
(
    order_nbr ,cur_promo_eff_nbr ,prev_promo_eff_nbr ,order_dt ,complete_dt ,bsns_intracn_key 
    ,bsns_intracn_item_key ,intracn_stat  ,pchse_order_nbr ,order_desc ,order_ctgry ,dlr_cd 
    ,sl_cd ,tol_tech ,ref_cvg_cd ,ref_bundle_id ,cust_typ ,prod_key double ,actv_cd ,actv_desc 
    ,ref_prod_nbr ,prev_promo ,prev_promo_eff_dt ,prev_disc ,prev_pct_disc double 
    ,prev_baht_disc double ,prev_pkg_price double ,prev_rev_shre_price double ,cur_promo 
    ,cur_promo_eff_dt ,cur_disc ,cur_pct_disc double ,cur_baht_disc double 
    ,cur_pkg_price double ,cur_rev_shre_price double ,rc_diff double ,install_dt 
    ,cur_promo_aging ,dt_diff ,dwh_prod_stat_desc ,dwh_prod_ccaatt_cd ,dlr_partner_cd 
    ,dlr_partner_nm ,dlr_partner_type ,dlr_tds_chnl ,dlr_tds_sub_chnl ,dlr_outlet_cd 
    ,dlr_outlet_nm ,sl_partner_cd ,sl_partner_nm ,sl_partner_type ,sl_tds_chnl 
    ,sl_tds_sub_chnl ,sl_outlet_cd ,sl_outlet_nm ,tds_prvnc_key ,tds_prvnc ,tds_cluster 
    ,tds_sub_cluster ,prvnc_nm ,region_nm ,tds_gmd ,hop_hint ,smui_pchse_ordr_nbr 
    ,smui_ref_sl_cd ,clm_tran_id ,clm_cmpgn_cd ,sl_cmpgn_nm ,sl_cmpgn_desc ,lead_sl_id 
    ,hd_loaddate ,SOURCE ,PAR_KEY ,VC_PAR_KEY ,VC_SYN_DATE 
)
SELECT    
    order_nbr ,cur_promo_eff_nbr ,prev_promo_eff_nbr ,order_dt ,complete_dt ,bsns_intracn_key 
    ,bsns_intracn_item_key ,intracn_stat  ,pchse_order_nbr ,order_desc ,order_ctgry ,dlr_cd 
    ,sl_cd ,tol_tech ,ref_cvg_cd ,ref_bundle_id ,cust_typ ,prod_key double ,actv_cd ,actv_desc 
    ,ref_prod_nbr ,prev_promo ,prev_promo_eff_dt ,prev_disc ,prev_pct_disc double 
    ,prev_baht_disc double ,prev_pkg_price double ,prev_rev_shre_price double ,cur_promo 
    ,cur_promo_eff_dt ,cur_disc ,cur_pct_disc double ,cur_baht_disc double 
    ,cur_pkg_price double ,cur_rev_shre_price double ,rc_diff double ,install_dt 
    ,cur_promo_aging ,dt_diff ,dwh_prod_stat_desc ,dwh_prod_ccaatt_cd ,dlr_partner_cd 
    ,dlr_partner_nm ,dlr_partner_type ,dlr_tds_chnl ,dlr_tds_sub_chnl ,dlr_outlet_cd 
    ,dlr_outlet_nm ,sl_partner_cd ,sl_partner_nm ,sl_partner_type ,sl_tds_chnl 
    ,sl_tds_sub_chnl ,sl_outlet_cd ,sl_outlet_nm ,tds_prvnc_key ,tds_prvnc ,tds_cluster 
    ,tds_sub_cluster ,prvnc_nm ,region_nm ,tds_gmd ,hop_hint ,smui_pchse_ordr_nbr 
    ,smui_ref_sl_cd ,clm_tran_id ,clm_cmpgn_cd ,sl_cmpgn_nm ,sl_cmpgn_desc ,lead_sl_id 
    ,hd_loaddate 
    ,'TRUE' AS SOURCE
    ,PAR_KEY
    ,'${DATE_DATE}'::DATE AS VC_PAR_KEY
    ,CURRENT_TIMESTAMP AS VC_SYN_DATE 
FROM EDWOACS.TRU_SL_FCT_UPSELL_TOL
WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE;







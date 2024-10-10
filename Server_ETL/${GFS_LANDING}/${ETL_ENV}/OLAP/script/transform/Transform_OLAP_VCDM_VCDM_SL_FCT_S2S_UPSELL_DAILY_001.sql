/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_SL_FCT_S2S_UPSELL_DAILY_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_SL_FCT_S2S_UPSELL_DAILY
#  Developer       :  Sasipin S.
#  --------------------------------------------------------------------
#  Purpose         : SQL Script to load T3
#  Target Table    : EDWACS.SL_FCT_S2S_UPSELL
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
DELETE FROM EDWACS.SL_FCT_S2S_UPSELL;

--STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDWACS.SL_FCT_S2S_UPSELL
(
    src
    ,as_of_mth
    ,sr_nbr
    ,sr_area
    ,sr_sub_area
    ,prod_ctgry
    ,prod_type
    ,solution_nm
    ,activity_open_dt_tm 
    ,activity_close_dt_tm 
    ,own_division
    ,creator_division
    ,asset_nbr
    ,text_desc 
    ,sr_stat_id
    ,disc_rsn
    ,sub_disc_rsn
    ,created_dt 
    ,last_upd_dt 
    ,creator_id  
    ,creator_first_nm  
    ,creator_last_nm  
    ,own_id  
    ,own_first_nm  
    ,own_last_nm  
    ,committed_dt 
    ,activity_rsn
    ,acct_nm  
    ,acct_nbr
    ,activity_open_dt  
    ,resource_nbr  
    ,fcr_flag  
    ,summary_msg 
    ,idnt_nbr  
    ,contact_idnt_nbr  
    ,cvg_flag  
    ,sub_connect  
    ,exist_port_profile  
    ,agent_emp_id  
    ,agent_first_nm  
    ,agent_last_nm  
    ,agent_level  
    ,sup_emp_id  
    ,sup_nm  
    ,manager_emp_id  
    ,manager_nm  
    ,admin_emp_id  
    ,admin_nm  
    ,site_nm  
    ,section_nm  
    ,sub_section_nm  
    ,department_grp  
    ,department_nm  
    ,exist_port_profile  
    ,up_sell_ind  
    ,agent_type  
    ,tmh_asset_nbr  
    ,tol_asset_nbr  
    ,tvs_asset_nbr  
    ,fl_asset_nbr  
    ,flp_asset_nbr  
    ,tmh_acct_nbr  
    ,tol_acct_nbr  
    ,tvs_acct_nbr  
    ,fl_acct_nbr  
    ,flp_acct_nbr  
    ,sr_first 
    ,activity_chnl
    ,rev_amt 
    ,hd_loaddate 
    ,SOURCE
    ,PAR_KEY 
    ,VC_PAR_KEY 
    ,VC_SYN_DATE 
)
SELECT    
    src
    ,as_of_mth
    ,sr_nbr
    ,sr_area
    ,sr_sub_area
    ,prod_ctgry
    ,prod_type
    ,solution_nm
    ,activity_open_dt_tm 
    ,activity_close_dt_tm 
    ,own_division
    ,creator_division
    ,asset_nbr
    ,text_desc 
    ,sr_stat_id
    ,disc_rsn
    ,sub_disc_rsn
    ,created_dt 
    ,last_upd_dt 
    ,creator_id  
    ,creator_first_nm  
    ,creator_last_nm  
    ,own_id  
    ,own_first_nm  
    ,own_last_nm  
    ,committed_dt 
    ,activity_rsn
    ,acct_nm  
    ,acct_nbr
    ,activity_open_dt  
    ,resource_nbr  
    ,fcr_flag  
    ,summary_msg 
    ,idnt_nbr  
    ,contact_idnt_nbr  
    ,cvg_flag  
    ,sub_connect  
    ,exist_port_profile  
    ,agent_emp_id  
    ,agent_first_nm  
    ,agent_last_nm  
    ,agent_level  
    ,sup_emp_id  
    ,sup_nm  
    ,manager_emp_id  
    ,manager_nm  
    ,admin_emp_id  
    ,admin_nm  
    ,site_nm  
    ,section_nm  
    ,sub_section_nm  
    ,department_grp  
    ,department_nm  
    ,exist_port_profile  
    ,up_sell_ind  
    ,agent_type  
    ,tmh_asset_nbr  
    ,tol_asset_nbr  
    ,tvs_asset_nbr  
    ,fl_asset_nbr  
    ,flp_asset_nbr  
    ,tmh_acct_nbr  
    ,tol_acct_nbr  
    ,tvs_acct_nbr  
    ,fl_acct_nbr  
    ,flp_acct_nbr  
    ,sr_first 
    ,activity_chnl
    ,rev_amt 
    ,hd_loaddate 
    ,'TRUE' AS SOURCE
    ,PAR_KEY
    ,'${DATE_DATE}'::DATE AS VC_PAR_KEY
    ,CURRENT_TIMESTAMP AS VC_SYN_DATE 
FROM EDWOACS.TRU_SL_FCT_S2S_UPSELL
WHERE VC_PAR_KEY = '${DATE_DATE}'::DATE;







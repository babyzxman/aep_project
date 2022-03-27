/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_USG_A_USAGE_DAILY_002.sql
#  Project              :  DTAC - AEP
#  Process name         :  IUSAGE_USG_A_USAGE_DAILY
#  Team                 :  BI
#  Developer        	:  Thanyalak S.
#  SA                   :  Ugrite Hita
#  Description       	:  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose             	:  SQL Script to load T3
#  Target Table     	:  DTPHTC.USG_A_USAGE_DAILY
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  IMPALA
#      ${DB_STAGE}    =  DTPHTT
#      ${DB_ODS}      =  DTPHTO
#      ${DB_AGG}      =  DTPHTA
#      ${DB_TRG}      =  DTPHTC
#      ${DB_COMMON}   =  DTPHTC
#      ${DB_BASE}     =  DTPHTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0     Gun T.            2021-02-15         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
-- 
-- ##############################################################################
-- #                           TEMP FOR TRANSFER TO VERTICA
-- ##############################################################################
DROP TABLE IF EXISTS ${DB_STAGE}.USG_A_USAGE_DAILY_2VC_TMP;

CREATE TABLE ${DB_STAGE}.USG_A_USAGE_DAILY_2VC_TMP 
(
     call_srvc_type_cd              varchar(50)  
    ,usg_srvc_prod_nm               varchar(200) 
    ,call_type_cat                  varchar(200) 
    ,call_type_grp                  varchar(200) 
    ,call_type_sub_grp              varchar(200) 
    ,data_chrg_meth                 varchar(200) 
    ,ntwrk_acty_rerated_ind         int          
    ,chrgd_sbscrpn_id               decimal(38,4)
    ,chrgd_accs_meth_id             varchar(50)  
    ,ntwk_acty_dirctn_cd            varchar(50)  
    ,ntwk_acty_dirctn_dsc           varchar(100) 
    ,ntwk_acty_path_type_cd         int          
    ,ntwk_acty_path_type_dsc        varchar(100) 
    ,pre_pst_now_pmt_cd             varchar(50)  
    ,wrls_rmr_type_cd               varchar(50)  
    ,wrls_rmr_type_dsc              varchar(100) 
    ,origng_cell_site_id            varchar(50)  
    ,prim_offer_id                  varchar(50)  
    ,prim_prod_id                   varchar(50)  
    ,chrgd_acct_id                  varchar(50)  
    ,bll_cycl_id                    varchar(50)  
    ,chrg_party_ind                 varchar(50)  
    ,origng_roamg_ntwk_opr_id       decimal(38,4)
    ,rmng_optr_id                   decimal(38,4)
    ,rmng_cntry_cd                  int          
    ,rmng_cntry_nm                  varchar(100) 
    ,calld_from_roamg_cntry_id      varchar(100) 
    ,calld_from_roamg_cntry_nm      varchar(100) 
    ,call_type_cd                   int          
    ,ncall                          decimal(38,4)
    ,dur_meas                       decimal(38,4)
    ,dur_uom_cd                     varchar(50)  
    ,chrg_dur_meas                  decimal(38,4)
    ,chrg_dur_uom_cd                varchar(50)  
    ,ntwk_acty_chrg_debt_amt        decimal(38,4)
    ,ntwk_acty_chrg_amt_main        decimal(38,4)
    ,ntwk_acty_chrg_amt_bonus       decimal(38,4)
    ,ntwk_acty_chrg_amt_all_bonus   decimal(38,4)
    ,ntwk_acty_chrg_amt_bonus_happy decimal(38,4)
    ,ntwk_acty_chrg_amt_other       decimal(38,4)
    ,ntwk_acty_chrg_amt_loan        decimal(38,4)
    ,ntwk_acty_ttl_disc_amt         decimal(38,4)
    ,calld_to_roamg_cntry_id        varchar(100) 
    ,calld_to_roamg_cntry_nm        varchar(100) 
    ,trmng_roamg_ntwk_opr_id        decimal(38,4)
    ,atx_prod_id                    varchar(100) 
    ,prim_defnd_val_id              varchar(100) 
    ,usg_srvc_prod_id               varchar(50)  
    ,idd_prefix                     varchar(50)  
    ,ntwk_acty_chrg_amt             decimal(38,4)
    ,comp_cd                        varchar(50)  
    ,execution_id                   decimal(38,4)
    ,apn_id_val                     varchar(100) 
    ,contnt_app_cd                  varchar(100) 
    ,rat_type_cd                    int          
    ,rat_type_dsc                   varchar(100) 
    ,ttl_data_vol_num               decimal(38,4)
    ,ttl_data_vol_num_uom_cd        varchar(50)  
    ,contnt_item_prod_id            varchar(100) 
    ,cntnt_pymnt_ind                int          
    ,srvc_type_cd                   varchar(50)  
    ,artm_type                      int          
    ,chrg_byte_other                decimal(38,4)
    ,chrg_byte                      decimal(38,4)
    ,chrg_time_other                decimal(38,4)
    ,chrg_time                      decimal(38,4)
    ,usg_type_cd                    varchar(50)  
    ,process_name                   varchar(100) 
    ,data_dt                        varchar(10)  
    ,ntwk_acty_start_dt             varchar(50)  
    ,call_nation                    varchar(200) 
    ,data_connectivity              varchar(200) 
    ,origng_hm_ntwk_opr_id          varchar(50)  
    ,trmng_hm_ntwk_opr_id           varchar(50)  
-- 15-Feb-21 : Add adjust flag.
    ,adjustment_flag                int
    ,primary_acct_id                decimal(38,4) -- add new
    ,ntwk_acty_roamg_prtnr_chrg_amt decimal(38,4) -- add new
);

REFRESH ${DB_STAGE}.USG_A_USAGE_DAILY_2VC_TMP;

--PREPAID
INSERT INTO ${DB_STAGE}.USG_A_USAGE_DAILY_2VC_TMP
SELECT
    cast(call_srvc_type_cd                    as varchar(50)  ) as call_srvc_type_cd
   ,cast(usg_srvc_prod_nm                     as varchar(200) ) as usg_srvc_prod_nm
   ,cast(call_type_cat                        as varchar(200) ) as call_type_cat
   ,cast(call_type_grp                        as varchar(200) ) as call_type_grp
   ,cast(call_type_sub_grp                    as varchar(200) ) as call_type_sub_grp
   ,cast(data_chrg_meth                       as varchar(200) ) as data_chrg_meth
   ,cast(ntwrk_acty_rerated_ind               as int          ) as ntwrk_acty_rerated_ind
   ,cast(chrgd_sbscrpn_id                     as decimal(38,4)) as chrgd_sbscrpn_id
   ,cast(chrgd_accs_meth_id                   as varchar(50)  ) as chrgd_accs_meth_id
   ,cast(ntwk_acty_dirctn_cd                  as varchar(50)  ) as ntwk_acty_dirctn_cd
   ,cast(ntwk_acty_dirctn_dsc                 as varchar(100) ) as ntwk_acty_dirctn_dsc
   ,cast(ntwk_acty_path_type_cd               as int          ) as ntwk_acty_path_type_cd
   ,cast(ntwk_acty_path_type_dsc              as varchar(100) ) as ntwk_acty_path_type_dsc
   ,cast(pre_pst_now_pmt_cd                   as varchar(50)  ) as pre_pst_now_pmt_cd
   ,cast(wrls_rmr_type_cd                     as varchar(50)  ) as wrls_rmr_type_cd
   ,cast(wrls_rmr_type_dsc                    as varchar(100) ) as wrls_rmr_type_dsc
   ,cast(origng_cell_site_id                  as varchar(50)  ) as origng_cell_site_id
   ,cast(prim_offer_id                        as varchar(50)  ) as prim_offer_id
   ,cast(prim_prod_id                         as varchar(50)  ) as prim_prod_id
   ,cast(chrgd_acct_id                        as varchar(50)  ) as chrgd_acct_id
   ,cast(bll_cycl_id                          as varchar(50)  ) as bll_cycl_id
   ,cast(chrg_party_ind                       as varchar(50)  ) as chrg_party_ind
   ,cast(origng_roamg_ntwk_opr_id             as decimal(38,4)) as origng_roamg_ntwk_opr_id
   ,cast(rmng_optr_id                         as decimal(38,4)) as rmng_optr_id
   ,cast(rmng_cntry_cd                        as int          ) as rmng_cntry_cd
   ,cast(rmng_cntry_nm                        as varchar(100) ) as rmng_cntry_nm
   ,cast(calld_from_roamg_cntry_id            as varchar(100) ) as calld_from_roamg_cntry_id
   ,cast(calld_from_roamg_cntry_nm            as varchar(100) ) as calld_from_roamg_cntry_nm
   ,cast(call_type_cd                         as int          ) as call_type_cd
   ,cast(sum(ncall)                           as decimal(38,4)) as ncall
   ,cast(sum(dur_meas)                        as decimal(38,4)) as dur_meas
   ,cast(dur_uom_cd                           as varchar(50)  ) as dur_uom_cd
   ,cast(sum(chrg_dur_meas)                   as decimal(38,4)) as chrg_dur_meas
   ,cast(chrg_dur_uom_cd                      as varchar(50)  ) as chrg_dur_uom_cd
   ,cast(sum(ntwk_acty_chrg_debt_amt)         as decimal(38,4)) as ntwk_acty_chrg_debt_amt
   ,cast(sum(ntwk_acty_chrg_amt_main)         as decimal(38,4)) as ntwk_acty_chrg_amt_main
   ,cast(sum(ntwk_acty_chrg_amt_bonus)        as decimal(38,4)) as ntwk_acty_chrg_amt_bonus
   ,cast(sum(ntwk_acty_chrg_amt_all_bonus)    as decimal(38,4)) as ntwk_acty_chrg_amt_all_bonus
   ,cast(sum(ntwk_acty_chrg_amt_bonus_happy)  as decimal(38,4)) as ntwk_acty_chrg_amt_bonus_happ
   ,cast(sum(ntwk_acty_chrg_amt_other)        as decimal(38,4)) as ntwk_acty_chrg_amt_other
   ,cast(sum(ntwk_acty_chrg_amt_loan)         as decimal(38,4)) as ntwk_acty_chrg_amt_loan
   ,cast(sum(ntwk_acty_ttl_disc_amt)          as decimal(38,4)) as ntwk_acty_ttl_disc_amt
   ,cast(calld_to_roamg_cntry_id              as varchar(100) ) as calld_to_roamg_cntry_id
   ,cast(calld_to_roamg_cntry_nm              as varchar(100) ) as calld_to_roamg_cntry_nm
   ,cast(trmng_roamg_ntwk_opr_id              as decimal(38,4)) as trmng_roamg_ntwk_opr_id
   ,cast(atx_prod_id                          as varchar(100) ) as atx_prod_id
   ,cast(prim_defnd_val_id                    as varchar(100) ) as prim_defnd_val_id
   ,cast(usg_srvc_prod_id                     as varchar(50)  ) as usg_srvc_prod_id
   ,cast(idd_prefix                           as varchar(50)  ) as idd_prefix
   ,cast(sum(ntwk_acty_chrg_amt)              as decimal(38,4)) as ntwk_acty_chrg_amt
   ,cast(comp_cd                              as varchar(50)  ) as comp_cd
   ,cast(execution_id                         as bigint       ) as execution_id
   ,cast(apn_id_val                           as varchar(100) ) as apn_id_val
   ,cast(contnt_app_cd                        as varchar(100) ) as contnt_app_cd
   ,cast(rat_type_cd                          as int          ) as rat_type_cd
   ,cast(rat_type_dsc                         as varchar(100) ) as rat_type_dsc
   ,cast(sum(ttl_data_vol_num)                as decimal(38,4)) as ttl_data_vol_num
   ,cast(ttl_data_vol_num_uom_cd              as varchar(50)  ) as ttl_data_vol_num_uom_cd
   ,cast(contnt_item_prod_id                  as varchar(100) ) as contnt_item_prod_id
   ,cast(cntnt_pymnt_ind                      as int          ) as cntnt_pymnt_ind
   ,cast(srvc_type_cd                         as varchar(50)  ) as srvc_type_cd
   ,cast(artm_type                            as int          ) as artm_type
   ,cast(sum(chrg_byte_other)                 as decimal(38,4)) as chrg_byte_other
   ,cast(sum(chrg_byte)                       as decimal(38,4)) as chrg_byte
   ,cast(sum(chrg_time_other)                 as decimal(38,4)) as chrg_time_other
   ,cast(sum(chrg_time)                       as decimal(38,4)) as chrg_time
   ,cast(usg_type_cd                          as varchar(50)  ) as usg_type_cd
   ,cast(process_name                         as varchar(100) ) as process_name
   ,cast(data_dt                              as varchar(10)  ) as data_dt
   ,cast(ntwk_acty_start_dt                   as varchar(50)  ) as ntwk_acty_start_dt
   ,cast(call_nation                          as varchar(200) ) as call_nation
   ,cast(data_connectivity                    as varchar(200) ) as data_connectivity
   ,cast(origng_hm_ntwk_opr_id                as varchar(50)  ) as origng_hm_ntwk_opr_id
   ,cast(trmng_hm_ntwk_opr_id                 as varchar(50)  ) as trmng_hm_ntwk_opr_id
-- 15-Feb-21 : Add adjust flag.
   ,cast(adjustment_flag                      as int          ) as adjustment_flag
-- 06-Mar-21 : Add primary_acct_id, ntwk_acty_roamg_prtnr_chrg_amt.
   ,cast(primary_acct_id                      as decimal(38,4)) as primary_acct_id
   ,cast(sum(ntwk_acty_roamg_prtnr_chrg_amt)  as decimal(38,4)) as ntwk_acty_roamg_prtnr_chrg_amt
FROM ${DB_COMMON}.USG_A_USAGE_DAILY
WHERE DATA_DT = '${DATE_DATE}'
  AND pre_pst_now_pmt_cd = '0'
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,
15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,
32,34, 43,44,45,46,47,48,49, 51,52,53,54,55,56,
58,59,60,61,62, 67,68,69,70,71,72,73,74,75,76;

REFRESH ${DB_STAGE}.USG_A_USAGE_DAILY_2VC_TMP;

-- POSTPAID
INSERT INTO ${DB_STAGE}.USG_A_USAGE_DAILY_2VC_TMP
SELECT
    cast(call_srvc_type_cd                    as varchar(50)  ) as call_srvc_type_cd
   ,cast(usg_srvc_prod_nm                     as varchar(200) ) as usg_srvc_prod_nm
   ,cast(call_type_cat                        as varchar(200) ) as call_type_cat
   ,cast(call_type_grp                        as varchar(200) ) as call_type_grp
   ,cast(call_type_sub_grp                    as varchar(200) ) as call_type_sub_grp
   ,cast(data_chrg_meth                       as varchar(200) ) as data_chrg_meth
   ,cast(ntwrk_acty_rerated_ind               as int          ) as ntwrk_acty_rerated_ind
   ,cast(chrgd_sbscrpn_id                     as decimal(38,4)) as chrgd_sbscrpn_id
   ,cast(chrgd_accs_meth_id                   as varchar(50)  ) as chrgd_accs_meth_id
   ,cast(ntwk_acty_dirctn_cd                  as varchar(50)  ) as ntwk_acty_dirctn_cd
   ,cast(ntwk_acty_dirctn_dsc                 as varchar(100) ) as ntwk_acty_dirctn_dsc
   ,cast(ntwk_acty_path_type_cd               as int          ) as ntwk_acty_path_type_cd
   ,cast(ntwk_acty_path_type_dsc              as varchar(100) ) as ntwk_acty_path_type_dsc
   ,cast(pre_pst_now_pmt_cd                   as varchar(50)  ) as pre_pst_now_pmt_cd
   ,cast(wrls_rmr_type_cd                     as varchar(50)  ) as wrls_rmr_type_cd
   ,cast(wrls_rmr_type_dsc                    as varchar(100) ) as wrls_rmr_type_dsc
   ,cast(origng_cell_site_id                  as varchar(50)  ) as origng_cell_site_id
   ,cast(prim_offer_id                        as varchar(50)  ) as prim_offer_id
   ,cast(prim_prod_id                         as varchar(50)  ) as prim_prod_id
   ,cast(chrgd_acct_id                        as varchar(50)  ) as chrgd_acct_id
   ,cast(bll_cycl_id                          as varchar(50)  ) as bll_cycl_id
   ,cast(chrg_party_ind                       as varchar(50)  ) as chrg_party_ind
   ,cast(origng_roamg_ntwk_opr_id             as decimal(38,4)) as origng_roamg_ntwk_opr_id
   ,cast(rmng_optr_id                         as decimal(38,4)) as rmng_optr_id
   ,cast(rmng_cntry_cd                        as int          ) as rmng_cntry_cd
   ,cast(rmng_cntry_nm                        as varchar(100) ) as rmng_cntry_nm
   ,cast(calld_from_roamg_cntry_id            as varchar(100) ) as calld_from_roamg_cntry_id
   ,cast(calld_from_roamg_cntry_nm            as varchar(100) ) as calld_from_roamg_cntry_nm
   ,cast(call_type_cd                         as int          ) as call_type_cd
   ,cast(sum(ncall)                           as decimal(38,4)) as ncall
   ,cast(sum(dur_meas)                        as decimal(38,4)) as dur_meas
   ,cast(dur_uom_cd                           as varchar(50)  ) as dur_uom_cd
   ,cast(sum(chrg_dur_meas)                   as decimal(38,4)) as chrg_dur_meas
   ,cast(chrg_dur_uom_cd                      as varchar(50)  ) as chrg_dur_uom_cd
   ,cast(sum(ntwk_acty_chrg_debt_amt)         as decimal(38,4)) as ntwk_acty_chrg_debt_amt
   ,cast(sum(ntwk_acty_chrg_amt_main)         as decimal(38,4)) as ntwk_acty_chrg_amt_main
   ,cast(sum(ntwk_acty_chrg_amt_bonus)        as decimal(38,4)) as ntwk_acty_chrg_amt_bonus
   ,cast(sum(ntwk_acty_chrg_amt_all_bonus)    as decimal(38,4)) as ntwk_acty_chrg_amt_all_bonus
   ,cast(sum(ntwk_acty_chrg_amt_bonus_happy)  as decimal(38,4)) as ntwk_acty_chrg_amt_bonus_happ
   ,cast(sum(ntwk_acty_chrg_amt_other)        as decimal(38,4)) as ntwk_acty_chrg_amt_other
   ,cast(sum(ntwk_acty_chrg_amt_loan)         as decimal(38,4)) as ntwk_acty_chrg_amt_loan
   ,cast(sum(ntwk_acty_ttl_disc_amt)          as decimal(38,4)) as ntwk_acty_ttl_disc_amt
   ,cast(calld_to_roamg_cntry_id              as varchar(100) ) as calld_to_roamg_cntry_id
   ,cast(calld_to_roamg_cntry_nm              as varchar(100) ) as calld_to_roamg_cntry_nm
   ,cast(trmng_roamg_ntwk_opr_id              as decimal(38,4)) as trmng_roamg_ntwk_opr_id
   ,cast(atx_prod_id                          as varchar(100) ) as atx_prod_id
   ,cast(prim_defnd_val_id                    as varchar(100) ) as prim_defnd_val_id
   ,cast(usg_srvc_prod_id                     as varchar(50)  ) as usg_srvc_prod_id
   ,cast(idd_prefix                           as varchar(50)  ) as idd_prefix
   ,cast(sum(ntwk_acty_chrg_amt)              as decimal(38,4)) as ntwk_acty_chrg_amt
   ,cast(comp_cd                              as varchar(50)  ) as comp_cd
   ,cast(execution_id                         as bigint       ) as execution_id
   ,cast(apn_id_val                           as varchar(100) ) as apn_id_val
   ,cast(contnt_app_cd                        as varchar(100) ) as contnt_app_cd
   ,cast(rat_type_cd                          as int          ) as rat_type_cd
   ,cast(rat_type_dsc                         as varchar(100) ) as rat_type_dsc
   ,cast(sum(ttl_data_vol_num)                as decimal(38,4)) as ttl_data_vol_num
   ,cast(ttl_data_vol_num_uom_cd              as varchar(50)  ) as ttl_data_vol_num_uom_cd
   ,cast(contnt_item_prod_id                  as varchar(100) ) as contnt_item_prod_id
   ,cast(cntnt_pymnt_ind                      as int          ) as cntnt_pymnt_ind
   ,cast(srvc_type_cd                         as varchar(50)  ) as srvc_type_cd
   ,cast(artm_type                            as int          ) as artm_type
   ,cast(sum(chrg_byte_other)                 as decimal(38,4)) as chrg_byte_other
   ,cast(sum(chrg_byte)                       as decimal(38,4)) as chrg_byte
   ,cast(sum(chrg_time_other)                 as decimal(38,4)) as chrg_time_other
   ,cast(sum(chrg_time)                       as decimal(38,4)) as chrg_time
   ,cast(usg_type_cd                          as varchar(50)  ) as usg_type_cd
   ,cast(process_name                         as varchar(100) ) as process_name
   ,cast(data_dt                              as varchar(10)  ) as data_dt
   ,cast(ntwk_acty_start_dt                   as varchar(50)  ) as ntwk_acty_start_dt
   ,cast(call_nation                          as varchar(200) ) as call_nation
   ,cast(data_connectivity                    as varchar(200) ) as data_connectivity
   ,cast(origng_hm_ntwk_opr_id                as varchar(50)  ) as origng_hm_ntwk_opr_id
   ,cast(trmng_hm_ntwk_opr_id                 as varchar(50)  ) as trmng_hm_ntwk_opr_id
-- 15-Feb-21 : Add adjust flag.
   ,cast(adjustment_flag                      as int          ) as adjustment_flag
-- 06-Mar-21 : Add primary_acct_id, ntwk_acty_roamg_prtnr_chrg_amt.
   ,cast(primary_acct_id                      as decimal(38,4)) as primary_acct_id
   ,cast(sum(ntwk_acty_roamg_prtnr_chrg_amt)  as decimal(38,4)) as ntwk_acty_roamg_prtnr_chrg_amt
FROM ${DB_COMMON}.USG_A_USAGE_DAILY
WHERE DATA_DT = '${DATE_DATE}'
  AND pre_pst_now_pmt_cd = '1'
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,
15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,
32,34, 43,44,45,46,47,48,49, 51,52,53,54,55,56,
58,59,60,61,62, 67,68,69,70,71,72,73,74,75,76;

REFRESH ${DB_STAGE}.USG_A_USAGE_DAILY_2VC_TMP;

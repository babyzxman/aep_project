/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_DAIL_USG_OUT_PRP_005.sql
#  Project              :  DTAC - AEP
#  Process name         :  IUSAGE_IUSAGE_DAIL_USG_OUT_PRP
#  Team                 :  BI
#  Developer            :  Gun T.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 - summary usage postpaid daily.
#  Target Table         :  DTPHTC.DAIL_USG_OUT_PRP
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
#  1.0     Gun T.            2020-10-19         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
-- --------------------------------------------------
-- MERGING PROCESS.
-- --------------------------------------------------

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

-- --------------------------------------------------
-- INSERT DATA INTO RTG_TABLE_NAME
-- --------------------------------------------------
/* INSERT INTO ${DB_STAGE}.DAIL_USG_OUT_PRP_IUSAGE */
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
 (
    call_start_dt
   ,party_id
   ,acct_id
   ,sbscrpn_id
   ,accs_meth_id
   ,accs_meth_val
   ,comp_cd
   ,comp_shrt_nm
   ,offer_id
   ,vc_onet_cnt
   ,vc_onet_amt
   ,vc_onet_pckt_bons_amt
   ,vc_onet_pckt_hpff_amt
   ,vc_onet_mou
   ,vc_onet_moc
   ,vc_onet_durn
   ,vc_ofnet_cnt
   ,vc_ofnet_amt
   ,vc_ofnet_pckt_bons_amt
   ,vc_ofnet_pckt_hpff_amt
   ,vc_ofnet_mou
   ,vc_ofnet_moc
   ,vc_ofnet_durn
   ,vc_ais_cnt
   ,vc_ais_amt
   ,vc_ais_mou
   ,vc_ais_moc
   ,vc_ais_durn
   ,vc_dpc_cnt
   ,vc_dpc_amt
   ,vc_dpc_mou
   ,vc_dpc_moc
   ,vc_dpc_durn
   ,vc_dtac_cnt
   ,vc_dtac_amt
   ,vc_dtac_mou
   ,vc_dtac_moc
   ,vc_dtac_durn
   ,vc_trinet_cnt
   ,vc_trinet_amt
   ,vc_trinet_mou
   ,vc_trinet_moc
   ,vc_trinet_durn
   ,vc_dtn_cnt
   ,vc_dtn_amt
   ,vc_dtn_mou
   ,vc_dtn_moc
   ,vc_dtn_durn
   ,vc_hutch_cnt
   ,vc_hutch_amt
   ,vc_hutch_mou
   ,vc_hutch_moc
   ,vc_hutch_durn
   ,vc_true_cnt
   ,vc_true_amt
   ,vc_true_mou
   ,vc_true_moc
   ,vc_true_durn
   ,vc_ttt_cnt
   ,vc_ttt_amt
   ,vc_ttt_mou
   ,vc_ttt_moc
   ,vc_ttt_durn
   ,vc_onet_peak1822_cnt
   ,vc_onet_peak1822_amt
   ,vc_onet_peak1822_mou
   ,vc_onet_peak1822_moc
   ,vc_onet_peak1822_durn
   ,vc_ofnet_peak1822_cnt
   ,vc_ofnet_peak1822_amt
   ,vc_ofnet_peak1822_mou
   ,vc_ofnet_peak1822_moc
   ,vc_ofnet_peak1822_durn
   ,vc_onet_shrtcall1min_cnt
   ,vc_onet_shrtcall1min_amt
   ,vc_onet_shrtcall1min_mou
   ,vc_onet_shrtcall1min_moc
   ,vc_onet_shrtcall1min_durn
   ,vc_ofnet_shrtcall1min_cnt
   ,vc_ofnet_shrtcall1min_amt
   ,vc_ofnet_shrtcall1min_mou
   ,vc_ofnet_shrtcall1min_moc
   ,vc_ofnet_shrtcall1min_durn
   ,vc_onet_shrtcall3min_cnt
   ,vc_onet_shrtcall3min_amt
   ,vc_onet_shrtcall3min_mou
   ,vc_onet_shrtcall3min_moc
   ,vc_onet_shrtcall3min_durn
   ,vc_ofnet_shrtcall3min_cnt
   ,vc_ofnet_shrtcall3min_amt
   ,vc_ofnet_shrtcall3min_mou
   ,vc_ofnet_shrtcall3min_moc
   ,vc_ofnet_shrtcall3min_durn
   ,vc_freecall_cnt
   ,vc_freecall_mou
   ,vc_freecall_moc
   ,vc_freecall_durn
   ,vc_freenumb_cnt
   ,vc_freenumb_mou
   ,vc_freenumb_moc
   ,vc_freenumb_durn
   ,ir_vc_cnt
   ,ir_vc_amt
   ,ir_vc_mou
   ,ir_vc_moc
   ,ir_vc_durn
   ,ir_sms_cnt
   ,ir_sms_amt
   ,ir_gprs_cnt
   ,ir_gprs_amt
   ,ir_gprs_nbyte
   ,ir_gprs_durn
   ,idd_cat_cnt
   ,idd_cat_amt
   ,idd_cat_mou
   ,idd_cat_moc
   ,idd_cat_durn
   ,idd_tot_cnt
   ,idd_tot_amt
   ,idd_tot_mou
   ,idd_tot_moc
   ,idd_tot_durn
   ,idd_dtn_cnt
   ,idd_dtn_amt
   ,idd_dtn_mou
   ,idd_dtn_moc
   ,idd_dtn_durn
   ,vas_cnt
   ,vas_pckt_vas_cnt
   ,vas_bons_pckt_cnt
   ,vas_amt
   ,vas_bons_pckt_amt
   ,vas_bons_pckt_hpff_amt
   ,sms_onet_cnt
   ,sms_onet_pckt_vas_cnt
   ,sms_onet_bons_pckt_cnt
   ,sms_onet_amt
   ,sms_onet_bons_pckt_amt
   ,sms_onet_pckt_hpff_amt
   ,sms_onet_dr_cnt
   ,sms_onet_dom_cnt
   ,sms_onet_dom_pckt_vas_cnt
   ,sms_onet_dom_amt
   ,sms_onet_dom_dr_cnt
   ,sms_ofnet_cnt
   ,sms_ofnet_pckt_vas_cnt
   ,sms_ofnet_bons_pckt_cnt
   ,sms_ofnet_amt
   ,sms_ofnet_bons_pckt_amt
   ,sms_ofnet_pckt_hpff_amt
   ,sms_ofnet_dr_cnt
   ,sms_ofnet_dom_cnt
   ,sms_ofnet_dom_pckt_vas_cnt
   ,sms_ofnet_dom_amt
   ,sms_ofnet_dom_dr_cnt
   ,sms_ais_cnt
   ,sms_ais_amt
   ,sms_ais_dr_cnt
   ,sms_dpc_cnt
   ,sms_dpc_amt
   ,sms_dpc_dr_cnt
   ,sms_hutch_cnt
   ,sms_hutch_amt
   ,sms_hutch_dr_cnt
   ,sms_true_cnt
   ,sms_true_amt
   ,sms_true_dr_cnt
   ,sms_inter_cnt
   ,sms_inter_amt
   ,sms_inter_dr_cnt
   ,mms_onet_cnt
   ,mms_onet_pckt_vas_cnt
   ,mms_onet_bons_pckt_cnt
   ,mms_onet_amt
   ,mms_onet_bons_pckt_amt
   ,mms_onet_pckt_hpff_amt
   ,mms_onet_nbyte
   ,mms_onet_pckt_vas_nbyte
   ,mms_onet_dr_cnt
   ,mms_onet_dom_cnt
   ,mms_onet_dom_pckt_vas_cnt
   ,mms_onet_dom_amt
   ,mms_onet_dom_nbyte
   ,mms_onet_dom_pckt_vas_nbyte
   ,mms_onet_dom_dr_cnt
   ,mms_ofnet_cnt
   ,mms_ofnet_pckt_vas_cnt
   ,mms_ofnet_bons_pckt_cnt
   ,mms_ofnet_amt
   ,mms_ofnet_bons_pckt_amt
   ,mms_ofnet_pckt_hpff_amt
   ,mms_ofnet_nbyte
   ,mms_ofnet_pckt_vas_nbyte
   ,mms_ofnet_dr_cnt
   ,mms_ofnet_dom_cnt
   ,mms_ofnet_dom_pckt_vas_cnt
   ,mms_ofnet_dom_amt
   ,mms_ofnet_dom_nbyte
   ,mms_ofnet_dom_pckt_vas_nbyte
   ,mms_ofnet_dom_dr_cnt
   ,mms_ais_cnt
   ,mms_ais_amt
   ,mms_ais_nbyte
   ,mms_ais_dr_cnt
   ,mms_dpc_cnt
   ,mms_dpc_amt
   ,mms_dpc_nbyte
   ,mms_dpc_dr_cnt
   ,mms_hutch_cnt
   ,mms_hutch_amt
   ,mms_hutch_nbyte
   ,mms_hutch_dr_cnt
   ,mms_true_cnt
   ,mms_true_amt
   ,mms_true_nbyte
   ,mms_true_dr_cnt
   ,mms_inter_cnt
   ,mms_inter_amt
   ,mms_inter_nbyte
   ,mms_inter_dr_cnt
   ,gprs_byte_cnt
   ,gprs_byte_pckt_vas_cnt
   ,gprs_byte_bons_pckt_cnt
   ,gprs_byte_actl_nbyte
   ,gprs_byte_nbyte
   ,gprs_byte_pckt_vas_nbyte
   ,gprs_byte_bons_pckt_nbyte
   ,gprs_byte_durn
   ,gprs_byte_pckt_vas_durn
   ,gprs_byte_bons_pckt_durn
   ,gprs_byte_amt
   ,gprs_byte_bons_pckt_amt
   ,gprs_byte_pckt_hpff_amt
   ,gprs_tm_cnt
   ,gprs_tm_pckt_vas_cnt
   ,gprs_tm_bons_pckt_cnt
   ,gprs_tm_mou
   ,gprs_tm_pckt_vas_mou
   ,gprs_tm_bons_pckt_mou
   ,gprs_tm_moc
   ,gprs_tm_pckt_vas_moc
   ,gprs_tm_bons_pckt_moc
   ,gprs_tm_durn
   ,gprs_tm_pckt_vas_durn
   ,gprs_tm_bons_pckt_durn
   ,gprs_tm_amt
   ,gprs_tm_bons_pckt_amt
   ,gprs_tm_pckt_hpff_amt
   ,gprs_tm_nbyte
   ,cpa_sms_cnt
   ,cpa_sms_amt
   ,cpa_mms_cnt
   ,cpa_mms_amt
   ,cpa_mms_nbyte
   ,cpa_ivr_cnt
   ,cpa_ivr_amt
   ,cpa_wap_cnt
   ,cpa_wap_mou
   ,cpa_wap_moc
   ,cpa_wap_durn
   ,cpa_wap_amt
   ,cpa_oth_cnt
   ,cpa_oth_amt
   ,auditx_cnt
   ,auditx_mou
   ,auditx_moc
   ,auditx_durn
   ,auditx_amt
   ,prem_auditx_cnt
   ,prem_auditx_mou
   ,prem_auditx_moc
   ,prem_auditx_durn
   ,prem_auditx_amt
   ,rng4u_cnt
   ,rng4u_amt
   ,atm_sim_cnt
   ,atm_sim_amt
   ,wap_cnt
   ,wap_mou
   ,wap_moc
   ,wap_durn
   ,wap_amt
   ,vc_mail_cnt
   ,vc_mail_mou
   ,vc_mail_moc
   ,vc_mail_durn
   ,vc_mail_amt
   ,data_srvc_cnt
   ,data_srvc_amt
   ,gprs3g_byte_cnt
   ,gprs3g_byte_kbyte
   ,gprs3g_byte_actl_kbyte
   ,gprs3g_byte_durn
   ,gprs3g_byte_amt
   ,gprs3g_tm_cnt
   ,gprs3g_tm_moc
   ,gprs3g_tm_kbyte
   ,gprs3g_tm_amt
   ,gprs3g_tm_durn
   ,gprs3g_850_byte_cnt
   ,gprs3g_850_byte_kbyte
   ,gprs3g_850_byte_actl_kbyte
   ,gprs3g_850_byte_durn
   ,gprs3g_850_byte_amt
   ,gprs3g_850_tm_cnt
   ,gprs3g_850_tm_moc
   ,gprs3g_850_tm_kbyte
   ,gprs3g_850_tm_amt
   ,gprs3g_850_tm_durn
   ,gprs3g_2100_byte_cnt
   ,gprs3g_2100_byte_kbyte
   ,gprs3g_2100_byte_actl_kbyte
   ,gprs3g_2100_byte_durn
   ,gprs3g_2100_byte_amt
   ,gprs3g_2100_tm_cnt
   ,gprs3g_2100_tm_moc
   ,gprs3g_2100_tm_kbyte
   ,gprs3g_2100_tm_amt
   ,gprs3g_2100_tm_durn
   ,gprs3g_unkn_byte_cnt
   ,gprs3g_unkn_byte_kbyte
   ,gprs3g_unkn_byte_actl_kbyte
   ,gprs3g_unkn_byte_durn
   ,gprs3g_unkn_byte_amt
   ,gprs3g_unkn_tm_cnt
   ,gprs3g_unkn_tm_moc
   ,gprs3g_unkn_tm_kbyte
   ,gprs3g_unkn_tm_amt
   ,gprs3g_unkn_tm_durn
   ,gprs4g_byte_cnt
   ,gprs4g_byte_kbyte
   ,gprs4g_byte_actl_kbyte
   ,gprs4g_byte_durn
   ,gprs4g_byte_amt
   ,gprs4g_tm_cnt
   ,gprs4g_tm_moc
   ,gprs4g_tm_kbyte
   ,gprs4g_tm_amt
   ,gprs4g_tm_durn
   ,gprs4g_1800_byte_cnt
   ,gprs4g_1800_byte_kbyte
   ,gprs4g_1800_byte_actl_kbyte
   ,gprs4g_1800_byte_durn
   ,gprs4g_1800_byte_amt
   ,gprs4g_1800_tm_cnt
   ,gprs4g_1800_tm_moc
   ,gprs4g_1800_tm_kbyte
   ,gprs4g_1800_tm_amt
   ,gprs4g_1800_tm_durn
   ,gprs4g_2100_byte_cnt
   ,gprs4g_2100_byte_kbyte
   ,gprs4g_2100_byte_actl_kbyte
   ,gprs4g_2100_byte_durn
   ,gprs4g_2100_byte_amt
   ,gprs4g_2100_tm_cnt
   ,gprs4g_2100_tm_moc
   ,gprs4g_2100_tm_kbyte
   ,gprs4g_2100_tm_amt
   ,gprs4g_2100_tm_durn
   ,gprs4g_2300_byte_cnt
   ,gprs4g_2300_byte_kbyte
   ,gprs4g_2300_byte_actl_kbyte
   ,gprs4g_2300_byte_durn
   ,gprs4g_2300_byte_amt
   ,gprs4g_2300_tm_cnt
   ,gprs4g_2300_tm_moc
   ,gprs4g_2300_tm_kbyte
   ,gprs4g_2300_tm_amt
   ,gprs4g_2300_tm_durn
   ,gprs4g_unkn_byte_cnt
   ,gprs4g_unkn_byte_kbyte
   ,gprs4g_unkn_byte_actl_kbyte
   ,gprs4g_unkn_byte_durn
   ,gprs4g_unkn_byte_amt
   ,gprs4g_unkn_tm_cnt
   ,gprs4g_unkn_tm_moc
   ,gprs4g_unkn_tm_kbyte
   ,gprs4g_unkn_tm_amt
   ,gprs4g_unkn_tm_durn
-- processing columns.
   ,rec_start_dt
   ,rec_end_dt
   ,rec_deleted_flag
   ,ctl_id
   ,ins_proc_name
   ,ins_txf_batchid
   ,upd_proc_name
   ,upd_txf_batchid
 )
SELECT DISTINCT
   cast(call_start_dt                              as varchar(10)   ) call_start_dt
  ,null as party_id
  ,cast(acct_id                                    as bigint        ) acct_id
  ,cast(sbscrpn_id                                 as bigint        ) sbscrpn_id
  ,cast(accs_meth_id                               as varchar(30)   ) accs_meth_id
  ,cast(accs_meth_id                               as varchar(30)   ) accs_meth_val
  ,cast(comp_cd                                    as varchar(2)    ) comp_cd
  ,cast(comp_shrt_nm                               as varchar(50)   ) comp_shrt_nm
  ,cast(offer_id                                   as varchar(10)   ) offer_id
  ,cast(coalesce(vc_onet_cnt                   ,0) as bigint        ) vc_onet_cnt
  ,cast(coalesce(vc_onet_amt                   ,0) as decimal(18,4) ) vc_onet_amt
  ,cast(coalesce(vc_onet_pckt_bons_amt         ,0) as decimal(18,4) ) vc_onet_pckt_bons_amt
  ,cast(coalesce(vc_onet_pckt_hpff_amt         ,0) as decimal(18,4) ) vc_onet_pckt_hpff_amt
  ,cast(coalesce(vc_onet_mou                   ,0) as bigint        ) vc_onet_mou
  ,cast(coalesce(vc_onet_moc                   ,0) as decimal(18,2) ) vc_onet_moc
  ,cast(coalesce(vc_onet_durn                  ,0) as bigint        ) vc_onet_durn
  ,cast(coalesce(vc_ofnet_cnt                  ,0) as bigint        ) vc_ofnet_cnt
  ,cast(coalesce(vc_ofnet_amt                  ,0) as decimal(18,4) ) vc_ofnet_amt
  ,cast(coalesce(vc_ofnet_pckt_bons_amt        ,0) as decimal(18,4) ) vc_ofnet_pckt_bons_amt
  ,cast(coalesce(vc_ofnet_pckt_hpff_amt        ,0) as decimal(18,4) ) vc_ofnet_pckt_hpff_amt
  ,cast(coalesce(vc_ofnet_mou                  ,0) as bigint        ) vc_ofnet_mou
  ,cast(coalesce(vc_ofnet_moc                  ,0) as decimal(18,2) ) vc_ofnet_moc
  ,cast(coalesce(vc_ofnet_durn                 ,0) as bigint        ) vc_ofnet_durn
  ,cast(coalesce(vc_ais_cnt                    ,0) as bigint        ) vc_ais_cnt
  ,cast(coalesce(vc_ais_amt                    ,0) as decimal(18,4) ) vc_ais_amt
  ,cast(coalesce(vc_ais_mou                    ,0) as bigint        ) vc_ais_mou
  ,cast(coalesce(vc_ais_moc                    ,0) as decimal(18,2) ) vc_ais_moc
  ,cast(coalesce(vc_ais_durn                   ,0) as bigint        ) vc_ais_durn
  ,cast(coalesce(vc_dpc_cnt                    ,0) as bigint        ) vc_dpc_cnt
  ,cast(coalesce(vc_dpc_amt                    ,0) as decimal(18,4) ) vc_dpc_amt
  ,cast(coalesce(vc_dpc_mou                    ,0) as bigint        ) vc_dpc_mou
  ,cast(coalesce(vc_dpc_moc                    ,0) as decimal(18,2) ) vc_dpc_moc
  ,cast(coalesce(vc_dpc_durn                   ,0) as bigint        ) vc_dpc_durn
  ,cast(coalesce(vc_dtac_cnt                   ,0) as bigint        ) vc_dtac_cnt
  ,cast(coalesce(vc_dtac_amt                   ,0) as decimal(18,4) ) vc_dtac_amt
  ,cast(coalesce(vc_dtac_mou                   ,0) as bigint        ) vc_dtac_mou
  ,cast(coalesce(vc_dtac_moc                   ,0) as decimal(18,2) ) vc_dtac_moc
  ,cast(coalesce(vc_dtac_durn                  ,0) as bigint        ) vc_dtac_durn
  ,cast(coalesce(vc_trinet_cnt                 ,0) as bigint        ) vc_trinet_cnt
  ,cast(coalesce(vc_trinet_amt                 ,0) as decimal(18,4) ) vc_trinet_amt
  ,cast(coalesce(vc_trinet_mou                 ,0) as bigint        ) vc_trinet_mou
  ,cast(coalesce(vc_trinet_moc                 ,0) as decimal(18,2) ) vc_trinet_moc
  ,cast(coalesce(vc_trinet_durn                ,0) as bigint        ) vc_trinet_durn
  ,cast(coalesce(vc_dtn_cnt                    ,0) as bigint        ) vc_dtn_cnt
  ,cast(coalesce(vc_dtn_amt                    ,0) as decimal(18,4) ) vc_dtn_amt
  ,cast(coalesce(vc_dtn_mou                    ,0) as bigint        ) vc_dtn_mou
  ,cast(coalesce(vc_dtn_moc                    ,0) as decimal(18,2) ) vc_dtn_moc
  ,cast(coalesce(vc_dtn_durn                   ,0) as bigint        ) vc_dtn_durn
  ,cast(coalesce(vc_hutch_cnt                  ,0) as bigint        ) vc_hutch_cnt
  ,cast(coalesce(vc_hutch_amt                  ,0) as decimal(18,4) ) vc_hutch_amt
  ,cast(coalesce(vc_hutch_mou                  ,0) as bigint        ) vc_hutch_mou
  ,cast(coalesce(vc_hutch_moc                  ,0) as decimal(18,2) ) vc_hutch_moc
  ,cast(coalesce(vc_hutch_durn                 ,0) as bigint        ) vc_hutch_durn
  ,cast(coalesce(vc_true_cnt                   ,0) as bigint        ) vc_true_cnt
  ,cast(coalesce(vc_true_amt                   ,0) as decimal(18,4) ) vc_true_amt
  ,cast(coalesce(vc_true_mou                   ,0) as bigint        ) vc_true_mou
  ,cast(coalesce(vc_true_moc                   ,0) as decimal(18,2) ) vc_true_moc
  ,cast(coalesce(vc_true_durn                  ,0) as bigint        ) vc_true_durn
  ,cast(coalesce(vc_ttt_cnt                    ,0) as bigint        ) vc_ttt_cnt
  ,cast(coalesce(vc_ttt_amt                    ,0) as decimal(18,4) ) vc_ttt_amt
  ,cast(coalesce(vc_ttt_mou                    ,0) as bigint        ) vc_ttt_mou
  ,cast(coalesce(vc_ttt_moc                    ,0) as decimal(18,2) ) vc_ttt_moc
  ,cast(coalesce(vc_ttt_durn                   ,0) as bigint        ) vc_ttt_durn
  ,cast(coalesce(vc_onet_peak1822_cnt          ,0) as bigint        ) vc_onet_peak1822_cnt
  ,cast(coalesce(vc_onet_peak1822_amt          ,0) as decimal(18,4) ) vc_onet_peak1822_amt
  ,cast(coalesce(vc_onet_peak1822_mou          ,0) as bigint        ) vc_onet_peak1822_mou
  ,cast(coalesce(vc_onet_peak1822_moc          ,0) as decimal(18,2) ) vc_onet_peak1822_moc
  ,cast(coalesce(vc_onet_peak1822_durn         ,0) as bigint        ) vc_onet_peak1822_durn
  ,cast(coalesce(vc_ofnet_peak1822_cnt         ,0) as bigint        ) vc_ofnet_peak1822_cnt
  ,cast(coalesce(vc_ofnet_peak1822_amt         ,0) as decimal(18,4) ) vc_ofnet_peak1822_amt
  ,cast(coalesce(vc_ofnet_peak1822_mou         ,0) as bigint        ) vc_ofnet_peak1822_mou
  ,cast(coalesce(vc_ofnet_peak1822_moc         ,0) as decimal(18,2) ) vc_ofnet_peak1822_moc
  ,cast(coalesce(vc_ofnet_peak1822_durn        ,0) as bigint        ) vc_ofnet_peak1822_durn
  ,cast(coalesce(vc_onet_shrtcall1min_cnt      ,0) as bigint        ) vc_onet_shrtcall1min_cnt
  ,cast(coalesce(vc_onet_shrtcall1min_amt      ,0) as decimal(18,4) ) vc_onet_shrtcall1min_amt
  ,cast(coalesce(vc_onet_shrtcall1min_mou      ,0) as bigint        ) vc_onet_shrtcall1min_mou
  ,cast(coalesce(vc_onet_shrtcall1min_moc      ,0) as decimal(18,2) ) vc_onet_shrtcall1min_moc
  ,cast(coalesce(vc_onet_shrtcall1min_durn     ,0) as bigint        ) vc_onet_shrtcall1min_durn
  ,cast(coalesce(vc_ofnet_shrtcall1min_cnt     ,0) as bigint        ) vc_ofnet_shrtcall1min_cnt
  ,cast(coalesce(vc_ofnet_shrtcall1min_amt     ,0) as decimal(18,4) ) vc_ofnet_shrtcall1min_amt
  ,cast(coalesce(vc_ofnet_shrtcall1min_mou     ,0) as bigint        ) vc_ofnet_shrtcall1min_mou
  ,cast(coalesce(vc_ofnet_shrtcall1min_moc     ,0) as decimal(18,2) ) vc_ofnet_shrtcall1min_moc
  ,cast(coalesce(vc_ofnet_shrtcall1min_durn    ,0) as bigint        ) vc_ofnet_shrtcall1min_durn
  ,cast(coalesce(vc_onet_shrtcall3min_cnt      ,0) as bigint        ) vc_onet_shrtcall3min_cnt
  ,cast(coalesce(vc_onet_shrtcall3min_amt      ,0) as decimal(18,4) ) vc_onet_shrtcall3min_amt
  ,cast(coalesce(vc_onet_shrtcall3min_mou      ,0) as bigint        ) vc_onet_shrtcall3min_mou
  ,cast(coalesce(vc_onet_shrtcall3min_moc      ,0) as decimal(18,2) ) vc_onet_shrtcall3min_moc
  ,cast(coalesce(vc_onet_shrtcall3min_durn     ,0) as bigint        ) vc_onet_shrtcall3min_durn
  ,cast(coalesce(vc_ofnet_shrtcall3min_cnt     ,0) as bigint        ) vc_ofnet_shrtcall3min_cnt
  ,cast(coalesce(vc_ofnet_shrtcall3min_amt     ,0) as decimal(18,4) ) vc_ofnet_shrtcall3min_amt
  ,cast(coalesce(vc_ofnet_shrtcall3min_mou     ,0) as bigint        ) vc_ofnet_shrtcall3min_mou
  ,cast(coalesce(vc_ofnet_shrtcall3min_moc     ,0) as decimal(18,2) ) vc_ofnet_shrtcall3min_moc
  ,cast(coalesce(vc_ofnet_shrtcall3min_durn    ,0) as bigint        ) vc_ofnet_shrtcall3min_durn
  ,cast(coalesce(vc_freecall_cnt               ,0) as bigint        ) vc_freecall_cnt
  ,cast(coalesce(vc_freecall_mou               ,0) as bigint        ) vc_freecall_mou
  ,cast(coalesce(vc_freecall_moc               ,0) as decimal(18,2) ) vc_freecall_moc
  ,cast(coalesce(vc_freecall_durn              ,0) as bigint        ) vc_freecall_durn
  ,cast(coalesce(vc_freenumb_cnt               ,0) as bigint        ) vc_freenumb_cnt
  ,cast(coalesce(vc_freenumb_mou               ,0) as bigint        ) vc_freenumb_mou
  ,cast(coalesce(vc_freenumb_moc               ,0) as decimal(18,2) ) vc_freenumb_moc
  ,cast(coalesce(vc_freenumb_durn              ,0) as bigint        ) vc_freenumb_durn
  ,cast(coalesce(ir_vc_cnt                     ,0) as bigint        ) ir_vc_cnt
  ,cast(coalesce(ir_vc_amt                     ,0) as decimal(18,4) ) ir_vc_amt
  ,cast(coalesce(ir_vc_mou                     ,0) as bigint        ) ir_vc_mou
  ,cast(coalesce(ir_vc_moc                     ,0) as decimal(18,2) ) ir_vc_moc
  ,cast(coalesce(ir_vc_durn                    ,0) as bigint        ) ir_vc_durn
  ,cast(coalesce(ir_sms_cnt                    ,0) as bigint        ) ir_sms_cnt
  ,cast(coalesce(ir_sms_amt                    ,0) as decimal(18,4) ) ir_sms_amt
  ,cast(coalesce(ir_gprs_cnt                   ,0) as bigint        ) ir_gprs_cnt
  ,cast(coalesce(ir_gprs_amt                   ,0) as decimal(18,4) ) ir_gprs_amt
  ,cast(coalesce(ir_gprs_nbyte                 ,0) as decimal(18,2) ) ir_gprs_nbyte
  ,cast(coalesce(ir_gprs_durn                  ,0) as bigint        ) ir_gprs_durn
  ,cast(coalesce(idd_cat_cnt                   ,0) as bigint        ) idd_cat_cnt
  ,cast(coalesce(idd_cat_amt                   ,0) as decimal(18,4) ) idd_cat_amt
  ,cast(coalesce(idd_cat_mou                   ,0) as bigint        ) idd_cat_mou
  ,cast(coalesce(idd_cat_moc                   ,0) as decimal(18,2) ) idd_cat_moc
  ,cast(coalesce(idd_cat_durn                  ,0) as bigint        ) idd_cat_durn
  ,cast(coalesce(idd_tot_cnt                   ,0) as bigint        ) idd_tot_cnt
  ,cast(coalesce(idd_tot_amt                   ,0) as decimal(18,4) ) idd_tot_amt
  ,cast(coalesce(idd_tot_mou                   ,0) as bigint        ) idd_tot_mou
  ,cast(coalesce(idd_tot_moc                   ,0) as decimal(18,2) ) idd_tot_moc
  ,cast(coalesce(idd_tot_durn                  ,0) as bigint        ) idd_tot_durn
  ,cast(coalesce(idd_dtn_cnt                   ,0) as bigint        ) idd_dtn_cnt
  ,cast(coalesce(idd_dtn_amt                   ,0) as decimal(18,4) ) idd_dtn_amt
  ,cast(coalesce(idd_dtn_mou                   ,0) as bigint        ) idd_dtn_mou
  ,cast(coalesce(idd_dtn_moc                   ,0) as decimal(18,2) ) idd_dtn_moc
  ,cast(coalesce(idd_dtn_durn                  ,0) as bigint        ) idd_dtn_durn
  ,cast(coalesce(vas_cnt                       ,0) as bigint        ) vas_cnt
  ,cast(coalesce(vas_pckt_vas_cnt              ,0) as bigint        ) vas_pckt_vas_cnt
  ,cast(coalesce(vas_bons_pckt_cnt             ,0) as bigint        ) vas_bons_pckt_cnt
  ,cast(coalesce(vas_amt                       ,0) as decimal(18,4) ) vas_amt
  ,cast(coalesce(vas_bons_pckt_amt             ,0) as decimal(18,4) ) vas_bons_pckt_amt
  ,cast(coalesce(vas_bons_pckt_hpff_amt        ,0) as decimal(18,4) ) vas_bons_pckt_hpff_amt
  ,cast(coalesce(sms_onet_cnt                  ,0) as bigint        ) sms_onet_cnt
  ,cast(coalesce(sms_onet_pckt_vas_cnt         ,0) as bigint        ) sms_onet_pckt_vas_cnt
  ,cast(coalesce(sms_onet_bons_pckt_cnt        ,0) as bigint        ) sms_onet_bons_pckt_cnt
  ,cast(coalesce(sms_onet_amt                  ,0) as decimal(18,4) ) sms_onet_amt
  ,cast(coalesce(sms_onet_bons_pckt_amt        ,0) as decimal(18,4) ) sms_onet_bons_pckt_amt
  ,cast(coalesce(sms_onet_pckt_hpff_amt        ,0) as decimal(18,4) ) sms_onet_pckt_hpff_amt
  ,cast(coalesce(sms_onet_dr_cnt               ,0) as bigint        ) sms_onet_dr_cnt
  ,cast(coalesce(sms_onet_dom_cnt              ,0) as bigint        ) sms_onet_dom_cnt
  ,cast(coalesce(sms_onet_dom_pckt_vas_cnt     ,0) as bigint        ) sms_onet_dom_pckt_vas_cnt
  ,cast(coalesce(sms_onet_dom_amt              ,0) as decimal(18,4) ) sms_onet_dom_amt
  ,cast(coalesce(sms_onet_dom_dr_cnt           ,0) as bigint        ) sms_onet_dom_dr_cnt
  ,cast(coalesce(sms_ofnet_cnt                 ,0) as bigint        ) sms_ofnet_cnt
  ,cast(coalesce(sms_ofnet_pckt_vas_cnt        ,0) as bigint        ) sms_ofnet_pckt_vas_cnt
  ,cast(coalesce(sms_ofnet_bons_pckt_cnt       ,0) as bigint        ) sms_ofnet_bons_pckt_cnt
  ,cast(coalesce(sms_ofnet_amt                 ,0) as decimal(18,4) ) sms_ofnet_amt
  ,cast(coalesce(sms_ofnet_bons_pckt_amt       ,0) as decimal(18,4) ) sms_ofnet_bons_pckt_amt
  ,cast(coalesce(sms_ofnet_pckt_hpff_amt       ,0) as decimal(18,4) ) sms_ofnet_pckt_hpff_amt
  ,cast(coalesce(sms_ofnet_dr_cnt              ,0) as bigint        ) sms_ofnet_dr_cnt
  ,cast(coalesce(sms_ofnet_dom_cnt             ,0) as bigint        ) sms_ofnet_dom_cnt
  ,cast(coalesce(sms_ofnet_dom_pckt_vas_cnt    ,0) as bigint        ) sms_ofnet_dom_pckt_vas_cnt
  ,cast(coalesce(sms_ofnet_dom_amt             ,0) as decimal(18,4) ) sms_ofnet_dom_amt
  ,cast(coalesce(sms_ofnet_dom_dr_cnt          ,0) as bigint        ) sms_ofnet_dom_dr_cnt
  ,cast(coalesce(sms_ais_cnt                   ,0) as bigint        ) sms_ais_cnt
  ,cast(coalesce(sms_ais_amt                   ,0) as decimal(18,4) ) sms_ais_amt
  ,cast(coalesce(sms_ais_dr_cnt                ,0) as bigint        ) sms_ais_dr_cnt
  ,cast(coalesce(sms_dpc_cnt                   ,0) as bigint        ) sms_dpc_cnt
  ,cast(coalesce(sms_dpc_amt                   ,0) as decimal(18,4) ) sms_dpc_amt
  ,cast(coalesce(sms_dpc_dr_cnt                ,0) as bigint        ) sms_dpc_dr_cnt
  ,cast(coalesce(sms_hutch_cnt                 ,0) as bigint        ) sms_hutch_cnt
  ,cast(coalesce(sms_hutch_amt                 ,0) as decimal(18,4) ) sms_hutch_amt
  ,cast(coalesce(sms_hutch_dr_cnt              ,0) as bigint        ) sms_hutch_dr_cnt
  ,cast(coalesce(sms_true_cnt                  ,0) as bigint        ) sms_true_cnt
  ,cast(coalesce(sms_true_amt                  ,0) as decimal(18,4) ) sms_true_amt
  ,cast(coalesce(sms_true_dr_cnt               ,0) as bigint        ) sms_true_dr_cnt
  ,cast(coalesce(sms_inter_cnt                 ,0) as bigint        ) sms_inter_cnt
  ,cast(coalesce(sms_inter_amt                 ,0) as decimal(18,4) ) sms_inter_amt
  ,cast(coalesce(sms_inter_dr_cnt              ,0) as bigint        ) sms_inter_dr_cnt
  ,cast(coalesce(mms_onet_cnt                  ,0) as bigint        ) mms_onet_cnt
  ,cast(coalesce(mms_onet_pckt_vas_cnt         ,0) as bigint        ) mms_onet_pckt_vas_cnt
  ,cast(coalesce(mms_onet_bons_pckt_cnt        ,0) as bigint        ) mms_onet_bons_pckt_cnt
  ,cast(coalesce(mms_onet_amt                  ,0) as decimal(18,4) ) mms_onet_amt
  ,cast(coalesce(mms_onet_bons_pckt_amt        ,0) as decimal(18,4) ) mms_onet_bons_pckt_amt
  ,cast(coalesce(mms_onet_pckt_hpff_amt        ,0) as decimal(18,4) ) mms_onet_pckt_hpff_amt
  ,cast(coalesce(mms_onet_nbyte                ,0) as decimal(18,2) ) mms_onet_nbyte
  ,cast(coalesce(mms_onet_pckt_vas_nbyte       ,0) as decimal(18,2) ) mms_onet_pckt_vas_nbyte
  ,cast(coalesce(mms_onet_dr_cnt               ,0) as bigint        ) mms_onet_dr_cnt
  ,cast(coalesce(mms_onet_dom_cnt              ,0) as bigint        ) mms_onet_dom_cnt
  ,cast(coalesce(mms_onet_dom_pckt_vas_cnt     ,0) as bigint        ) mms_onet_dom_pckt_vas_cnt
  ,cast(coalesce(mms_onet_dom_amt              ,0) as decimal(18,4) ) mms_onet_dom_amt
  ,cast(coalesce(mms_onet_dom_nbyte            ,0) as decimal(18,2) ) mms_onet_dom_nbyte
  ,cast(coalesce(mms_onet_dom_pckt_vas_nbyte   ,0) as decimal(18,2) ) mms_onet_dom_pckt_vas_nbyte
  ,cast(coalesce(mms_onet_dom_dr_cnt           ,0) as bigint        ) mms_onet_dom_dr_cnt
  ,cast(coalesce(mms_ofnet_cnt                 ,0) as bigint        ) mms_ofnet_cnt
  ,cast(coalesce(mms_ofnet_pckt_vas_cnt        ,0) as bigint        ) mms_ofnet_pckt_vas_cnt
  ,cast(coalesce(mms_ofnet_bons_pckt_cnt       ,0) as bigint        ) mms_ofnet_bons_pckt_cnt
  ,cast(coalesce(mms_ofnet_amt                 ,0) as decimal(18,4) ) mms_ofnet_amt
  ,cast(coalesce(mms_ofnet_bons_pckt_amt       ,0) as decimal(18,4) ) mms_ofnet_bons_pckt_amt
  ,cast(coalesce(mms_ofnet_pckt_hpff_amt       ,0) as decimal(18,4) ) mms_ofnet_pckt_hpff_amt
  ,cast(coalesce(mms_ofnet_nbyte               ,0) as decimal(18,2) ) mms_ofnet_nbyte
  ,cast(coalesce(mms_ofnet_pckt_vas_nbyte      ,0) as decimal(18,2) ) mms_ofnet_pckt_vas_nbyte
  ,cast(coalesce(mms_ofnet_dr_cnt              ,0) as bigint        ) mms_ofnet_dr_cnt
  ,cast(coalesce(mms_ofnet_dom_cnt             ,0) as bigint        ) mms_ofnet_dom_cnt
  ,cast(coalesce(mms_ofnet_dom_pckt_vas_cnt    ,0) as bigint        ) mms_ofnet_dom_pckt_vas_cnt
  ,cast(coalesce(mms_ofnet_dom_amt             ,0) as decimal(18,4) ) mms_ofnet_dom_amt
  ,cast(coalesce(mms_ofnet_dom_nbyte           ,0) as decimal(18,2) ) mms_ofnet_dom_nbyte
  ,cast(coalesce(mms_ofnet_dom_pckt_vas_nbyte  ,0) as decimal(18,2) ) mms_ofnet_dom_pckt_vas_nbyte
  ,cast(coalesce(mms_ofnet_dom_dr_cnt          ,0) as bigint        ) mms_ofnet_dom_dr_cnt
  ,cast(coalesce(mms_ais_cnt                   ,0) as bigint        ) mms_ais_cnt
  ,cast(coalesce(mms_ais_amt                   ,0) as decimal(18,4) ) mms_ais_amt
  ,cast(coalesce(mms_ais_nbyte                 ,0) as decimal(18,2) ) mms_ais_nbyte
  ,cast(coalesce(mms_ais_dr_cnt                ,0) as bigint        ) mms_ais_dr_cnt
  ,cast(coalesce(mms_dpc_cnt                   ,0) as bigint        ) mms_dpc_cnt
  ,cast(coalesce(mms_dpc_amt                   ,0) as decimal(18,4) ) mms_dpc_amt
  ,cast(coalesce(mms_dpc_nbyte                 ,0) as decimal(18,2) ) mms_dpc_nbyte
  ,cast(coalesce(mms_dpc_dr_cnt                ,0) as bigint        ) mms_dpc_dr_cnt
  ,cast(coalesce(mms_hutch_cnt                 ,0) as bigint        ) mms_hutch_cnt
  ,cast(coalesce(mms_hutch_amt                 ,0) as decimal(18,4) ) mms_hutch_amt
  ,cast(coalesce(mms_hutch_nbyte               ,0) as decimal(18,2) ) mms_hutch_nbyte
  ,cast(coalesce(mms_hutch_dr_cnt              ,0) as bigint        ) mms_hutch_dr_cnt
  ,cast(coalesce(mms_true_cnt                  ,0) as bigint        ) mms_true_cnt
  ,cast(coalesce(mms_true_amt                  ,0) as decimal(18,4) ) mms_true_amt
  ,cast(coalesce(mms_true_nbyte                ,0) as decimal(18,2) ) mms_true_nbyte
  ,cast(coalesce(mms_true_dr_cnt               ,0) as bigint        ) mms_true_dr_cnt
  ,cast(coalesce(mms_inter_cnt                 ,0) as bigint        ) mms_inter_cnt
  ,cast(coalesce(mms_inter_amt                 ,0) as decimal(18,4) ) mms_inter_amt
  ,cast(coalesce(mms_inter_nbyte               ,0) as decimal(18,2) ) mms_inter_nbyte
  ,cast(coalesce(mms_inter_dr_cnt              ,0) as bigint        ) mms_inter_dr_cnt
  ,cast(coalesce(gprs_byte_cnt                 ,0) as bigint        ) gprs_byte_cnt
  ,cast(coalesce(gprs_byte_pckt_vas_cnt        ,0) as bigint        ) gprs_byte_pckt_vas_cnt
  ,cast(coalesce(gprs_byte_bons_pckt_cnt       ,0) as bigint        ) gprs_byte_bons_pckt_cnt
  ,cast(coalesce(gprs_byte_actl_nbyte          ,0) as decimal(18,2) ) gprs_byte_actl_nbyte
  ,cast(coalesce(gprs_byte_nbyte               ,0) as decimal(18,2) ) gprs_byte_nbyte
  ,cast(coalesce(gprs_byte_pckt_vas_nbyte      ,0) as decimal(18,2) ) gprs_byte_pckt_vas_nbyte
  ,cast(coalesce(gprs_byte_bons_pckt_nbyte     ,0) as decimal(18,2) ) gprs_byte_bons_pckt_nbyte
  ,cast(coalesce(gprs_byte_durn                ,0) as bigint        ) gprs_byte_durn
  ,cast(coalesce(gprs_byte_pckt_vas_durn       ,0) as bigint        ) gprs_byte_pckt_vas_durn
  ,cast(coalesce(gprs_byte_bons_pckt_durn      ,0) as bigint        ) gprs_byte_bons_pckt_durn
  ,cast(coalesce(gprs_byte_amt                 ,0) as decimal(18,4) ) gprs_byte_amt
  ,cast(coalesce(gprs_byte_bons_pckt_amt       ,0) as decimal(18,4) ) gprs_byte_bons_pckt_amt
  ,cast(coalesce(gprs_byte_pckt_hpff_amt       ,0) as decimal(18,4) ) gprs_byte_pckt_hpff_amt
  ,cast(coalesce(gprs_tm_cnt                   ,0) as bigint        ) gprs_tm_cnt
  ,cast(coalesce(gprs_tm_pckt_vas_cnt          ,0) as bigint        ) gprs_tm_pckt_vas_cnt
  ,cast(coalesce(gprs_tm_bons_pckt_cnt         ,0) as bigint        ) gprs_tm_bons_pckt_cnt
  ,cast(coalesce(gprs_tm_mou                   ,0) as bigint        ) gprs_tm_mou
  ,cast(coalesce(gprs_tm_pckt_vas_mou          ,0) as bigint        ) gprs_tm_pckt_vas_mou
  ,cast(coalesce(gprs_tm_bons_pckt_mou         ,0) as bigint        ) gprs_tm_bons_pckt_mou
  ,cast(coalesce(gprs_tm_moc                   ,0) as decimal(18,2) ) gprs_tm_moc
  ,cast(coalesce(gprs_tm_pckt_vas_moc          ,0) as decimal(18,2) ) gprs_tm_pckt_vas_moc
  ,cast(coalesce(gprs_tm_bons_pckt_moc         ,0) as decimal(18,2) ) gprs_tm_bons_pckt_moc
  ,cast(coalesce(gprs_tm_durn                  ,0) as bigint        ) gprs_tm_durn
  ,cast(coalesce(gprs_tm_pckt_vas_durn         ,0) as bigint        ) gprs_tm_pckt_vas_durn
  ,cast(coalesce(gprs_tm_bons_pckt_durn        ,0) as bigint        ) gprs_tm_bons_pckt_durn
  ,cast(coalesce(gprs_tm_amt                   ,0) as decimal(18,4) ) gprs_tm_amt
  ,cast(coalesce(gprs_tm_bons_pckt_amt         ,0) as decimal(18,4) ) gprs_tm_bons_pckt_amt
  ,cast(coalesce(gprs_tm_pckt_hpff_amt         ,0) as decimal(18,4) ) gprs_tm_pckt_hpff_amt
  ,cast(coalesce(gprs_tm_nbyte                 ,0) as decimal(18,2) ) gprs_tm_nbyte
  ,cast(coalesce(cpa_sms_cnt                   ,0) as bigint        ) cpa_sms_cnt
  ,cast(coalesce(cpa_sms_amt                   ,0) as decimal(18,4) ) cpa_sms_amt
  ,cast(coalesce(cpa_mms_cnt                   ,0) as bigint        ) cpa_mms_cnt
  ,cast(coalesce(cpa_mms_amt                   ,0) as decimal(18,4) ) cpa_mms_amt
  ,cast(coalesce(cpa_mms_nbyte                 ,0) as decimal(18,2) ) cpa_mms_nbyte
  ,cast(coalesce(cpa_ivr_cnt                   ,0) as bigint        ) cpa_ivr_cnt
  ,cast(coalesce(cpa_ivr_amt                   ,0) as decimal(18,4) ) cpa_ivr_amt
  ,cast(coalesce(cpa_wap_cnt                   ,0) as bigint        ) cpa_wap_cnt
  ,cast(coalesce(cpa_wap_mou                   ,0) as bigint        ) cpa_wap_mou
  ,cast(coalesce(cpa_wap_moc                   ,0) as decimal(18,2) ) cpa_wap_moc
  ,cast(coalesce(cpa_wap_durn                  ,0) as bigint        ) cpa_wap_durn
  ,cast(coalesce(cpa_wap_amt                   ,0) as decimal(18,4) ) cpa_wap_amt
  ,cast(coalesce(cpa_oth_cnt                   ,0) as bigint        ) cpa_oth_cnt
  ,cast(coalesce(cpa_oth_amt                   ,0) as decimal(18,4) ) cpa_oth_amt
  ,cast(coalesce(auditx_cnt                    ,0) as bigint        ) auditx_cnt
  ,cast(coalesce(auditx_mou                    ,0) as bigint        ) auditx_mou
  ,cast(coalesce(auditx_moc                    ,0) as decimal(18,2) ) auditx_moc
  ,cast(coalesce(auditx_durn                   ,0) as bigint        ) auditx_durn
  ,cast(coalesce(auditx_amt                    ,0) as decimal(18,4) ) auditx_amt
  ,cast(coalesce(prem_auditx_cnt               ,0) as bigint        ) prem_auditx_cnt
  ,cast(coalesce(prem_auditx_mou               ,0) as bigint        ) prem_auditx_mou
  ,cast(coalesce(prem_auditx_moc               ,0) as decimal(18,2) ) prem_auditx_moc
  ,cast(coalesce(prem_auditx_durn              ,0) as bigint        ) prem_auditx_durn
  ,cast(coalesce(prem_auditx_amt               ,0) as decimal(18,4) ) prem_auditx_amt
  ,cast(coalesce(rng4u_cnt                     ,0) as bigint        ) rng4u_cnt
  ,cast(coalesce(rng4u_amt                     ,0) as decimal(18,4) ) rng4u_amt
  ,cast(coalesce(atm_sim_cnt                   ,0) as bigint        ) atm_sim_cnt
  ,cast(coalesce(atm_sim_amt                   ,0) as decimal(18,4) ) atm_sim_amt
  ,cast(coalesce(wap_cnt                       ,0) as bigint        ) wap_cnt
  ,cast(coalesce(wap_mou                       ,0) as bigint        ) wap_mou
  ,cast(coalesce(wap_moc                       ,0) as decimal(18,2) ) wap_moc
  ,cast(coalesce(wap_durn                      ,0) as bigint        ) wap_durn
  ,cast(coalesce(wap_amt                       ,0) as decimal(18,4) ) wap_amt
  ,cast(coalesce(vc_mail_cnt                   ,0) as bigint        ) vc_mail_cnt
  ,cast(coalesce(vc_mail_mou                   ,0) as bigint        ) vc_mail_mou
  ,cast(coalesce(vc_mail_moc                   ,0) as decimal(18,2) ) vc_mail_moc
  ,cast(coalesce(vc_mail_durn                  ,0) as bigint        ) vc_mail_durn
  ,cast(coalesce(vc_mail_amt                   ,0) as decimal(18,4) ) vc_mail_amt
  ,cast(coalesce(data_srvc_cnt                 ,0) as bigint        ) data_srvc_cnt
  ,cast(coalesce(data_srvc_amt                 ,0) as decimal(18,4) ) data_srvc_amt
  ,cast(coalesce(gprs3g_byte_cnt               ,0) as bigint        ) gprs3g_byte_cnt
  ,cast(coalesce(gprs3g_byte_kbyte             ,0) as decimal(18,4) ) gprs3g_byte_kbyte
  ,cast(coalesce(gprs3g_byte_actl_kbyte        ,0) as decimal(18,4) ) gprs3g_byte_actl_kbyte
  ,cast(coalesce(gprs3g_byte_durn              ,0) as bigint        ) gprs3g_byte_durn
  ,cast(coalesce(gprs3g_byte_amt               ,0) as decimal(18,4) ) gprs3g_byte_amt
  ,cast(coalesce(gprs3g_tm_cnt                 ,0) as bigint        ) gprs3g_tm_cnt
  ,cast(coalesce(gprs3g_tm_moc                 ,0) as decimal(18,2) ) gprs3g_tm_moc
  ,cast(coalesce(gprs3g_tm_kbyte               ,0) as decimal(18,4) ) gprs3g_tm_kbyte
  ,cast(coalesce(gprs3g_tm_amt                 ,0) as decimal(18,4) ) gprs3g_tm_amt
  ,cast(coalesce(gprs3g_tm_durn                ,0) as bigint        ) gprs3g_tm_durn
  ,cast(coalesce(gprs3g_850_byte_cnt           ,0) as bigint        ) gprs3g_850_byte_cnt
  ,cast(coalesce(gprs3g_850_byte_kbyte         ,0) as decimal(18,4) ) gprs3g_850_byte_kbyte
  ,cast(coalesce(gprs3g_850_byte_actl_kbyte    ,0) as decimal(18,4) ) gprs3g_850_byte_actl_kbyte
  ,cast(coalesce(gprs3g_850_byte_durn          ,0) as bigint        ) gprs3g_850_byte_durn
  ,cast(coalesce(gprs3g_850_byte_amt           ,0) as decimal(18,4) ) gprs3g_850_byte_amt
  ,cast(coalesce(gprs3g_850_tm_cnt             ,0) as bigint        ) gprs3g_850_tm_cnt
  ,cast(coalesce(gprs3g_850_tm_moc             ,0) as decimal(18,2) ) gprs3g_850_tm_moc
  ,cast(coalesce(gprs3g_850_tm_kbyte           ,0) as decimal(18,4) ) gprs3g_850_tm_kbyte
  ,cast(coalesce(gprs3g_850_tm_amt             ,0) as decimal(18,4) ) gprs3g_850_tm_amt
  ,cast(coalesce(gprs3g_850_tm_durn            ,0) as bigint        ) gprs3g_850_tm_durn
  ,cast(coalesce(gprs3g_2100_byte_cnt          ,0) as bigint        ) gprs3g_2100_byte_cnt
  ,cast(coalesce(gprs3g_2100_byte_kbyte        ,0) as decimal(18,4) ) gprs3g_2100_byte_kbyte
  ,cast(coalesce(gprs3g_2100_byte_actl_kbyte   ,0) as decimal(18,4) ) gprs3g_2100_byte_actl_kbyte
  ,cast(coalesce(gprs3g_2100_byte_durn         ,0) as bigint        ) gprs3g_2100_byte_durn
  ,cast(coalesce(gprs3g_2100_byte_amt          ,0) as decimal(18,4) ) gprs3g_2100_byte_amt
  ,cast(coalesce(gprs3g_2100_tm_cnt            ,0) as bigint        ) gprs3g_2100_tm_cnt
  ,cast(coalesce(gprs3g_2100_tm_moc            ,0) as decimal(18,2) ) gprs3g_2100_tm_moc
  ,cast(coalesce(gprs3g_2100_tm_kbyte          ,0) as decimal(18,4) ) gprs3g_2100_tm_kbyte
  ,cast(coalesce(gprs3g_2100_tm_amt            ,0) as decimal(18,4) ) gprs3g_2100_tm_amt
  ,cast(coalesce(gprs3g_2100_tm_durn           ,0) as bigint        ) gprs3g_2100_tm_durn
  ,cast(coalesce(gprs3g_unkn_byte_cnt          ,0) as bigint        ) gprs3g_unkn_byte_cnt
  ,cast(coalesce(gprs3g_unkn_byte_kbyte        ,0) as decimal(18,4) ) gprs3g_unkn_byte_kbyte
  ,cast(coalesce(gprs3g_unkn_byte_actl_kbyte   ,0) as decimal(18,4) ) gprs3g_unkn_byte_actl_kbyte
  ,cast(coalesce(gprs3g_unkn_byte_durn         ,0) as bigint        ) gprs3g_unkn_byte_durn
  ,cast(coalesce(gprs3g_unkn_byte_amt          ,0) as decimal(18,4) ) gprs3g_unkn_byte_amt
  ,cast(coalesce(gprs3g_unkn_tm_cnt            ,0) as bigint        ) gprs3g_unkn_tm_cnt
  ,cast(coalesce(gprs3g_unkn_tm_moc            ,0) as decimal(18,2) ) gprs3g_unkn_tm_moc
  ,cast(coalesce(gprs3g_unkn_tm_kbyte          ,0) as decimal(18,4) ) gprs3g_unkn_tm_kbyte
  ,cast(coalesce(gprs3g_unkn_tm_amt            ,0) as decimal(18,4) ) gprs3g_unkn_tm_amt
  ,cast(coalesce(gprs3g_unkn_tm_durn           ,0) as bigint        ) gprs3g_unkn_tm_durn
  ,cast(coalesce(gprs4g_byte_cnt               ,0) as bigint        ) gprs4g_byte_cnt
  ,cast(coalesce(gprs4g_byte_kbyte             ,0) as decimal(18,4) ) gprs4g_byte_kbyte
  ,cast(coalesce(gprs4g_byte_actl_kbyte        ,0) as decimal(18,4) ) gprs4g_byte_actl_kbyte
  ,cast(coalesce(gprs4g_byte_durn              ,0) as bigint        ) gprs4g_byte_durn
  ,cast(coalesce(gprs4g_byte_amt               ,0) as decimal(18,4) ) gprs4g_byte_amt
  ,cast(coalesce(gprs4g_tm_cnt                 ,0) as bigint        ) gprs4g_tm_cnt
  ,cast(coalesce(gprs4g_tm_moc                 ,0) as decimal(18,2) ) gprs4g_tm_moc
  ,cast(coalesce(gprs4g_tm_kbyte               ,0) as decimal(18,4) ) gprs4g_tm_kbyte
  ,cast(coalesce(gprs4g_tm_amt                 ,0) as decimal(18,4) ) gprs4g_tm_amt
  ,cast(coalesce(gprs4g_tm_durn                ,0) as bigint        ) gprs4g_tm_durn
  ,cast(coalesce(gprs4g_1800_byte_cnt          ,0) as bigint        ) gprs4g_1800_byte_cnt
  ,cast(coalesce(gprs4g_1800_byte_kbyte        ,0) as decimal(18,4) ) gprs4g_1800_byte_kbyte
  ,cast(coalesce(gprs4g_1800_byte_actl_kbyte   ,0) as decimal(18,4) ) gprs4g_1800_byte_actl_kbyte
  ,cast(coalesce(gprs4g_1800_byte_durn         ,0) as bigint        ) gprs4g_1800_byte_durn
  ,cast(coalesce(gprs4g_1800_byte_amt          ,0) as decimal(18,4) ) gprs4g_1800_byte_amt
  ,cast(coalesce(gprs4g_1800_tm_cnt            ,0) as bigint        ) gprs4g_1800_tm_cnt
  ,cast(coalesce(gprs4g_1800_tm_moc            ,0) as decimal(18,2) ) gprs4g_1800_tm_moc
  ,cast(coalesce(gprs4g_1800_tm_kbyte          ,0) as decimal(18,4) ) gprs4g_1800_tm_kbyte
  ,cast(coalesce(gprs4g_1800_tm_amt            ,0) as decimal(18,4) ) gprs4g_1800_tm_amt
  ,cast(coalesce(gprs4g_1800_tm_durn           ,0) as bigint        ) gprs4g_1800_tm_durnmr
  ,cast(coalesce(gprs4g_2100_byte_cnt          ,0) as bigint        ) gprs4g_2100_byte_cnt
  ,cast(coalesce(gprs4g_2100_byte_kbyte        ,0) as decimal(18,4) ) gprs4g_2100_byte_kbyte
  ,cast(coalesce(gprs4g_2100_byte_actl_kbyte   ,0) as decimal(18,4) ) gprs4g_2100_byte_actl_kbyte
  ,cast(coalesce(gprs4g_2100_byte_durn         ,0) as bigint        ) gprs4g_2100_byte_durn
  ,cast(coalesce(gprs4g_2100_byte_amt          ,0) as decimal(18,4) ) gprs4g_2100_byte_amt
  ,cast(coalesce(gprs4g_2100_tm_cnt            ,0) as bigint        ) gprs4g_2100_tm_cnt
  ,cast(coalesce(gprs4g_2100_tm_moc            ,0) as decimal(18,2) ) gprs4g_2100_tm_moc
  ,cast(coalesce(gprs4g_2100_tm_kbyte          ,0) as decimal(18,4) ) gprs4g_2100_tm_kbyte
  ,cast(coalesce(gprs4g_2100_tm_amt            ,0) as decimal(18,4) ) gprs4g_2100_tm_amt
  ,cast(coalesce(gprs4g_2100_tm_durn           ,0) as bigint        ) gprs4g_2100_tm_durn
  ,cast(coalesce(gprs4g_2300_byte_cnt          ,0) as bigint        ) gprs4g_2300_byte_cnt
  ,cast(coalesce(gprs4g_2300_byte_kbyte        ,0) as decimal(18,4) ) gprs4g_2300_byte_kbyte
  ,cast(coalesce(gprs4g_2300_byte_actl_kbyte   ,0) as decimal(18,4) ) gprs4g_2300_byte_actl_kbyte
  ,cast(coalesce(gprs4g_2300_byte_durn         ,0) as bigint        ) gprs4g_2300_byte_durn
  ,cast(coalesce(gprs4g_2300_byte_amt          ,0) as decimal(18,4) ) gprs4g_2300_byte_amt
  ,cast(coalesce(gprs4g_2300_tm_cnt            ,0) as bigint        ) gprs4g_2300_tm_cnt
  ,cast(coalesce(gprs4g_2300_tm_moc            ,0) as decimal(18,2) ) gprs4g_2300_tm_moc
  ,cast(coalesce(gprs4g_2300_tm_kbyte          ,0) as decimal(18,4) ) gprs4g_2300_tm_kbyte
  ,cast(coalesce(gprs4g_2300_tm_amt            ,0) as decimal(18,4) ) gprs4g_2300_tm_amt
  ,cast(coalesce(gprs4g_2300_tm_durn           ,0) as bigint        ) gprs4g_2300_tm_durn
  ,cast(coalesce(gprs4g_unkn_byte_cnt          ,0) as bigint        ) gprs4g_unkn_byte_cnt
  ,cast(coalesce(gprs4g_unkn_byte_kbyte        ,0) as decimal(18,4) ) gprs4g_unkn_byte_kbyte
  ,cast(coalesce(gprs4g_unkn_byte_actl_kbyte   ,0) as decimal(18,4) ) gprs4g_unkn_byte_actl_kbyte
  ,cast(coalesce(gprs4g_unkn_byte_durn         ,0) as bigint        ) gprs4g_unkn_byte_durn
  ,cast(coalesce(gprs4g_unkn_byte_amt          ,0) as decimal(18,4) ) gprs4g_unkn_byte_amt
  ,cast(coalesce(gprs4g_unkn_tm_cnt            ,0) as bigint        ) gprs4g_unkn_tm_cnt
  ,cast(coalesce(gprs4g_unkn_tm_moc            ,0) as decimal(18,2) ) gprs4g_unkn_tm_moc
  ,cast(coalesce(gprs4g_unkn_tm_kbyte          ,0) as decimal(18,4) ) gprs4g_unkn_tm_kbyte
  ,cast(coalesce(gprs4g_unkn_tm_amt            ,0) as decimal(18,4) ) gprs4g_unkn_tm_amt
  ,cast(coalesce(gprs4g_unkn_tm_durn           ,0) as bigint        ) gprs4g_unkn_tm_durn
-- processing columns.
  ,cast('${DATE_DATE} 00:00:00'       as varchar(19))   REC_START_DT
  ,cast('9999-12-31 23:59:59'         as varchar(19))   REC_END_DT
  ,cast('0'                           as bigint)        REC_DELETED_FLAG
  ,cast('${EXECUTION_ID}'             as varchar(10))   CTL_ID
  ,cast('${PROCESS_NAME}'             as varchar(30))   INS_PROC_NAME
  ,cast('${EXECUTION_ID}'             as bigint)        INS_TXF_BATCHID
  ,cast(NULL                          as varchar(30))   UPD_PROC_NAME
  ,cast(NULL                          as bigint)        UPD_TXF_BATCHID
FROM DTPHTA.DAIL_USG_OUT_PRP;


/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_DAIL_USG_OUT_POP_004.sql
#  Project              :  DTAC - AEP
#  Process name         :  IUSAGE_IUSAGE_DAIL_USG_OUT_POP
#  Team                 :  BI
#  Developer            :  Gun T.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 - summary usage postpaid daily.
#  Target Table         :  DTPHTC.DAIL_USG_OUT_POP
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
/* INSERT INTO ${DB_STAGE}.DAIL_USG_OUT_POP_IUSAGE */
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
 (
   acct_id
    ,sbscrpn_id
    ,accs_meth_id
	,ACCS_METH_VAL
    ,comp_cd
	,COMP_SHRT_NM
    ,offer_id
    ,vc_onet_cnt
    ,vc_onet_amt
    ,vc_onet_mou
    ,vc_onet_moc
    ,vc_onet_durn
    ,vc_ofnet_cnt
    ,vc_ofnet_amt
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
    ,vas_amt
    ,sms_onet_cnt
    ,sms_onet_amt
    ,sms_onet_dr_cnt
    ,sms_onet_dr_amt
    ,sms_onet_dom_cnt
    ,sms_onet_dom_amt
    ,sms_onet_dom_dr_cnt
    ,sms_onet_dom_dr_amt
    ,sms_ofnet_cnt
    ,sms_ofnet_amt
    ,sms_ofnet_dr_cnt
    ,sms_ofnet_dr_amt
    ,sms_ofnet_dom_cnt
    ,sms_ofnet_dom_amt
    ,sms_ofnet_dom_dr_cnt
    ,sms_ofnet_dom_dr_amt
    ,sms_ais_cnt
    ,sms_ais_amt
    ,sms_ais_dr_cnt
    ,sms_ais_dr_amt
    ,sms_dpc_cnt
    ,sms_dpc_amt
    ,sms_dpc_dr_cnt
    ,sms_dpc_dr_amt
    ,sms_hutch_cnt
    ,sms_hutch_amt
    ,sms_hutch_dr_cnt
    ,sms_hutch_dr_amt
    ,sms_true_cnt
    ,sms_true_amt
    ,sms_true_dr_cnt
    ,sms_true_dr_amt
    ,sms_inter_cnt
    ,sms_inter_amt
    ,sms_inter_dr_cnt
    ,sms_inter_dr_amt
    ,mms_onet_cnt
    ,mms_onet_amt
    ,mms_onet_nbyte
    ,mms_onet_dr_cnt
    ,mms_onet_dr_amt
    ,mms_onet_dom_cnt
    ,mms_onet_dom_amt
    ,mms_onet_dom_nbyte
    ,mms_onet_dom_dr_cnt
    ,mms_onet_dom_dr_amt
    ,mms_ofnet_cnt
    ,mms_ofnet_amt
    ,mms_ofnet_nbyte
    ,mms_ofnet_dr_cnt
    ,mms_ofnet_dr_amt
    ,mms_ofnet_dom_cnt
    ,mms_ofnet_dom_amt
    ,mms_ofnet_dom_nbyte
    ,mms_ofnet_dom_dr_cnt
    ,mms_ofnet_dom_dr_amt
    ,mms_ais_cnt
    ,mms_ais_amt
    ,mms_ais_nbyte
    ,mms_ais_dr_cnt
    ,mms_ais_dr_amt
    ,mms_dpc_cnt
    ,mms_dpc_amt
    ,mms_dpc_nbyte
    ,mms_dpc_dr_cnt
    ,mms_dpc_dr_amt
    ,mms_hutch_cnt
    ,mms_hutch_amt
    ,mms_hutch_nbyte
    ,mms_hutch_dr_cnt
    ,mms_hutch_dr_amt
    ,mms_true_cnt
    ,mms_true_amt
    ,mms_true_nbyte
    ,mms_true_dr_cnt
    ,mms_true_dr_amt
    ,mms_inter_cnt
    ,mms_inter_amt
    ,mms_inter_nbyte
    ,mms_inter_dr_cnt
    ,mms_inter_dr_amt
    ,gprs_byte_cnt
    ,gprs_byte_actl_nbyte
    ,gprs_byte_nbyte
    ,gprs_byte_durn
    ,gprs_byte_amt
    ,gprs_tm_cnt
    ,gprs_tm_mou
    ,gprs_tm_moc
    ,gprs_tm_durn
    ,gprs_tm_amt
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
    ,execution_id
    ,process_name
    ,call_start_dt
 )
SELECT DISTINCT
   cast(acct_id                     as bigint        ) as acct_id
    ,cast(sbscrpn_id                  as bigint        ) as sbscrpn_id
    ,cast(accs_meth_id                as varchar(30)        ) as accs_meth_id
	,cast(accs_meth_id                as varchar(30)        ) as ACCS_METH_VAL
    ,cast(comp_cd                     as varchar(2)    ) as comp_cd
	,cast(COMP_SHRT_NM				  as varchar(50)   ) as COMP_SHRT_NM
    ,cast(offer_id                    as varchar(10)   ) as offer_id
    ,cast(vc_onet_cnt                 as bigint        ) as vc_onet_cnt
    ,cast(vc_onet_amt                 as decimal(18,4) ) as vc_onet_amt
    ,cast(vc_onet_mou                 as bigint        ) as vc_onet_mou
    ,cast(vc_onet_moc                 as decimal(18,2) ) as vc_onet_moc
    ,cast(vc_onet_durn                as bigint        ) as vc_onet_durn
    ,cast(vc_ofnet_cnt                as bigint        ) as vc_ofnet_cnt
    ,cast(vc_ofnet_amt                as decimal(18,4) ) as vc_ofnet_amt
    ,cast(vc_ofnet_mou                as bigint        ) as vc_ofnet_mou
    ,cast(vc_ofnet_moc                as decimal(18,2) ) as vc_ofnet_moc
    ,cast(vc_ofnet_durn               as bigint        ) as vc_ofnet_durn
    ,cast(vc_ais_cnt                  as bigint        ) as vc_ais_cnt
    ,cast(vc_ais_amt                  as decimal(18,4) ) as vc_ais_amt
    ,cast(vc_ais_mou                  as bigint        ) as vc_ais_mou
    ,cast(vc_ais_moc                  as decimal(18,2) ) as vc_ais_moc
    ,cast(vc_ais_durn                 as bigint        ) as vc_ais_durn
    ,cast(vc_dpc_cnt                  as bigint        ) as vc_dpc_cnt
    ,cast(vc_dpc_amt                  as decimal(18,4) ) as vc_dpc_amt
    ,cast(vc_dpc_mou                  as bigint        ) as vc_dpc_mou
    ,cast(vc_dpc_moc                  as decimal(18,2) ) as vc_dpc_moc
    ,cast(vc_dpc_durn                 as bigint        ) as vc_dpc_durn
    ,cast(vc_dtac_cnt                 as bigint        ) as vc_dtac_cnt
    ,cast(vc_dtac_amt                 as decimal(18,4) ) as vc_dtac_amt
    ,cast(vc_dtac_mou                 as bigint        ) as vc_dtac_mou
    ,cast(vc_dtac_moc                 as decimal(18,2) ) as vc_dtac_moc
    ,cast(vc_dtac_durn                as bigint        ) as vc_dtac_durn
    ,cast(vc_trinet_cnt               as bigint        ) as vc_trinet_cnt
    ,cast(vc_trinet_amt               as decimal(18,4) ) as vc_trinet_amt
    ,cast(vc_trinet_mou               as bigint        ) as vc_trinet_mou
    ,cast(vc_trinet_moc               as decimal(18,2) ) as vc_trinet_moc
    ,cast(vc_trinet_durn              as bigint        ) as vc_trinet_durn
    ,cast(vc_dtn_cnt                  as bigint        ) as vc_dtn_cnt
    ,cast(vc_dtn_amt                  as decimal(18,4) ) as vc_dtn_amt
    ,cast(vc_dtn_mou                  as bigint        ) as vc_dtn_mou
    ,cast(vc_dtn_moc                  as decimal(18,2) ) as vc_dtn_moc
    ,cast(vc_dtn_durn                 as bigint        ) as vc_dtn_durn
    ,cast(vc_hutch_cnt                as bigint        ) as vc_hutch_cnt
    ,cast(vc_hutch_amt                as decimal(18,4) ) as vc_hutch_amt
    ,cast(vc_hutch_mou                as bigint        ) as vc_hutch_mou
    ,cast(vc_hutch_moc                as decimal(18,2) ) as vc_hutch_moc
    ,cast(vc_hutch_durn               as bigint        ) as vc_hutch_durn
    ,cast(vc_true_cnt                 as bigint        ) as vc_true_cnt
    ,cast(vc_true_amt                 as decimal(18,4) ) as vc_true_amt
    ,cast(vc_true_mou                 as bigint        ) as vc_true_mou
    ,cast(vc_true_moc                 as decimal(18,2) ) as vc_true_moc
    ,cast(vc_true_durn                as bigint        ) as vc_true_durn
    ,cast(vc_ttt_cnt                  as bigint        ) as vc_ttt_cnt
    ,cast(vc_ttt_amt                  as decimal(18,4) ) as vc_ttt_amt
    ,cast(vc_ttt_mou                  as bigint        ) as vc_ttt_mou
    ,cast(vc_ttt_moc                  as decimal(18,2) ) as vc_ttt_moc
    ,cast(vc_ttt_durn                 as bigint        ) as vc_ttt_durn
    ,cast(vc_onet_peak1822_cnt        as bigint        ) as vc_onet_peak1822_cnt
    ,cast(vc_onet_peak1822_amt        as decimal(18,4) ) as vc_onet_peak1822_amt
    ,cast(vc_onet_peak1822_mou        as bigint        ) as vc_onet_peak1822_mou
    ,cast(vc_onet_peak1822_moc        as decimal(18,2) ) as vc_onet_peak1822_moc
    ,cast(vc_onet_peak1822_durn       as bigint        ) as vc_onet_peak1822_durn
    ,cast(vc_ofnet_peak1822_cnt       as bigint        ) as vc_ofnet_peak1822_cnt
    ,cast(vc_ofnet_peak1822_amt       as decimal(18,4) ) as vc_ofnet_peak1822_amt
    ,cast(vc_ofnet_peak1822_mou       as bigint        ) as vc_ofnet_peak1822_mou
    ,cast(vc_ofnet_peak1822_moc       as decimal(18,2) ) as vc_ofnet_peak1822_moc
    ,cast(vc_ofnet_peak1822_durn      as bigint        ) as vc_ofnet_peak1822_durn
    ,cast(vc_onet_shrtcall1min_cnt    as bigint        ) as vc_onet_shrtcall1min_cnt
    ,cast(vc_onet_shrtcall1min_amt    as decimal(18,4) ) as vc_onet_shrtcall1min_amt
    ,cast(vc_onet_shrtcall1min_mou    as bigint        ) as vc_onet_shrtcall1min_mou
    ,cast(vc_onet_shrtcall1min_moc    as decimal(18,2) ) as vc_onet_shrtcall1min_moc
    ,cast(vc_onet_shrtcall1min_durn   as bigint        ) as vc_onet_shrtcall1min_durn
    ,cast(vc_ofnet_shrtcall1min_cnt   as bigint        ) as vc_ofnet_shrtcall1min_cnt
    ,cast(vc_ofnet_shrtcall1min_amt   as decimal(18,4) ) as vc_ofnet_shrtcall1min_amt
    ,cast(vc_ofnet_shrtcall1min_mou   as bigint        ) as vc_ofnet_shrtcall1min_mou
    ,cast(vc_ofnet_shrtcall1min_moc   as decimal(18,2) ) as vc_ofnet_shrtcall1min_moc
    ,cast(vc_ofnet_shrtcall1min_durn  as bigint        ) as vc_ofnet_shrtcall1min_durn
    ,cast(vc_onet_shrtcall3min_cnt    as bigint        ) as vc_onet_shrtcall3min_cnt
    ,cast(vc_onet_shrtcall3min_amt    as decimal(18,4) ) as vc_onet_shrtcall3min_amt
    ,cast(vc_onet_shrtcall3min_mou    as bigint        ) as vc_onet_shrtcall3min_mou
    ,cast(vc_onet_shrtcall3min_moc    as decimal(18,2) ) as vc_onet_shrtcall3min_moc
    ,cast(vc_onet_shrtcall3min_durn   as bigint        ) as vc_onet_shrtcall3min_durn
    ,cast(vc_ofnet_shrtcall3min_cnt   as bigint        ) as vc_ofnet_shrtcall3min_cnt
    ,cast(vc_ofnet_shrtcall3min_amt   as decimal(18,4) ) as vc_ofnet_shrtcall3min_amt
    ,cast(vc_ofnet_shrtcall3min_mou   as bigint        ) as vc_ofnet_shrtcall3min_mou
    ,cast(vc_ofnet_shrtcall3min_moc   as decimal(18,2) ) as vc_ofnet_shrtcall3min_moc
    ,cast(vc_ofnet_shrtcall3min_durn  as bigint        ) as vc_ofnet_shrtcall3min_durn
    ,cast(vc_freecall_cnt             as bigint        ) as vc_freecall_cnt
    ,cast(vc_freecall_mou             as bigint        ) as vc_freecall_mou
    ,cast(vc_freecall_moc             as decimal(18,2) ) as vc_freecall_moc
    ,cast(vc_freecall_durn            as bigint        ) as vc_freecall_durn
    ,cast(vc_freenumb_cnt             as bigint        ) as vc_freenumb_cnt
    ,cast(vc_freenumb_mou             as bigint        ) as vc_freenumb_mou
    ,cast(vc_freenumb_moc             as decimal(18,2) ) as vc_freenumb_moc
    ,cast(vc_freenumb_durn            as bigint        ) as vc_freenumb_durn
    ,cast(ir_vc_cnt                   as bigint        ) as ir_vc_cnt
    ,cast(ir_vc_amt                   as decimal(18,4) ) as ir_vc_amt
    ,cast(ir_vc_mou                   as bigint        ) as ir_vc_mou
    ,cast(ir_vc_moc                   as decimal(18,2) ) as ir_vc_moc
    ,cast(ir_vc_durn                  as bigint        ) as ir_vc_durn
    ,cast(ir_sms_cnt                  as bigint        ) as ir_sms_cnt
    ,cast(ir_sms_amt                  as decimal(18,4) ) as ir_sms_amt
    ,cast(ir_gprs_cnt                 as bigint        ) as ir_gprs_cnt
    ,cast(ir_gprs_amt                 as decimal(18,4) ) as ir_gprs_amt
    ,cast(ir_gprs_nbyte               as decimal(18,2) ) as ir_gprs_nbyte
    ,cast(ir_gprs_durn                as bigint        ) as ir_gprs_durn
    ,cast(idd_cat_cnt                 as bigint        ) as idd_cat_cnt
    ,cast(idd_cat_amt                 as decimal(18,4) ) as idd_cat_amt
    ,cast(idd_cat_mou                 as bigint        ) as idd_cat_mou
    ,cast(idd_cat_moc                 as decimal(18,2) ) as idd_cat_moc
    ,cast(idd_cat_durn                as bigint        ) as idd_cat_durn
    ,cast(idd_tot_cnt                 as bigint        ) as idd_tot_cnt
    ,cast(idd_tot_amt                 as decimal(18,4) ) as idd_tot_amt
    ,cast(idd_tot_mou                 as bigint        ) as idd_tot_mou
    ,cast(idd_tot_moc                 as decimal(18,2) ) as idd_tot_moc
    ,cast(idd_tot_durn                as bigint        ) as idd_tot_durn
    ,cast(idd_dtn_cnt                 as bigint        ) as idd_dtn_cnt
    ,cast(idd_dtn_amt                 as decimal(18,4) ) as idd_dtn_amt
    ,cast(idd_dtn_mou                 as bigint        ) as idd_dtn_mou
    ,cast(idd_dtn_moc                 as decimal(18,2) ) as idd_dtn_moc
    ,cast(idd_dtn_durn                as bigint        ) as idd_dtn_durn
    ,cast(vas_cnt                     as bigint        ) as vas_cnt
    ,cast(vas_amt                     as decimal(18,4) ) as vas_amt
    ,cast(sms_onet_cnt                as bigint        ) as sms_onet_cnt
    ,cast(sms_onet_amt                as decimal(18,4) ) as sms_onet_amt
    ,cast(sms_onet_dr_cnt             as bigint        ) as sms_onet_dr_cnt
    ,cast(sms_onet_dr_amt             as decimal(18,4) ) as sms_onet_dr_amt
    ,cast(sms_onet_dom_cnt            as bigint        ) as sms_onet_dom_cnt
    ,cast(sms_onet_dom_amt            as decimal(18,4) ) as sms_onet_dom_amt
    ,cast(sms_onet_dom_dr_cnt         as bigint        ) as sms_onet_dom_dr_cnt
    ,cast(sms_onet_dom_dr_amt         as decimal(18,4) ) as sms_onet_dom_dr_amt
    ,cast(sms_ofnet_cnt               as bigint        ) as sms_ofnet_cnt
    ,cast(sms_ofnet_amt               as decimal(18,4) ) as sms_ofnet_amt
    ,cast(sms_ofnet_dr_cnt            as bigint        ) as sms_ofnet_dr_cnt
    ,cast(sms_ofnet_dr_amt            as decimal(18,4) ) as sms_ofnet_dr_amt
    ,cast(sms_ofnet_dom_cnt           as bigint        ) as sms_ofnet_dom_cnt
    ,cast(sms_ofnet_dom_amt           as decimal(18,4) ) as sms_ofnet_dom_amt
    ,cast(sms_ofnet_dom_dr_cnt        as bigint        ) as sms_ofnet_dom_dr_cnt
    ,cast(sms_ofnet_dom_dr_amt        as decimal(18,4) ) as sms_ofnet_dom_dr_amt
    ,cast(sms_ais_cnt                 as bigint        ) as sms_ais_cnt
    ,cast(sms_ais_amt                 as decimal(18,4) ) as sms_ais_amt
    ,cast(sms_ais_dr_cnt              as bigint        ) as sms_ais_dr_cnt
    ,cast(sms_ais_dr_amt              as decimal(18,4) ) as sms_ais_dr_amt
    ,cast(sms_dpc_cnt                 as bigint        ) as sms_dpc_cnt
    ,cast(sms_dpc_amt                 as decimal(18,4) ) as sms_dpc_amt
    ,cast(sms_dpc_dr_cnt              as bigint        ) as sms_dpc_dr_cnt
    ,cast(sms_dpc_dr_amt              as decimal(18,4) ) as sms_dpc_dr_amt
    ,cast(sms_hutch_cnt               as bigint        ) as sms_hutch_cnt
    ,cast(sms_hutch_amt               as decimal(18,4) ) as sms_hutch_amt
    ,cast(sms_hutch_dr_cnt            as bigint        ) as sms_hutch_dr_cnt
    ,cast(sms_hutch_dr_amt            as decimal(18,4) ) as sms_hutch_dr_amt
    ,cast(sms_true_cnt                as bigint        ) as sms_true_cnt
    ,cast(sms_true_amt                as decimal(18,4) ) as sms_true_amt
    ,cast(sms_true_dr_cnt             as bigint        ) as sms_true_dr_cnt
    ,cast(sms_true_dr_amt             as decimal(18,4) ) as sms_true_dr_amt
    ,cast(sms_inter_cnt               as bigint        ) as sms_inter_cnt
    ,cast(sms_inter_amt               as decimal(18,4) ) as sms_inter_amt
    ,cast(sms_inter_dr_cnt            as bigint        ) as sms_inter_dr_cnt
    ,cast(sms_inter_dr_amt            as decimal(18,4) ) as sms_inter_dr_amt
    ,cast(mms_onet_cnt                as bigint        ) as mms_onet_cnt
    ,cast(mms_onet_amt                as decimal(18,4) ) as mms_onet_amt
    ,cast(mms_onet_nbyte              as decimal(18,2) ) as mms_onet_nbyte
    ,cast(mms_onet_dr_cnt             as bigint        ) as mms_onet_dr_cnt
    ,cast(mms_onet_dr_amt             as decimal(18,4) ) as mms_onet_dr_amt
    ,cast(mms_onet_dom_cnt            as bigint        ) as mms_onet_dom_cnt
    ,cast(mms_onet_dom_amt            as decimal(18,4) ) as mms_onet_dom_amt
    ,cast(mms_onet_dom_nbyte          as decimal(18,2) ) as mms_onet_dom_nbyte
    ,cast(mms_onet_dom_dr_cnt         as bigint        ) as mms_onet_dom_dr_cnt
    ,cast(mms_onet_dom_dr_amt         as decimal(18,4) ) as mms_onet_dom_dr_amt
    ,cast(mms_ofnet_cnt               as bigint        ) as mms_ofnet_cnt
    ,cast(mms_ofnet_amt               as decimal(18,4) ) as mms_ofnet_amt
    ,cast(mms_ofnet_nbyte             as decimal(18,2) ) as mms_ofnet_nbyte
    ,cast(mms_ofnet_dr_cnt            as bigint        ) as mms_ofnet_dr_cnt
    ,cast(mms_ofnet_dr_amt            as decimal(18,4) ) as mms_ofnet_dr_amt
    ,cast(mms_ofnet_dom_cnt           as bigint        ) as mms_ofnet_dom_cnt
    ,cast(mms_ofnet_dom_amt           as decimal(18,4) ) as mms_ofnet_dom_amt
    ,cast(mms_ofnet_dom_nbyte         as decimal(18,2) ) as mms_ofnet_dom_nbyte
    ,cast(mms_ofnet_dom_dr_cnt        as bigint        ) as mms_ofnet_dom_dr_cnt
    ,cast(mms_ofnet_dom_dr_amt        as decimal(18,4) ) as mms_ofnet_dom_dr_amt
    ,cast(mms_ais_cnt                 as bigint        ) as mms_ais_cnt
    ,cast(mms_ais_amt                 as decimal(18,4) ) as mms_ais_amt
    ,cast(mms_ais_nbyte               as decimal(18,2) ) as mms_ais_nbyte
    ,cast(mms_ais_dr_cnt              as bigint        ) as mms_ais_dr_cnt
    ,cast(mms_ais_dr_amt              as decimal(18,4) ) as mms_ais_dr_amt
    ,cast(mms_dpc_cnt                 as bigint        ) as mms_dpc_cnt
    ,cast(mms_dpc_amt                 as decimal(18,4) ) as mms_dpc_amt
    ,cast(mms_dpc_nbyte               as decimal(18,2) ) as mms_dpc_nbyte
    ,cast(mms_dpc_dr_cnt              as bigint        ) as mms_dpc_dr_cnt
    ,cast(mms_dpc_dr_amt              as decimal(18,4) ) as mms_dpc_dr_amt
    ,cast(mms_hutch_cnt               as bigint        ) as mms_hutch_cnt
    ,cast(mms_hutch_amt               as decimal(18,4) ) as mms_hutch_amt
    ,cast(mms_hutch_nbyte             as decimal(18,2) ) as mms_hutch_nbyte
    ,cast(mms_hutch_dr_cnt            as bigint        ) as mms_hutch_dr_cnt
    ,cast(mms_hutch_dr_amt            as decimal(18,4) ) as mms_hutch_dr_amt
    ,cast(mms_true_cnt                as bigint        ) as mms_true_cnt
    ,cast(mms_true_amt                as decimal(18,4) ) as mms_true_amt
    ,cast(mms_true_nbyte              as decimal(18,2) ) as mms_true_nbyte
    ,cast(mms_true_dr_cnt             as bigint        ) as mms_true_dr_cnt
    ,cast(mms_true_dr_amt             as decimal(18,4) ) as mms_true_dr_amt
    ,cast(mms_inter_cnt               as bigint        ) as mms_inter_cnt
    ,cast(mms_inter_amt               as decimal(18,4) ) as mms_inter_amt
    ,cast(mms_inter_nbyte             as decimal(18,2) ) as mms_inter_nbyte
    ,cast(mms_inter_dr_cnt            as bigint        ) as mms_inter_dr_cnt
    ,cast(mms_inter_dr_amt            as decimal(18,4) ) as mms_inter_dr_amt
    ,cast(gprs_byte_cnt               as bigint        ) as gprs_byte_cnt
    ,cast(gprs_byte_actl_nbyte        as decimal(18,2) ) as gprs_byte_actl_nbyte
    ,cast(gprs_byte_nbyte             as decimal(18,2) ) as gprs_byte_nbyte
    ,cast(gprs_byte_durn              as bigint        ) as gprs_byte_durn
    ,cast(gprs_byte_amt               as decimal(18,4) ) as gprs_byte_amt
    ,cast(gprs_tm_cnt                 as bigint        ) as gprs_tm_cnt
    ,cast(gprs_tm_mou                 as bigint        ) as gprs_tm_mou
    ,cast(gprs_tm_moc                 as decimal(18,2) ) as gprs_tm_moc
    ,cast(gprs_tm_durn                as bigint        ) as gprs_tm_durn
    ,cast(gprs_tm_amt                 as decimal(18,4) ) as gprs_tm_amt
    ,cast(gprs_tm_nbyte               as decimal(18,2) ) as gprs_tm_nbyte
    ,cast(cpa_sms_cnt                 as bigint        ) as cpa_sms_cnt
    ,cast(cpa_sms_amt                 as decimal(18,4) ) as cpa_sms_amt
    ,cast(cpa_mms_cnt                 as bigint        ) as cpa_mms_cnt
    ,cast(cpa_mms_amt                 as decimal(18,4) ) as cpa_mms_amt
    ,cast(cpa_mms_nbyte               as decimal(18,2) ) as cpa_mms_nbyte
    ,cast(cpa_ivr_cnt                 as bigint        ) as cpa_ivr_cnt
    ,cast(cpa_ivr_amt                 as decimal(18,4) ) as cpa_ivr_amt
    ,cast(cpa_wap_cnt                 as bigint        ) as cpa_wap_cnt
    ,cast(cpa_wap_mou                 as bigint        ) as cpa_wap_mou
    ,cast(cpa_wap_moc                 as decimal(18,2) ) as cpa_wap_moc
    ,cast(cpa_wap_durn                as bigint        ) as cpa_wap_durn
    ,cast(cpa_wap_amt                 as decimal(18,4) ) as cpa_wap_amt
    ,cast(cpa_oth_cnt                 as bigint        ) as cpa_oth_cnt
    ,cast(cpa_oth_amt                 as decimal(18,4) ) as cpa_oth_amt
    ,cast(auditx_cnt                  as bigint        ) as auditx_cnt
    ,cast(auditx_mou                  as bigint        ) as auditx_mou
    ,cast(auditx_moc                  as decimal(18,2) ) as auditx_moc
    ,cast(auditx_durn                 as bigint        ) as auditx_durn
    ,cast(auditx_amt                  as decimal(18,4) ) as auditx_amt
    ,cast(prem_auditx_cnt             as bigint        ) as prem_auditx_cnt
    ,cast(prem_auditx_mou             as bigint        ) as prem_auditx_mou
    ,cast(prem_auditx_moc             as decimal(18,2) ) as prem_auditx_moc
    ,cast(prem_auditx_durn            as bigint        ) as prem_auditx_durn
    ,cast(prem_auditx_amt             as decimal(18,4) ) as prem_auditx_amt
    ,cast(rng4u_cnt                   as bigint        ) as rng4u_cnt
    ,cast(rng4u_amt                   as decimal(18,4) ) as rng4u_amt
    ,cast(atm_sim_cnt                 as bigint        ) as atm_sim_cnt
    ,cast(atm_sim_amt                 as decimal(18,4) ) as atm_sim_amt
    ,cast(wap_cnt                     as bigint        ) as wap_cnt
    ,cast(wap_mou                     as bigint        ) as wap_mou
    ,cast(wap_moc                     as decimal(18,2) ) as wap_moc
    ,cast(wap_durn                    as bigint        ) as wap_durn
    ,cast(wap_amt                     as decimal(18,4) ) as wap_amt
    ,cast(vc_mail_cnt                 as bigint        ) as vc_mail_cnt
    ,cast(vc_mail_mou                 as bigint        ) as vc_mail_mou
    ,cast(vc_mail_moc                 as decimal(18,2) ) as vc_mail_moc
    ,cast(vc_mail_durn                as bigint        ) as vc_mail_durn
    ,cast(vc_mail_amt                 as decimal(18,4) ) as vc_mail_amt
    ,cast(data_srvc_cnt               as bigint        ) as data_srvc_cnt
    ,cast(data_srvc_amt               as decimal(18,4) ) as data_srvc_amt
    ,cast(gprs3g_byte_cnt             as bigint        ) as gprs3g_byte_cnt
    ,cast(gprs3g_byte_kbyte           as decimal(18,4) ) as gprs3g_byte_kbyte
    ,cast(gprs3g_byte_actl_kbyte      as decimal(18,4) ) as gprs3g_byte_actl_kbyte
    ,cast(gprs3g_byte_durn            as bigint        ) as gprs3g_byte_durn
    ,cast(gprs3g_byte_amt             as decimal(18,4) ) as gprs3g_byte_amt
    ,cast(gprs3g_tm_cnt               as bigint        ) as gprs3g_tm_cnt
    ,cast(gprs3g_tm_moc               as decimal(18,2) ) as gprs3g_tm_moc
    ,cast(gprs3g_tm_kbyte             as decimal(18,4) ) as gprs3g_tm_kbyte
    ,cast(gprs3g_tm_amt               as decimal(18,4) ) as gprs3g_tm_amt
    ,cast(gprs3g_tm_durn              as bigint        ) as gprs3g_tm_durn
    ,cast(gprs3g_850_byte_cnt         as bigint        ) as gprs3g_850_byte_cnt
    ,cast(gprs3g_850_byte_kbyte       as decimal(18,4) ) as gprs3g_850_byte_kbyte
    ,cast(gprs3g_850_byte_actl_kbyte  as decimal(18,4) ) as gprs3g_850_byte_actl_kbyte
    ,cast(gprs3g_850_byte_durn        as bigint        ) as gprs3g_850_byte_durn
    ,cast(gprs3g_850_byte_amt         as decimal(18,4) ) as gprs3g_850_byte_amt
    ,cast(gprs3g_850_tm_cnt           as bigint        ) as gprs3g_850_tm_cnt
    ,cast(gprs3g_850_tm_moc           as decimal(18,2) ) as gprs3g_850_tm_moc
    ,cast(gprs3g_850_tm_kbyte         as decimal(18,4) ) as gprs3g_850_tm_kbyte
    ,cast(gprs3g_850_tm_amt           as decimal(18,4) ) as gprs3g_850_tm_amt
    ,cast(gprs3g_850_tm_durn          as bigint        ) as gprs3g_850_tm_durn
    ,cast(gprs3g_2100_byte_cnt        as bigint        ) as gprs3g_2100_byte_cnt
    ,cast(gprs3g_2100_byte_kbyte      as decimal(18,4) ) as gprs3g_2100_byte_kbyte
    ,cast(gprs3g_2100_byte_actl_kbyte as decimal(18,4) ) as gprs3g_2100_byte_actl_kbyte
    ,cast(gprs3g_2100_byte_durn       as bigint        ) as gprs3g_2100_byte_durn
    ,cast(gprs3g_2100_byte_amt        as decimal(18,4) ) as gprs3g_2100_byte_amt
    ,cast(gprs3g_2100_tm_cnt          as bigint        ) as gprs3g_2100_tm_cnt
    ,cast(gprs3g_2100_tm_moc          as decimal(18,2) ) as gprs3g_2100_tm_moc
    ,cast(gprs3g_2100_tm_kbyte        as decimal(18,4) ) as gprs3g_2100_tm_kbyte
    ,cast(gprs3g_2100_tm_amt          as decimal(18,4) ) as gprs3g_2100_tm_amt
    ,cast(gprs3g_2100_tm_durn         as bigint        ) as gprs3g_2100_tm_durn
    ,cast(gprs3g_unkn_byte_cnt        as bigint        ) as gprs3g_unkn_byte_cnt
    ,cast(gprs3g_unkn_byte_kbyte      as decimal(18,4) ) as gprs3g_unkn_byte_kbyte
    ,cast(gprs3g_unkn_byte_actl_kbyte as decimal(18,4) ) as gprs3g_unkn_byte_actl_kbyte
    ,cast(gprs3g_unkn_byte_durn       as bigint        ) as gprs3g_unkn_byte_durn
    ,cast(gprs3g_unkn_byte_amt        as decimal(18,4) ) as gprs3g_unkn_byte_amt
    ,cast(gprs3g_unkn_tm_cnt          as bigint        ) as gprs3g_unkn_tm_cnt
    ,cast(gprs3g_unkn_tm_moc          as decimal(18,2) ) as gprs3g_unkn_tm_moc
    ,cast(gprs3g_unkn_tm_kbyte        as decimal(18,4) ) as gprs3g_unkn_tm_kbyte
    ,cast(gprs3g_unkn_tm_amt          as decimal(18,4) ) as gprs3g_unkn_tm_amt
    ,cast(gprs3g_unkn_tm_durn         as bigint        ) as gprs3g_unkn_tm_durn
    ,cast(gprs4g_byte_cnt             as bigint        ) as gprs4g_byte_cnt
    ,cast(gprs4g_byte_kbyte           as decimal(18,4) ) as gprs4g_byte_kbyte
    ,cast(gprs4g_byte_actl_kbyte      as decimal(18,4) ) as gprs4g_byte_actl_kbyte
    ,cast(gprs4g_byte_durn            as bigint        ) as gprs4g_byte_durn
    ,cast(gprs4g_byte_amt             as decimal(18,4) ) as gprs4g_byte_amt
    ,cast(gprs4g_tm_cnt               as bigint        ) as gprs4g_tm_cnt
    ,cast(gprs4g_tm_moc               as decimal(18,2) ) as gprs4g_tm_moc
    ,cast(gprs4g_tm_kbyte             as decimal(18,4) ) as gprs4g_tm_kbyte
    ,cast(gprs4g_tm_amt               as decimal(18,4) ) as gprs4g_tm_amt
    ,cast(gprs4g_tm_durn              as bigint        ) as gprs4g_tm_durn
    ,cast(gprs4g_1800_byte_cnt        as bigint        ) as gprs4g_1800_byte_cnt
    ,cast(gprs4g_1800_byte_kbyte      as decimal(18,4) ) as gprs4g_1800_byte_kbyte
    ,cast(gprs4g_1800_byte_actl_kbyte as decimal(18,4) ) as gprs4g_1800_byte_actl_kbyte
    ,cast(gprs4g_1800_byte_durn       as bigint        ) as gprs4g_1800_byte_durn
    ,cast(gprs4g_1800_byte_amt        as decimal(18,4) ) as gprs4g_1800_byte_amt
    ,cast(gprs4g_1800_tm_cnt          as bigint        ) as gprs4g_1800_tm_cnt
    ,cast(gprs4g_1800_tm_moc          as decimal(18,2) ) as gprs4g_1800_tm_moc
    ,cast(gprs4g_1800_tm_kbyte        as decimal(18,4) ) as gprs4g_1800_tm_kbyte
    ,cast(gprs4g_1800_tm_amt          as decimal(18,4) ) as gprs4g_1800_tm_amt
    ,cast(gprs4g_1800_tm_durn         as bigint        ) as gprs4g_1800_tm_durn
    ,cast(gprs4g_2100_byte_cnt        as bigint        ) as gprs4g_2100_byte_cnt
    ,cast(gprs4g_2100_byte_kbyte      as decimal(18,4) ) as gprs4g_2100_byte_kbyte
    ,cast(gprs4g_2100_byte_actl_kbyte as decimal(18,4) ) as gprs4g_2100_byte_actl_kbyte
    ,cast(gprs4g_2100_byte_durn       as bigint        ) as gprs4g_2100_byte_durn
    ,cast(gprs4g_2100_byte_amt        as decimal(18,4) ) as gprs4g_2100_byte_amt
    ,cast(gprs4g_2100_tm_cnt          as bigint        ) as gprs4g_2100_tm_cnt
    ,cast(gprs4g_2100_tm_moc          as decimal(18,2) ) as gprs4g_2100_tm_moc
    ,cast(gprs4g_2100_tm_kbyte        as decimal(18,4) ) as gprs4g_2100_tm_kbyte
    ,cast(gprs4g_2100_tm_amt          as decimal(18,4) ) as gprs4g_2100_tm_amt
    ,cast(gprs4g_2100_tm_durn         as bigint        ) as gprs4g_2100_tm_durn
    ,cast(gprs4g_2300_byte_cnt        as bigint        ) as gprs4g_2300_byte_cnt
    ,cast(gprs4g_2300_byte_kbyte      as decimal(18,2) ) as gprs4g_2300_byte_kbyte
    ,cast(gprs4g_2300_byte_actl_kbyte as decimal(18,2) ) as gprs4g_2300_byte_actl_kbyte
    ,cast(gprs4g_2300_byte_durn       as bigint        ) as gprs4g_2300_byte_durn
    ,cast(gprs4g_2300_byte_amt        as decimal(18,4) ) as gprs4g_2300_byte_amt
    ,cast(gprs4g_2300_tm_cnt          as bigint        ) as gprs4g_2300_tm_cnt
    ,cast(gprs4g_2300_tm_moc          as decimal(18,2) ) as gprs4g_2300_tm_moc
    ,cast(gprs4g_2300_tm_kbyte        as decimal(18,4) ) as gprs4g_2300_tm_kbyte
    ,cast(gprs4g_2300_tm_amt          as decimal(18,4) ) as gprs4g_2300_tm_amt
    ,cast(gprs4g_2300_tm_durn         as bigint        ) as gprs4g_2300_tm_durn
    ,cast(gprs4g_unkn_byte_cnt        as bigint        ) as gprs4g_unkn_byte_cnt
    ,cast(gprs4g_unkn_byte_kbyte      as decimal(18,4) ) as gprs4g_unkn_byte_kbyte
    ,cast(gprs4g_unkn_byte_actl_kbyte as decimal(18,4) ) as gprs4g_unkn_byte_actl_kbyte
    ,cast(gprs4g_unkn_byte_durn       as bigint        ) as gprs4g_unkn_byte_durn
    ,cast(gprs4g_unkn_byte_amt        as decimal(18,4) ) as gprs4g_unkn_byte_amt
    ,cast(gprs4g_unkn_tm_cnt          as bigint        ) as gprs4g_unkn_tm_cnt
    ,cast(gprs4g_unkn_tm_moc          as decimal(18,2) ) as gprs4g_unkn_tm_moc
    ,cast(gprs4g_unkn_tm_kbyte        as decimal(18,4) ) as gprs4g_unkn_tm_kbyte
    ,cast(gprs4g_unkn_tm_amt          as decimal(18,4) ) as gprs4g_unkn_tm_amt
    ,cast(gprs4g_unkn_tm_durn         as bigint        ) as gprs4g_unkn_tm_durn
  -- processing columns.
    ,to_timestamp('${DATE_DATE} 00:00:00','yyyy-MM-dd HH:mm:ss')  as REC_START_DT
    ,to_timestamp('9999-12-31 23:59:59','yyyy-MM-dd HH:mm:ss')    as REC_END_DT
    ,cast('0'                         as bigint)                  as REC_DELETED_FLAG
    ,cast('${EXECUTION_ID}'           as varchar(10))             as CTL_ID
    ,cast('${PROCESS_NAME}'           as varchar(30))             as INS_PROC_NAME
    ,cast('${EXECUTION_ID}'           as bigint)                  as INS_TXF_BATCHID
    ,cast(NULL                        as varchar(30))             as UPD_PROC_NAME
    ,cast(NULL                        as bigint)                  as UPD_TXF_BATCHID
    ,cast(${EXECUTION_ID}             as bigint)                  as execution_id
    ,cast('${PROCESS_NAME}'           as varchar(600))            as process_name
    ,cast(call_start_dt               as varchar(10))             as call_start_dt
FROM DTPHTA.DAIL_USG_OUT_POP;


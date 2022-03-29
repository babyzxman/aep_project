/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_USG_A_POCKET_USAGE_DAILY_002.sql
#  Project              :  DTAC - AEP
#  Process name         :  IUSAGE_USG_A_POCKET_USAGE_DAILY
#  Team                 :  BI
#  Developer        	:  Thanyalak S.
#  SA                   :  Ugrite Hita
#  Description       	:  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose             	:  SQL Script to load T3
#  Target Table     	:  DTPHTC.USG_A_POCKET_USAGE_DAILY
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
#  1.0     Gun T.            2021-01-21         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
ALTER TABLE DTPHTC.USG_A_POCKET_USAGE_DAILY DROP IF EXISTS PARTITION (DATA_DT='${DATE_DATE}');

-- lot : 0 
INSERT INTO DTPHTC.USG_A_POCKET_USAGE_DAILY PARTITION(DATA_DT=CAST('${DATE_DATE}' AS VARCHAR(10)))
SELECT
   cast(a.ntwk_acty_start_dt   as varchar(10))  as ntwk_acty_start_dt
  ,a.ntwrk_acty_rerated_ind
  ,a.chrgd_sbscrpn_id
  ,cast(a.chrgd_acct_id        as varchar(50))  as chrgd_acct_id
  ,cast(a.chrgd_accs_meth_id   as varchar(50))  as chrgd_accs_meth_id
  ,cast(a.pre_pst_now_pmt_cd   as varchar(50))  as pre_pst_now_pmt_cd
  ,cast(a.usg_srvc_prod_id     as varchar(50))  as usg_srvc_prod_id
  ,cast(b.main_offer_id        as varchar(50))  as chrgd_offer_id
  ,cast(b.chrgd_prod_id        as varchar(50))  as chrgd_prod_id
  ,cast(a.contnt_app_cd        as varchar(100)) as contnt_app_cd
  ,cast(a.contnt_item_prod_id  as varchar(100)) as contnt_item_prod_id
  ,cast(a.trmng_hm_ntwk_opr_id as varchar(50))  as trmng_hm_ntwk_opr_id
  ,cast(b.defnd_val_id         as varchar(50))  as pock_cd
  ,cast(a.bll_cycl_id          as varchar(50))  as bll_cycl_id
  ,a.adjustment_flag
  ,sum(coalesce(b.defnd_val_chrg_dur_meas,0))       as defnd_val_chrg_dur_meas
  ,cast(b.defnd_val_chrg_dur_uom_cd as varchar(50)) as defnd_val_chrg_dur_uom_cd
  ,sum(coalesce(b.sub_acct_chrg_amt,0))             as sub_acct_chrg_amt
  ,cast(b.sub_acct_chrg_uom_cd as varchar(50))      as sub_acct_chrg_uom_cd
  ,${EXECUTION_ID}                                  as execution_id
  ,cast(b.usg_type_cd          as varchar(20))      as usg_type_cd
 FROM ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1     AS A
 INNER JOIN /*+ shuffle */
      ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2     AS B
 ON a.ntwrk_actvty_id         = B.ntwk_acty_id
   AND a.ntwk_acty_start_dttm = B.ntwk_acty_start_dttm
   AND a.actvty_tmstmp        = B.actvty_tmstmp
   AND a.pre_pst_now_pmt_cd   = B.pre_pst_now_pmt_cd
   AND a.data_dt = b.data_dt
 WHERE  a.lot = 0
    AND b.lot = 0
 GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,17,19,20,21;

REFRESH ${DB_COMMON}.USG_A_POCKET_USAGE_DAILY;

-- lot : 1
INSERT INTO DTPHTC.USG_A_POCKET_USAGE_DAILY PARTITION(DATA_DT=CAST('${DATE_DATE}' AS VARCHAR(10)))
SELECT
   cast(a.ntwk_acty_start_dt   as varchar(10))  as ntwk_acty_start_dt
  ,a.ntwrk_acty_rerated_ind
  ,a.chrgd_sbscrpn_id
  ,cast(a.chrgd_acct_id        as varchar(50))  as chrgd_acct_id
  ,cast(a.chrgd_accs_meth_id   as varchar(50))  as chrgd_accs_meth_id
  ,cast(a.pre_pst_now_pmt_cd   as varchar(50))  as pre_pst_now_pmt_cd
  ,cast(a.usg_srvc_prod_id     as varchar(50))  as usg_srvc_prod_id
  ,cast(b.main_offer_id        as varchar(50))  as chrgd_offer_id
  ,cast(b.chrgd_prod_id        as varchar(50))  as chrgd_prod_id
  ,cast(a.contnt_app_cd        as varchar(100)) as contnt_app_cd
  ,cast(a.contnt_item_prod_id  as varchar(100)) as contnt_item_prod_id
  ,cast(a.trmng_hm_ntwk_opr_id as varchar(50))  as trmng_hm_ntwk_opr_id
  ,cast(b.defnd_val_id         as varchar(50))  as pock_cd
  ,cast(a.bll_cycl_id          as varchar(50))  as bll_cycl_id
  ,a.adjustment_flag
  ,sum(coalesce(b.defnd_val_chrg_dur_meas,0))       as defnd_val_chrg_dur_meas
  ,cast(b.defnd_val_chrg_dur_uom_cd as varchar(50)) as defnd_val_chrg_dur_uom_cd
  ,sum(coalesce(b.sub_acct_chrg_amt,0))             as sub_acct_chrg_amt
  ,cast(b.sub_acct_chrg_uom_cd as varchar(50))      as sub_acct_chrg_uom_cd
  ,${EXECUTION_ID}                                  as execution_id
  ,cast(b.usg_type_cd          as varchar(20))      as usg_type_cd
 FROM ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1     AS A
 INNER JOIN /*+ shuffle */
      ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2     AS B
 ON a.ntwrk_actvty_id         = B.ntwk_acty_id
   AND a.ntwk_acty_start_dttm = B.ntwk_acty_start_dttm
   AND a.actvty_tmstmp        = B.actvty_tmstmp
   AND a.pre_pst_now_pmt_cd   = B.pre_pst_now_pmt_cd
   AND a.data_dt = b.data_dt
 WHERE  a.lot = 1
    AND b.lot = 1
 GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,17,19,20,21;

REFRESH ${DB_COMMON}.USG_A_POCKET_USAGE_DAILY;

-- lot : 2
INSERT INTO DTPHTC.USG_A_POCKET_USAGE_DAILY PARTITION(DATA_DT=CAST('${DATE_DATE}' AS VARCHAR(10)))
SELECT
   cast(a.ntwk_acty_start_dt   as varchar(10))  as ntwk_acty_start_dt
  ,a.ntwrk_acty_rerated_ind
  ,a.chrgd_sbscrpn_id
  ,cast(a.chrgd_acct_id        as varchar(50))  as chrgd_acct_id
  ,cast(a.chrgd_accs_meth_id   as varchar(50))  as chrgd_accs_meth_id
  ,cast(a.pre_pst_now_pmt_cd   as varchar(50))  as pre_pst_now_pmt_cd
  ,cast(a.usg_srvc_prod_id     as varchar(50))  as usg_srvc_prod_id
  ,cast(b.main_offer_id        as varchar(50))  as chrgd_offer_id
  ,cast(b.chrgd_prod_id        as varchar(50))  as chrgd_prod_id
  ,cast(a.contnt_app_cd        as varchar(100)) as contnt_app_cd
  ,cast(a.contnt_item_prod_id  as varchar(100)) as contnt_item_prod_id
  ,cast(a.trmng_hm_ntwk_opr_id as varchar(50))  as trmng_hm_ntwk_opr_id
  ,cast(b.defnd_val_id         as varchar(50))  as pock_cd
  ,cast(a.bll_cycl_id          as varchar(50))  as bll_cycl_id
  ,a.adjustment_flag
  ,sum(coalesce(b.defnd_val_chrg_dur_meas,0))       as defnd_val_chrg_dur_meas
  ,cast(b.defnd_val_chrg_dur_uom_cd as varchar(50)) as defnd_val_chrg_dur_uom_cd
  ,sum(coalesce(b.sub_acct_chrg_amt,0))             as sub_acct_chrg_amt
  ,cast(b.sub_acct_chrg_uom_cd as varchar(50))      as sub_acct_chrg_uom_cd
  ,${EXECUTION_ID}                                  as execution_id
  ,cast(b.usg_type_cd          as varchar(20))      as usg_type_cd
 FROM ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1     AS A
 INNER JOIN /*+ shuffle */
      ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2     AS B
 ON a.ntwrk_actvty_id         = B.ntwk_acty_id
   AND a.ntwk_acty_start_dttm = B.ntwk_acty_start_dttm
   AND a.actvty_tmstmp        = B.actvty_tmstmp
   AND a.pre_pst_now_pmt_cd   = B.pre_pst_now_pmt_cd
   AND a.data_dt = b.data_dt
 WHERE  a.lot = 2
    AND b.lot = 2
 GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,17,19,20,21;

REFRESH ${DB_COMMON}.USG_A_POCKET_USAGE_DAILY;

-- lot : 3
INSERT INTO DTPHTC.USG_A_POCKET_USAGE_DAILY PARTITION(DATA_DT=CAST('${DATE_DATE}' AS VARCHAR(10)))
SELECT
   cast(a.ntwk_acty_start_dt   as varchar(10))  as ntwk_acty_start_dt
  ,a.ntwrk_acty_rerated_ind
  ,a.chrgd_sbscrpn_id
  ,cast(a.chrgd_acct_id        as varchar(50))  as chrgd_acct_id
  ,cast(a.chrgd_accs_meth_id   as varchar(50))  as chrgd_accs_meth_id
  ,cast(a.pre_pst_now_pmt_cd   as varchar(50))  as pre_pst_now_pmt_cd
  ,cast(a.usg_srvc_prod_id     as varchar(50))  as usg_srvc_prod_id
  ,cast(b.main_offer_id        as varchar(50))  as chrgd_offer_id
  ,cast(b.chrgd_prod_id        as varchar(50))  as chrgd_prod_id
  ,cast(a.contnt_app_cd        as varchar(100)) as contnt_app_cd
  ,cast(a.contnt_item_prod_id  as varchar(100)) as contnt_item_prod_id
  ,cast(a.trmng_hm_ntwk_opr_id as varchar(50))  as trmng_hm_ntwk_opr_id
  ,cast(b.defnd_val_id         as varchar(50))  as pock_cd
  ,cast(a.bll_cycl_id          as varchar(50))  as bll_cycl_id
  ,a.adjustment_flag
  ,sum(coalesce(b.defnd_val_chrg_dur_meas,0))       as defnd_val_chrg_dur_meas
  ,cast(b.defnd_val_chrg_dur_uom_cd as varchar(50)) as defnd_val_chrg_dur_uom_cd
  ,sum(coalesce(b.sub_acct_chrg_amt,0))             as sub_acct_chrg_amt
  ,cast(b.sub_acct_chrg_uom_cd as varchar(50))      as sub_acct_chrg_uom_cd
  ,${EXECUTION_ID}                                  as execution_id
  ,cast(b.usg_type_cd          as varchar(20))      as usg_type_cd
 FROM ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1     AS A
 INNER JOIN /*+ shuffle */
      ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2     AS B
 ON a.ntwrk_actvty_id         = B.ntwk_acty_id
   AND a.ntwk_acty_start_dttm = B.ntwk_acty_start_dttm
   AND a.actvty_tmstmp        = B.actvty_tmstmp
   AND a.pre_pst_now_pmt_cd   = B.pre_pst_now_pmt_cd
   AND a.data_dt = b.data_dt
 WHERE  a.lot = 3
    AND b.lot = 3
 GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,17,19,20,21;

REFRESH ${DB_COMMON}.USG_A_POCKET_USAGE_DAILY;

-- lot : 4
INSERT INTO DTPHTC.USG_A_POCKET_USAGE_DAILY PARTITION(DATA_DT=CAST('${DATE_DATE}' AS VARCHAR(10)))
SELECT
   cast(a.ntwk_acty_start_dt   as varchar(10))  as ntwk_acty_start_dt
  ,a.ntwrk_acty_rerated_ind
  ,a.chrgd_sbscrpn_id
  ,cast(a.chrgd_acct_id        as varchar(50))  as chrgd_acct_id
  ,cast(a.chrgd_accs_meth_id   as varchar(50))  as chrgd_accs_meth_id
  ,cast(a.pre_pst_now_pmt_cd   as varchar(50))  as pre_pst_now_pmt_cd
  ,cast(a.usg_srvc_prod_id     as varchar(50))  as usg_srvc_prod_id
  ,cast(b.main_offer_id        as varchar(50))  as chrgd_offer_id
  ,cast(b.chrgd_prod_id        as varchar(50))  as chrgd_prod_id
  ,cast(a.contnt_app_cd        as varchar(100)) as contnt_app_cd
  ,cast(a.contnt_item_prod_id  as varchar(100)) as contnt_item_prod_id
  ,cast(a.trmng_hm_ntwk_opr_id as varchar(50))  as trmng_hm_ntwk_opr_id
  ,cast(b.defnd_val_id         as varchar(50))  as pock_cd
  ,cast(a.bll_cycl_id          as varchar(50))  as bll_cycl_id
  ,a.adjustment_flag
  ,sum(coalesce(b.defnd_val_chrg_dur_meas,0))       as defnd_val_chrg_dur_meas
  ,cast(b.defnd_val_chrg_dur_uom_cd as varchar(50)) as defnd_val_chrg_dur_uom_cd
  ,sum(coalesce(b.sub_acct_chrg_amt,0))             as sub_acct_chrg_amt
  ,cast(b.sub_acct_chrg_uom_cd as varchar(50))      as sub_acct_chrg_uom_cd
  ,${EXECUTION_ID}                                  as execution_id
  ,cast(b.usg_type_cd          as varchar(20))      as usg_type_cd
 FROM ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1     AS A
 INNER JOIN /*+ shuffle */
      ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2     AS B
 ON a.ntwrk_actvty_id         = B.ntwk_acty_id
   AND a.ntwk_acty_start_dttm = B.ntwk_acty_start_dttm
   AND a.actvty_tmstmp        = B.actvty_tmstmp
   AND a.pre_pst_now_pmt_cd   = B.pre_pst_now_pmt_cd
   AND a.data_dt = b.data_dt
 WHERE  a.lot = 4
    AND b.lot = 4
 GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,17,19,20,21;

REFRESH ${DB_COMMON}.USG_A_POCKET_USAGE_DAILY;
 
-- lot : 5
INSERT INTO DTPHTC.USG_A_POCKET_USAGE_DAILY PARTITION(DATA_DT=CAST('${DATE_DATE}' AS VARCHAR(10)))
SELECT
   cast(a.ntwk_acty_start_dt   as varchar(10))  as ntwk_acty_start_dt
  ,a.ntwrk_acty_rerated_ind
  ,a.chrgd_sbscrpn_id
  ,cast(a.chrgd_acct_id        as varchar(50))  as chrgd_acct_id
  ,cast(a.chrgd_accs_meth_id   as varchar(50))  as chrgd_accs_meth_id
  ,cast(a.pre_pst_now_pmt_cd   as varchar(50))  as pre_pst_now_pmt_cd
  ,cast(a.usg_srvc_prod_id     as varchar(50))  as usg_srvc_prod_id
  ,cast(b.main_offer_id        as varchar(50))  as chrgd_offer_id
  ,cast(b.chrgd_prod_id        as varchar(50))  as chrgd_prod_id
  ,cast(a.contnt_app_cd        as varchar(100)) as contnt_app_cd
  ,cast(a.contnt_item_prod_id  as varchar(100)) as contnt_item_prod_id
  ,cast(a.trmng_hm_ntwk_opr_id as varchar(50))  as trmng_hm_ntwk_opr_id
  ,cast(b.defnd_val_id         as varchar(50))  as pock_cd
  ,cast(a.bll_cycl_id          as varchar(50))  as bll_cycl_id
  ,a.adjustment_flag
  ,sum(coalesce(b.defnd_val_chrg_dur_meas,0))       as defnd_val_chrg_dur_meas
  ,cast(b.defnd_val_chrg_dur_uom_cd as varchar(50)) as defnd_val_chrg_dur_uom_cd
  ,sum(coalesce(b.sub_acct_chrg_amt,0))             as sub_acct_chrg_amt
  ,cast(b.sub_acct_chrg_uom_cd as varchar(50))      as sub_acct_chrg_uom_cd
  ,${EXECUTION_ID}                                  as execution_id
  ,cast(b.usg_type_cd          as varchar(20))      as usg_type_cd
 FROM ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1     AS A
 INNER JOIN /*+ shuffle */
      ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2     AS B
 ON a.ntwrk_actvty_id         = B.ntwk_acty_id
   AND a.ntwk_acty_start_dttm = B.ntwk_acty_start_dttm
   AND a.actvty_tmstmp        = B.actvty_tmstmp
   AND a.pre_pst_now_pmt_cd   = B.pre_pst_now_pmt_cd
   AND a.data_dt = b.data_dt
 WHERE  a.lot = 5
    AND b.lot = 5
 GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,17,19,20,21;

REFRESH ${DB_COMMON}.USG_A_POCKET_USAGE_DAILY;

-- lot : 6
INSERT INTO DTPHTC.USG_A_POCKET_USAGE_DAILY PARTITION(DATA_DT=CAST('${DATE_DATE}' AS VARCHAR(10)))
SELECT
   cast(a.ntwk_acty_start_dt   as varchar(10))  as ntwk_acty_start_dt
  ,a.ntwrk_acty_rerated_ind
  ,a.chrgd_sbscrpn_id
  ,cast(a.chrgd_acct_id        as varchar(50))  as chrgd_acct_id
  ,cast(a.chrgd_accs_meth_id   as varchar(50))  as chrgd_accs_meth_id
  ,cast(a.pre_pst_now_pmt_cd   as varchar(50))  as pre_pst_now_pmt_cd
  ,cast(a.usg_srvc_prod_id     as varchar(50))  as usg_srvc_prod_id
  ,cast(b.main_offer_id        as varchar(50))  as chrgd_offer_id
  ,cast(b.chrgd_prod_id        as varchar(50))  as chrgd_prod_id
  ,cast(a.contnt_app_cd        as varchar(100)) as contnt_app_cd
  ,cast(a.contnt_item_prod_id  as varchar(100)) as contnt_item_prod_id
  ,cast(a.trmng_hm_ntwk_opr_id as varchar(50))  as trmng_hm_ntwk_opr_id
  ,cast(b.defnd_val_id         as varchar(50))  as pock_cd
  ,cast(a.bll_cycl_id          as varchar(50))  as bll_cycl_id
  ,a.adjustment_flag
  ,sum(coalesce(b.defnd_val_chrg_dur_meas,0))       as defnd_val_chrg_dur_meas
  ,cast(b.defnd_val_chrg_dur_uom_cd as varchar(50)) as defnd_val_chrg_dur_uom_cd
  ,sum(coalesce(b.sub_acct_chrg_amt,0))             as sub_acct_chrg_amt
  ,cast(b.sub_acct_chrg_uom_cd as varchar(50))      as sub_acct_chrg_uom_cd
  ,${EXECUTION_ID}                                  as execution_id
  ,cast(b.usg_type_cd          as varchar(20))      as usg_type_cd
 FROM ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1     AS A
 INNER JOIN /*+ shuffle */
      ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2     AS B
 ON a.ntwrk_actvty_id         = B.ntwk_acty_id
   AND a.ntwk_acty_start_dttm = B.ntwk_acty_start_dttm
   AND a.actvty_tmstmp        = B.actvty_tmstmp
   AND a.pre_pst_now_pmt_cd   = B.pre_pst_now_pmt_cd
   AND a.data_dt = b.data_dt
 WHERE  a.lot = 6
    AND b.lot = 6
 GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,17,19,20,21;

REFRESH ${DB_COMMON}.USG_A_POCKET_USAGE_DAILY;

-- lot : 7
INSERT INTO DTPHTC.USG_A_POCKET_USAGE_DAILY PARTITION(DATA_DT=CAST('${DATE_DATE}' AS VARCHAR(10)))
SELECT
   cast(a.ntwk_acty_start_dt   as varchar(10))  as ntwk_acty_start_dt
  ,a.ntwrk_acty_rerated_ind
  ,a.chrgd_sbscrpn_id
  ,cast(a.chrgd_acct_id        as varchar(50))  as chrgd_acct_id
  ,cast(a.chrgd_accs_meth_id   as varchar(50))  as chrgd_accs_meth_id
  ,cast(a.pre_pst_now_pmt_cd   as varchar(50))  as pre_pst_now_pmt_cd
  ,cast(a.usg_srvc_prod_id     as varchar(50))  as usg_srvc_prod_id
  ,cast(b.main_offer_id        as varchar(50))  as chrgd_offer_id
  ,cast(b.chrgd_prod_id        as varchar(50))  as chrgd_prod_id
  ,cast(a.contnt_app_cd        as varchar(100)) as contnt_app_cd
  ,cast(a.contnt_item_prod_id  as varchar(100)) as contnt_item_prod_id
  ,cast(a.trmng_hm_ntwk_opr_id as varchar(50))  as trmng_hm_ntwk_opr_id
  ,cast(b.defnd_val_id         as varchar(50))  as pock_cd
  ,cast(a.bll_cycl_id          as varchar(50))  as bll_cycl_id
  ,a.adjustment_flag
  ,sum(coalesce(b.defnd_val_chrg_dur_meas,0))       as defnd_val_chrg_dur_meas
  ,cast(b.defnd_val_chrg_dur_uom_cd as varchar(50)) as defnd_val_chrg_dur_uom_cd
  ,sum(coalesce(b.sub_acct_chrg_amt,0))             as sub_acct_chrg_amt
  ,cast(b.sub_acct_chrg_uom_cd as varchar(50))      as sub_acct_chrg_uom_cd
  ,${EXECUTION_ID}                                  as execution_id
  ,cast(b.usg_type_cd          as varchar(20))      as usg_type_cd
 FROM ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1     AS A
 INNER JOIN /*+ shuffle */
      ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2     AS B
 ON a.ntwrk_actvty_id         = B.ntwk_acty_id
   AND a.ntwk_acty_start_dttm = B.ntwk_acty_start_dttm
   AND a.actvty_tmstmp        = B.actvty_tmstmp
   AND a.pre_pst_now_pmt_cd   = B.pre_pst_now_pmt_cd
   AND a.data_dt = b.data_dt
 WHERE  a.lot = 7
    AND b.lot = 7
 GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,17,19,20,21;

REFRESH ${DB_COMMON}.USG_A_POCKET_USAGE_DAILY;

-- lot : 8
INSERT INTO DTPHTC.USG_A_POCKET_USAGE_DAILY PARTITION(DATA_DT=CAST('${DATE_DATE}' AS VARCHAR(10)))
SELECT
   cast(a.ntwk_acty_start_dt   as varchar(10))  as ntwk_acty_start_dt
  ,a.ntwrk_acty_rerated_ind
  ,a.chrgd_sbscrpn_id
  ,cast(a.chrgd_acct_id        as varchar(50))  as chrgd_acct_id
  ,cast(a.chrgd_accs_meth_id   as varchar(50))  as chrgd_accs_meth_id
  ,cast(a.pre_pst_now_pmt_cd   as varchar(50))  as pre_pst_now_pmt_cd
  ,cast(a.usg_srvc_prod_id     as varchar(50))  as usg_srvc_prod_id
  ,cast(b.main_offer_id        as varchar(50))  as chrgd_offer_id
  ,cast(b.chrgd_prod_id        as varchar(50))  as chrgd_prod_id
  ,cast(a.contnt_app_cd        as varchar(100)) as contnt_app_cd
  ,cast(a.contnt_item_prod_id  as varchar(100)) as contnt_item_prod_id
  ,cast(a.trmng_hm_ntwk_opr_id as varchar(50))  as trmng_hm_ntwk_opr_id
  ,cast(b.defnd_val_id         as varchar(50))  as pock_cd
  ,cast(a.bll_cycl_id          as varchar(50))  as bll_cycl_id
  ,a.adjustment_flag
  ,sum(coalesce(b.defnd_val_chrg_dur_meas,0))       as defnd_val_chrg_dur_meas
  ,cast(b.defnd_val_chrg_dur_uom_cd as varchar(50)) as defnd_val_chrg_dur_uom_cd
  ,sum(coalesce(b.sub_acct_chrg_amt,0))             as sub_acct_chrg_amt
  ,cast(b.sub_acct_chrg_uom_cd as varchar(50))      as sub_acct_chrg_uom_cd
  ,${EXECUTION_ID}                                  as execution_id
  ,cast(b.usg_type_cd          as varchar(20))      as usg_type_cd
 FROM ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1     AS A
 INNER JOIN /*+ shuffle */
      ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2     AS B
 ON a.ntwrk_actvty_id         = B.ntwk_acty_id
   AND a.ntwk_acty_start_dttm = B.ntwk_acty_start_dttm
   AND a.actvty_tmstmp        = B.actvty_tmstmp
   AND a.pre_pst_now_pmt_cd   = B.pre_pst_now_pmt_cd
   AND a.data_dt = b.data_dt
 WHERE  a.lot = 8
    AND b.lot = 8
 GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,17,19,20,21;

REFRESH ${DB_COMMON}.USG_A_POCKET_USAGE_DAILY;

-- lot : 9
INSERT INTO DTPHTC.USG_A_POCKET_USAGE_DAILY PARTITION(DATA_DT=CAST('${DATE_DATE}' AS VARCHAR(10)))
SELECT
   cast(a.ntwk_acty_start_dt   as varchar(10))  as ntwk_acty_start_dt
  ,a.ntwrk_acty_rerated_ind
  ,a.chrgd_sbscrpn_id
  ,cast(a.chrgd_acct_id        as varchar(50))  as chrgd_acct_id
  ,cast(a.chrgd_accs_meth_id   as varchar(50))  as chrgd_accs_meth_id
  ,cast(a.pre_pst_now_pmt_cd   as varchar(50))  as pre_pst_now_pmt_cd
  ,cast(a.usg_srvc_prod_id     as varchar(50))  as usg_srvc_prod_id
  ,cast(b.main_offer_id        as varchar(50))  as chrgd_offer_id
  ,cast(b.chrgd_prod_id        as varchar(50))  as chrgd_prod_id
  ,cast(a.contnt_app_cd        as varchar(100)) as contnt_app_cd
  ,cast(a.contnt_item_prod_id  as varchar(100)) as contnt_item_prod_id
  ,cast(a.trmng_hm_ntwk_opr_id as varchar(50))  as trmng_hm_ntwk_opr_id
  ,cast(b.defnd_val_id         as varchar(50))  as pock_cd
  ,cast(a.bll_cycl_id          as varchar(50))  as bll_cycl_id
  ,a.adjustment_flag
  ,sum(coalesce(b.defnd_val_chrg_dur_meas,0))       as defnd_val_chrg_dur_meas
  ,cast(b.defnd_val_chrg_dur_uom_cd as varchar(50)) as defnd_val_chrg_dur_uom_cd
  ,sum(coalesce(b.sub_acct_chrg_amt,0))             as sub_acct_chrg_amt
  ,cast(b.sub_acct_chrg_uom_cd as varchar(50))      as sub_acct_chrg_uom_cd
  ,${EXECUTION_ID}                                  as execution_id
  ,cast(b.usg_type_cd          as varchar(20))      as usg_type_cd
 FROM ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1     AS A
 INNER JOIN /*+ shuffle */
      ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2     AS B
 ON a.ntwrk_actvty_id         = B.ntwk_acty_id
   AND a.ntwk_acty_start_dttm = B.ntwk_acty_start_dttm
   AND a.actvty_tmstmp        = B.actvty_tmstmp
   AND a.pre_pst_now_pmt_cd   = B.pre_pst_now_pmt_cd
   AND a.data_dt = b.data_dt
 WHERE  a.lot = 9
    AND b.lot = 9
 GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,17,19,20,21;

REFRESH ${DB_COMMON}.USG_A_POCKET_USAGE_DAILY;


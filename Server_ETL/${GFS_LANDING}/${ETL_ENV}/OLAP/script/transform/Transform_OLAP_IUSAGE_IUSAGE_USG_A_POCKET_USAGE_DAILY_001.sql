/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_USG_A_POCKET_USAGE_DAILY_001.sql
#  Project              :  DTAC - AEP
#  Process name    	    :  IUSAGE_USG_A_POCKET_USAGE_DAILY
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
-- -----------------------------------------------------------
-- part of usage common. tmp1
-- -----------------------------------------------------------
REFRESH ${DB_COMMON}.USG_A_POCKET_USAGE_DAILY;

DROP TABLE IF EXISTS ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1_SEQ;

CREATE TABLE ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1_SEQ
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS 
(
 SELECT distinct
   cast(a.ntwrk_actvty_id    as string) as ntwrk_actvty_id
  ,a.ntwk_acty_start_dttm
  ,a.actvty_tmstmp
  ,a.ntwk_acty_start_dt
  ,a.ntwrk_acty_rerated_ind
  ,a.chrgd_sbscrpn_id
  ,a.chrgd_acct_id
  ,a.chrgd_accs_meth_id
  ,a.pre_pst_now_pmt_cd   
  ,a.usg_srvc_prod_id     
  ,a.contnt_app_cd        
  ,a.contnt_item_prod_id  
  ,a.trmng_hm_ntwk_opr_id 
  ,a.bll_cycl_id          
  ,a.comp_cd              
  ,a.adjustment_flag
  ,a.data_dt
  ,abs(fnv_hash(a.ntwrk_actvty_id))%10 as lot
 -- ,row_number() over (partition by a.ntwrk_actvty_id, a.ntwrk_acty_rerated_ind, a.adjustment_flag order by actvty_tmstmp desc) as seq
 FROM  DTPHTC.USG_A_USAGE_DAILY     AS A
 where a.data_dt = '${DATE_DATE}'
);

REFRESH ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1_SEQ;

DROP TABLE IF EXISTS ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1;

CREATE TABLE ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1 -- usage
(
    ntwrk_actvty_id          string
   ,ntwk_acty_start_dttm     timestamp
   ,actvty_tmstmp            timestamp
   ,ntwk_acty_start_dt       varchar(50)
   ,ntwrk_acty_rerated_ind   int
   ,chrgd_sbscrpn_id         decimal(38,4)
   ,chrgd_acct_id            varchar(50)
   ,chrgd_accs_meth_id       varchar(50)
   ,pre_pst_now_pmt_cd       string
   ,usg_srvc_prod_id         varchar(50)
   ,contnt_app_cd            varchar(100)
   ,contnt_item_prod_id      varchar(100)
   ,trmng_hm_ntwk_opr_id     varchar(50)
   ,bll_cycl_id              varchar(50)
   ,comp_cd                  varchar(50)
   ,adjustment_flag          int
   ,data_dt                  string
)
partitioned by (lot bigint)
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('field.delim'='|', 'serialization.format'='|')
STORED AS PARQUET;

REFRESH ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1;

-- lot 0
INSERT INTO ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1 PARTITION(LOT = 0)
SELECT
   ntwrk_actvty_id
  ,ntwk_acty_start_dttm
  ,actvty_tmstmp
  ,ntwk_acty_start_dt
  ,ntwrk_acty_rerated_ind
  ,chrgd_sbscrpn_id
  ,chrgd_acct_id
  ,chrgd_accs_meth_id
  ,pre_pst_now_pmt_cd   
  ,usg_srvc_prod_id     
  ,contnt_app_cd        
  ,contnt_item_prod_id  
  ,trmng_hm_ntwk_opr_id 
  ,bll_cycl_id          
  ,comp_cd              
  ,adjustment_flag
  ,data_dt
 FROM  ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1_SEQ
 WHERE lot = 0
   -- AND seq = 0
   ;

REFRESH ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1;
   
-- lot 1
INSERT INTO ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1 PARTITION(LOT = 1)
SELECT
   ntwrk_actvty_id
  ,ntwk_acty_start_dttm
  ,actvty_tmstmp
  ,ntwk_acty_start_dt
  ,ntwrk_acty_rerated_ind
  ,chrgd_sbscrpn_id
  ,chrgd_acct_id
  ,chrgd_accs_meth_id
  ,pre_pst_now_pmt_cd   
  ,usg_srvc_prod_id     
  ,contnt_app_cd        
  ,contnt_item_prod_id  
  ,trmng_hm_ntwk_opr_id 
  ,bll_cycl_id          
  ,comp_cd              
  ,adjustment_flag
  ,data_dt
 FROM  ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1_SEQ
 WHERE lot = 1
   -- AND seq = 1
   ;

REFRESH ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1;

-- lot 2
INSERT INTO ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1 PARTITION(LOT = 2)
SELECT
   ntwrk_actvty_id
  ,ntwk_acty_start_dttm
  ,actvty_tmstmp
  ,ntwk_acty_start_dt
  ,ntwrk_acty_rerated_ind
  ,chrgd_sbscrpn_id
  ,chrgd_acct_id
  ,chrgd_accs_meth_id
  ,pre_pst_now_pmt_cd   
  ,usg_srvc_prod_id     
  ,contnt_app_cd        
  ,contnt_item_prod_id  
  ,trmng_hm_ntwk_opr_id 
  ,bll_cycl_id          
  ,comp_cd              
  ,adjustment_flag
  ,data_dt
 FROM  ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1_SEQ
 WHERE lot = 2
   -- AND seq = 1
   ;

REFRESH ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1;

-- lot 3
INSERT INTO ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1 PARTITION(LOT = 3)
SELECT
   ntwrk_actvty_id
  ,ntwk_acty_start_dttm
  ,actvty_tmstmp
  ,ntwk_acty_start_dt
  ,ntwrk_acty_rerated_ind
  ,chrgd_sbscrpn_id
  ,chrgd_acct_id
  ,chrgd_accs_meth_id
  ,pre_pst_now_pmt_cd   
  ,usg_srvc_prod_id     
  ,contnt_app_cd        
  ,contnt_item_prod_id  
  ,trmng_hm_ntwk_opr_id 
  ,bll_cycl_id          
  ,comp_cd              
  ,adjustment_flag
  ,data_dt
 FROM  ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1_SEQ
 WHERE lot = 3
   --AND seq = 1
   ;

REFRESH ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1;

-- lot 4
INSERT INTO ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1 PARTITION(LOT = 4)
SELECT
   ntwrk_actvty_id
  ,ntwk_acty_start_dttm
  ,actvty_tmstmp
  ,ntwk_acty_start_dt
  ,ntwrk_acty_rerated_ind
  ,chrgd_sbscrpn_id
  ,chrgd_acct_id
  ,chrgd_accs_meth_id
  ,pre_pst_now_pmt_cd   
  ,usg_srvc_prod_id     
  ,contnt_app_cd        
  ,contnt_item_prod_id  
  ,trmng_hm_ntwk_opr_id 
  ,bll_cycl_id          
  ,comp_cd              
  ,adjustment_flag
  ,data_dt
 FROM  ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1_SEQ
 WHERE lot = 4
   --AND seq = 1
   ;

REFRESH ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1;

-- lot 5
INSERT INTO ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1 PARTITION(LOT = 5)
SELECT
   ntwrk_actvty_id
  ,ntwk_acty_start_dttm
  ,actvty_tmstmp
  ,ntwk_acty_start_dt
  ,ntwrk_acty_rerated_ind
  ,chrgd_sbscrpn_id
  ,chrgd_acct_id
  ,chrgd_accs_meth_id
  ,pre_pst_now_pmt_cd   
  ,usg_srvc_prod_id     
  ,contnt_app_cd        
  ,contnt_item_prod_id  
  ,trmng_hm_ntwk_opr_id 
  ,bll_cycl_id          
  ,comp_cd              
  ,adjustment_flag
  ,data_dt
 FROM  ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1_SEQ
 WHERE lot = 5
   -- AND seq = 1
   ;

REFRESH ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1;

-- lot 6
INSERT INTO ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1 PARTITION(LOT = 6)
SELECT
   ntwrk_actvty_id
  ,ntwk_acty_start_dttm
  ,actvty_tmstmp
  ,ntwk_acty_start_dt
  ,ntwrk_acty_rerated_ind
  ,chrgd_sbscrpn_id
  ,chrgd_acct_id
  ,chrgd_accs_meth_id
  ,pre_pst_now_pmt_cd   
  ,usg_srvc_prod_id     
  ,contnt_app_cd        
  ,contnt_item_prod_id  
  ,trmng_hm_ntwk_opr_id 
  ,bll_cycl_id          
  ,comp_cd              
  ,adjustment_flag
  ,data_dt
 FROM  ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1_SEQ
 WHERE lot = 6
   -- AND seq = 1
   ;

REFRESH ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1;

-- lot 7
INSERT INTO ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1 PARTITION(LOT = 7)
SELECT
   ntwrk_actvty_id
  ,ntwk_acty_start_dttm
  ,actvty_tmstmp
  ,ntwk_acty_start_dt
  ,ntwrk_acty_rerated_ind
  ,chrgd_sbscrpn_id
  ,chrgd_acct_id
  ,chrgd_accs_meth_id
  ,pre_pst_now_pmt_cd   
  ,usg_srvc_prod_id     
  ,contnt_app_cd        
  ,contnt_item_prod_id  
  ,trmng_hm_ntwk_opr_id 
  ,bll_cycl_id          
  ,comp_cd              
  ,adjustment_flag
  ,data_dt
 FROM  ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1_SEQ
 WHERE lot = 7
   -- AND seq = 1
   ;

REFRESH ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1;

-- lot 8
INSERT INTO ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1 PARTITION(LOT = 8)
SELECT
   ntwrk_actvty_id
  ,ntwk_acty_start_dttm
  ,actvty_tmstmp
  ,ntwk_acty_start_dt
  ,ntwrk_acty_rerated_ind
  ,chrgd_sbscrpn_id
  ,chrgd_acct_id
  ,chrgd_accs_meth_id
  ,pre_pst_now_pmt_cd   
  ,usg_srvc_prod_id     
  ,contnt_app_cd        
  ,contnt_item_prod_id  
  ,trmng_hm_ntwk_opr_id 
  ,bll_cycl_id          
  ,comp_cd              
  ,adjustment_flag
  ,data_dt
 FROM  ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1_SEQ
 WHERE lot = 8
   --AND seq = 1
   ;

REFRESH ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1;

-- lot 9
INSERT INTO ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1 PARTITION(LOT = 9)
SELECT
   ntwrk_actvty_id
  ,ntwk_acty_start_dttm
  ,actvty_tmstmp
  ,ntwk_acty_start_dt
  ,ntwrk_acty_rerated_ind
  ,chrgd_sbscrpn_id
  ,chrgd_acct_id
  ,chrgd_accs_meth_id
  ,pre_pst_now_pmt_cd   
  ,usg_srvc_prod_id     
  ,contnt_app_cd        
  ,contnt_item_prod_id  
  ,trmng_hm_ntwk_opr_id 
  ,bll_cycl_id          
  ,comp_cd              
  ,adjustment_flag
  ,data_dt
 FROM  ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1_SEQ
 WHERE lot = 9
   -- AND seq = 1
   ;

REFRESH ${DB_STAGE}.USG_A_POCKET_USAGE_TMP1;

-- -----------------------------------------------------------
-- part of pocket. tmp2
-- -----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2_SEQ;

CREATE TABLE ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2_SEQ
 ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
 WITH SERDEPROPERTIES ('FIELD.DELIM'='|', 'SERIALIZTION.FORMAT'='|')
 STORED AS PARQUET AS 
(
 SELECT distinct
   b.ntwk_acty_id
  ,b.ntwk_acty_start_dttm
  ,b.ntwk_acty_stat_dttm     as actvty_tmstmp
  ,b.pre_pst_now_pmt_cd
  ,b.main_offer_id
  ,cast((case when b.chrgd_prod_id = '' then null else b.chrgd_prod_id end) as string) chrgd_prod_id
  ,b.defnd_val_id
  ,b.defnd_val_chrg_dur_meas 
  ,b.defnd_val_chrg_dur_uom_cd 
  ,b.sub_acct_chrg_amt 
  ,b.sub_acct_chrg_uom_cd
  ,b.data_dt
  ,b.usg_type_cd
  ,abs(fnv_hash(b.ntwk_acty_id))%10 as lot
 FROM  DTPHTC.USG_T_SUB_ACCT_USAGE_DAILY AS B
 WHERE b.data_dt = '${DATE_DATE}'
 );

REFRESH ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2_SEQ;

-- Add data rerated from T_SUB_ACCT.
INSERT INTO ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2_SEQ
SELECT distinct
   b.ntwk_acty_id
  ,b.ntwk_acty_start_dttm
  ,b.ntwk_acty_stat_dttm     as actvty_tmstmp
  ,b.pre_pst_now_pmt_cd
  ,b.main_offer_id
  ,cast((case when b.chrgd_prod_id = '' then null else b.chrgd_prod_id end) as string) chrgd_prod_id
  ,b.defnd_val_id
  ,b.defnd_val_chrg_dur_meas
  ,b.defnd_val_chrg_dur_uom_cd
  ,b.sub_acct_chrg_amt
  ,b.sub_acct_chrg_uom_cd
  ,b.data_dt
  ,b.usg_type_cd
  ,abs(fnv_hash(b.ntwk_acty_id))%10 as lot
 FROM  DTPHTC.USG_T_SUB_ACCT_USAGE_DAILY_RERATED AS B
 WHERE b.data_dt = '${DATE_DATE}'; 

REFRESH ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2_SEQ;

DROP TABLE IF EXISTS ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2;

CREATE TABLE ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2 -- pocket
(
    ntwk_acty_id               string
   ,ntwk_acty_start_dttm       timestamp
   ,actvty_tmstmp              timestamp
   ,pre_pst_now_pmt_cd         string
   ,main_offer_id              string
   ,chrgd_prod_id              string
   ,defnd_val_id               string
   ,defnd_val_chrg_dur_meas    decimal(38,0)
   ,defnd_val_chrg_dur_uom_cd  string
   ,sub_acct_chrg_amt          decimal(38,4)
   ,sub_acct_chrg_uom_cd       string
   ,data_dt                    string
   ,usg_type_cd                string
)
partitioned by (lot bigint)
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|'
WITH SERDEPROPERTIES ('field.delim'='|', 'serialization.format'='|')
STORED AS PARQUET;

REFRESH ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2;

-- lot 0
INSERT INTO ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2 PARTITION(LOT=0)
SELECT
   ntwk_acty_id
  ,ntwk_acty_start_dttm
  ,actvty_tmstmp
  ,pre_pst_now_pmt_cd
  ,main_offer_id
  ,chrgd_prod_id
  ,defnd_val_id
  ,defnd_val_chrg_dur_meas 
  ,defnd_val_chrg_dur_uom_cd 
  ,sub_acct_chrg_amt 
  ,sub_acct_chrg_uom_cd
  ,data_dt
  ,usg_type_cd
 FROM ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2_SEQ
 WHERE lot = 0;

REFRESH ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2;
 
-- lot 1
INSERT INTO ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2 PARTITION(LOT=1)
SELECT
   ntwk_acty_id
  ,ntwk_acty_start_dttm
  ,actvty_tmstmp
  ,pre_pst_now_pmt_cd
  ,main_offer_id
  ,chrgd_prod_id
  ,defnd_val_id
  ,defnd_val_chrg_dur_meas 
  ,defnd_val_chrg_dur_uom_cd 
  ,sub_acct_chrg_amt 
  ,sub_acct_chrg_uom_cd
  ,data_dt
  ,usg_type_cd
 FROM ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2_SEQ
 WHERE lot = 1;

REFRESH ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2;

-- lot 2
INSERT INTO ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2 PARTITION(LOT=2)
SELECT
   ntwk_acty_id
  ,ntwk_acty_start_dttm
  ,actvty_tmstmp
  ,pre_pst_now_pmt_cd
  ,main_offer_id
  ,chrgd_prod_id
  ,defnd_val_id
  ,defnd_val_chrg_dur_meas 
  ,defnd_val_chrg_dur_uom_cd 
  ,sub_acct_chrg_amt 
  ,sub_acct_chrg_uom_cd
  ,data_dt
  ,usg_type_cd
 FROM ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2_SEQ
 WHERE lot = 2;

REFRESH ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2;

-- lot 3
INSERT INTO ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2 PARTITION(LOT=3)
SELECT
   ntwk_acty_id
  ,ntwk_acty_start_dttm
  ,actvty_tmstmp
  ,pre_pst_now_pmt_cd
  ,main_offer_id
  ,chrgd_prod_id
  ,defnd_val_id
  ,defnd_val_chrg_dur_meas 
  ,defnd_val_chrg_dur_uom_cd 
  ,sub_acct_chrg_amt 
  ,sub_acct_chrg_uom_cd
  ,data_dt
  ,usg_type_cd
 FROM ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2_SEQ
 WHERE lot = 3;

REFRESH ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2;

-- lot 4
INSERT INTO ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2 PARTITION(LOT=4)
SELECT
   ntwk_acty_id
  ,ntwk_acty_start_dttm
  ,actvty_tmstmp
  ,pre_pst_now_pmt_cd
  ,main_offer_id
  ,chrgd_prod_id
  ,defnd_val_id
  ,defnd_val_chrg_dur_meas 
  ,defnd_val_chrg_dur_uom_cd 
  ,sub_acct_chrg_amt 
  ,sub_acct_chrg_uom_cd
  ,data_dt
  ,usg_type_cd
 FROM ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2_SEQ
 WHERE lot = 4;

REFRESH ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2;

-- lot 5
INSERT INTO ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2 PARTITION(LOT=5)
SELECT
   ntwk_acty_id
  ,ntwk_acty_start_dttm
  ,actvty_tmstmp
  ,pre_pst_now_pmt_cd
  ,main_offer_id
  ,chrgd_prod_id
  ,defnd_val_id
  ,defnd_val_chrg_dur_meas 
  ,defnd_val_chrg_dur_uom_cd 
  ,sub_acct_chrg_amt 
  ,sub_acct_chrg_uom_cd
  ,data_dt
  ,usg_type_cd
 FROM ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2_SEQ
 WHERE lot = 5;

REFRESH ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2;

-- lot 6
INSERT INTO ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2 PARTITION(LOT=6)
SELECT
   ntwk_acty_id
  ,ntwk_acty_start_dttm
  ,actvty_tmstmp
  ,pre_pst_now_pmt_cd
  ,main_offer_id
  ,chrgd_prod_id
  ,defnd_val_id
  ,defnd_val_chrg_dur_meas 
  ,defnd_val_chrg_dur_uom_cd 
  ,sub_acct_chrg_amt 
  ,sub_acct_chrg_uom_cd
  ,data_dt
  ,usg_type_cd
 FROM ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2_SEQ
 WHERE lot = 6;

REFRESH ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2;

-- lot 7
INSERT INTO ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2 PARTITION(LOT=7)
SELECT
   ntwk_acty_id
  ,ntwk_acty_start_dttm
  ,actvty_tmstmp
  ,pre_pst_now_pmt_cd
  ,main_offer_id
  ,chrgd_prod_id
  ,defnd_val_id
  ,defnd_val_chrg_dur_meas 
  ,defnd_val_chrg_dur_uom_cd 
  ,sub_acct_chrg_amt 
  ,sub_acct_chrg_uom_cd
  ,data_dt
  ,usg_type_cd
 FROM ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2_SEQ
 WHERE lot = 7;

REFRESH ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2;

-- lot 8
INSERT INTO ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2 PARTITION(LOT=8)
SELECT
   ntwk_acty_id
  ,ntwk_acty_start_dttm
  ,actvty_tmstmp
  ,pre_pst_now_pmt_cd
  ,main_offer_id
  ,chrgd_prod_id
  ,defnd_val_id
  ,defnd_val_chrg_dur_meas 
  ,defnd_val_chrg_dur_uom_cd 
  ,sub_acct_chrg_amt 
  ,sub_acct_chrg_uom_cd
  ,data_dt
  ,usg_type_cd
 FROM ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2_SEQ
 WHERE lot = 8;

REFRESH ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2;

-- lot 9
INSERT INTO ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2 PARTITION(LOT=9)
SELECT
ntwk_acty_id
  ,ntwk_acty_start_dttm
  ,actvty_tmstmp
  ,pre_pst_now_pmt_cd
  ,main_offer_id
  ,chrgd_prod_id
  ,defnd_val_id
  ,defnd_val_chrg_dur_meas 
  ,defnd_val_chrg_dur_uom_cd 
  ,sub_acct_chrg_amt 
  ,sub_acct_chrg_uom_cd
  ,data_dt
  ,usg_type_cd
 FROM ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2_SEQ
 WHERE lot = 9;

REFRESH ${DB_STAGE}.USG_A_POCKET_USAGE_TMP2;

/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_DAIL_IR_OUTBOUND_USG_002.sql
#  Project              :  DTAC - AEP
#  Process name         :  USAGE_DAIL_IR_OUTBOUND_USG
#  Team                 :  BI
#  Developer            :  Aman M.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 .
#  Target Table         :  DTPHTC.DAIL_IR_OUTBOUND_USG
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  IMPALA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0     Aman M.            2020-12-03         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS DTPVTT.EXT_VOL_POP_IR_USG_POP;
DROP TABLE IF EXISTS DTPVTT.VOL_POP_IR_USG_POP;
DROP TABLE IF EXISTS DTPVTT.VOL_DAIL_IR_OUTB_USG_T02;

CREATE EXTERNAL TABLE DTPVTT.EXT_VOL_POP_IR_USG_POP
(
  ntwrk_actvty_id 				VARCHAR(100),
  ntwk_acty_start_dt 			VARCHAR(20),
  ntwk_acty_start_dttm 			VARCHAR(20),
  pre_pst_now_pmt_cd 			VARCHAR(50),
  origng_srvc_num_val 			VARCHAR(100),
  trmng_accs_meth_id 			VARCHAR(100),
  ntwk_acty_dirctn_cd 			VARCHAR(50),
  chrgd_sbscrpn_id 				DECIMAL(38,4),
  trmng_sbscrpn_id 				DECIMAL(38,4),
  calld_to_hm_cntry_id 			VARCHAR(50),
  calld_from_hm_cntry_id 		VARCHAR(50),
  origng_hm_ntwk_opr_id 		VARCHAR(50),
  trmng_roamg_ntwk_opr_id 		DECIMAL(38,4),
  origng_roamg_ntwk_opr_id 		DECIMAL(38,4),
  calld_to_roamg_cntry_id 		VARCHAR(100),
  calld_from_roamg_cntry_id 	VARCHAR(100),
  srvc_type_cd 					VARCHAR(50),
  comp_cd 						VARCHAR(50),
  origng_imsi_num 				VARCHAR(50),
  dur_uom_cd 					VARCHAR(50),
  dur_meas 						DECIMAL(18,4),
  chrg_dur_meas 				DECIMAL(18,4),
  ttl_data_vol_num 				DECIMAL(38,4),
  rat_type_cd 					INT,
  defnd_val_chrg_dur_uom_cd 	VARCHAR(80),
  usg_srvc_prod_id 				INT,
  main_offer_id 				varchar(20),
  chrgd_prod_id 				VARCHAR(80),
  srvc_prod_id 					VARCHAR(80),
  chrgd_acct_id 				VARCHAR(80),
  sub_acct_chrg_uom_cd 			VARCHAR(80),
  usg_srvc_prod_src_cd 			VARCHAR(15),
  defnd_val_class_type_grp_nm 	VARCHAR(20),
  ntwk_acty_chrg_amt 			DECIMAL(38,4),
  defnd_val_chrg_dur_meas 		DECIMAL(38,4),
  irownum 						VARCHAR(50),
  TRMNG_CNTRY_ID				VARCHAR(10),
  ORIGNG_CNTRY_ID				VARCHAR(10)
)
AS 
COPY FROM 'hdfs://dtacprodnamenode/user/hive/warehouse/dtphtt.db/vol_pop_ir_usg_pop/*.parq'
PARQUET;

CREATE TABLE DTPVTT.VOL_POP_IR_USG_POP
(
	ntwrk_actvty_id 				VARCHAR(100),
  	ntwk_acty_start_dt 				VARCHAR(20),
  	ntwk_acty_start_dttm 			VARCHAR(20),
  	pre_pst_now_pmt_cd 				VARCHAR(50),
  	origng_srvc_num_val 			VARCHAR(100),
  	trmng_accs_meth_id 				VARCHAR(100),
  	ntwk_acty_dirctn_cd 			VARCHAR(50),
  	chrgd_sbscrpn_id 				DECIMAL(38,4),
  	trmng_sbscrpn_id 				DECIMAL(38,4),
  	calld_to_hm_cntry_id 			VARCHAR(50),
  	calld_from_hm_cntry_id 			VARCHAR(50),
  	origng_hm_ntwk_opr_id 			VARCHAR(50),
  	trmng_roamg_ntwk_opr_id 		DECIMAL(38,4),
  	origng_roamg_ntwk_opr_id 		DECIMAL(38,4),
  	calld_to_roamg_cntry_id 		VARCHAR(100),
  	calld_from_roamg_cntry_id 		VARCHAR(100),
  	srvc_type_cd 					VARCHAR(50),
  	comp_cd 						VARCHAR(50),
  	origng_imsi_num 				VARCHAR(50),
  	dur_uom_cd 						VARCHAR(50),
  	dur_meas 						DECIMAL(18,4),
  	chrg_dur_meas 					DECIMAL(18,4),
  	ttl_data_vol_num 				DECIMAL(38,4),
  	rat_type_cd 					INT,
  	defnd_val_chrg_dur_uom_cd 		VARCHAR(80),
  	usg_srvc_prod_id 				INT,
  	main_offer_id 					varchar(20),
  	chrgd_prod_id 					VARCHAR(80),
  	srvc_prod_id 					VARCHAR(80),
  	chrgd_acct_id 					VARCHAR(80),
  	sub_acct_chrg_uom_cd 			VARCHAR(80),
  	usg_srvc_prod_src_cd 			VARCHAR(15),
  	defnd_val_class_type_grp_nm 	VARCHAR(20),
  	ntwk_acty_chrg_amt 				DECIMAL(38,4),
  	defnd_val_chrg_dur_meas 		DECIMAL(38,4),
  	irownum 						VARCHAR(50),
	TRMNG_CNTRY_ID					VARCHAR(10),
	ORIGNG_CNTRY_ID					VARCHAR(10)
);

INSERT INTO DTPVTT.VOL_POP_IR_USG_POP
SELECT
	ntwrk_actvty_id 			
  	,ntwk_acty_start_dt 			
  	,ntwk_acty_start_dttm 		
  	,pre_pst_now_pmt_cd 			
  	,origng_srvc_num_val 		
  	,trmng_accs_meth_id 			
  	,ntwk_acty_dirctn_cd 		
  	,chrgd_sbscrpn_id 			
  	,trmng_sbscrpn_id 			
  	,calld_to_hm_cntry_id 		
  	,calld_from_hm_cntry_id 		
  	,origng_hm_ntwk_opr_id 		
  	,trmng_roamg_ntwk_opr_id 	
  	,origng_roamg_ntwk_opr_id 	
  	,calld_to_roamg_cntry_id 	
  	,calld_from_roamg_cntry_id 	
  	,srvc_type_cd 				
  	,comp_cd 					
  	,origng_imsi_num 			
  	,dur_uom_cd 					
  	,dur_meas 					
  	,chrg_dur_meas 				
  	,ttl_data_vol_num 			
  	,rat_type_cd 				
  	,defnd_val_chrg_dur_uom_cd 	
  	,usg_srvc_prod_id 			
  	,main_offer_id 				
  	,chrgd_prod_id 				
  	,srvc_prod_id 				
  	,chrgd_acct_id 				
  	,sub_acct_chrg_uom_cd 		
  	,usg_srvc_prod_src_cd 		
  	,defnd_val_class_type_grp_nm 
  	,ntwk_acty_chrg_amt 			
  	,defnd_val_chrg_dur_meas 	
  	,irownum
	,TRMNG_CNTRY_ID
	,ORIGNG_CNTRY_ID
FROM DTPVTT.EXT_VOL_POP_IR_USG_POP;

/* Run On Vretica */

CREATE TABLE DTPVTT.VOL_DAIL_IR_OUTB_USG_T02 AS
(
SELECT
		IR_USG.NTWK_ACTY_START_DT        
	,(CASE  
		WHEN IR_USG.NTWK_ACTY_DIRCTN_CD = 1 /* Mobile terminating */
			THEN IR_USG.TRMNG_SBSCRPN_ID
		ELSE IR_USG.CHRGD_SBSCRPN_ID END)  							AS SBSCRPN_ID             
	,IR_USG.NTWK_ACTY_DIRCTN_CD
	,IR_USG.USG_SRVC_PROD_ID
	,IR_USG.SRVC_TYPE_CD                 
	,1 AS ACCT_TYPE_CD    -- 0 is Prepiad ,   1  is Postpaid      
	,ACH.ACCT_CLASS_CD
	,IR_USG.MAIN_OFFER_ID 												AS OFFER_ID
	,CAST(NULL AS VARCHAR(10)) 											AS ADD_OFFER_ID
	,IR_USG.CHRGD_PROD_ID 												AS ADD_PROD_ID
	,IR_USG.SRVC_PROD_ID
	,CASE
		WHEN IR_USG.NTWK_ACTY_DIRCTN_CD = 1 /* Mobile terminating */
			THEN IR_USG.TRMNG_ROAMG_NTWK_OPR_ID
		ELSE IR_USG.ORIGNG_ROAMG_NTWK_OPR_ID
	END  																AS ORIGNG_NTWK_CD
	,IR_USG.TRMNG_CNTRY_ID
	,IR_USG.ORIGNG_CNTRY_ID
	,CAST(NULL AS INT) AS TRMNG_CONTINENT_ZONE_ID
	,CASE
		WHEN CTHC.name_lang1 = 'THAILAND'
			THEN '0' /* Back Home */
		WHEN IR_USG.ORIGNG_CNTRY_ID = IR_USG.TRMNG_CNTRY_ID
			THEN '1' --'Local'
		WHEN (IR_USG.ORIGNG_CNTRY_ID IS NULL) AND (IR_USG.TRMNG_CNTRY_ID IS NULL)
			THEN '5' /* Not Available */
		ELSE '2' /* International */
	END 																AS CALL_DEST
	,CAST(NULL AS INT) 													AS R2M_IND  
	,CASE
		WHEN IR_USG.MAIN_OFFER_ID = '0212010402'
			THEN 1 
		ELSE 0
	END 																AS HAPP_GO_INTR_IND    
	,CASE
		WHEN IR_USG.USG_SRVC_PROD_SRC_CD IN ('1113', '1114', '1313')
			THEN '1'
		ELSE '0'
	END 																AS PREP_CAML_IND
	,CAST(1 AS INT) 														AS INFO_SRC /* Data from CDR Source*/ 
	,IR_USG.comp_cd 													AS CO_TYPE_CD
	,IR_USG.RAT_TYPE_CD	--- Add new column 201502
	,COUNT(DISTINCT IR_USG.NTWRK_ACTVTY_ID) 								AS NCALL
	,CAST(SUM(CASE
				WHEN IR_USG.DUR_UOM_CD = 'Second' /* 3*/ AND IR_USG.iROWNUM = 1
					THEN IR_USG.DUR_MEAS  
				WHEN IR_USG.DUR_UOM_CD = 'Item' /*101*/ AND IR_USG.iROWNUM = 1
					THEN (IR_USG.DUR_MEAS * 60.0000)
				ELSE 0.0000
			END ) AS DECIMAL(18,4)) 										AS ACTL_DUR_SEC
	,CAST(SUM(CASE
				WHEN IR_USG.DUR_UOM_CD = 'Second' /*3*/ AND IR_USG.iROWNUM = 1
					THEN IR_USG.DUR_MEAS  
				WHEN IR_USG.DUR_UOM_CD = 'Item' /*101*/ AND IR_USG.iROWNUM = 1
					THEN (IR_USG.DUR_MEAS * 60.0000)
				ELSE 0.0000
			END ) AS DECIMAL(18,4)) / 60.0000 								AS ACTL_DUR_MIN    		 
	,CAST(SUM(CASE 
	     		WHEN IR_USG.DEFND_VAL_CHRG_DUR_UOM_CD = 'Second' /* 3*/
				 	THEN IR_USG.DEFND_VAL_CHRG_DUR_MEAS
	     		WHEN IR_USG.DEFND_VAL_CHRG_DUR_UOM_CD = 'Item' /* 101*/
					THEN (IR_USG.DEFND_VAL_CHRG_DUR_MEAS * 60.0000) 
	     		ELSE 0.0000
	  		END) AS DECIMAL(18,4)) 											AS CHRG_DUR_SEC   
	,CAST(SUM(CASE 
	    		WHEN IR_USG.DEFND_VAL_CHRG_DUR_UOM_CD = 'Second' /* 3*/
					THEN IR_USG.DEFND_VAL_CHRG_DUR_MEAS
	     		WHEN IR_USG.DEFND_VAL_CHRG_DUR_UOM_CD = 'Item' /* 101*/
				 	THEN (IR_USG.DEFND_VAL_CHRG_DUR_MEAS * 60.0000) 
	     		ELSE 0.0000
	  		END) AS DECIMAL(18,4)) / 60.0000 								AS CHRG_DUR_MIN
	,SUM(ZEROIFNULL(CAST(IR_USG.TTL_DATA_VOL_NUM AS DECIMAL(18,4)) / 1024.0000))	AS ACTL_VOL             
	,CAST(SUM(CASE
				WHEN IR_USG.DEFND_VAL_CHRG_DUR_UOM_CD = 'Byte' /* 4*/
					THEN CAST(IR_USG.DEFND_VAL_CHRG_DUR_MEAS AS DECIMAL(18,4))/1024.0000 
	            ELSE 0.0000
			END) AS DECIMAL(18,4)) 											AS CHRG_VOL
	,CAST(SUM(CASE
				WHEN IR_USG.SUB_ACCT_CHRG_UOM_CD = 'Baht' /*0*/ AND IR_USG.DEFND_VAL_CLASS_TYPE_GRP_NM = 'M'
					THEN (IR_USG.NTWK_ACTY_CHRG_AMT)
				ELSE 0.0000
			END ) AS DECIMAL(18,4)) 										AS ACTL_AMNT  
	,CAST(SUM(
			CAST(ZEROIFNULL(IR_USG.NTWK_ACTY_CHRG_AMT) AS DECIMAL(18,4))
			/(CASE
					WHEN CTR.exchange_rate  IS NOT NULL
						THEN CTR.exchange_rate  
					ELSE 1 
			END)) AS DECIMAL(18,4))											AS SDR_AMNT
	,CAST(SUM(CASE
				WHEN  IR_USG.SUB_ACCT_CHRG_UOM_CD = 'Baht' /*0*/ AND IR_USG.DEFND_VAL_CLASS_TYPE_GRP_NM = 'M'
					THEN (IR_USG.NTWK_ACTY_CHRG_AMT)
				ELSE 0.0000
			END ) AS DECIMAL(18,4)) 										AS BASE_AMNT
FROM DTPVTT.VOL_POP_IR_USG_POP AS IR_USG
LEFT JOIN DTPVTC.SUB_D_PROFILE_SUBSCRIPTION_DAILY AS ACH
	ON IR_USG.CHRGD_ACCT_ID = ACH.ACCT_ID
	--AND ( IR_USG.NTWK_ACTY_START_DTTM BETWEEN ACH.REC_START_DT AND ACH.REC_END_DT )
LEFT JOIN DTPVTO.DIM_CBS_TB_COUNTRYDEF AS CTHC
	ON CTHC.COUNTRYCODE = IR_USG.TRMNG_CNTRY_ID 
LEFT OUTER JOIN dtpvto.dim_prm_exchange_rate  AS CTR
	ON CTR.FILE_DATE = '${DATE_DATE}'  
	--'${DATE_DATE} 00:00:00' BETWEEN CTR.CRCY_TRNSLTN_RATE_START_DTTM  AND CTR.CRCY_TRNSLTN_RATE_END_DTTM
GROUP BY  1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22 
);

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
      (
       NTWK_ACTY_START_DT
      ,SBSCRPN_ID
      ,NTWK_ACTY_DIRCTN_CD
      ,USG_SRVC_PROD_ID
      ,SRVC_TYPE_CD
      ,ACCT_TYPE_CD
      ,ACCT_CLASS_CD
      ,OFFER_ID
      ,ADD_OFFER_ID
      ,ADD_PROD_ID
      ,SRVC_PROD_ID
      ,ORIGNG_NTWK_CD
      ,ORIGNG_CNTRY_ID
      ,TRMNG_CNTRY_ID
      ,TRMNG_CONTINENT_ZONE_ID
      ,CALL_DEST
      ,R2M_IND
      ,HAPP_GO_INTR_IND
      ,PREP_CAML_IND
      ,INFO_SRC
      ,NCALL
      ,ACTL_DUR_SEC
      ,ACTL_DUR_MIN
      ,CHRG_DUR_SEC
      ,CHRG_DUR_MIN
      ,ACTL_VOL
      ,CHRG_VOL
      ,ACTL_AMNT
      ,SDR_AMNT
      ,BASE_AMNT
      ,CO_TYPE_CD
      ,RAT_TYPE_CD	--- Add new column 201502
      ,REC_START_DT
      ,REC_END_DT
      ,REC_DELETED_FLAG
      ,CTL_ID
      ,INS_PROC_NAME
      ,INS_TXF_BATCHID
      ,UPD_PROC_NAME
      ,UPD_TXF_BATCHID
      ,BUSINESS_DATE
)
SELECT 
      CAST(NTWK_ACTY_START_DT AS TIMESTAMP)
      ,SBSCRPN_ID
      ,NTWK_ACTY_DIRCTN_CD
      ,USG_SRVC_PROD_ID
      ,SRVC_TYPE_CD
      ,ACCT_TYPE_CD
      ,ACCT_CLASS_CD
      ,OFFER_ID
      ,ADD_OFFER_ID
      ,ADD_PROD_ID
      ,SRVC_PROD_ID
      ,ORIGNG_NTWK_CD
      ,CAST(ORIGNG_CNTRY_ID AS INT)
      ,CAST(TRMNG_CNTRY_ID AS INT)
      ,TRMNG_CONTINENT_ZONE_ID
      ,CAST(CALL_DEST AS INT)
      ,R2M_IND
      ,HAPP_GO_INTR_IND
      ,CAST(PREP_CAML_IND AS INT)
      ,INFO_SRC
      ,NCALL
      ,ACTL_DUR_SEC
      ,ACTL_DUR_MIN
      ,CHRG_DUR_SEC
      ,CHRG_DUR_MIN
      ,ACTL_VOL
      ,CHRG_VOL
      ,ACTL_AMNT
      ,SDR_AMNT
      ,BASE_AMNT
      ,CO_TYPE_CD
      ,RAT_TYPE_CD
      ,'${DATE_DATE} 00:00:00'          AS REC_START_DT
      ,'9999-12-31 23:59:59'            AS REC_END_DT
      ,'0'                              AS REC_DELETED_FLAG
      ,CAST(0 AS VARCHAR(10))           AS CTL_ID
      ,'${PROCESS_NAME}'                AS INS_PROC_NAME
      ,CAST(NULL AS INT)                AS INS_TXF_BATCHID
      ,CAST(NULL AS VARCHAR(30))        AS UPD_PROC_NAME
      ,CAST(NULL AS INT)                AS UPD_TXF_BATCHID
      ,'${DATE_DATE}'					AS BUSINESS_DATE
FROM  DTPVTT.VOL_DAIL_IR_OUTB_USG_T02;

--DROP TABLE IF EXISTS DTPVTT.EXT_VOL_POP_IR_USG_POP;
--DROP TABLE IF EXISTS DTPVTT.VOL_POP_IR_USG_POP;
--DROP TABLE IF EXISTS DTPVTT.VOL_DAIL_IR_OUTB_USG_T02;

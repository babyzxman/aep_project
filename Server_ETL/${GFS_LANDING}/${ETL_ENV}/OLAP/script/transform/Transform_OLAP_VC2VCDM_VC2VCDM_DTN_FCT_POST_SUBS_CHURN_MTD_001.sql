/*#######################################################################
#  Script          :  Transform_OLAP_VC2VCDM_VC2VCDM_DTN_FCT_POST_SUBS_CHURN_MTD_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DTN_FCT_POST_SUBS_CHURN_MTD
#  Team            :  BI
#  Developer       :  Nattawut K.
#  SA              :  Kobchai M.
#  Description     :  Postpaid Subs Churn (Month-To-Date) 
#  --------------------------------------------------------------------
#  Purpose         :  Daily Load for Postpaid Subs Churn (Month-To-Date) 
#  Target Table    :  EDWOACS.DTN_FCT_POST_SUBS_CHURN_MTD						
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#
#  Source Tables
#  DTPVTA.DTN_FCT_POST_SUBS_CHURN_MTD
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0		Nattawut K.	           2024-11-05	   INITIAL VERSION
#  ---------------------------------------------------------------------
########################################################################*/


CREATE TABLE IF NOT EXISTS DTPVTT.VC2VCDM_DTN_FCT_POST_SUBS_CHURN_MTD
(
    SNAP_TM_KEY_DAY int,
    CHURN_TM_KEY_DAY int,
    RE_ACTVTN_TM_KEY_DAY int,
    CHURN_DT date,
    CHURN_CTGRY varchar(15),
    CUST_ACCT_KEY numeric(38,0),
    CUST_ACCT_NBR varchar(50),
    PROD_KEY numeric(38,0),
    PROD_NBR varchar(300),
    REF_RESRE_NBR varchar(150),
    CMPNY_CD varchar(15),
    CUST_CTGRY varchar(50),
    PROD_TYP_CD numeric(38,0),
    PROD_TYP_NM varchar(750),
    PROD_CTGRY varchar(150),
    PROD_STAT varchar(100),
    PROD_SUB_TYP varchar(20),
    CUR_PP_KEY numeric(38,0),
    CUR_PP_NM varchar(128),
    CUR_PP_DESC varchar(1024),
    CUR_PP_RATE numeric(19,4),
    PROD_OFR_SGMNT varchar(100),
    CUR_PPS_KEY numeric(38,0),
    CUR_PPS_NM varchar(30),
    CUR_PPS_DESC varchar(1024),
    CUR_PPS_SEGMENT varchar(255),
    CUR_OFR_GRP varchar(100),
    CUR_OFR_GRP_DESC varchar(200),
    SUBS_ACTV_DT date,
    SUBS_ACTV_TM_KEY_DAY int,
    AOU int,
    ACTV_GROUP varchar(6),
    CUR_STAT_KEY varchar(100),
    STAT_ACTVTY_RS_DESC varchar(512),
    STAT_KPI_DESC varchar(50),
    STAT_KPI_GRP_DESC varchar(50),
    STAT_ACTVTY_DESC varchar(512),
    DWH_CHURN_TYPE varchar(20),
    DWH_SL_CD varchar(50),
    BILL_CCAATT_CD varchar(18),
    SL_CCAATT_CD varchar(18),
    SBCRBR_CCAATT_CD varchar(18),
    DWH_CCAATT_CD varchar(18),
    MOST_USE_CCAATT_CD varchar(18),
    MOST_USE_CELLSITE varchar(100),
    MOST_USE_CELLSITE_CCAATT_CD varchar(18),
    MOST_USE_CELLSITE_NM varchar(100),
    BILL_STMT_NBR varchar(180),
    BILL_AMT numeric(38,0),
    INVC_MTH numeric(38,0),
    INVC_KEY varchar(50),
    INVC_NBR varchar(50),
    CYCL_KEY numeric(38,0),
    CONVERGENCE_CD varchar(30),
    VOLUN_DEACTV_DLR_CD varchar(20),
    VOLUN_DEACTV_SL_CD varchar(32),
    VOLUN_RSN_DESC varchar(200),
    VOLUN_SUB_RSN_DESC varchar(100),
    VOLUN_MNP_TYP varchar(30),
    VOLUN_RCP varchar(60),
    VOLUN_REC_OPRTR varchar(2),
    VOLUN_REC_OPRTR_NM varchar(50),
    FST_OVERDUE_TYP varchar(2),
    FST_OVERDUE_SEQ_NO numeric(4,0),
    FST_OVERDUE_MNTH numeric(38,0),
    FST_OVERDUE_CYCL_KEY numeric(38,0),
    FST_OVERDUE_INVC_KEY varchar(50),
    FST_OVERDUE_DUE_DT date,
    OPEN_INVC int,
    VOLUN_IND int,
    INVOLUN_IND int,
    SILENT_IND int,
    SILENT_IN_IND int,
    SILENT_OUT_IND int,
    SILENT_STAT varchar(3),
    SILENT_STAT_DT date,
    SRC_DATA_DT int,
    HD_LOADDATE timestamp,
    ACTVN_TYP varchar(50),
    DWH_MNP_TYP varchar(30),
    CHURN_CTGRY_TYPE int,
    PAR_KEY int,
    CUR_PP_GRP varchar(50),
    SUBR_ID int,
    BUSINESS_DATE date,
    SWON_TYP varchar(30),
    SWON_SL_CHNL varchar(30),
    SWOF_CHNL varchar(30),
    VOLUN_DEACTV_DLR_NM varchar(256),
    SWON_PRTNR_CD varchar(30),
    SWON_PRTNR_NM varchar(256),
    USG_MTH int,
    AVG_VOICE_OUT_DUR_MINS_3M numeric(18,4),
    AVG_VOICE_OUT_DOM_DUR_MINS_3M numeric(18,4),
    AVG_VOICE_OUT_IDD_DUR_MINS_3M numeric(18,4),
    AVG_VOICE_OUT_IR_DUR_MINS_3M numeric(18,4),
    AVG_DATA_VOL_MB_3M numeric(18,4),
    AVG_DATA_VOL_DOM_MB_3M numeric(18,4),
    AVG_DATA_VOL_IR_MB_3M numeric(18,4),
    ROOT_SUBS_ACTV_DT timestamp(0),
    ROOT_SUBS_ACTV_TM_KEY_DAY int,
	BILL_AMT_INC_VAT numeric(18,4),
	ORIG_PPS_KEY varchar(1),
	ORIG_PPS_NM varchar(1),
	PREV_PPS_KEY varchar(1),
	PREV_PPS_NM varchar(1),
	RESUME_TM_KEY_DAY INT ,
	VOLUN_RCP_CD varchar(2),
	DWH_START_DT timestamp(0),
	DWH_START_TM_KEY_DAY INT,
	REPORTED_SUBS_STAT varchar(1),
	TEST_SIM_FLAG varchar(1),
	SPECIAL_NBR_FLAG varchar(1),
	CHURN_IND INT,
	CUR_PPS_EXP_DT DATE,
	PREV_PPS_EXP_DT DATE
	);


TRUNCATE TABLE DTPVTT.VC2VCDM_DTN_FCT_POST_SUBS_CHURN_MTD;

INSERT INTO DTPVTT.VC2VCDM_DTN_FCT_POST_SUBS_CHURN_MTD 
(
    SNAP_TM_KEY_DAY
    ,CHURN_TM_KEY_DAY
    ,RE_ACTVTN_TM_KEY_DAY
    ,CHURN_DT
    ,CHURN_CTGRY
    ,CUST_ACCT_KEY
    ,CUST_ACCT_NBR
    ,PROD_KEY
    ,PROD_NBR
    ,REF_RESRE_NBR
    ,CMPNY_CD
    ,CUST_CTGRY
    ,PROD_TYP_CD
    ,PROD_TYP_NM
    ,PROD_CTGRY
    ,PROD_STAT
    ,PROD_SUB_TYP
    ,CUR_PP_KEY
    ,CUR_PP_NM
    ,CUR_PP_DESC
    ,CUR_PP_RATE
    ,PROD_OFR_SGMNT
    ,CUR_PPS_KEY
    ,CUR_PPS_NM
    ,CUR_PPS_DESC
    ,CUR_PPS_SEGMENT
    ,CUR_OFR_GRP
    ,CUR_OFR_GRP_DESC
    ,SUBS_ACTV_DT
    ,SUBS_ACTV_TM_KEY_DAY
    ,AOU
    ,ACTV_GROUP
    ,CUR_STAT_KEY
    ,STAT_ACTVTY_RS_DESC
    ,STAT_KPI_DESC
    ,STAT_KPI_GRP_DESC
    ,STAT_ACTVTY_DESC
    ,DWH_CHURN_TYPE
    ,DWH_SL_CD
    ,BILL_CCAATT_CD
    ,SL_CCAATT_CD
    ,SBCRBR_CCAATT_CD
    ,DWH_CCAATT_CD
    ,MOST_USE_CCAATT_CD
    ,MOST_USE_CELLSITE
    ,MOST_USE_CELLSITE_CCAATT_CD
    ,MOST_USE_CELLSITE_NM
    ,BILL_STMT_NBR
    ,BILL_AMT
    ,INVC_MTH
    ,INVC_KEY
    ,INVC_NBR
    ,CYCL_KEY
    ,CONVERGENCE_CD
    ,VOLUN_DEACTV_DLR_CD
    ,VOLUN_DEACTV_SL_CD
    ,VOLUN_RSN_DESC
    ,VOLUN_SUB_RSN_DESC
    ,VOLUN_MNP_TYP
    ,VOLUN_RCP
    ,VOLUN_REC_OPRTR
    ,VOLUN_REC_OPRTR_NM
    ,FST_OVERDUE_TYP
    ,FST_OVERDUE_SEQ_NO
    ,FST_OVERDUE_MNTH
    ,FST_OVERDUE_CYCL_KEY
    ,FST_OVERDUE_INVC_KEY
    ,FST_OVERDUE_DUE_DT
    ,OPEN_INVC
    ,VOLUN_IND
    ,INVOLUN_IND
    ,SILENT_IND
    ,SILENT_IN_IND
    ,SILENT_OUT_IND
    ,SILENT_STAT
    ,SILENT_STAT_DT
    ,SRC_DATA_DT
    ,HD_LOADDATE
    ,ACTVN_TYP
    ,DWH_MNP_TYP
    ,CHURN_CTGRY_TYPE
    ,PAR_KEY
    ,CUR_PP_GRP
    ,SUBR_ID
	,BUSINESS_DATE
    ,SWON_TYP 
    ,SWON_SL_CHNL
    ,SWOF_CHNL
    ,VOLUN_DEACTV_DLR_NM
    ,SWON_PRTNR_CD
    ,SWON_PRTNR_NM
    ,USG_MTH
    ,AVG_VOICE_OUT_DUR_MINS_3M
    ,AVG_VOICE_OUT_DOM_DUR_MINS_3M
    ,AVG_VOICE_OUT_IDD_DUR_MINS_3M
    ,AVG_VOICE_OUT_IR_DUR_MINS_3M
    ,AVG_DATA_VOL_MB_3M
    ,AVG_DATA_VOL_DOM_MB_3M
    ,AVG_DATA_VOL_IR_MB_3M
    ,ROOT_SUBS_ACTV_DT 
    ,ROOT_SUBS_ACTV_TM_KEY_DAY 
	,BILL_AMT_INC_VAT
	,ORIG_PPS_KEY
	,ORIG_PPS_NM 
	,PREV_PPS_KEY 
	,PREV_PPS_NM 
	,RESUME_TM_KEY_DAY
	,VOLUN_RCP_CD 
	,DWH_START_DT 
	,DWH_START_TM_KEY_DAY 
	,REPORTED_SUBS_STAT
	,TEST_SIM_FLAG 
	,SPECIAL_NBR_FLAG 
	,CHURN_IND 
	,CUR_PPS_EXP_DT 
	,PREV_PPS_EXP_DT 

)
SELECT
    SNAP_TM_KEY_DAY
    ,CHURN_TM_KEY_DAY
    ,RE_ACTVTN_TM_KEY_DAY
    ,CHURN_DT
    ,CHURN_CTGRY
    ,CUST_ACCT_KEY
    ,CUST_ACCT_NBR
    ,PROD_KEY
    ,PROD_NBR
    ,REF_RESRE_NBR
    ,CMPNY_CD
    ,CUST_CTGRY
    ,PROD_TYP_CD
    ,PROD_TYP_NM
    ,PROD_CTGRY
    ,PROD_STAT
    ,PROD_SUB_TYP
    ,CUR_PP_KEY
    ,CUR_PP_NM
    ,CUR_PP_DESC
    ,CUR_PP_RATE
    ,PROD_OFR_SGMNT
    ,CUR_PPS_KEY
    ,CUR_PPS_NM
    ,CUR_PPS_DESC
    ,CUR_PPS_SEGMENT
    ,CUR_OFR_GRP
    ,CUR_OFR_GRP_DESC
    ,SUBS_ACTV_DT
    ,SUBS_ACTV_TM_KEY_DAY
    ,AOU
    ,ACTV_GROUP
    ,CUR_STAT_KEY
    ,STAT_ACTVTY_RS_DESC
    ,STAT_KPI_DESC
    ,STAT_KPI_GRP_DESC
    ,STAT_ACTVTY_DESC
    ,DWH_CHURN_TYPE
    ,DWH_SL_CD
    ,BILL_CCAATT_CD
    ,SL_CCAATT_CD
    ,SBCRBR_CCAATT_CD
    ,DWH_CCAATT_CD
    ,MOST_USE_CCAATT_CD
    ,MOST_USE_CELLSITE
    ,MOST_USE_CELLSITE_CCAATT_CD
    ,MOST_USE_CELLSITE_NM
    ,BILL_STMT_NBR
    ,BILL_AMT
    ,INVC_MTH
    ,INVC_KEY
    ,INVC_NBR
    ,CYCL_KEY
    ,CONVERGENCE_CD
    ,VOLUN_DEACTV_DLR_CD
    ,VOLUN_DEACTV_SL_CD
    ,VOLUN_RSN_DESC
    ,VOLUN_SUB_RSN_DESC
    ,VOLUN_MNP_TYP
    ,VOLUN_RCP
    ,VOLUN_REC_OPRTR
    ,VOLUN_REC_OPRTR_NM
    ,FST_OVERDUE_TYP
    ,FST_OVERDUE_SEQ_NO
    ,FST_OVERDUE_MNTH
    ,FST_OVERDUE_CYCL_KEY
    ,FST_OVERDUE_INVC_KEY
    ,FST_OVERDUE_DUE_DT
    ,OPEN_INVC
    ,VOLUN_IND
    ,INVOLUN_IND
    ,SILENT_IND
    ,SILENT_IN_IND
    ,SILENT_OUT_IND
    ,SILENT_STAT
    ,SILENT_STAT_DT
    ,SRC_DATA_DT
    ,HD_LOADDATE
    ,ACTVN_TYP
    ,DWH_MNP_TYP
    ,CHURN_CTGRY_TYPE
    ,PAR_KEY
    ,CUR_PP_GRP
    ,SUBR_ID
	,BUSINESS_DATE
    ,SWON_TYP 
    ,SWON_SL_CHNL
    ,SWOF_CHNL
    ,VOLUN_DEACTV_DLR_NM
    ,SWON_PRTNR_CD
    ,SWON_PRTNR_NM
    ,USG_MTH
    ,AVG_VOICE_OUT_DUR_MINS_3M
    ,AVG_VOICE_OUT_DOM_DUR_MINS_3M
    ,AVG_VOICE_OUT_IDD_DUR_MINS_3M
    ,AVG_VOICE_OUT_IR_DUR_MINS_3M
    ,AVG_DATA_VOL_MB_3M
    ,AVG_DATA_VOL_DOM_MB_3M
    ,AVG_DATA_VOL_IR_MB_3M
    ,ROOT_SUBS_ACTV_DT 
    ,ROOT_SUBS_ACTV_TM_KEY_DAY
	,BILL_AMT_INC_VAT
	,ORIG_PPS_KEY
	,ORIG_PPS_NM 
	,PREV_PPS_KEY 
	,PREV_PPS_NM 
	,RESUME_TM_KEY_DAY
	,VOLUN_RCP_CD 
	,DWH_START_DT 
	,DWH_START_TM_KEY_DAY 
	,REPORTED_SUBS_STAT
	,TEST_SIM_FLAG 
	,SPECIAL_NBR_FLAG 
	,CHURN_IND 
	,CUR_PPS_EXP_DT 
	,PREV_PPS_EXP_DT 
FROM DTPVTA.DTN_FCT_POST_SUBS_CHURN_MTD
WHERE BUSINESS_DATE::DATE =  CAST('${DATE_DATE}' AS DATE) ;
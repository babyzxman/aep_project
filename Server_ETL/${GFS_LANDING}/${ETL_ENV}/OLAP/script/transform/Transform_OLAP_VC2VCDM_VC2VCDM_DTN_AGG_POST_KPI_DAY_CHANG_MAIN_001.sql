/*#######################################################################
#  Script          :  Transform_OLAP_VC2VCDM_VC2VCDM_DTN_AGG_POST_KPI_DAY_CHANG_MAIN_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DTN_AGG_POST_KPI_DAY_CHANG_MAIN
#  Team            :  BI
#  Developer       :  Ratthanan B.
#  SA              :  
#  Description     :  Postpaid Revenue -1 
#  --------------------------------------------------------------------
#  Purpose         :  Daily Load for Postpaid Revenue -1
#  Target Table    :  EDMTMP.DTN_AGG_POST_KPI_DAY_CHANG_MAIN						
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
#  DTPVTA.AGG_POST_KPI_DAY
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0		Ratthanan B.	           2025-01-21	   INITIAL VERSION
#  ---------------------------------------------------------------------
########################################################################*/

CREATE TABLE IF NOT EXISTS DTPVTT.VC2VCDM_DTN_AGG_POST_KPI_DAY_CHANG_MAIN
(	
	MNTH_ID int,
    KPI_GRP varchar(100),
    KPI_TM_KEY_DAY int,
    KPI_DATA_DT date,
    BILL_CYCLE_MTH_KEY int,
    BILL_CYCLE_CD int,
    COMPANY_NM varchar(50),
    PROD_CTGRY varchar(20),
    SRC_CTGRY varchar(100),
    GRP_SPECIAL_CHNL varchar(100),
    GRP_CHNL varchar(100),
    GRP_TDS_SPECIAL_CHNL varchar(100),
    TDS_SPECIAL_CHNL varchar(100),
    PARTNER_TYPE varchar(20),
    CCAATT_CD varchar(20),
    KPI_GRP_CTGRY_SEQ numeric(38,0),
    KPI_GRP_CTGRY varchar(200),
    KPI_CTGRY_L1_SEQ numeric(38,0),
    KPI_CTGRY_L1 varchar(200),
    KPI_CTGRY_L2_SEQ numeric(38,0),
    KPI_CTGRY_L2 varchar(200),
    KPI_CTGRY_L3_SEQ numeric(38,0),
    KPI_CTGRY_L3 varchar(200),
    KPI_CTGRY_L4_SEQ numeric(38,0),
    KPI_CTGRY_L4 varchar(200),
    KPI_TYPE varchar(50),
    TOTAL_AMT numeric(38,4),
    UOM varchar(50),
    TOTAL_SUB numeric(38,0),
    KPI_GRP_IND int,
    SRC_CTGRY_IND int,
    BUSINESS_DATE date,
    EXECUTION_ID int,
    PROCESS_NAME varchar(100),
    DW_LAST_UPDATE_DT timestamp,
	VC_PAR_KEY date,
	VC_SYN_DATE timestamp
);

TRUNCATE TABLE DTPVTT.VC2VCDM_DTN_AGG_POST_KPI_DAY_CHANG_MAIN;

INSERT INTO DTPVTT.VC2VCDM_DTN_AGG_POST_KPI_DAY_CHANG_MAIN 
(
	MNTH_ID,
    KPI_GRP,
    KPI_TM_KEY_DAY,
    KPI_DATA_DT,
    BILL_CYCLE_MTH_KEY,
    BILL_CYCLE_CD,
    COMPANY_NM,
    PROD_CTGRY,
    SRC_CTGRY,
    GRP_SPECIAL_CHNL,
    GRP_CHNL,
    GRP_TDS_SPECIAL_CHNL,
    TDS_SPECIAL_CHNL,
    PARTNER_TYPE,
    CCAATT_CD,
    KPI_GRP_CTGRY_SEQ,
    KPI_GRP_CTGRY,
    KPI_CTGRY_L1_SEQ,
    KPI_CTGRY_L1,
    KPI_CTGRY_L2_SEQ,
    KPI_CTGRY_L2,
    KPI_CTGRY_L3_SEQ,
    KPI_CTGRY_L3,
    KPI_CTGRY_L4_SEQ,
    KPI_CTGRY_L4,
    KPI_TYPE,
    TOTAL_AMT,
    UOM,
    TOTAL_SUB,
    KPI_GRP_IND,
    SRC_CTGRY_IND,
    BUSINESS_DATE,
    EXECUTION_ID,
    PROCESS_NAME,
    DW_LAST_UPDATE_DT,
	VC_PAR_KEY,
	VC_SYN_DATE
)
SELECT
	MNTH_ID,
    KPI_GRP,
    KPI_TM_KEY_DAY,
    KPI_DATA_DT,
    BILL_CYCLE_MTH_KEY,
    BILL_CYCLE_CD,
    COMPANY_NM,
    PROD_CTGRY,
    SRC_CTGRY,
    GRP_SPECIAL_CHNL,
    GRP_CHNL,
    GRP_TDS_SPECIAL_CHNL,
    TDS_SPECIAL_CHNL,
    PARTNER_TYPE,
    CCAATT_CD,
    KPI_GRP_CTGRY_SEQ,
    KPI_GRP_CTGRY,
    KPI_CTGRY_L1_SEQ,
    KPI_CTGRY_L1,
    KPI_CTGRY_L2_SEQ,
    KPI_CTGRY_L2,
    KPI_CTGRY_L3_SEQ,
    KPI_CTGRY_L3,
    KPI_CTGRY_L4_SEQ,
    KPI_CTGRY_L4,
    KPI_TYPE,
    TOTAL_AMT,
    UOM,
    TOTAL_SUB,
    KPI_GRP_IND,
    SRC_CTGRY_IND,
    BUSINESS_DATE,
    EXECUTION_ID,
    PROCESS_NAME,
    DW_LAST_UPDATE_DT,
	KPI_DATA_DT as VC_PAR_KEY,
    CURRENT_TIMESTAMP as VC_SYN_DATE
FROM
    DTPVTA.AGG_POST_KPI_DAY
WHERE MNTH_ID =  CAST(TO_CHAR(DATE '${DATE_DATE}' - 1, 'YYYYMM') AS INT)
AND SRC_CTGRY_IND = 5 ;
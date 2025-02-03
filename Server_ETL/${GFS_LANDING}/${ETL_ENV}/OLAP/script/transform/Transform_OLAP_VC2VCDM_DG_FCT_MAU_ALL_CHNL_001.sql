/*#######################################################################
#  Script          :  Transform_OLAP_VC2VCDM_DG_FCT_MAU_ALL_CHNL_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  VC2VCDM_DG_FCT_MAU_ALL_CHNL
#  Team            :  BI
#  Developer       :  Ratthanan B.
#  SA              :
#  Description     :  Postpaid Revenue -1
#  --------------------------------------------------------------------
#  Purpose         :  Daily Load for Postpaid Revenue -1
#  Target Table    :  EDMTMP.VC2VCDM_DG_FCT_MAU_ALL_CHNL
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
#  1. EDMOACS.TRU_DG_FCT_MAU_ALL_CHNL
#  2. EDMOACS.DTN_DG_FCT_MAU_ALL_CHNL
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0		Suebsakul A.           2025-01-27	   INITIAL VERSION
#  ---------------------------------------------------------------------
########################################################################*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} /* EDMTMP.VC2VCDM_DG_FCT_MAU_ALL_CHNL */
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
WHERE MNTH_ID =  CAST(TO_CHAR(DATE '${DATE_DATE}', 'YYYYMM') AS INT)
AND SRC_CTGRY_IND = 1 ;

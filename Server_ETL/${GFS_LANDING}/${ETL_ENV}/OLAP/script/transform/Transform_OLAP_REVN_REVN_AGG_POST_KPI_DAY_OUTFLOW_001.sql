/*#######################################################################
#  Script        :  Transform_OLAP_REVN_REVN_AGG_POST_KPI_DAY_OUTFLOW_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  REVN_AGG_POST_KPI_DAY_OUTFLOW
#  Team          :  BI
#  Developer     :  Ratthanan B.
#  SA            :  
#  Description   :  Performanc Postpaid Outflow
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3-DASH
#  Target Table  :  DTPVTA.AGG_POST_KPI_DAY
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#      ${DB_AGG_DASH} =  DTPVTA_DASH
#      ${DB_STAGE_PO} =  DTPVTT_PO
#  ---------------------------------------------------------------------
# Author         : Ratthanan B.
# Change History :
# Change Date  Changed By             Change Description
# -----------  ---------------------  ---------------------------------------------------------------------------------
# 09-01-2025	Ratthanan B.		Create Version 1.0
#------------------------------------------------------
# Description
# SRC_CTGRY_IND = 1 from DAIL_PERF_PO_BILL
# SRC_CTGRY_IND = 2 from DAIL_PERF_PO_REVN_CCAATT
# SRC_CTGRY_IND = 3 from DAIL_PERF_PO_INFLOW_CCAATT
# SRC_CTGRY_IND = 4 from DAIL_PERF_PO_OUTFLOW_CCAATT
# SRC_CTGRY_IND = 5 from DAIL_PERF_PO_CHANG_MAIN_CCAATT
# SRC_CTGRY_IND = 6 from DAIL_PERF_PO_TOPPING_CCAATT
# SRC_CTGRY_IND = 7 from DAIL_PERF_PO_USER_CCAATT
#
########################################################################*/
---------------Key Master---------------
DROP TABLE IF EXISTS ${DB_STAGE}.agg_post_kpi_d_out_key_tmp;
CREATE  TABLE IF NOT EXISTS ${DB_STAGE}.agg_post_kpi_d_out_key_tmp as   
SELECT 
    DAY_ID,
    CASE 
        WHEN UPPER(TRIM(ouf.SWOF_TYPE)) = 'CLOSE' THEN 'SWITCH OFF'
        WHEN UPPER(TRIM(ouf.SWOF_TYPE)) = 'PORT OUT' THEN 'MNP PORT OUT'
        WHEN UPPER(TRIM(ouf.SWOF_TYPE)) = 'POST TO PRE' THEN 'POST TO PRE'
        ELSE 'OTHER SWITCH OFF TYPE' 
    END AS swof_key_join,
    CASE 
        WHEN UPPER(TRIM(ouf.AOU_BAND)) = '1) AOU <= 3M' THEN '1) AOU <= 3M'
        WHEN UPPER(TRIM(ouf.AOU_BAND)) = '2) AOU 4 - 12M' THEN '2) AOU 4 - 12M'
        WHEN UPPER(TRIM(ouf.AOU_BAND)) = '3) AOU 1 - 2Y' THEN '3) AOU 1 - 2Y'
        WHEN UPPER(TRIM(ouf.AOU_BAND)) = '4) AOU > 2Y' THEN '4) AOU > 2Y'
    END AS aou_key_join,
    CASE 
        WHEN UPPER(TRIM(ouf.ARPU_BAND)) = '01) 0 B' THEN '01) ARPU 0 B'
        WHEN UPPER(TRIM(ouf.ARPU_BAND)) = '02) 1 - 100 B' THEN '02) ARPU 1 - 100 B'
        WHEN UPPER(TRIM(ouf.ARPU_BAND)) = '03) 101 - 150 B' THEN '03) ARPU 101 - 150 B'
        WHEN UPPER(TRIM(ouf.ARPU_BAND)) = '04) 151 - 250 B' THEN '04) ARPU 151 - 250 B'
        WHEN UPPER(TRIM(ouf.ARPU_BAND)) = '05) 251 - 300 B' THEN '05) ARPU 251 - 300 B'
        WHEN UPPER(TRIM(ouf.ARPU_BAND)) = '06) 301 - 500 B' THEN '06) ARPU 301 - 500 B'
        WHEN UPPER(TRIM(ouf.ARPU_BAND)) = '07) 501 - 750 B' THEN '07) ARPU 501 - 750 B'
        WHEN UPPER(TRIM(ouf.ARPU_BAND)) = '08) 751 - 1000 B' THEN '08) ARPU 751 - 1000 B'
        WHEN UPPER(TRIM(ouf.ARPU_BAND)) = '09) 1001 - 1949 B' THEN '09) ARPU 1001 - 1949 B'
        WHEN UPPER(TRIM(ouf.ARPU_BAND)) = '10) > 1949 B' THEN '10) ARPU > 1949 B'
    END AS arpu_key_join,
    CCAATT,
    CHURN_REVN_AMNT,
    STOP_BILL_REVN_AMNT,
    RECON_STOP_BILL_REVN_AMNT,
    CHURN_NSUBR,
    STOP_BILL_NSUBR,
    RECON_STOP_BILL_NSUBR,
    OUTFLOW_TYPE,
	BUSINESS_DATE
FROM ${DB_AGG}.DAIL_PERF_PO_OUTFLOW_CCAATT ouf
WHERE DAY_ID BETWEEN DATE '${MONTH_FDATE}' AND DATE '${DATE_DATE}'
AND UPPER(TRIM(ACCT_CLASS_NM)) = 'INDIVIDUAL';

--------------------------------------------------------------------------------------------------------------------

---------------Involun---------------
DROP TABLE IF EXISTS ${DB_STAGE}.agg_post_kpi_d_out_tmp;
CREATE  TABLE IF NOT EXISTS ${DB_STAGE}.agg_post_kpi_d_out_tmp as
SELECT 
	CAST(TO_CHAR(tmp.DAY_ID, 'YYYYMM') AS INT) AS MNTH_ID,
     kpi.KPI_GRP,
     CAST(TO_CHAR(tmp.DAY_ID, 'YYYYMMDD') AS INT) AS KPI_TM_KEY_DAY,
     tmp.DAY_ID AS KPI_DATA_DT,
     kpi.SRC_CTGRY ,
     tmp.ccaatt AS CCAATT_CD,
     kpi.KPI_GRP_CTGRY_SEQ,
     kpi.KPI_GRP_CTGRY,
     kpi.KPI_CTGRY_L1_SEQ,
     kpi.KPI_CTGRY_L1,
     kpi.KPI_CTGRY_L2_SEQ,
     kpi.KPI_CTGRY_L2,
     kpi.KPI_CTGRY_L3_SEQ,
     kpi.KPI_CTGRY_L3,
     kpi.KPI_CTGRY_L4_SEQ,
     kpi.KPI_CTGRY_L4,
     SUM(tmp.CHURN_REVN_AMNT) AS TOTAL_AMT,
     SUM(tmp.CHURN_NSUBR) AS TOTAL_SUB,
     kpi.kpi_grp_ind,
     kpi.DTN_SRC_CTGRY_IND,
     tmp.BUSINESS_DATE
FROM ${DB_STAGE}.agg_post_kpi_d_out_key_tmp tmp
LEFT JOIN ${DB_AGG}.C_KPI_POST_REV_CTGRY KPI
ON 1=1
  AND kpi.DTN_SRC_CTGRY_IND = 4
  AND UPPER(TRIM(kpi.SRC_CTGRY)) = 'OUTFLOW - INVOLUN' 
  AND UPPER(TRIM(kpi.KPI_CTGRY_L1)) = 'TOTAL INVOLUNTARY CHURN VALUE'
  WHERE UPPER(TRIM(tmp.OUTFLOW_TYPE)) = 'INVOLUNTARY CHURN'
GROUP BY
	MNTH_ID,
     kpi.KPI_GRP,
     KPI_TM_KEY_DAY,
     KPI_DATA_DT,
     kpi.SRC_CTGRY ,
     tmp.ccaatt, 
     kpi.KPI_GRP_CTGRY_SEQ,
     kpi.KPI_GRP_CTGRY,
     kpi.KPI_CTGRY_L1_SEQ,
     kpi.KPI_CTGRY_L1,
     kpi.KPI_CTGRY_L2_SEQ,
     kpi.KPI_CTGRY_L2,
     kpi.KPI_CTGRY_L3_SEQ,
     kpi.KPI_CTGRY_L3,
     kpi.KPI_CTGRY_L4_SEQ,
     kpi.KPI_CTGRY_L4,
     kpi.kpi_grp_ind,
     kpi.DTN_SRC_CTGRY_IND,
     tmp.BUSINESS_DATE
----------------------------------------------------------------------------
UNION ALL

---------------Volun---------------	
SELECT 
	CAST(TO_CHAR(tmp.DAY_ID, 'YYYYMM') AS INT) AS MNTH_ID,
     kpi.KPI_GRP,
     CAST(TO_CHAR(tmp.DAY_ID, 'YYYYMMDD') AS INT) AS KPI_TM_KEY_DAY,
     tmp.DAY_ID AS KPI_DATA_DT,
     kpi.SRC_CTGRY ,
     tmp.ccaatt AS CCAATT_CD,
     kpi.KPI_GRP_CTGRY_SEQ,
     kpi.KPI_GRP_CTGRY,
     kpi.KPI_CTGRY_L1_SEQ,
     kpi.KPI_CTGRY_L1,
     kpi.KPI_CTGRY_L2_SEQ,
     kpi.KPI_CTGRY_L2,
     kpi.KPI_CTGRY_L3_SEQ,
     kpi.KPI_CTGRY_L3,
     kpi.KPI_CTGRY_L4_SEQ,
     kpi.KPI_CTGRY_L4,
     SUM(tmp.CHURN_REVN_AMNT) AS TOTAL_AMT,
     SUM(tmp.CHURN_NSUBR) as TOTAL_SUB,
     kpi.kpi_grp_ind,
     kpi.DTN_SRC_CTGRY_IND,
     tmp.BUSINESS_DATE
FROM ${DB_STAGE}.agg_post_kpi_d_out_key_tmp tmp
LEFT JOIN ${DB_AGG}.C_KPI_POST_REV_CTGRY KPI
ON 1=1
  AND kpi.DTN_SRC_CTGRY_IND = 4 
  AND UPPER(TRIM(kpi.SRC_CTGRY)) = 'OUTFLOW - VOLUN'
  AND UPPER(TRIM(kpi.KPI_CTGRY_L1)) = 'TOTAL VOLUNTARY CHURN VALUE'
  WHERE UPPER(TRIM(tmp.OUTFLOW_TYPE))  = 'VOLUNTARY CHURN'
GROUP BY
	MNTH_ID,
    kpi.KPI_GRP,
     KPI_TM_KEY_DAY,
     KPI_DATA_DT,
     kpi.SRC_CTGRY ,
     tmp.ccaatt, 
     kpi.KPI_GRP_CTGRY_SEQ,
     kpi.KPI_GRP_CTGRY,
     kpi.KPI_CTGRY_L1_SEQ,
     kpi.KPI_CTGRY_L1,
     kpi.KPI_CTGRY_L2_SEQ,
     kpi.KPI_CTGRY_L2,
     kpi.KPI_CTGRY_L3_SEQ,
     kpi.KPI_CTGRY_L3,
     kpi.KPI_CTGRY_L4_SEQ,
     kpi.KPI_CTGRY_L4,
     kpi.kpi_grp_ind,
     kpi.DTN_SRC_CTGRY_IND,
     tmp.BUSINESS_DATE
--------------------------------------------------------------------
UNION ALL

---------------First Stop Bill---------------		 
SELECT 
	CAST(TO_CHAR(tmp.DAY_ID, 'YYYYMM') AS INT) AS MNTH_ID,
     kpi.KPI_GRP,
     CAST(TO_CHAR(tmp.DAY_ID, 'YYYYMMDD') AS INT) AS KPI_TM_KEY_DAY,
     tmp.DAY_ID AS KPI_DATA_DT,
     kpi.SRC_CTGRY ,
     tmp.ccaatt AS CCAATT_CD,
     kpi.KPI_GRP_CTGRY_SEQ,
     kpi.KPI_GRP_CTGRY,
     kpi.KPI_CTGRY_L1_SEQ,
     kpi.KPI_CTGRY_L1,
     kpi.KPI_CTGRY_L2_SEQ,
     kpi.KPI_CTGRY_L2,
     kpi.KPI_CTGRY_L3_SEQ,
     kpi.KPI_CTGRY_L3,
     kpi.KPI_CTGRY_L4_SEQ,
     kpi.KPI_CTGRY_L4,
     SUM(tmp.STOP_BILL_REVN_AMNT) AS TOTAL_AMT,
     SUM(tmp.STOP_BILL_NSUBR) as TOTAL_SUB,
     kpi.kpi_grp_ind,
     kpi.DTN_SRC_CTGRY_IND,
     tmp.BUSINESS_DATE
FROM ${DB_STAGE}.agg_post_kpi_d_out_key_tmp tmp
LEFT JOIN ${DB_AGG}.C_KPI_POST_REV_CTGRY KPI
ON 1=1
  AND kpi.DTN_SRC_CTGRY_IND = 4 
  AND UPPER(TRIM(kpi.SRC_CTGRY)) = 'OUTFLOW - FIRST STOP BILL'
  AND UPPER(TRIM(kpi.KPI_CTGRY_L1)) = 'TOTAL FIRST STOP BILL'
  WHERE UPPER(TRIM(tmp.OUTFLOW_TYPE)) = 'FIRST STOP BILL'
GROUP BY
	MNTH_ID,
    kpi.KPI_GRP,
     KPI_TM_KEY_DAY,
     KPI_DATA_DT,
     kpi.SRC_CTGRY ,
     tmp.ccaatt ,
     kpi.KPI_GRP_CTGRY_SEQ,
     kpi.KPI_GRP_CTGRY,
     kpi.KPI_CTGRY_L1_SEQ,
     kpi.KPI_CTGRY_L1,
     kpi.KPI_CTGRY_L2_SEQ,
     kpi.KPI_CTGRY_L2,
     kpi.KPI_CTGRY_L3_SEQ,
     kpi.KPI_CTGRY_L3,
     kpi.KPI_CTGRY_L4_SEQ,
     kpi.KPI_CTGRY_L4,
     kpi.kpi_grp_ind,
     kpi.DTN_SRC_CTGRY_IND,
     tmp.BUSINESS_DATE
-------------------------------------------------------------------------------------
UNION ALL

---------------Reconnect---------------	
SELECT 
	CAST(TO_CHAR(tmp.DAY_ID, 'YYYYMM') AS INT) AS MNTH_ID,
     kpi.KPI_GRP,
     CAST(TO_CHAR(tmp.DAY_ID, 'YYYYMMDD') AS INT) AS KPI_TM_KEY_DAY,
     tmp.DAY_ID AS KPI_DATA_DT,
     kpi.SRC_CTGRY ,
     tmp.ccaatt AS CCAATT_CD,
     kpi.KPI_GRP_CTGRY_SEQ,
     kpi.KPI_GRP_CTGRY,
     kpi.KPI_CTGRY_L1_SEQ,
     kpi.KPI_CTGRY_L1,
     kpi.KPI_CTGRY_L2_SEQ,
     kpi.KPI_CTGRY_L2,
     kpi.KPI_CTGRY_L3_SEQ,
     kpi.KPI_CTGRY_L3,
     kpi.KPI_CTGRY_L4_SEQ,
     kpi.KPI_CTGRY_L4,
     SUM(tmp.RECON_STOP_BILL_REVN_AMNT)* -1 AS TOTAL_AMT,
     SUM(tmp.RECON_STOP_BILL_NSUBR) * -1 as TOTAL_SUB,
     kpi.kpi_grp_ind,
     kpi.DTN_SRC_CTGRY_IND,
     tmp.BUSINESS_DATE
FROM ${DB_STAGE}.agg_post_kpi_d_out_key_tmp tmp
LEFT JOIN ${DB_AGG}.C_KPI_POST_REV_CTGRY KPI
ON 1=1
  AND kpi.DTN_SRC_CTGRY_IND = 4 
  AND UPPER(TRIM(kpi.SRC_CTGRY)) = 'OUTFLOW - RECONNECT'
  AND UPPER(TRIM(kpi.KPI_CTGRY_L1)) = 'TOTAL OUTFLOW - RECONNECT'
  WHERE UPPER(TRIM(tmp.OUTFLOW_TYPE)) = 'RECONNECT'
GROUP BY
	MNTH_ID,
    kpi.KPI_GRP,
     KPI_TM_KEY_DAY,
     KPI_DATA_DT,
     kpi.SRC_CTGRY ,
     tmp.ccaatt, 
     kpi.KPI_GRP_CTGRY_SEQ,
     kpi.KPI_GRP_CTGRY,
     kpi.KPI_CTGRY_L1_SEQ,
     kpi.KPI_CTGRY_L1,
     kpi.KPI_CTGRY_L2_SEQ,
     kpi.KPI_CTGRY_L2,
     kpi.KPI_CTGRY_L3_SEQ,
     kpi.KPI_CTGRY_L3,
     kpi.KPI_CTGRY_L4_SEQ,
     kpi.KPI_CTGRY_L4,
     kpi.kpi_grp_ind,
     kpi.DTN_SRC_CTGRY_IND,
     tmp.BUSINESS_DATE;
	 

--------------------------------------------------------------------------------------------------

--------------------------------------------------------------------------------------------------

--------------Insert to Target-----------------

INSERT INTO ${DB_STAGE}.AGG_POST_KPI_DAY_OUTFLOW
SELECT
	 MNTH_ID,
	KPI_GRP,
     KPI_TM_KEY_DAY,
     KPI_DATA_DT,
     NULL AS BILL_CYCLE_MTH_KEY,
     NULL AS BILL_CYCLE_CD,
     'DTAC' AS COMPANY_NM,
     NULL AS PROD_CTGRY,
     SRC_CTGRY,
     NULL AS GRP_SPECIAL_CHNL,
     NULL AS GRP_CHNL,
     NULL AS GRP_TDS_SPECIAL_CHNL,
     NULL AS TDS_SPECIAL_CHNL,
     NULL AS PARTNER_TYPE,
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
     'Revenue' AS KPI_TYPE,
     IFNULL(TOTAL_AMT,0) AS TOTAL_AMT,
     'THB' AS UOM,
     IFNULL(TOTAL_SUB,0) AS TOTAL_SUB,
     kpi_grp_ind,
     DTN_SRC_CTGRY_IND as SRC_CTGRY_IND,
     BUSINESS_DATE,
     ${EXECUTION_ID} as EXECUTION_ID,
	 '${PROCESS_NAME}' as PROCESS_NAME,
	 CURRENT_TIMESTAMP(0) AS DW_LAST_UPDATE_DT
from ${DB_STAGE}.agg_post_kpi_d_out_tmp;

--------------SWAP DATA----------------
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(

  '${DB_STAGE}.AGG_POST_KPI_DAY_OUTFLOW',

  hash(CAST(TO_CHAR(DATE '${DATE_DATE}' , 'YYYYMM') AS INT),4),

  hash(CAST(TO_CHAR(DATE '${DATE_DATE}' , 'YYYYMM') AS INT),4),

  '${DB_AGG}.AGG_POST_KPI_DAY'

);

-----------------------------------------------

TRUNCATE TABLE ${DB_STAGE}.AGG_POST_KPI_DAY_OUTFLOW;

DROP TABLE IF EXISTS ${DB_STAGE}.agg_post_kpi_d_out_key_tmp;
DROP TABLE IF EXISTS ${DB_STAGE}.agg_post_kpi_d_out_tmp;
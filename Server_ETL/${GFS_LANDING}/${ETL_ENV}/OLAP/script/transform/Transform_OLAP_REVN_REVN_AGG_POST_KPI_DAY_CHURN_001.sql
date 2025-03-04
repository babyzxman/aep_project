/*#######################################################################
#  Script        :  Transform_OLAP_REVN_REVN_AGG_POST_KPI_DAY_CHURN_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  REVN_AGG_POST_KPI_DAY_CHURN
#  Team          :  BI
#  Developer     :  Ratthanan B.
#  SA            :  
#  Description   :  Performanc Postpaid Churn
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
# SRC_CTGRY_IND = 8 from DTN_FCT_POST_SUBS_CHURN_MTD
#
########################################################################*/
---------------Key Master---------------
DROP TABLE IF EXISTS ${DB_STAGE}.agg_post_kpi_d_chun_key_tmp;
CREATE  TABLE IF NOT EXISTS ${DB_STAGE}.agg_post_kpi_d_chun_key_tmp as   
SELECT 
    CHURN_DT,
    CASE 
        WHEN UPPER(TRIM(ouf.DWH_CHURN_TYPE)) = 'CLOSING' THEN 'SWITCH OFF'
        WHEN UPPER(TRIM(ouf.DWH_CHURN_TYPE)) = 'PORT-OUT' THEN 'MNP PORT OUT'
        WHEN UPPER(TRIM(ouf.DWH_CHURN_TYPE)) = 'POST TO PREPAID' THEN 'POST TO PRE'
        ELSE 'OTHER SWITCH OFF TYPE' 
    END AS dwh_key_join,
    CASE 
        WHEN ouf.AOU <= 3   THEN '1) AOU <= 3M'
        WHEN ouf.AOU <= 12  THEN '2) AOU 4 - 12M'
        WHEN ouf.AOU <= 24  THEN '3) AOU 1 - 2Y'
        WHEN ouf.AOU > 24   THEN '4) AOU > 2Y'
    END AS aou_key_join,
    CASE 
        WHEN ouf.BILL_AMT = 0 THEN '01) ARPU 0 B'
        WHEN ouf.BILL_AMT <= 100 THEN '02) ARPU 1 - 100 B'
        WHEN ouf.BILL_AMT <= 150 THEN '03) ARPU 101 - 150 B'
        WHEN ouf.BILL_AMT <= 250 THEN '04) ARPU 151 - 250 B'
        WHEN ouf.BILL_AMT <= 300 THEN '05) ARPU 251 - 300 B'
        WHEN ouf.BILL_AMT <= 500 THEN '06) ARPU 301 - 500 B'
        WHEN ouf.BILL_AMT <= 750 THEN '07) ARPU 501 - 750 B'
        WHEN ouf.BILL_AMT <= 1000 THEN '08) ARPU 751 - 1000 B'
        WHEN ouf.BILL_AMT <= 1949 THEN '09) ARPU 1001 - 1949 B'
        WHEN ouf.BILL_AMT  > 1949 THEN '10) ARPU > 1949 B'
    END AS bill_key_join,
	DWH_CCAATT_CD,
	BILL_AMT,
	INVOLUN_IND,
	VOLUN_IND,
    CHURN_CTGRY,
	BUSINESS_DATE
FROM ${DB_AGG}.DTN_FCT_POST_SUBS_CHURN_MTD  ouf
WHERE BUSINESS_DATE = DATE '${DATE_DATE}'
AND CHURN_DT BETWEEN DATE '${MONTH_FDATE}' AND DATE '${DATE_DATE}'
AND UPPER(TRIM(CUST_CTGRY)) = 'I'		
AND PROD_TYP_CD = 1
AND UPPER(TRIM(CHURN_CTGRY)) IN ('INVOLUN', 'VOLUN')
AND  SUBS_ACTV_DT::DATE  <> CHURN_DT::DATE;

--------------------------------------------------------------------------------------------------------------------

---------------Involun---------------
DROP TABLE IF EXISTS ${DB_STAGE}.agg_post_kpi_d_chun_tmp;
CREATE  TABLE IF NOT EXISTS ${DB_STAGE}.agg_post_kpi_d_chun_tmp as
SELECT 
	CAST(TO_CHAR(tmp.CHURN_DT, 'YYYYMM') AS INT) AS MNTH_ID,
     kpi.KPI_GRP,
     CAST(TO_CHAR(tmp.CHURN_DT, 'YYYYMMDD') AS INT) AS KPI_TM_KEY_DAY,
     tmp.CHURN_DT AS KPI_DATA_DT,
     kpi.SRC_CTGRY ,
     tmp.DWH_CCAATT_CD AS CCAATT_CD,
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
     SUM(tmp.BILL_AMT) AS TOTAL_AMT,
     SUM(tmp.INVOLUN_IND) AS TOTAL_SUB,
     kpi.kpi_grp_ind,
     kpi.DTN_SRC_CTGRY_IND,
     tmp.BUSINESS_DATE
FROM ${DB_STAGE}.agg_post_kpi_d_chun_key_tmp tmp
LEFT JOIN ${DB_AGG}.C_KPI_POST_REV_CTGRY KPI
ON 1=1
  AND kpi.DTN_SRC_CTGRY_IND = 8
  AND UPPER(TRIM(kpi.SRC_CTGRY)) = 'OUTFLOW - INVOLUN' 
  AND UPPER(TRIM(kpi.KPI_CTGRY_L1)) = 'TOTAL INVOLUNTARY CHURN VALUE'
  WHERE UPPER(TRIM(tmp.CHURN_CTGRY))  = 'INVOLUN'
GROUP BY
	MNTH_ID,
     kpi.KPI_GRP,
     KPI_TM_KEY_DAY,
     KPI_DATA_DT,
     kpi.SRC_CTGRY ,
     tmp.DWH_CCAATT_CD, 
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
	CAST(TO_CHAR(tmp.CHURN_DT, 'YYYYMM') AS INT) AS MNTH_ID,
     kpi.KPI_GRP,
     CAST(TO_CHAR(tmp.CHURN_DT, 'YYYYMMDD') AS INT) AS KPI_TM_KEY_DAY,
     tmp.CHURN_DT AS KPI_DATA_DT,
     kpi.SRC_CTGRY ,
     tmp.DWH_CCAATT_CD AS CCAATT_CD,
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
     SUM(tmp.BILL_AMT) AS TOTAL_AMT,
     SUM(tmp.VOLUN_IND) as TOTAL_SUB,
     kpi.kpi_grp_ind,
     kpi.DTN_SRC_CTGRY_IND,
     tmp.BUSINESS_DATE
FROM ${DB_STAGE}.agg_post_kpi_d_chun_key_tmp tmp
LEFT JOIN ${DB_AGG}.C_KPI_POST_REV_CTGRY KPI
ON 1=1
  AND kpi.DTN_SRC_CTGRY_IND = 8 
  AND UPPER(TRIM(kpi.SRC_CTGRY)) = 'OUTFLOW - VOLUN'
  AND UPPER(TRIM(kpi.KPI_CTGRY_L1)) = 'TOTAL VOLUNTARY CHURN VALUE'
  WHERE UPPER(TRIM(tmp.CHURN_CTGRY))  = 'VOLUN'
GROUP BY
	MNTH_ID,
    kpi.KPI_GRP,
     KPI_TM_KEY_DAY,
     KPI_DATA_DT,
     kpi.SRC_CTGRY ,
     tmp.DWH_CCAATT_CD, 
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
--------------------------------------------------------------------

	 

--------------------------------------------------------------------------------------------------

--------------------------------------------------------------------------------------------------

--------------Insert to Target-----------------

INSERT INTO ${DB_STAGE}.AGG_POST_KPI_DAY_CHURN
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
from ${DB_STAGE}.agg_post_kpi_d_chun_tmp;

--------------SWAP DATA----------------
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(

  '${DB_STAGE}.AGG_POST_KPI_DAY_CHURN',

  hash(CAST(TO_CHAR(DATE '${DATE_DATE}' , 'YYYYMM') AS INT),8),

  hash(CAST(TO_CHAR(DATE '${DATE_DATE}' , 'YYYYMM') AS INT),8),

  '${DB_AGG}.AGG_POST_KPI_DAY'

);

-----------------------------------------------

TRUNCATE TABLE ${DB_STAGE}.AGG_POST_KPI_DAY_CHURN;

DROP TABLE IF EXISTS ${DB_STAGE}.agg_post_kpi_d_chun_key_tmp;
DROP TABLE IF EXISTS ${DB_STAGE}.agg_post_kpi_d_chun_tmp;
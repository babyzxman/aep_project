/*#######################################################################
#  Script        :  Transform_OLAP_REVN_REVN_AGG_POST_KPI_DAY_TOPPING_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  REVN_AGG_POST_KPI_DAY_TOPPING
#  Team          :  BI
#  Developer     :  Ratthanan B.
#  SA            :  
#  Description   :  Performanc Postpaid Topping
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
DROP TABLE IF EXISTS ${DB_STAGE}.agg_post_kpi_d_top_key_tmp;
CREATE TABLE IF NOT EXISTS ${DB_STAGE}.agg_post_kpi_d_top_key_tmp as   
SELECT 
    DAY_ID,
    CASE 
        WHEN UPPER(TRIM(tp.PKG_GRP)) = 'COMBO' THEN 'VOICE & DATA'
		WHEN UPPER(TRIM(tp.PKG_GRP)) = 'VOICE' THEN 'VOICE'
        WHEN UPPER(TRIM(tp.PKG_GRP)) = 'DATA' THEN 'DATA'
        WHEN UPPER(TRIM(tp.PKG_GRP)) = 'IDD' THEN 'IDD'
        WHEN UPPER(TRIM(tp.PKG_GRP)) = 'IR' THEN 'IR'
        WHEN UPPER(TRIM(tp.PKG_GRP)) = 'SMS' THEN 'SMS'
        WHEN UPPER(TRIM(tp.PKG_GRP)) = 'MMS' THEN 'MMS'
        WHEN UPPER(TRIM(tp.PKG_GRP)) = 'WIFI' THEN 'WIFI'
		WHEN UPPER(TRIM(tp.PKG_GRP)) = 'ADV' THEN 'ADV'
        ELSE 'OTHER PACKAGE GROUP' 
    END AS pkg_key_join,
	MAIN_CHANNEL ,
	SUB_CHANNEL,
	GROUP_CHANNEL,
    CCAATT,
    REVN_AMNT,
	TXN_CNT,
	PKG_RECURRING_FLAG,
	BUSINESS_DATE
FROM ${DB_AGG}.DAIL_PERF_PO_TOPPING_CCAATT tp
WHERE DAY_ID BETWEEN DATE '${MONTH_FDATE}' AND DATE '${DATE_DATE}'
AND UPPER(TRIM(ACCT_CLASS_NM)) = 'INDIVIDUAL';

--------------------------------------------------------------------------------------------------------------------

---------------One-Time Revenue-Topping---------------
DROP TABLE IF EXISTS ${DB_STAGE}.agg_post_kpi_d_top_tmp;
CREATE TABLE IF NOT EXISTS ${DB_STAGE}.agg_post_kpi_d_top_tmp as
SELECT 
	CAST(TO_CHAR(tmp.DAY_ID, 'YYYYMM') AS INT) AS MNTH_ID,
     kpi.KPI_GRP,
     CAST(TO_CHAR(tmp.DAY_ID, 'YYYYMMDD') AS INT) AS KPI_TM_KEY_DAY,
     tmp.DAY_ID AS KPI_DATA_DT,
	 kpi.SRC_CTGRY ,
	 NULL AS GRP_SPECIAL_CHNL,
     NULL AS GRP_CHNL,
     NULL AS GRP_TDS_SPECIAL_CHNL,
     NULL AS TDS_SPECIAL_CHNL,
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
     SUM(tmp.REVN_AMNT) AS TOTAL_AMT,
	 SUM(tmp.TXN_CNT) as TOTAL_SUB,
     kpi.kpi_grp_ind,
     kpi.DTN_SRC_CTGRY_IND
FROM ${DB_STAGE}.agg_post_kpi_d_top_key_tmp tmp
LEFT JOIN ${DB_AGG}.C_KPI_POST_REV_CTGRY KPI
ON 1=1
  AND kpi.DTN_SRC_CTGRY_IND = 6 
  AND UPPER(TRIM(kpi.SRC_CTGRY)) = 'ONETIME - TOPPING' 
  AND UPPER(TRIM(kpi.KPI_CTGRY_L1)) = 'TOTAL TOPPING'
WHERE tmp.PKG_RECURRING_FLAG <> 'Y'
GROUP BY
	MNTH_ID,
    kpi.KPI_GRP,
     KPI_TM_KEY_DAY,
     KPI_DATA_DT,
	 kpi.SRC_CTGRY ,
	 GRP_SPECIAL_CHNL,
     GRP_CHNL,
     GRP_TDS_SPECIAL_CHNL,
     TDS_SPECIAL_CHNL,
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
     kpi.DTN_SRC_CTGRY_IND
	 
UNION ALL

SELECT 
	CAST(TO_CHAR(tmp.DAY_ID, 'YYYYMM') AS INT) AS MNTH_ID,
     kpi.KPI_GRP,
     CAST(TO_CHAR(tmp.DAY_ID, 'YYYYMMDD') AS INT) AS KPI_TM_KEY_DAY,
     tmp.DAY_ID AS KPI_DATA_DT,
	 kpi.SRC_CTGRY ,
	 NULL AS GRP_SPECIAL_CHNL,
     NULL AS GRP_CHNL,
     NULL AS GRP_TDS_SPECIAL_CHNL,
     NULL AS TDS_SPECIAL_CHNL,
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
     SUM(tmp.REVN_AMNT) AS TOTAL_AMT,
	 SUM(tmp.TXN_CNT) as TOTAL_SUB,
     kpi.kpi_grp_ind,
     kpi.DTN_SRC_CTGRY_IND
FROM ${DB_STAGE}.agg_post_kpi_d_top_key_tmp tmp
LEFT JOIN ${DB_AGG}.C_KPI_POST_REV_CTGRY KPI
ON 1=1
  AND kpi.DTN_SRC_CTGRY_IND = 6 
  AND UPPER(TRIM(kpi.SRC_CTGRY)) = 'ONETIME - RC TOPPING' 
  AND UPPER(TRIM(kpi.KPI_CTGRY_L1)) = 'TOTAL RC TOPPING'
WHERE tmp.PKG_RECURRING_FLAG = 'Y'
GROUP BY
	MNTH_ID,
    kpi.KPI_GRP,
     KPI_TM_KEY_DAY,
     KPI_DATA_DT,
	 kpi.SRC_CTGRY ,
	 GRP_SPECIAL_CHNL,
     GRP_CHNL,
     GRP_TDS_SPECIAL_CHNL,
     TDS_SPECIAL_CHNL,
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
     kpi.DTN_SRC_CTGRY_IND;   
----------------------------------------------------------------------------------


------------------------------------------------------------------------

--------------Insert to Target-----------------

INSERT INTO ${DB_STAGE}.AGG_POST_KPI_DAY_TOPPING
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
     GRP_SPECIAL_CHNL,
     GRP_CHNL,
     GRP_TDS_SPECIAL_CHNL,
     TDS_SPECIAL_CHNL,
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
     DATE'${DATE_DATE}' AS BUSINESS_DATE,
     ${EXECUTION_ID} as EXECUTION_ID,
	 '${PROCESS_NAME}' as PROCESS_NAME,
	 CURRENT_TIMESTAMP(0) AS DW_LAST_UPDATE_DT
from ${DB_STAGE}.agg_post_kpi_d_top_tmp;

--------------SWAP DATA----------------
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(

  '${DB_STAGE}.AGG_POST_KPI_DAY_TOPPING',

  hash(CAST(TO_CHAR(DATE '${DATE_DATE}' , 'YYYYMM') AS INT),6),

  hash(CAST(TO_CHAR(DATE '${DATE_DATE}' , 'YYYYMM') AS INT),6),

  '${DB_AGG}.AGG_POST_KPI_DAY'

);

-----------------------------------------------

TRUNCATE TABLE ${DB_STAGE}.AGG_POST_KPI_DAY_TOPPING;

DROP TABLE IF EXISTS ${DB_STAGE}.agg_post_kpi_d_top_key_tmp;
DROP TABLE IF EXISTS ${DB_STAGE}.agg_post_kpi_d_top_tmp;
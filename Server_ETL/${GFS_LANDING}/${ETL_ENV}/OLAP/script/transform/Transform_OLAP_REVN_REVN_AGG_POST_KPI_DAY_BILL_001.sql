/*#######################################################################
#  Script        :  Transform_OLAP_REVN_REVN_AGG_POST_KPI_DAY_BILL_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  REVN_AGG_POST_KPI_DAY_BILL
#  Team          :  BI
#  Developer     :  Ratthanan B.
#  SA            :  
#  Description   :  Performanc Postpaid Bill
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
DROP TABLE IF EXISTS ${DB_STAGE}.agg_post_kpi_d_bill_key_tmp;
CREATE  TABLE IF NOT EXISTS ${DB_STAGE}.agg_post_kpi_d_bill_key_tmp AS  
SELECT 
    bill.DAY_ID,
    CASE
        WHEN UPPER(TRIM(REPORT_CATG)) = 'TOTAL' 
             AND UPPER(TRIM(REPORT_SUB_CATG)) = 'TOTAL'
        THEN 'TOTAL BILL REVENUE'
        ELSE UPPER(TRIM(REPORT_CATG)) 
    END AS kpi_ctgry_l1,
    
    CASE 
        WHEN UPPER(TRIM(REPORT_CATG)) = 'CHARGE_TYPE' 
             AND UPPER(TRIM(REPORT_SUB_CATG)) NOT IN ('RECURRING', 'NON RECURRING') 
        THEN 'Other Charge Type'       
        WHEN UPPER(TRIM(REPORT_CATG)) = 'REFILL' 
             AND UPPER(TRIM(REPORT_SUB_CATG)) NOT IN ('POSTPAID TOP UP TO PREPAID', 'TRANSFEE') 
        THEN 'Other Refill'       
        WHEN UPPER(TRIM(REPORT_CATG)) = 'AIRTIME TYPE' 
             AND UPPER(TRIM(REPORT_SUB_CATG)) NOT IN ('AUDIO TEXT', 'CARRIER BILLING', 'DATA', 'DATA APPLICATIONS', 
                                                       'IVR APPLICATIONS', 'MMS', 'RBT', 'SMS', 
                                                       'SMS APPLICATIONS', 'VOICE', 'VOICE MAIL') 
        THEN 'Other Airtime Type'       
        WHEN UPPER(TRIM(REPORT_CATG)) = 'DEDUCTION' 
             AND UPPER(TRIM(REPORT_SUB_CATG)) NOT IN ('INVOICE DISCOUNT', 'DISCOUNT SHARING LEVEL 2') 
        THEN 'Other Deduction'
        WHEN UPPER(TRIM(REPORT_CATG)) = 'TOTAL' 
             AND UPPER(TRIM(REPORT_SUB_CATG)) = 'TOTAL'
        THEN NULL
        ELSE UPPER(TRIM(REPORT_SUB_CATG)) 
    END AS kpi_ctgry_l2,
    
    CASE 
        WHEN UPPER(TRIM(REPORT_CATG)) IN ('AIRTIME TYPE','REFILL') 
        THEN NULL         
        WHEN UPPER(TRIM(REPORT_CATG)) = 'CHARGE TYPE' 
             AND UPPER(TRIM(REPORT_SUB_CATG)) NOT IN ('RECURRING', 'NON RECURRING')
        THEN NULL       
        WHEN UPPER(TRIM(REPORT_CATG)) = 'DEDUCTION' 
             AND UPPER(TRIM(REPORT_SUB_CATG)) NOT IN ('INVOICE DISCOUNT', 'DISCOUNT SHARING LEVEL 2')
        THEN NULL
        WHEN UPPER(TRIM(REPORT_CATG)) = 'TOTAL' 
             AND UPPER(TRIM(REPORT_SUB_CATG)) = 'TOTAL'
        THEN NULL		
        ELSE UPPER(TRIM(USG_SRVC_PROD_NM)) 
    END AS kpi_ctgry_l3,
	bill.INV_MNTH,
	bill.BILL_CYCLE ,
    bill.CCAATT,
    bill.TOTL_BILL_AMNT,
    bill.BUSINESS_DATE
FROM ${DB_AGG}.DAIL_PERF_PO_BILL bill
WHERE bill.DAY_ID BETWEEN DATE '${MONTH_FDATE}' AND DATE '${DATE_DATE}'
AND UPPER(TRIM(ACCT_CLASS)) = 'INDIVIDUAL' and UPPER(TRIM(SUB_TYPE_NM)) = 'NON-STAFF & VIP' ;
-------------------------------------------------------------------------------------------------------------------------------

DROP TABLE IF EXISTS ${DB_STAGE}.agg_post_kpi_d_bill_tmp;
CREATE  TABLE IF NOT EXISTS ${DB_STAGE}.agg_post_kpi_d_bill_tmp as
SELECT
	CAST(TO_CHAR(tmp.DAY_ID, 'YYYYMM') AS INT) AS MNTH_ID,
     kpi.KPI_GRP,
     CAST(TO_CHAR(tmp.DAY_ID, 'YYYYMMDD') AS INT) AS KPI_TM_KEY_DAY,
     tmp.DAY_ID AS KPI_DATA_DT,
	 tmp.INV_MNTH as BILL_CYCLE_MTH_KEY,
	 tmp.BILL_CYCLE as BILL_CYCLE_CD,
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
     SUM(tmp.TOTL_BILL_AMNT) AS TOTAL_AMT,
     0 as TOTAL_SUB,
     kpi.kpi_grp_ind,
     kpi.DTN_SRC_CTGRY_IND
FROM ${DB_STAGE}.agg_post_kpi_d_bill_key_tmp tmp
LEFT JOIN ${DB_AGG}.C_KPI_POST_REV_CTGRY kpi
    ON UPPER(TRIM(tmp.kpi_ctgry_l1)) = UPPER(TRIM(kpi.kpi_ctgry_l1))
    AND NVL(UPPER(TRIM(tmp.kpi_ctgry_l2)), '#') = NVL(UPPER(TRIM(kpi.kpi_ctgry_l2)), '#') 
    AND NVL(UPPER(TRIM(tmp.kpi_ctgry_l3)), '#') = NVL(UPPER(TRIM(kpi.kpi_ctgry_l3)), '#')
WHERE kpi.DTN_SRC_CTGRY_IND = 1 
  AND UPPER(TRIM(kpi.SRC_CTGRY)) = 'BILL REVENUE'
GROUP BY 
	MNTH_ID,
	 kpi.KPI_GRP,
     KPI_TM_KEY_DAY,
     KPI_DATA_DT,
	 tmp.INV_MNTH  ,
	 tmp.BILL_CYCLE  ,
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
     TOTAL_SUB,
     kpi.kpi_grp_ind,
     kpi.DTN_SRC_CTGRY_IND;

-------------------------------------------------------------------------------------------------------------------------------------------

------------------------------------------------------------------------------------------------------------------------------------------


INSERT INTO ${DB_STAGE}.AGG_POST_KPI_DAY_BILL
SELECT
	MNTH_ID,
	KPI_GRP,
     KPI_TM_KEY_DAY,
     KPI_DATA_DT,
     BILL_CYCLE_MTH_KEY,
     BILL_CYCLE_CD,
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
     DATE'${DATE_DATE}' AS BUSINESS_DATE,
     ${EXECUTION_ID} as EXECUTION_ID,
	 '${PROCESS_NAME}' as PROCESS_NAME,
	 CURRENT_TIMESTAMP(0) AS DW_LAST_UPDATE_DT
from ${DB_STAGE}.agg_post_kpi_d_bill_tmp;

--------------SWAP DATA----------------
SELECT SWAP_PARTITIONS_BETWEEN_TABLES(

  '${DB_STAGE}.AGG_POST_KPI_DAY_BILL',

  hash(CAST(TO_CHAR(DATE '${DATE_DATE}' , 'YYYYMM') AS INT),1),

  hash(CAST(TO_CHAR(DATE '${DATE_DATE}' , 'YYYYMM') AS INT),1),

  '${DB_AGG}.AGG_POST_KPI_DAY'

);

-----------------------------------------------

TRUNCATE TABLE ${DB_STAGE}.AGG_POST_KPI_DAY_BILL;


DROP TABLE IF EXISTS ${DB_STAGE}.agg_post_kpi_d_bill_key_tmp;
DROP TABLE IF EXISTS ${DB_STAGE}.agg_post_kpi_d_bill_tmp;
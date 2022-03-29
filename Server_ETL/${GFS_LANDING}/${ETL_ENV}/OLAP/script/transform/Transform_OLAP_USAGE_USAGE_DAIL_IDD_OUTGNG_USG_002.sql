/*#######################################################################
#  Script                :  Transform_OLAP_USAGE_USAGE_DAIL_IDD_OUTGNG_USG_002.sql
#  Project               :  DTAC - AEP
#  Process name                  :  -
#  Team                  :  BI
#  Developer             :  Chutima K.
#  SA                    :  Ugrite H.
#  Description           :  -
#  --------------------------------------------------------------------
#  Purpose             :  SQL Script to load T3
#  Target Table        :  DTPVTC.DAIL_IDD_OUTGNG_USG
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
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
#  1.0           Chutima K.            2020-11-30         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
-------------------------------------------------------------*/

--------------------------------------------------------------------------------------------------
------------------------- Postpaid Usage -------------------------------------------------------
--------------------------------------------------------------------------------------------------
-- TMP_NTWK_IDD_OUTGNG_POP
DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_NTWK_IDD_OUTGNG_POP;

CREATE TABLE ${DB_STAGE}.USAGE_NTWK_IDD_OUTGNG_POP AS (
SELECT
	 USG.NTWRK_ACTVTY_ID AS NTWK_ACTVTY_ID
	,CAST(USG.NTWK_ACTY_START_DTTM AS DATE)     AS NTWK_ACTY_START_DT
	,CAST(USG.NTWK_ACTY_START_DTTM AS TIME(6))  AS NTWK_ACTY_START_TM	
	,CAST(1 AS INT)            AS ACCT_TYPE_CD  --# Postpaid
    ,TRIM(ACH.ACCT_CLASS_CD)   AS ACCT_CLASS_CD	 
	,USG.MAIN_OFFER_ID
	,CAST(NULL AS VARCHAR(10)) AS ADD_OFFER_ID	
	,USG.ADD_PROD_ID
	,USG.ORIGNG_SRVC_NUM_VAL
	,CAST(USG.TRMNG_CNTRY_ID AS VARCHAR(10)) AS TRMNG_CNTRY_ID
	,CAST(NULL AS INT) AS TRMNG_CNTRY_ZN_ID
    ,CAST(NULL AS INT) AS TRMNG_TLNR_CNTRY_ZN_ID
	,USG.ROAMG_OPR_NTWK_CD
    ,OPTR.NTWK_SRC_CD          AS ROAMG_OPR_CD
    ,CAST(NULL AS VARCHAR(10)) AS ROAMG_OPR_GRP_ID
    ,CAST(NULL AS INT) AS ROAMG_CNTRY_ZN_ID
    ,CAST(NULL AS INT) AS ROAMG_TLNR_CNTRY_ZN_ID
	,CAST(USG.ROAMG_CNTRY_ID AS VARCHAR(10)) AS ROAMG_CNTRY_ID
	,USG.ORIGNG_CELL_SITE_ID
    ,COALESCE(SITE.AMPHUR_CD,'-1') AS AMPHUR_ID	
	,CAST(NULL AS INT) AS AIRTM_TYPE_CD
	,USG.USG_SRVC_PROD_ID
	,CASE WHEN CAST(USG.NTWK_ACTY_START_DTTM AS TIME(6)) >= CAST('08:00:00' AS TIME(6)) AND
	           CAST(USG.NTWK_ACTY_START_DTTM AS TIME(6)) <= CAST( '20:00:00'  AS TIME(6)) THEN '1'
	      ELSE '0'  END  AS PEAK_IND
    ,CAST('0' AS VARCHAR(1)) AS  INBOUND_IND  --# Data from CDR Source
	,USG.SBSCRPN_ID
	,USG.DUR_MEAS
	,USG.DUR_UOM_CD
	--,USG.CHRG_DUR_MEAS
	--,USG.CHRG_DUR_UOM_CD
	,USG.DEFND_VAL_CHRG_DUR_MEAS AS CHRG_DUR_MEAS
	,USG.DEFND_VAL_CHRG_DUR_UOM_CD AS CHRG_DUR_UOM_CD
	,CASE WHEN USG.DEFND_VAL_CLASS_TYPE_GRP_NM = 'M' THEN USG.NTWK_ACTY_CHRG_AMT
	      ELSE 0.0000 END AS NTWK_ACTY_CHRG_AMT
	,USG.COMP_CD AS CO_PARTY_ID
	,USG.ADJUSTMENT_FLAG
    ,CAST('MAIN USAGE' AS VARCHAR(30)) AS SRC	
    ,ROW_NUMBER() OVER(PARTITION BY USG.NTWRK_ACTVTY_ID ORDER BY USG.NTWK_ACTY_START_DTTM)  AS  RNK	
FROM ${DB_STAGE}.USAGE_DAIL_IDD_OUTGNG_USG AS USG
LEFT JOIN  ${DB_COMMON}.SUB_D_PROFILE_SUBSCRIPTION_DAILY AS ACH
--	ON USG.CHRGD_ACCT_ID = ACH.ACCT_ID
    ON USG.SBSCRPN_ID = ACH.SBSCRPN_ID
   AND ACH.DAY_ID = '${DATE_DATE}'
LEFT JOIN ${DB_AGG}.MAPP_OPTR OPTR
    ON USG.TRMNG_HM_NTWK_OPR_ID = OPTR.NTWK_SRC_CD
LEFT JOIN ${DB_COMMON}.MAST_CELL_SITE SITE
    ON USG.ORIGNG_CELL_SITE_ID = SITE.CELL_ID
WHERE USG.DATA_DT  = '${DATE_DATE}'
AND USG.PRE_PST_NOW_PMT_CD = 1
)
SEGMENTED BY hash(SBSCRPN_ID) ALL NODES KSAFE 1;

-- TMP_NTWK_IDD_OUTGNG_POP_SUM
DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_NTWK_IDD_OUTGNG_POP_SUM;
CREATE TABLE ${DB_STAGE}.USAGE_NTWK_IDD_OUTGNG_POP_SUM AS (
SELECT  A.NTWK_ACTY_START_DT
       ,A.ACCT_TYPE_CD
       ,A.ACCT_CLASS_CD
       ,A.MAIN_OFFER_ID
       ,A.ADD_OFFER_ID
       ,A.ADD_PROD_ID
       ,A.ORIGNG_SRVC_NUM_VAL
       ,A.TRMNG_CNTRY_ID
       ,A.TRMNG_CNTRY_ZN_ID
       ,A.TRMNG_TLNR_CNTRY_ZN_ID
       ,A.ROAMG_OPR_NTWK_CD
       ,A.ROAMG_OPR_CD
       ,A.ROAMG_OPR_GRP_ID
       ,A.ROAMG_CNTRY_ZN_ID
       ,A.ROAMG_TLNR_CNTRY_ZN_ID
       ,A.ROAMG_CNTRY_ID
       ,A.ORIGNG_CELL_SITE_ID
       ,A.AMPHUR_ID
       ,A.USG_SRVC_PROD_ID
       ,A.PEAK_IND
       ,A.INBOUND_IND
       ,A.SBSCRPN_ID
       ,A.CO_PARTY_ID
       ,CAST(SUM(CASE WHEN A.ADJUSTMENT_FLAG = 1 THEN (CASE WHEN A.RNK = 1 THEN 1 ELSE 0 END) * -1
                      ELSE (CASE WHEN A.RNK = 1 THEN 1 ELSE 0 END)
	              END) AS DECIMAL(18,0)) AS N_CALL
       ,CAST(SUM(CASE WHEN A.ADJUSTMENT_FLAG = 1 THEN (CASE WHEN A.RNK = 1 AND A.DUR_UOM_CD = 'Second' THEN (CAST(A.DUR_MEAS AS DECIMAL(18,4))/60.0000) ELSE 0.0000 END) * -1
                      ELSE (CASE WHEN A.RNK = 1 AND A.DUR_UOM_CD = 'Second' THEN (CAST(A.DUR_MEAS AS DECIMAL(18,4))/60.0000) ELSE 0.0000 END)
	             END) AS DECIMAL(18,4)) AS ACTL_DUR_MIN
       ,CAST(SUM(CASE WHEN A.ADJUSTMENT_FLAG = 1 THEN (CASE WHEN A.RNK = 1 AND A.CHRG_DUR_UOM_CD = 'Second' THEN (CAST(A.CHRG_DUR_MEAS AS DECIMAL(18,4))/60.0000) ELSE 0.0000 END) * -1
                      ELSE (CASE WHEN A.RNK = 1 AND A.CHRG_DUR_UOM_CD = 'Second' THEN (CAST(A.CHRG_DUR_MEAS AS DECIMAL(18,4))/60.0000) ELSE 0.0000 END) 
	              END) AS DECIMAL(18,4))  AS CHRG_DUR_MIN
       ,CAST(SUM(CASE WHEN A.ADJUSTMENT_FLAG = 1 THEN (CAST((A.NTWK_ACTY_CHRG_AMT*100.0000)/(107.0000) AS DECIMAL(18,4))) * -1
                      ELSE (CAST((A.NTWK_ACTY_CHRG_AMT*100.0000)/(107.0000) AS DECIMAL(18,4)))
	              END) AS DECIMAL(18,4)) AS ACTL_AMT_EXC_VAT
       ,CAST(SUM(CASE WHEN A.ADJUSTMENT_FLAG = 1 THEN A.NTWK_ACTY_CHRG_AMT * -1
                      ELSE A.NTWK_ACTY_CHRG_AMT END) AS DECIMAL(18,4)) AS ACTL_AMT_INC_VAT
FROM ${DB_STAGE}.USAGE_NTWK_IDD_OUTGNG_POP AS A
WHERE A.SRC = 'MAIN USAGE'
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23
)
SEGMENTED BY HASH(ORIGNG_SRVC_NUM_VAL, USG_SRVC_PROD_ID, TRMNG_CNTRY_ID, ROAMG_CNTRY_ID) ALL NODES KSAFE 1;

--------------------------------------------------------------------------------------------------
-- INSERT TO FACT TABLE --
--------------------------------------------------------------------------------------------------

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
         NTWK_ACTY_START_DT
        ,ACCT_TYPE_CD
        ,ACCT_CLASS_CD
        ,MAIN_OFFER_ID
        ,ADD_OFFER_ID
        ,ADD_PROD_ID
        ,ORIGNG_SRVC_NUM_VAL
        ,TRMNG_CNTRY_ID
	,TRMNG_CNTRY_NM		
        ,TRMNG_CNTRY_ZN_ID
        ,TRMNG_TLNR_CNTRY_ZN_ID
        ,ROAMG_OPR_NTWK_CD
        ,ROAMG_OPR_CD
        ,ROAMG_OPR_GRP_ID
        ,ROAMG_CNTRY_ZN_ID
        ,ROAMG_TLNR_CNTRY_ZN_ID
        ,ROAMG_CNTRY_ID
	,ROAMG_CNTRY_NM		
        ,ORIGNG_CELL_SITE_ID
        ,AMPHUR_ID
        ,USG_SRVC_PROD_ID
        ,PEAK_IND
        ,INBOUND_IND
        ,SBSCRPN_ID
        ,N_CALL
        ,ACTL_DUR_MIN
        ,CHRG_DUR_MIN
        ,ACTL_AMT_EXC_VAT
        ,ACTL_AMT_INC_VAT
        ,CO_TYPE_CD
        ,REC_START_DT
        ,REC_END_DT
        ,REC_DELETED_FLAG
        ,CTL_ID
        ,INS_PROC_NAME
        ,INS_TXF_BATCHID
        ,UPD_PROC_NAME
        ,UPD_TXF_BATCHID
        ,BUSINESS_DATE
	,EXECUTION_ID
	,PROCESS_NAME
)
SELECT
         NTWK_ACTY_START_DT
        ,ACCT_TYPE_CD
        ,ACCT_CLASS_CD
        ,MAIN_OFFER_ID
        ,ADD_OFFER_ID
        ,ADD_PROD_ID
        ,ORIGNG_SRVC_NUM_VAL
        ,TRMNG_CNTRY_ID
	,TRMNG_CN.CNTRY_NM AS TRMNG_CNTRY_NM		
        ,TRMNG_CNTRY_ZN_ID
        ,TRMNG_TLNR_CNTRY_ZN_ID
        ,ROAMG_OPR_NTWK_CD
        ,ROAMG_OPR_CD
        ,ROAMG_OPR_GRP_ID
        ,ROAMG_CNTRY_ZN_ID
        ,ROAMG_TLNR_CNTRY_ZN_ID
        ,ROAMG_CNTRY_ID
	,ROAMG_CN.CNTRY_NM AS ROAMG_CNTRY_NM		
        ,ORIGNG_CELL_SITE_ID
        ,AMPHUR_ID
        ,USG_SRVC_PROD_ID
        ,PEAK_IND
        ,INBOUND_IND
        ,SBSCRPN_ID
        ,N_CALL
        ,ACTL_DUR_MIN
        ,CHRG_DUR_MIN
        ,ACTL_AMT_EXC_VAT
        ,ACTL_AMT_INC_VAT
        ,CO_PARTY_ID AS CO_TYPE_CD
        ,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
        ,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS REC_END_DT
        ,0 AS REC_DELETED_FLAG
        ,0 AS CTL_ID
        ,NULL AS INS_PROC_NAME
        ,NULL AS INS_TXF_BATCHID
        ,NULL AS UPD_PROC_NAME
        ,NULL AS UPD_TXF_BATCHID
        ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	,CAST('${EXECUTION_ID}' AS BIGINT)   AS EXECUTION_ID
	,CAST('${PROCESS_NAME}' AS VARCHAR(600)) AS PROCESS_NAME		
FROM ${DB_STAGE}.USAGE_NTWK_IDD_OUTGNG_POP_SUM AS STG
LEFT JOIN ${DB_AGG}.CNTRY AS TRMNG_CN
	ON STG.TRMNG_CNTRY_ID = TRMNG_CN.CNTRY_ID
LEFT JOIN ${DB_AGG}.CNTRY AS ROAMG_CN
	ON STG.ROAMG_CNTRY_ID = ROAMG_CN.CNTRY_ID
;

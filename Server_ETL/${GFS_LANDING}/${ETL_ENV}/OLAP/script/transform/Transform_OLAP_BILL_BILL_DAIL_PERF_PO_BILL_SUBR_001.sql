--======================================================================================================================
--Script : Transform_OLAP_BILL_DAIL_PERF_PO_BILL_SUBR_001.sql
--Project : DTAC - AEP
--Process name : BILL_DAIL_PERF_PO_BILL_SUBR
--Team : BI
--Developer : Arunee D.
--SA : 
--Description : Postpaid Billing Revenue by Subscriber
------------------------------------------------------------------------------------------------------------------------
--Purpose : SQL Script to Vertica for Preparing T3
--Target Table : ${DB_AGG}.DAIL_PERF_PO_BILL_SUBR
------------------------------------------------------------------------------------------------------------------------
--DATABASE VARIABLES AND SUBSTITUTE VALUES
--${DB_RUNNING} = VERTICA
--${DB_STAGE}   = DTPVTT
--${DB_ODS}     = DTPVTO
--${DB_AGG}     = DTPVTA
--${DB_TRG}     = DTPVTC
--${DB_COMMON}  = DTPVTC
--${DB_BASE}    = DTPVTB
------------------------------------------------------------------------------------------------------------------------
--Change History:
--Version Changed By Date Descriptions
------------------------------------------------------------------------------------------------------------------------
--1.0  Arunee D.      14-08-2024     Initial Version
--======================================================================================================================

------------------------------------------------------------------------------------------------------------------------
--Insert Invoice Detailed Level Charged Amount from MNTH_BILL_CHRG_DETL (SRC = BILL_A_BILL_USAGE_SUMMARY )
------------------------------------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS TMP_CHRG_DTL;

CREATE LOCAL TEMPORARY TABLE TMP_CHRG_DTL ON COMMIT PRESERVE ROWS AS (
SELECT 
     CHRG.BUSINESS_DATE AS DAY_ID
    ,CHRG.INV_MNTH 
    ,CHRG.BILL_CYC_ID 
    ,CHRG.BILL_STMT_ID
    ,CHRG.CHRG_SBSCRPN_ID
    ,CHRG.SBSCRPN_CLASS_CD
    ,CHRG.CHRG_ACCT_ID AS ACCT_ID
    ,CHRG.ACCT_CLASS_CD 
    ,CASE WHEN SRVC.SUB_SRVC_TYPE = 'M2M' THEN 'Y' ELSE 'N' END AS M2M_FLAG
    ,CAST((CASE 
      WHEN CHRG.USAGE_TYPE = 'R' THEN 'Refill' 
      WHEN CHRG.USAGE_TYPE = 'U' THEN 'Airtime Type' 
      WHEN CHRG.USAGE_TYPE = 'M' THEN 'Charge Type'
      WHEN CHRG.USAGE_TYPE = 'O' THEN 'Deduction' 
    END ) AS VARCHAR(50)) AS REPORT_CATG
    ,CAST((CASE 
      WHEN CHRG.USAGE_TYPE = 'M' AND CHRG.USG_SRVC_PROD_ID IN ('2001','2007') THEN 'RECURRING'
      WHEN CHRG.USAGE_TYPE = 'M' AND CHRG.USG_SRVC_PROD_ID NOT IN ('2001','2007') THEN 'NON RECURRING'
      WHEN CHRG.USAGE_TYPE = 'O' THEN 'Invoice Discount' 
      WHEN CHRG.USAGE_TYPE = 'R' THEN UST.PROD_NM
      ELSE DCT.CALL_TYPE_GRP 
     END ) AS VARCHAR(50)) AS REPORT_SUB_CATG
    ,CASE 
      WHEN CHRG.USAGE_TYPE = 'M' THEN UST.PROD_NM 
      WHEN CHRG.USAGE_TYPE = 'O' THEN 
         CASE WHEN CHRG.OFFER_RANGE_NM = 'Main Offer (Postpaid)' AND MPR.PROD_RNG_NM = 'Fixed pay' 
               THEN CASE WHEN COALESCE(OFR.PKG_SRVC_BNDL_FLG, 'N') = 'Y' THEN 'Main Offer (Postpaid) Fixed pay Bundle'
                         WHEN COALESCE(OFR.PKG_SRVC_BNDL_FLG, 'N') = 'N' AND UPPER(COALESCE(OFR.SRVC_TYPE, 'NA')) = 'VOICE' 
                         THEN 'Main Offer (Postpaid) Fixed pay Non-Bundle-Voice'
                         WHEN COALESCE(OFR.PKG_SRVC_BNDL_FLG, 'N') = 'N' AND UPPER(COALESCE(OFR.SRVC_TYPE, 'NA')) = 'DATA' 
                         THEN 'Main Offer (Postpaid) Fixed pay Non-Bundle-Data'
                         WHEN COALESCE(OFR.PKG_SRVC_BNDL_FLG, 'N') = 'N' AND UPPER(COALESCE(OFR.SRVC_TYPE, 'NA')) = 'MMS' 
                         THEN 'Main Offer (Postpaid) Fixed pay Non-Bundle-MMS'
                         WHEN COALESCE(OFR.PKG_SRVC_BNDL_FLG, 'N') = 'N' AND UPPER(COALESCE(OFR.SRVC_TYPE, 'NA')) = 'SMS' 
                         THEN 'Main Offer (Postpaid) Fixed pay Non-Bundle-SMS'
                         WHEN COALESCE(OFR.PKG_SRVC_BNDL_FLG, 'N') = 'N' AND UPPER(COALESCE(OFR.SRVC_TYPE, 'NA')) NOT IN ('Voice', 'Data','MMS', 'SMS') 
                         THEN 'Main Offer (Postpaid) Fixed pay Non-Bundle-Others'
                         ELSE 'Unknown'
                   END
              WHEN CHRG.OFFER_RANGE_NM = 'Combo with pocket' AND MPR.PROD_RNG_NM = 'Fixed pay' AND COALESCE(DP.PROD_CAT, OFR.PKG_SRVC_BNDL_FLG, 'N') IN ('COMBO','Y') 
              THEN 'Combo with pocket Fixed pay Bundle'
              ELSE 'Invoice Discount - Other'
            END
      WHEN CHRG.USAGE_TYPE = 'U' THEN DCT.USG_SRVC_PROD_NM
     END AS USG_SRVC_PROD_NM
    ,CHRG.CHRG_AMT AS TOTL_BILL_AMNT
    ,CHRG.TAX_AMT AS TOTL_TAX_AMNT 
  FROM ${DB_AGG}.MNTH_BILL_CHRG_DETL AS CHRG 
  LEFT  JOIN  ${DB_AGG}.MAPP_POCKET AS MP
    ON  CHRG.DEFND_VAL_ID = MP.DEFND_VAL_ID 
  LEFT  JOIN  ${DB_AGG}.USAG_SEVE_TYPE AS UST
    ON  CHRG.USG_SRVC_PROD_ID = UST.PROD_ID
  LEFT  JOIN  ${DB_AGG}.DIM_CALL_TYPE AS DCT
    ON  CHRG.USG_SRVC_PROD_ID = DCT.USG_SRVC_PROD_ID
  LEFT  JOIN  ${DB_AGG}.MAPP_PROD_RNG AS MPR
    ON  CHRG.PROD_RANGE_ID = MPR.PROD_ID
  LEFT  JOIN  ${DB_AGG}.DIM_OFFER AS OFR
    ON  CHRG.CHRG_OFFER_ID = OFR.OFFER_ID
  LEFT  JOIN  ${DB_AGG}.DIM_PROD AS DP
    ON  CHRG.CHRG_PROD_ID = DP.PROD_ID
  LEFT  JOIN  ${DB_AGG}.ODS_DEF_MAST_SRVC_TYPE AS SRVC
    ON  OFR.PKG_CD =  SRVC.PACK_CD
  WHERE 1=1 
  AND CHRG.BUSINESS_DATE = '${DATE_DATE}'::DATE
  AND CHRG.BILL_PERD = ${PREV_MONTH_ID}
  AND CHRG.BILL_CYC_ID = ${CYCLE_NO}
  AND ( CHRG.SBSCRPN_CLASS_CD IN ('S', 'V') 
      AND MP.DEFND_VAL_CLASS_TYPE_GRP_NM IN ('M', 'P') 
        OR ( MP.DEFND_VAL_CLASS_TYPE_GRP_NM IN ('M') AND CHRG.USG_FLAG = 'Y'  )
  )  
  AND CHRG.CHRG_AMT <> 0  
)SEGMENTED BY HASH(BILL_STMT_ID) ALL NODES;

------------------------------------------------------------------------------------------------------------------------
--Insert Invoice Detailed Level Discount Amount from MNTH_BILL_CHRG_DETL (SRC = BILL_A_BILL_USAGE_SUMMARY )
------------------------------------------------------------------------------------------------------------------------
INSERT INTO TMP_CHRG_DTL 
SELECT  
     CHRG.BUSINESS_DATE AS DAY_ID
    ,CHRG.INV_MNTH
    ,CHRG.BILL_CYC_ID 
    ,CHRG.BILL_STMT_ID
    ,CHRG.CHRG_SBSCRPN_ID 
    ,CHRG.SBSCRPN_CLASS_CD
    ,CHRG.CHRG_ACCT_ID AS ACCT_ID
    ,CHRG.ACCT_CLASS_CD 
    ,CASE WHEN SRVC.SUB_SRVC_TYPE = 'M2M' THEN 'Y' ELSE 'N' END AS M2M_FLAG
    ,'Deduction' AS REPORT_CATG 
    ,'Invoice Discount' AS REPORT_SUB_CATG
    ,CASE WHEN CHRG.OFFER_RANGE_NM = 'Main Offer (Postpaid)' AND MPR.PROD_RNG_NM = 'Fixed pay' 
               THEN CASE WHEN COALESCE(OFR.PKG_SRVC_BNDL_FLG, 'N') = 'Y' THEN 'Main Offer (Postpaid) Fixed pay Bundle'
                         WHEN COALESCE(OFR.PKG_SRVC_BNDL_FLG, 'N') = 'N' AND UPPER(COALESCE(OFR.SRVC_TYPE, 'NA')) = 'VOICE' 
                         THEN 'Main Offer (Postpaid) Fixed pay Non-Bundle-Voice'
                         WHEN COALESCE(OFR.PKG_SRVC_BNDL_FLG, 'N') = 'N' AND UPPER(COALESCE(OFR.SRVC_TYPE, 'NA')) = 'DATA' 
                         THEN 'Main Offer (Postpaid) Fixed pay Non-Bundle-Data'
                         WHEN COALESCE(OFR.PKG_SRVC_BNDL_FLG, 'N') = 'N' AND UPPER(COALESCE(OFR.SRVC_TYPE, 'NA')) = 'MMS' 
                         THEN 'Main Offer (Postpaid) Fixed pay Non-Bundle-MMS'
                         WHEN COALESCE(OFR.PKG_SRVC_BNDL_FLG, 'N') = 'N' AND UPPER(COALESCE(OFR.SRVC_TYPE, 'NA')) = 'SMS' 
                         THEN 'Main Offer (Postpaid) Fixed pay Non-Bundle-SMS'
                         WHEN COALESCE(OFR.PKG_SRVC_BNDL_FLG, 'N') = 'N' AND UPPER(COALESCE(OFR.SRVC_TYPE, 'NA')) NOT IN ('Voice', 'Data','MMS', 'SMS') 
                         THEN 'Main Offer (Postpaid) Fixed pay Non-Bundle-Others'
                         ELSE 'Unknown'
                   END
          WHEN CHRG.OFFER_RANGE_NM = 'Combo with pocket' AND MPR.PROD_RNG_NM = 'Fixed pay' AND COALESCE(DP.PROD_CAT, OFR.PKG_SRVC_BNDL_FLG, 'N') IN ('COMBO','Y') 
              THEN 'Combo with pocket Fixed pay Bundle'
              ELSE 'Invoice Discount - Other'
     END AS USG_SRVC_PROD_NM
    ,CHRG.DISC_AMT*(-1) AS TOTL_BILL_AMNT
    ,0.00 AS TOTL_TAX_AMNT 
  FROM ${DB_AGG}.MNTH_BILL_CHRG_DETL AS CHRG 
  LEFT JOIN ${DB_AGG}.MAPP_POCKET AS MP
    ON CHRG.DEFND_VAL_ID = MP.DEFND_VAL_ID
  LEFT JOIN ${DB_AGG}.MAPP_PROD_RNG AS MPR
    ON CHRG.PROD_RANGE_ID = MPR.PROD_ID
  LEFT JOIN ${DB_AGG}.DIM_OFFER AS OFR
    ON CHRG.CHRG_OFFER_ID = OFR.OFFER_ID
  LEFT JOIN ${DB_AGG}.DIM_PROD AS DP
    ON CHRG.CHRG_PROD_ID = DP.PROD_ID
  LEFT JOIN ${DB_AGG}.ODS_DEF_MAST_SRVC_TYPE AS SRVC
    ON OFR.PKG_CD =  SRVC.PACK_CD
  WHERE  1=1 
  AND CHRG.BUSINESS_DATE = '${DATE_DATE}'::DATE
  AND CHRG.BILL_PERD = ${PREV_MONTH_ID}
  AND CHRG.BILL_CYC_ID = ${CYCLE_NO}
  AND (CHRG.SBSCRPN_CLASS_CD IN ('S', 'V') 
    AND MP.DEFND_VAL_CLASS_TYPE_GRP_NM IN ('M', 'P') 
    OR (MP.DEFND_VAL_CLASS_TYPE_GRP_NM IN ('M') AND CHRG.USG_FLAG = 'Y'  )
  ) 
  AND CHRG.DISC_AMT <> 0;

------------------------------------------------------------------------------------------------------------------------
--Prepare Main CHRG_SBSCRPN_ID in case one BILL_STMT_ID charge more than one SBSCRPN_ID 
--to use when SBSCRPN_ID in Invoice Header Level is null 
------------------------------------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS TMP_BILL_USG;

CREATE LOCAL TEMPORARY TABLE TMP_BILL_USG ON COMMIT PRESERVE ROWS AS  
(
  SELECT USG.INV_ID
        ,USG.BILL_MNTH
        ,USG.CHRG_SBSCRPN_ID
        ,USG.SBSCRPN_CLASS_CD
        ,SUM(USG.TTL_AFTR_DISC_AMNT) OVER ( PARTITION BY USG.INV_ID, USG.BILL_MNTH ) AS TTL_AFTR_DISC_AMNT
        ,ROW_NUMBER() OVER ( PARTITION BY USG.INV_ID, USG.BILL_MNTH
                             ORDER BY CASE WHEN USG.CHRG_SBSCRPN_ID IS NULL THEN 1 ELSE 0 END
                                    , USG.TTL_AFTR_DISC_AMNT DESC
                                    , USG.CHRG_SBSCRPN_ID ) AS MAX_USG_IND
  FROM 
  (  SELECT 
        USG.INV_ID 
       ,USG.BILL_MNTH
       ,USG.CHRG_SBSCRPN_ID
       ,SUBR.SUBR_TYPE AS SBSCRPN_CLASS_CD
       ,SUM(CHRG_AMT) AS TOTL_BILL_AMNT
       ,SUM(TAX_AMT) AS TOTL_TAX_AMNT
       ,SUM(COALESCE(AFTR_DISC_AMT,0) - COALESCE(TAX_AMT,0)) AS TTL_AFTR_DISC_AMNT
     FROM ${DB_COMMON}.BILL_A_BILL_USAGE_SUMMARY USG
     INNER JOIN ${DB_BASE}.DWR_CCB_CS_SUBR_PCN AS SUBR
       ON USG.CHRG_SBSCRPN_ID = SUBR.SBSCRPN_ID
     WHERE USG.INV_MNTH = ${MONTH_ID}
     AND USG.BILL_CYCL = ${CYCLE_NO}
     GROUP BY
        USG.INV_ID 
       ,USG.BILL_MNTH
       ,USG.CHRG_SBSCRPN_ID
       ,SUBR.SUBR_TYPE
  ) AS USG
) SEGMENTED BY HASH(INV_ID) ALL NODES;

------------------------------------------------------------------------------------------------------------------------
--Prepare Invoice Header Level (Charge Amount , Tax Amount) from BILL_T_INVOICE ( SRC of MNTH_BILL_HEDR )
------------------------------------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS TMP_MAIN_HEDR;

CREATE LOCAL TEMPORARY TABLE TMP_MAIN_HEDR ON COMMIT PRESERVE ROWS AS
(
SELECT 
   '${DATE_DATE}'::DATE AS DAY_ID
  ,INV.INV_MNTH
  ,INV.BILL_CYCL AS BILL_CYC_ID 
  ,INV.INV_ID AS BILL_STMT_ID
  ,COALESCE(BUS.CHRG_SBSCRPN_ID, INV.SBSCRPN_ID) AS CHRG_SBSCRPN_ID 
  ,COALESCE(BUS.SBSCRPN_CLASS_CD, 'N') AS SBSCRPN_CLASS_CD
  ,INV.INV_ACCT_ID AS ACCT_ID
  ,INV.ACCT_CLASS_CD
  ,CASE WHEN SRVC.SUB_SRVC_TYPE = 'M2M' THEN 'Y' ELSE 'N' END AS M2M_FLAG
  ,'Total' AS REPORT_CATG
  ,'Total' AS REPORT_SUB_CATG
  ,NULL AS USG_SRVC_PROD_NM
  ,CAST(COALESCE(INV.INV_AMT,0) - COALESCE(INV.INV_TAX_AMT,0) AS DECIMAL(38,4)) AS TOTL_BILL_AMNT
  ,CAST(COALESCE(INV.INV_TAX_AMT,0) AS DECIMAL(38,4)) AS TOTL_TAX_AMNT
FROM ${DB_COMMON}.BILL_T_INVOICE AS INV
LEFT JOIN TMP_BILL_USG BUS
  ON  INV.INV_ID = BUS.INV_ID
  AND INV.BILL_MNTH = BUS.BILL_MNTH
  AND BUS.MAX_USG_IND = 1
LEFT JOIN ${DB_AGG}.BILL_LAST_MAIN_PACK AS BLMP
  ON  INV.INV_ID = BLMP.BILL_STMT_ID
  AND BLMP.LVEL = 'H' 
LEFT JOIN ${DB_AGG}.ODS_DEF_MAST_SRVC_TYPE AS SRVC
  ON SUBSTR(BLMP.MAIN_OFFER_ID,3,8) =  SRVC.PACK_CD
WHERE INV.INV_TYPE_CD = '0' /* 0 : BILLING STATEMENT */
AND INV.BILL_MNTH = ${PREV_MONTH_ID}
AND INV.BILL_CYCL = ${CYCLE_NO}
AND ( (COALESCE(INV.INV_AMT,0) - COALESCE(INV.INV_TAX_AMT,0)) <> 0 OR BUS.TTL_AFTR_DISC_AMNT <> 0 )
) SEGMENTED BY HASH(BILL_STMT_ID) ALL NODES;

------------------------------------------------------------------------------------------------------------------------
--Insert Invoice Header Level Data
------------------------------------------------------------------------------------------------------------------------
DELETE FROM TMP_CHRG_DTL WHERE REPORT_SUB_CATG = 'Total';

INSERT INTO TMP_CHRG_DTL
( DAY_ID
 ,INV_MNTH
 ,BILL_CYC_ID 
 ,BILL_STMT_ID
 ,CHRG_SBSCRPN_ID
 ,SBSCRPN_CLASS_CD
 ,ACCT_ID
 ,ACCT_CLASS_CD  
 ,M2M_FLAG
 ,REPORT_CATG 
 ,REPORT_SUB_CATG
 ,USG_SRVC_PROD_NM
 ,TOTL_BILL_AMNT
 ,TOTL_TAX_AMNT
)
SELECT 
   DAY_ID
  ,INV_MNTH
  ,BILL_CYC_ID
  ,BILL_STMT_ID
  ,CHRG_SBSCRPN_ID
  ,SBSCRPN_CLASS_CD
  ,ACCT_ID
  ,ACCT_CLASS_CD
  ,M2M_FLAG
  ,REPORT_CATG 
  ,REPORT_SUB_CATG
  ,USG_SRVC_PROD_NM
  ,CAST(SUM(COALESCE(TOTL_BILL_AMNT,0)) AS DECIMAL(38,4))  AS TOTL_BILL_AMNT
  ,CAST(SUM(COALESCE(TOTL_TAX_AMNT,0)) AS DECIMAL(38,4)) AS TOTL_TAX_AMNT  
FROM  TMP_MAIN_HEDR AS HDR
GROUP BY 
   DAY_ID
  ,INV_MNTH
  ,BILL_CYC_ID
  ,BILL_STMT_ID
  ,CHRG_SBSCRPN_ID
  ,SBSCRPN_CLASS_CD
  ,ACCT_ID
  ,ACCT_CLASS_CD
  ,M2M_FLAG
  ,REPORT_CATG 
  ,REPORT_SUB_CATG
  ,USG_SRVC_PROD_NM;

------------------------------------------------------------------------------------------------------------------------
--Prepare Discount Sharing Level 2 Data (Diff between Invoice Header Amount and Invoice Detailed Level Amount)
------------------------------------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS TMP_DISC_LVL2;

CREATE LOCAL TEMPORARY TABLE TMP_DISC_LVL2 ON COMMIT PRESERVE ROWS AS
( SELECT *
  FROM 
  (  SELECT 
        DAY_ID
       ,INV_MNTH
       ,BILL_CYC_ID
       ,BILL_STMT_ID
       ,CAST(NULL AS INT) AS CHRG_SBSCRPN_ID
       ,SBSCRPN_CLASS_CD
       ,CAST(NULL AS INT) AS ACCT_ID
       ,ACCT_CLASS_CD
       ,M2M_FLAG
       ,'Deduction' AS REPORT_CATG  
       ,'Discount Sharing Level 2' AS REPORT_SUB_CATG
       ,NULL AS USG_SRVC_PROD_NM 
       ,SUM( CASE WHEN REPORT_SUB_CATG = 'Total' THEN CAST(COALESCE(TOTL_BILL_AMNT,0) AS DECIMAL(18,9)) ELSE 0.00 END ) -
        SUM( CASE WHEN COALESCE(REPORT_SUB_CATG,'-99') <> 'Total' THEN CAST(COALESCE(TOTL_BILL_AMNT,0) AS DECIMAL(18,9)) ELSE 0.00 END ) AS TOTL_BILL_AMNT
       ,SUM( CASE WHEN REPORT_SUB_CATG = 'Total' THEN CAST(COALESCE(TOTL_TAX_AMNT,0) AS DECIMAL(18,9)) ELSE 0.00 END ) - 
        SUM( CASE WHEN COALESCE(REPORT_SUB_CATG,'-99') <> 'Total' THEN CAST(COALESCE(TOTL_TAX_AMNT,0) AS DECIMAL(18,9)) ELSE 0.00 END ) AS TOTL_TAX_AMNT
     FROM TMP_CHRG_DTL
     WHERE REPORT_SUB_CATG <> 'Discount Sharing Level 2'
     GROUP BY 
        DAY_ID
       ,INV_MNTH
       ,BILL_CYC_ID
       ,BILL_STMT_ID
       ,SBSCRPN_CLASS_CD
       ,ACCT_CLASS_CD
       ,M2M_FLAG
     ) DISC
    WHERE ( DISC.TOTL_BILL_AMNT <> 0 OR DISC.TOTL_TAX_AMNT <> 0 )
);

------------------------------------------------------------------------------------------------------------------------
--Insert Discount level 2 data (Use SBSCRPN_ID, ACCT_ID, Area data of Header Level instead) 
------------------------------------------------------------------------------------------------------------------------
INSERT INTO TMP_CHRG_DTL 
(
  DAY_ID
 ,INV_MNTH
 ,BILL_CYC_ID
 ,BILL_STMT_ID
 ,CHRG_SBSCRPN_ID
 ,SBSCRPN_CLASS_CD
 ,ACCT_ID
 ,ACCT_CLASS_CD
 ,M2M_FLAG
 ,REPORT_CATG  
 ,REPORT_SUB_CATG
 ,USG_SRVC_PROD_NM 
 ,TOTL_BILL_AMNT
 ,TOTL_TAX_AMNT
)
SELECT 
  DISC.DAY_ID
 ,DISC.INV_MNTH
 ,DISC.BILL_CYC_ID
 ,DISC.BILL_STMT_ID
 ,HEDR.CHRG_SBSCRPN_ID
 ,DISC.SBSCRPN_CLASS_CD
 ,HEDR.ACCT_ID
 ,DISC.ACCT_CLASS_CD
 ,DISC.M2M_FLAG
 ,DISC.REPORT_CATG  
 ,DISC.REPORT_SUB_CATG
 ,DISC.USG_SRVC_PROD_NM 
 ,DISC.TOTL_BILL_AMNT
 ,DISC.TOTL_TAX_AMNT
FROM TMP_DISC_LVL2 DISC 
LEFT JOIN TMP_MAIN_HEDR HEDR
  ON DISC.BILL_STMT_ID = HEDR.BILL_STMT_ID;

------------------------------------------------------------------------------------------------------------------------
--Prepare BILL_TYPE_CD data from source since BILL_T_INVOICE.BILL_TYPE_CD changed every loading day
------------------------------------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS TMP_BILL_TYPE;

CREATE LOCAL TEMPORARY TABLE TMP_BILL_TYPE ON COMMIT PRESERVE ROWS AS
(
SELECT 
   BLDT.COMP_CD||'_'||BLDT.INVOICE_ID AS BILL_STMT_ID
  ,TO_CHAR(CAST(ACXT.ACCOUNT_TYPE AS INT)) AS BILL_TYPE_CD
  ,BT.BILL_TYPE_NM
FROM ${DB_BASE}.DWR_CBS_BLL_DATA AS BLDT
INNER JOIN ${DB_BASE}.DWR_CBS_BILLCYCLEID CYC 
  ON BLDT.BILL_CYCLE_ID = CYC.BILL_CYCLE_ID
  AND BLDT.COMP_CD = CYC.COMP_CD
LEFT  JOIN ${DB_BASE}.DWR_CBS_BLL_OCS_ACCOUNT_EXT_HIST AS ACXT
  ON  BLDT.ACCT_ID = ACXT.ACCOUNTKEY
  AND BLDT.COMP_CD = ACXT.COMP_CD
  AND BLDT.TO_DATEX >= ACXT.APPLYTIME
  AND BLDT.TO_DATEX <  ACXT.EXPIRETIME
  AND BLDT.TO_DATEX BETWEEN ACXT.RCRD_STRT_DT AND ACXT.RCRD_END_DT
LEFT JOIN ${DB_AGG}.BILL_TYPE AS BT
  ON TO_CHAR(CAST(ACXT.ACCOUNT_TYPE AS INT)) = BT.BILL_TYPE_CD
WHERE CYC.BILL_CYCLE_MONTH = ${PREV_MONTH_ID}
AND CASE WHEN CYC.BILL_CYCLE_TYPE BETWEEN 1 AND 4 THEN 1
         WHEN CYC.BILL_CYCLE_TYPE BETWEEN 5 AND 8 THEN 2 
         WHEN CYC.BILL_CYCLE_TYPE BETWEEN 9 AND 12 THEN 3
         WHEN CYC.BILL_CYCLE_TYPE BETWEEN 13 AND 16 THEN 4
         WHEN CYC.BILL_CYCLE_TYPE BETWEEN 17 AND 20 THEN 5
         WHEN CYC.BILL_CYCLE_TYPE BETWEEN 21 AND 24 THEN 6
         WHEN CYC.BILL_CYCLE_TYPE BETWEEN 25 AND 28 THEN 7
    END = ${CYCLE_NO}  
) SEGMENTED BY HASH(BILL_STMT_ID) ALL NODES;

------------------------------------------------------------------------------------------------------------------------
--Lookup profile data and description from master tables
------------------------------------------------------------------------------------------------------------------------
DROP TABLE IF EXISTS TMP_CLSTR_MAST;

CREATE LOCAL TEMPORARY TABLE TMP_CLSTR_MAST ON COMMIT PRESERVE ROWS AS
(
 SELECT 
   PROVINCE_CD
  ,AMPHUR_CD
  ,TUMBON_CD
  ,PROVINCE_EN
  ,AMPHUR_EN
  ,TUMBON_EN
FROM ${DB_AGG}.CLSTR_MAST
GROUP BY 1, 2, 3, 4, 5, 6
ORDER BY 1, 2, 3
) 
SEGMENTED BY HASH(PROVINCE_CD, AMPHUR_CD, TUMBON_CD) ALL NODES;
  
DROP TABLE IF EXISTS DAIL_PERF_PO_BILL_SUBR;

CREATE LOCAL TEMPORARY TABLE DAIL_PERF_PO_BILL_SUBR ON COMMIT PRESERVE ROWS AS 
(
SELECT 
   DTL.DAY_ID
  ,DTL.INV_MNTH
  ,DTL.BILL_CYC_ID AS BILL_CYCLE
  ,DTL.BILL_STMT_ID
  ,COALESCE(PRFL.SUBR_ID, DTL.CHRG_SBSCRPN_ID) AS SUBR_ID
  ,DTL.ACCT_ID
  ,'Postpaid' AS ACCT_TYPE
  ,AC.ACCT_CLASS_NM AS ACCT_CLASS
  ,DTL.M2M_FLAG
  ,COALESCE(PRFL.DVC_BNDLD_FLG,'N') AS DVC_BUNDLE_FLAG
  ,CASE COALESCE(PRFL.SBSCRPN_CLASS_CD, DTL.SBSCRPN_CLASS_CD)
     WHEN 'S' THEN 'Staff'
     WHEN 'V' THEN 'VIP'
   ELSE 'Non-Staff & VIP' 
   END AS SUB_TYPE_NM
  ,BLTP.BILL_TYPE_NM
  ,DTL.REPORT_CATG 
  ,DTL.REPORT_SUB_CATG
  ,DTL.USG_SRVC_PROD_NM
  ,COALESCE(MAP_LOCN.CCAATT_CD,'100000') AS CCAATT
  ,CAST(SUM(COALESCE(TOTL_BILL_AMNT,0)) AS DECIMAL(38,4))  AS TOTL_BILL_AMNT
  ,CAST(SUM(COALESCE(TOTL_TAX_AMNT,0)) AS DECIMAL(38,4)) AS TOTL_TAX_AMNT  
FROM TMP_CHRG_DTL DTL
LEFT JOIN TMP_BILL_TYPE BLTP
  ON DTL.BILL_STMT_ID = BLTP.BILL_STMT_ID
LEFT JOIN ${DB_AGG}.ACCT_CLASS AS AC
  ON DTL.ACCT_CLASS_CD = AC.ACCT_CLASS_CD
LEFT JOIN ${DB_AGG}.SBSCRPN_LOGIC SL
  ON DTL.CHRG_SBSCRPN_ID = SL.CURR_SBSCRPN_ID
LEFT JOIN ${DB_AGG}.SNP_DAIL_SUBR_PROFL AS PRFL
  ON  SL.SUBR_ID = PRFL.SUBR_ID
  AND PRFL.DT = '${DATE_DATE}'::DATE
LEFT JOIN TMP_CLSTR_MAST CLSTR 
  ON PRFL.MOST_USED_PROVNC_CD = CLSTR.PROVINCE_CD
  AND PRFL.MOST_USED_AMPHUR_CD = CLSTR.AMPHUR_CD
  AND PRFL.MOST_USED_TMBN_CD = CLSTR.TUMBON_CD
LEFT JOIN ${DB_BASE}.DWR_TRU_CCAATT_LOCN_HIST AS MAP_LOCN
  ON  UPPER(CLSTR.PROVINCE_EN) <=> MAP_LOCN.D_PROVINCE_EN
  AND UPPER(CLSTR.AMPHUR_EN)   <=> MAP_LOCN.D_AMPHUR_EN
  AND UPPER(CASE WHEN UPPER(CLSTR.PROVINCE_EN) = 'BUENG KAN' 
                 AND UPPER(CLSTR.AMPHUR_EN)   = 'MUEANG BUENG KAN' 
                 AND UPPER(CLSTR.TUMBON_EN)   = 'NONG KHENG' 
            THEN 'NON SAWANG' ELSE CLSTR.TUMBON_EN END
            ) <=> UPPER(MAP_LOCN.D_TUMBON_EN)
  AND   MAP_LOCN.RCRD_END_DT = '9999-12-31 23:59:59'::TIMESTAMP
GROUP BY 
   DTL.DAY_ID
  ,DTL.INV_MNTH
  ,DTL.BILL_CYC_ID
  ,DTL.BILL_STMT_ID
  ,COALESCE(PRFL.SUBR_ID, DTL.CHRG_SBSCRPN_ID)
  ,DTL.ACCT_ID
  ,AC.ACCT_CLASS_NM
  ,DTL.M2M_FLAG
  ,COALESCE(PRFL.DVC_BNDLD_FLG,'N')
  ,CASE COALESCE(PRFL.SBSCRPN_CLASS_CD, DTL.SBSCRPN_CLASS_CD)
     WHEN 'S' THEN 'Staff'
     WHEN 'V' THEN 'VIP'
   ELSE 'Non-Staff & VIP' 
   END
  ,BLTP.BILL_TYPE_NM
  ,DTL.REPORT_CATG 
  ,DTL.REPORT_SUB_CATG
  ,DTL.USG_SRVC_PROD_NM
  ,COALESCE(MAP_LOCN.CCAATT_CD,'100000')
);

------------------------------------------------------------------------------------------------------------------------
--Insert Data into Ready to Target table - DAIL_PERF_PO_BILL_SUBR
------------------------------------------------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
  DAY_ID
 ,INV_MNTH
 ,BILL_CYCLE
 ,BILL_STMT_ID
 ,SUBR_ID
 ,ACCT_ID
 ,ACCT_TYPE
 ,ACCT_CLASS
 ,M2M_FLAG
 ,DVC_BUNDLE_FLAG
 ,SUB_TYPE_NM
 ,BILL_TYPE_NM 
 ,REPORT_CATG
 ,REPORT_SUB_CATG  
 ,USG_SRVC_PROD_NM
 ,CCAATT
 ,TOTL_BILL_AMNT
 ,TOTL_TAX_AMNT 
 ,BUSINESS_DATE
)
SELECT 
  DAY_ID
 ,INV_MNTH
 ,BILL_CYCLE
 ,BILL_STMT_ID
 ,SUBR_ID
 ,ACCT_ID
 ,ACCT_TYPE
 ,ACCT_CLASS
 ,M2M_FLAG
 ,DVC_BUNDLE_FLAG
 ,SUB_TYPE_NM
 ,BILL_TYPE_NM 
 ,REPORT_CATG
 ,REPORT_SUB_CATG  
 ,USG_SRVC_PROD_NM
 ,CCAATT
 ,TOTL_BILL_AMNT
 ,TOTL_TAX_AMNT 
 ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM DAIL_PERF_PO_BILL_SUBR;

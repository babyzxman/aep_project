/*#######################################################################
#  Script        :  Transform_OLAP_DUNNING_DUNNING_OB_CBS_CR_LMT_CTRL_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  DUNNING_OB_CBS_CR_LMT_CTRL 
#  Team          :  BI
#  Developer     :  Khachornpop Wongphakam 
#  SA            :  Khachornpop Wongphakam
#  Description   :  Dunning Group Credit Limit
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  DTPVTA.OB_CBS_CR_LMT_CTRL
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
#  Version   Changed By       	Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Khachornpop W.   	2021-02-08		   Initial Version
#  1.1	     Nattawut K.  	    2021-11-10		   Change ODS to SCD1 --> DWO_CCB_CS_SBSP_PCN >> DWR_CCB_CS_SBSP_PCN
#  1.2		 Kosin Y.	        2022-07-05	       Change Step for lookup Package KnoxGuard of Temp ${DB_STAGE}.INDV_ACCT_INFO_DG_01 
#														>>> DPS.PKG_NM LIKE '%DV_KnoxGuard%' Change to Lookup with DEF_MAST_CRITERIA
#  2.1		 Kosin Y.			2022-08-25		   1. Set Green Segment if Dunning Group in (VIP - Individual , Goal , VIP - Business , Diamond , Staff)
#												   	  Fix in Temp : INDV_ACCT_INFO_NEW_01 , CORP_ACCT_INFO_01 
#												   2. Add Dunning Group (LE_VIP , LE_Max Credit Term) for Set Green Segment in Temp CORP_ACCT_INFO_01 
#												   3. Change Master CMAX to SCD2 and where Between EFFCTV_DT and EXP_DT 
#														DEF_CMAX_PAYMENT_METHOD ==> DWR_DEF_CMAX_PAYMENT_METHOD_HIST
#														DEF_CMAX_AOU ==> DWR_DEF_CMAX_AOU_HIST
#														DEF_CMAX_DUNNING_GROUP ==> DWR_DEF_CMAX_DUNNING_GROUP_HIST
#														DEF_CMAX_BLACKLIST_AR ==> DWR_DEF_CMAX_BLACKLIST_AR_HIST
#														DEF_CMAX_CREDIT_SEGMENT ==> DWR_DEF_CMAX_CREDIT_SEGMENT_HIST
#														DEF_CMAX_CREDIT_LIMIT ==> DWR_DEF_CMAX_CREDIT_LIMIT_HIST
#														DEF_CMAX_NEW_DUNNING_GROUP ==> DWR_DEF_CMAX_NEW_DUNNING_GROUP_HIST
#												   4. Temp : VOL_OB_CBS_CR_LMT_CTRL  
#														- Add more condition DUNNING_GRP NOT IN ('Direct Debit', 'LE_Direct Debit' , 'SME_Direct Debit')
#														- Change the concept Temp VOL_OB_CBS_CR_LMT_CTRL.NEW_DUNN_GRP in-case "Direct Debit" by separating LE_Direct Debit, SME_Direct Debit with ACCT_CLASS_CD
#														- Change Concept Temp : VOL_OB_CBS_CR_LMT_CTRL in-case Direct Debit to separate LE_Direct Debit , SME_Direct Debit with ACCT_CLASS_CD
#												   5. Add step : 31.2 Insert data for Separate Service Cancellation Segment
#												   6. Add Condition UPPER(CPPI.ACCT_CLASS_NM) = UPPER(CNWDG.CUST_TYPE) 
#														- 31.1 Insert data for Other Segment : Temp VOL_OB_CBS_CR_LMT_CTRL
#												   7. Temp INDV_ACCT_INFO_DG  : Add PKG_CD for LIMIT 1 OVER(PARTITION BY ACCT_ID ORDER BY xSWON, PKG_CD)
#												   8. Temp INDV_PMT_INDUE , CORP_PMT_INDUE : Add COALESCE(PMT.RVSL_DTTM , PMT.PMT_DTTM) for LIMIT 1 OVER(PARTITION BY CRPD2.ACCT_ID,BLST.INV_ID
#													  ORDER BY PMT_ALLC.ALLC_PMT_DATE DESC, COALESCE(PMT.RVSL_DTTM , PMT.PMT_DTTM) DESC )
#  3.0       Krailas S.   	    2021-02-08		   Validate data table DTPVTA_MN.PO_CREDIT_SCOR
#  ---------------------------------------------------------------------
########################################################################*/
--------------------------------------------------------------------
-- Validate data table DTPVTA_MN.PO_CREDIT_SCOR 

 SELECT CASE WHEN COUNT(*) < 1 THEN THROW_ERROR('Failure 9999 : NOT HAVE DATA IN PERIOD OF ${DB_AGG}_MN.PO_CREDIT_SCOR ') END
FROM 
(select *
 from ${DB_AGG}_MN.PO_CREDIT_SCOR 
 where KEY_MNTH = TO_CHAR('${DATE_DATE}'::DATE - INTERVAL '1 MONTH','YYYYMM')
  ) as VLD_PERIOD ;
 
-------------------------------------------------------------------------------
-------------------------------------------------------------------------------
--3.1 Credit Segmentation
-------------------------------------------------------------------------------
---------------------------------------------------------------------
-- Prepare Customer Profile
---------------------------------------------------------------------
-----------------------------------------------------------
-- 1 For Individual Customer Profile DATA
-----------------------------------------------------------

DROP TABLE IF EXISTS ${DB_STAGE}.QOTA;
CREATE TABLE ${DB_STAGE}.QOTA AS (
--????????? Lucky Number ?????????????? post to pre ?????????? swon ????????? ????????????????????? post ?????
SELECT SSP.SBSCRPN_ID
       ,OLD_CS_SUBR_PCN.swon_dttm AS SWTCH_ON_DT
FROM  ${DB_AGG}.SNP_SBSCRPN_POP AS SSP
INNER JOIN ${DB_ODS}.DWO_CCB_CS_SUBR_PCN OLD_CS_SUBR_PCN
    ON SSP.ACCT_ID = OLD_CS_SUBR_PCN.OLD_CUST_NUMB
    AND SSP.MSISDN =  OLD_CS_SUBR_PCN.OLD_SUBR_NUMB
WHERE SSP.DAY_ID = DATE'${DATE_DATE}'
AND SSP.SWON_RSN_CD = '11000007' --Normal swap nice no.
AND SSP.SBSCRPN_STAT_NM NOT IN ('Idle','Switch Off','Close')  -- Subscriber status ?Pre Active? & ?Switch Off?
)SEGMENTED BY HASH(SBSCRPN_ID) ALL NODES;

DROP TABLE IF EXISTS ${DB_STAGE}.INDV_ACCT_INFO_NEW_01;
CREATE TABLE ${DB_STAGE}.INDV_ACCT_INFO_NEW_01 AS (
SELECT   SAP.ACCT_ID
        ,SSP.SBSCRPN_ID
        ,'Individual' AS CUST_TYPE
        ,SAP.COMP_CD
        ,SAP.ACCT_CLASS_CD
        ,SAP.ACCT_CLASS_NM
        ,SAP.BILL_CYC AS BILL_CYC_ID
        ,CASE
            WHEN TRIM(SSP.SWON_RSN_TYPE_CD) = '45' --??????? Postpaid 1800 to 3G ,??????? Postpaid 1800 to 3G (OTA)
                THEN CAST(SSP.PREV_DTAC_SWON_DT AS DATE)
            WHEN TRIM(SSP.SWON_RSN_CD) = '11000007' --Normal swap nice no.
                THEN CAST(QOTA.SWTCH_ON_DT  AS DATE)
            ELSE CAST(SSP.SWON_DT AS DATE)
         END SWITCH_ON_DATE
        ,SSP.PREV_DTAC_SWON_DT -- Q102715_Revise credit segment
        ,SSP.SWON_DT -- Q102715_Revise credit segment
        --,ROUND((DATE'${DATE_DATE}' - SWITCH_ON_DATE) / 30.00) AS AOU
        ,TRIM(AAPH.DUNNING_GROUP_CODE) ARRRS_PLAN_CD
        ,CASE WHEN DATE'${DATE_DATE}' >= DATE'2018-03-04' --First cycle of March,2018
              THEN CASE WHEN UPPER(POCS.SCORE_GROUP) = 'RED' THEN 1 ELSE 0 END
              ELSE CASE WHEN POCS.SCORE >= 0.5 THEN 1 ELSE 0 END
         END AS CI_CRDT_SCORE -- Q105375 Change Model Credit Score
        ,CASE WHEN SSP.DTAC_RWRD_SEGMENT IN ('Blue Member','Platinum Blue') THEN 1 ELSE 0 END AS DTAC_RWRD_BLUE
        ,CAST(POCS.SCORE  AS DECIMAL(12,9)) AS SCORE
        ,COALESCE(SSP.PREV_DTAC_SWON_DT ,SSP.SWON_DT) AS xSWON
		,CASE 
			WHEN UPPER(AAPH.DUNNING_GROUP_CODE) IN ('VIP - INDIVIDUAL','GOLD','VIP - BUSINESS','DIAMOND','STAFF') 
			THEN 'Y' ELSE 'N' 
		END AS SEGMEN_GREEN_FLAG
FROM ${DB_AGG}.SNP_ACCOUNT_POP SAP
INNER JOIN ${DB_AGG}.SNP_SBSCRPN_POP AS SSP
    ON SAP.ACCT_ID = SSP.ACCT_ID
INNER JOIN ${DB_BASE}.DWR_ACCT_DUNNING_GROUP_HIST AAPH
    ON SAP.ACCT_ID = AAPH.ACCT_ID
    AND '${DATE_DATE}'::DATE BETWEEN CAST(AAPH.RCRD_STRT_DT AS DATE) AND CAST(AAPH.RCRD_END_DT AS DATE)
    --AND UPPER(AAPH.DUNNING_GROUP_CODE)  NOT IN ('VIP - INDIVIDUAL','GOLD','VIP - BUSINESS','DIAMOND','STAFF')
--INNER JOIN ${DB_STAGE}.DC_ACCT_GRP_RELATION AAPH
--    ON SAP.ACCT_ID = AAPH.ACCT_ID
LEFT JOIN ${DB_STAGE}.QOTA QOTA
    ON  SSP.SBSCRPN_ID = QOTA.SBSCRPN_ID
LEFT JOIN ${DB_AGG}_MN.PO_CREDIT_SCOR AS POCS -- Q102715_Revise credit segment
    ON  SSP.ACCT_ID = POCS.CUST_NUMB -- Q102715_Revise credit segment
    AND SSP.MSISDN  = POCS.SUBR_NUMB -- Q102715_Revise credit segment
    AND POCS.KEY_MNTH = TO_CHAR('${DATE_DATE}'::DATE - INTERVAL '1 MONTH','YYYYMM') -- Q102715_Revise credit segment
WHERE SAP.DAY_ID = DATE'${DATE_DATE}'
AND SSP.DAY_ID = DATE'${DATE_DATE}'
AND SAP.ACCT_CLASS_CD = 'I' -- Individual
AND SSP.SBSCRPN_STAT_NM NOT IN ('Idle','Switch Off','Close')  -- Subscriber status ?Pre Active? & ?Switch Off?
AND CASE WHEN DAY('${DATE_DATE}') = 4 THEN 1
         WHEN DAY('${DATE_DATE}') = 8 THEN 2
         WHEN DAY('${DATE_DATE}') = 12 THEN 3
         WHEN DAY('${DATE_DATE}') = 16 THEN 4
         WHEN DAY('${DATE_DATE}') = 20 THEN 5
         WHEN DAY('${DATE_DATE}') = 24 THEN 6
         WHEN DAY('${DATE_DATE}') = 28 THEN 7
    END = SAP.BILL_CYC
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;

DROP TABLE IF EXISTS ${DB_STAGE}.INDV_ACCT_INFO_NEW;
CREATE TABLE ${DB_STAGE}.INDV_ACCT_INFO_NEW AS (
    SELECT A.*
        ,ROUND((DATE'${DATE_DATE}' - A.SWITCH_ON_DATE) / 30.00) AS AOU
        --,COALESCE(PREV_DTAC_SWON_DT ,SWON_DT) AS xSWON
    FROM ${DB_STAGE}.INDV_ACCT_INFO_NEW_01 A
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;

-----------------------------------------------------------
-- 1.1 Individual Profile Qualify & MAX Credit Score
-----------------------------------------------------------

DROP TABLE IF EXISTS ${DB_STAGE}.INDV_ACCT_INFO;
CREATE TABLE ${DB_STAGE}.INDV_ACCT_INFO AS (
    SELECT ACCT_ID
            ,SBSCRPN_ID
            ,CUST_TYPE
            ,COMP_CD
            ,ACCT_CLASS_CD
            ,ACCT_CLASS_NM
            ,BILL_CYC_ID
            ,SWITCH_ON_DATE
            ,AOU
            ,ARRRS_PLAN_CD
            ,SCORE
			,SEGMEN_GREEN_FLAG
            ,MAX(CI_CRDT_SCORE) OVER(PARTITION BY ACCT_ID) AS CI_CRDT_SCORE -- Q105375 Change Model Credit Score
            ,MAX(DTAC_RWRD_BLUE) OVER(PARTITION BY ACCT_ID) AS DTAC_RWRD_BLUE -- Q102715_Revise credit segment
    FROM ${DB_STAGE}.INDV_ACCT_INFO_NEW
    LIMIT 1 OVER(PARTITION BY ACCT_ID ORDER BY xSWON) /* xSWON =COALESCE(PREV_DTAC_SWON_DT ,SWON_DT) */
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;
SELECT ANALYZE_STATISTICS ('${DB_STAGE}.INDV_ACCT_INFO' ,'ACCT_ID, SBSCRPN_ID');

-----------------------------------------------------------
-- 2 For Corporate, SME Customer Profile DATA
-----------------------------------------------------------

DROP TABLE IF EXISTS ${DB_STAGE}.CORP_ACCT_INFO_01;
CREATE TABLE ${DB_STAGE}.CORP_ACCT_INFO_01 AS (
SELECT   SAP.ACCT_ID
        ,SSP.SBSCRPN_ID
        ,'Corporate' AS CUST_TYPE
        ,SAP.COMP_CD
        ,SAP.ACCT_CLASS_CD
        ,SAP.ACCT_CLASS_NM
        ,SAP.BILL_CYC AS BILL_CYC_ID
        ,CASE WHEN TRIM(SSP.SWON_RSN_TYPE_CD) = '45' --??????? Postpaid 1800 to 3G ,??????? Postpaid 1800 to 3G (OTA)
              THEN CAST(SSP.PREV_DTAC_SWON_DT AS  DATE)
              ELSE CAST(SSP.SWON_DT AS  DATE)
         END SWITCH_ON_DATE
        --,ROUND((DATE'${DATE_DATE}' - SWITCH_ON_DATE) / 30.00) AS AOU
        ,TRIM(AAPH.DUNNING_GROUP_CODE) ARRRS_PLAN_CD
        ,COALESCE(SSP.PREV_DTAC_SWON_DT,SSP.SWON_DT) AS xSWON
		,CASE 
			WHEN UPPER(AAPH.DUNNING_GROUP_CODE) IN ('VIP - INDIVIDUAL','GOLD','VIP - BUSINESS','DIAMOND','STAFF', 'LE_VIP' , 'LE_MAX CREDIT TERM') 
			THEN 'Y' ELSE 'N' 
		END AS SEGMEN_GREEN_FLAG
FROM ${DB_AGG}.SNP_ACCOUNT_POP SAP
INNER JOIN ${DB_AGG}.SNP_SBSCRPN_POP AS SSP
    ON SAP.ACCT_ID = SSP.ACCT_ID
INNER JOIN ${DB_BASE}.DWR_ACCT_DUNNING_GROUP_HIST AAPH
    ON SAP.ACCT_ID = AAPH.ACCT_ID
    AND '${DATE_DATE}'::DATE  BETWEEN CAST(AAPH.RCRD_STRT_DT AS DATE) AND CAST(AAPH.RCRD_END_DT AS DATE)
    --AND UPPER(AAPH.DUNNING_GROUP_CODE) NOT IN ('VIP - INDIVIDUAL','GOLD','VIP - BUSINESS','DIAMOND','STAFF', 'LE_VIP' , 'LE_MAX CREDIT TERM')
--INNER JOIN ${DB_STAGE}.DC_ACCT_GRP_RELATION AAPH
--    ON SAP.ACCT_ID = AAPH.ACCT_ID /*CBS.ACCOUNTCODE*/
WHERE SAP.DAY_ID = DATE'${DATE_DATE}'
AND SSP.DAY_ID = DATE'${DATE_DATE}'
AND SAP.ACCT_CLASS_CD IN ('C', 'S') -- Corporate, SME
AND SSP.SBSCRPN_STAT_NM NOT IN ('Idle','Switch Off','Close')  -- subscriber status ?Pre Active? AND  ?Switch Off?
AND CASE WHEN DAY('${DATE_DATE}') = 4 THEN 1
         WHEN DAY('${DATE_DATE}') = 8 THEN 2
         WHEN DAY('${DATE_DATE}') = 12 THEN 3
         WHEN DAY('${DATE_DATE}') = 16 THEN 4
         WHEN DAY('${DATE_DATE}') = 20 THEN 5
         WHEN DAY('${DATE_DATE}') = 24 THEN 6
         WHEN DAY('${DATE_DATE}') = 28 THEN 7
    END = SAP.BILL_CYC
--QUALIFY ROW_NUMBER() OVER(PARTITION BY SAP.ACCT_ID ORDER BY COALESCE(SSP.PREV_DTAC_SWON_DT,SSP.SWON_DT) ) = 1
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;


DROP TABLE IF EXISTS ${DB_STAGE}.CORP_ACCT_INFO;
CREATE TABLE ${DB_STAGE}.CORP_ACCT_INFO AS (
    SELECT A.*
        ,ROUND((DATE'${DATE_DATE}' - SWITCH_ON_DATE) / 30.00) AS AOU
    FROM ${DB_STAGE}.CORP_ACCT_INFO_01 A
    LIMIT 1 OVER(PARTITION BY ACCT_ID ORDER BY xSWON) /*COALESCE(PREV_DTAC_SWON_DT,SWON_DT) AS xSWON*/
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;
SELECT ANALYZE_STATISTICS ('${DB_STAGE}.CORP_ACCT_INFO' ,'ACCT_ID, SBSCRPN_ID');
---------------------------------------------------------------------
-- Find Payment History Information for Credit Segmentation
---------------------------------------------------------------------
-----------------------------------------------------------
-- 3 For Individual see Historical 6 Months
-- PMT_T_PAYMENT_POSPAID_DAILY     >>>>> PDTVREDW.PMT
-- PMT_T_PAYMENT_ALLOC_DAILY       >>>>> PDTVREDW.AR_INV_PMT
-----------------------------------------------------------
--SELECT ANALYZE_STATISTICS ('${DB_COMMON}.BILL_T_INVOICE' ,'INV_ACCT_ID,INV_ID,BILL_MNTH,INV_DUE_DATE,INV_AMT');
DROP TABLE IF EXISTS ${DB_STAGE}.INDV_PAY_HST;
CREATE TABLE  ${DB_STAGE}.INDV_PAY_HST AS (
    SELECT   INAI.ACCT_ID
            ,INAI.SBSCRPN_ID
            ,BLST.INV_ID AS BILL_STMT_ID
            ,SUBSTRING(CAST(BLST.BILL_MNTH AS VARCHAR(10)),1,4)::INT AS BILL_YR_NUM
            ,SUBSTRING(CAST(BLST.BILL_MNTH AS VARCHAR(10)),5,2)::INT AS BILL_MNTH_NUM
            ,TO_DATE(BLST.BILL_MNTH||'01','YYYYMMDD') AS BILL_YMD
            --,CAST(TRIM((((BLST.BILL_YR_NUM::INT*100+BLST.BILL_MNTH_NUM::INT)*100)+1) || '') AS DATE ) AS BILL_YMD
            --,BLST.BILL_MNTH AS BILL_YMD
            ,8 - (((YEAR('${DATE_DATE}'::DATE)::INT - SUBSTRING(CAST(BLST.BILL_MNTH AS VARCHAR(10)),1,4)::INT ) * 12) + ((MONTH('${DATE_DATE}'::DATE))::INT - SUBSTRING(CAST(BLST.BILL_MNTH AS VARCHAR(10)),5,2)::INT)) AS MNTH
            --,8 - (  ( (EXTRACT(YEAR FROM DATE'${DATE_DATE}' ) - BLST.BILL_YR_NUM) * 12) + (EXTRACT(MONTH FROM DATE'${DATE_DATE}' ) - BLST.BILL_MNTH_NUM)) AS MNTH
            ,PMT_ALLC.ALLC_PMT_DATE
            ,BLST.INV_DUE_DATE AS INV_DUE_DT
            ,CASE WHEN TRIM(PMT_ALLC.PMT_FLAG) = 'F' -- 'F' CLOSE /* FULL PAYMENT*/
                 THEN CAST(PMT_ALLC.ALLC_PMT_DATE AS DATE) - CAST(BLST.INV_DUE_DATE AS DATE)
                 ELSE 9999
             END AS PAY_DAY_NUMB
            ,BLST.INV_AMT AS BILL_STMT_TTL_CHRG_AMT
            ,PMT.PMT_MTHD_TYPE_CD as PMT_METH_TYPE_NM
            ,PMT.PMT_MTHD_TYPE_DESC as PMT_METH_TYPE_DESC
            --,ROW_NUMBER() OVER(PARTITION BY INAI.ACCT_ID,BLST.BILL_MNTH
            --                              ORDER BY PMT_ALLC.ALLC_PMT_DATE DESC
            --                                      ,PMT_ALLC.PMT_FLAG
            --                                      ,PMT.PMT_AMT DESC
            --                                      ,PMT_ALLC.ALLC_PMT_AMT ) AS xRow
    FROM ${DB_STAGE}.INDV_ACCT_INFO INAI
    INNER JOIN ${DB_COMMON}.BILL_T_INVOICE AS BLST
        ON INAI.ACCT_ID = BLST.INV_ACCT_ID --PRIMARY_ACCT_ID
        AND BLST.BILL_MNTH BETWEEN TO_CHAR('${DATE_DATE}'::DATE - INTERVAL '8 MONTH','YYYYMM') AND TO_CHAR('${DATE_DATE}'::DATE - INTERVAL '1 MONTH','YYYYMM')
        AND BLST.INV_TYPE_CD = '0' -- 0=BILL_STMT, 1=NON_BILLG_STMT
        AND CASE
             WHEN DAY('${DATE_DATE}') = 4 THEN 1
             WHEN DAY('${DATE_DATE}') = 8 THEN 2
             WHEN DAY('${DATE_DATE}') = 12 THEN 3
             WHEN DAY('${DATE_DATE}') = 16 THEN 4
             WHEN DAY('${DATE_DATE}') = 20 THEN 5
             WHEN DAY('${DATE_DATE}') = 24 THEN 6
             WHEN DAY('${DATE_DATE}') = 28 THEN 7
            END = BLST.BILL_CYCL
    LEFT JOIN ${DB_AGG}.DAIL_PMT_ALLC PMT_ALLC
        ON BLST.INV_ID = PMT_ALLC.INV_ID
    LEFT JOIN ${DB_COMMON}.PMT_T_PAYMENT_POSPAID_DAILY PMT
        ON PMT_ALLC.PMT_ID = PMT.PMT_ID
        --AND PMT.BUSINESS_DATE = '${DATE_DATE}'
    --LEFT JOIN ${DB_BASE}.DEF_PMT_METH_TYPE AS PMT_METH_TYPE
    --    ON PMT.PMT_MTHD_TYPE_CD = PMT_METH_TYPE.PMT_METH_TYPE_CD
    WHERE PMT.PMT_CLASS_DESC = 'Postpaid Payment'
    AND CAST(PMT.PMT_DTTM AS DATE) <= DATE'${DATE_DATE}'
    AND DATE'${DATE_DATE}' > INAI.SWITCH_ON_DATE + INTERVAL '3 MONTH' --- AOU more than 3 months -- Q102715_Revise credit segment
    LIMIT 1 OVER(PARTITION BY INAI.ACCT_ID,BLST.BILL_MNTH
                                          ORDER BY PMT_ALLC.ALLC_PMT_DATE DESC
                                                  ,PMT_ALLC.PMT_FLAG
                                                  ,PMT.PMT_AMT DESC
                                                  ,PMT_ALLC.ALLC_PMT_AMT )
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;

---------------------------------------------------------------------
-- Find Payment History Information for Credit Segmentation
---------------------------------------------------------------------
-----------------------------------------------------------
-- 4 For Corporate see historical 9 Months
-----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.CORP_PAY_HST;
CREATE TABLE ${DB_STAGE}.CORP_PAY_HST as (
SELECT CPAI.ACCT_ID
      ,CPAI.SBSCRPN_ID
      ,BLST.INV_ID as BILL_STMT_ID
      ,SUBSTRING(CAST(BLST.BILL_MNTH AS VARCHAR(10)),1,4)::INT AS BILL_YR_NUM
      ,SUBSTRING(CAST(BLST.BILL_MNTH AS VARCHAR(10)),5,2)::INT AS BILL_MNTH_NUM
      ,TO_DATE(BLST.BILL_MNTH||'01','YYYYMMDD') AS BILL_YMD
      --,BLST.BILL_MNTH AS BILL_YMD /*DATA is 2020-03-01*/
      ,11 - (((YEAR('${DATE_DATE}'::DATE)::INT - SUBSTRING(CAST(BLST.BILL_MNTH AS VARCHAR(10)),1,4)::INT ) * 12) + ((MONTH('${DATE_DATE}'::DATE))::INT - SUBSTRING(CAST(BLST.BILL_MNTH AS VARCHAR(10)),5,2)::INT)) AS MNTH
      --CAST(11-(((EXTRACT(YEAR FROM DATE'${DATE_DATE}' ) - BLST.BILL_YR_NUM)*12) + (EXTRACT(MONTH FROM DATE'${DATE_DATE}' ) - BLST.BILL_MNTH_NUM)) AS CHAR(3)) AS MNTH
      ,PMT_ALLC.ALLC_PMT_DATE
      ,BLST.INV_DUE_DATE AS INV_DUE_DT
      ,CASE WHEN TRIM(PMT_ALLC.PMT_FLAG) = 'F'
            THEN CAST(PMT_ALLC.ALLC_PMT_DATE AS DATE) - CAST(BLST.INV_DUE_DATE AS DATE)
            ELSE 9999
       END AS PAY_DAY_NUMB
      ,BLST.INV_AMT AS BILL_STMT_TTL_CHRG_AMT
      ,PMT.PMT_MTHD_TYPE_CD as PMT_METH_TYPE_NM
      ,PMT.PMT_MTHD_TYPE_DESC as PMT_METH_TYPE_DESC
      --,ROW_NUMBER() OVER(PARTITION BY CPAI.ACCT_ID,BLST.BILL_MNTH
      --                        ORDER BY PMT_ALLC.ALLC_PMT_DATE DESC
      --                                ,PMT_ALLC.PMT_FLAG
      --                                ,PMT.PMT_AMT DESC
      --                                ,PMT_ALLC.ALLC_PMT_AMT ) AS xRow
FROM ${DB_STAGE}.CORP_ACCT_INFO CPAI
INNER JOIN ${DB_COMMON}.BILL_T_INVOICE AS BLST
    ON CPAI.ACCT_ID = BLST.INV_ACCT_ID --PRIMARY_ACCT_ID
    AND BLST.INV_TYPE_CD = '0' -- 0=BILL_STMT, 1=NON_BILLG_STMT
    AND TO_DATE(BLST.BILL_MNTH||'01','YYYYMMDD') BETWEEN ADD_MONTHS(DATE'${DATE_DATE}' ,-11) AND ADD_MONTHS(DATE'${DATE_DATE}',-1)
    AND CASE WHEN DAY('${DATE_DATE}') = 4 THEN 1
         WHEN DAY('${DATE_DATE}') = 8 THEN 2
         WHEN DAY('${DATE_DATE}') = 12 THEN 3
         WHEN DAY('${DATE_DATE}') = 16 THEN 4
         WHEN DAY('${DATE_DATE}') = 20 THEN 5
         WHEN DAY('${DATE_DATE}') = 24 THEN 6
         WHEN DAY('${DATE_DATE}') = 28 THEN 7
        END = BLST.BILL_CYCL
LEFT JOIN ${DB_AGG}.DAIL_PMT_ALLC PMT_ALLC
    ON BLST.INV_ID = PMT_ALLC.INV_ID
LEFT JOIN ${DB_COMMON}.PMT_T_PAYMENT_POSPAID_DAILY PMT
    ON PMT_ALLC.PMT_ID = PMT.PMT_ID
    --AND PMT.BUSINESS_DATE = '${DATE_DATE}'
--LEFT JOIN ${DB_BASE}.DEF_PMT_METH_TYPE AS PMT_METH_TYPE
--    ON PMT.PMT_MTHD_TYPE_CD = PMT_METH_TYPE.PMT_METH_TYPE_CD
WHERE PMT.PMT_CLASS_DESC = 'Postpaid Payment'
AND CAST(PMT.PMT_DTTM AS DATE) <= DATE'${DATE_DATE}'
AND DATE'${DATE_DATE}' > CPAI.SWITCH_ON_DATE + INTERVAL '6 MONTH' --- AOU more than 6 months    -- Q102715_Revise credit segment
LIMIT 1 OVER(PARTITION BY CPAI.ACCT_ID,BLST.BILL_MNTH
                              ORDER BY PMT_ALLC.ALLC_PMT_DATE DESC
                                      ,PMT_ALLC.PMT_FLAG
                                      ,PMT.PMT_AMT DESC
                                      ,PMT_ALLC.ALLC_PMT_AMT )
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;

-----------------------------------------------------------
-- 5 Find Total payment history for individual customer
-----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.TTL_INDV_PAY_HST;
CREATE TABLE ${DB_STAGE}.TTL_INDV_PAY_HST AS (
    SELECT INPH.ACCT_ID
          ,INPH.SBSCRPN_ID
          ,SUM(CCST.PCT) AS TTL_PAY_HIST_SCORE
    FROM ${DB_STAGE}.INDV_PAY_HST AS INPH
    INNER JOIN ${DB_BASE}.DWR_DEF_CMAX_CREDIT_SEGMENT_HIST AS CCST
        ON CCST.MNTH = INPH.MNTH
        AND INPH.PAY_DAY_NUMB BETWEEN CCST.MIN_DUE_DT AND CCST.MAX_DUE_DT
		AND DATE'${DATE_DATE}' BETWEEN CCST.RCRD_STRT_DT AND CCST.RCRD_END_DT
    WHERE CCST.CUST_TYPE = 'Individual'
    --AND CAST(CCST.EXP_DT AS DATE) = DATE'9999-12-31'
    --AND CAST(CCST.END_DATE AS DATE) = DATE'9999-12-31'
	AND DATE'${DATE_DATE}' BETWEEN CAST(CCST.EFFCTV_DT AS DATE) AND CAST(CCST.EXP_DT AS DATE)
    GROUP BY 1,2
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;

-----------------------------------------------------------
-- 6 Find Total payment history for Corporate customer
-----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.TTL_CORP_PAY_HST;
CREATE TABLE ${DB_STAGE}.TTL_CORP_PAY_HST AS (
    SELECT CPPH.ACCT_ID
          ,CPPH.SBSCRPN_ID
          ,SUM(CCST.PCT) AS TTL_PAY_HIST_SCORE
    FROM ${DB_STAGE}.CORP_PAY_HST AS CPPH
    INNER JOIN ${DB_BASE}.DWR_DEF_CMAX_CREDIT_SEGMENT_HIST AS CCST
        ON CCST.MNTH = CPPH.MNTH
        AND CPPH.PAY_DAY_NUMB BETWEEN MIN_DUE_DT AND MAX_DUE_DT
		AND DATE'${DATE_DATE}' BETWEEN CCST.RCRD_STRT_DT AND CCST.RCRD_END_DT
    WHERE CCST.CUST_TYPE = 'Corporate'
    --AND CAST(CCST.EXP_DT AS DATE) = DATE'9999-12-31'
    --AND CAST(CCST.END_DATE AS DATE) = DATE'9999-12-31'
	AND DATE'${DATE_DATE}' BETWEEN CAST(CCST.EFFCTV_DT AS DATE) AND CAST(CCST.EXP_DT AS DATE)
    GROUP BY 1,2
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;

-----------------------------------------------------------
-- 7 Find Payment Method Information for Individual
-----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.INDV_PMT_METH;
CREATE TABLE ${DB_STAGE}.INDV_PMT_METH AS (
    SELECT INPH.ACCT_ID
          ,INPH.SBSCRPN_ID
          ,CPTMD.SCORE AS PMT_METH_SCORE
          ,ROW_NUMBER() OVER(PARTITION BY ACCT_ID ,INPH.SBSCRPN_ID ORDER BY BILL_YR_NUM DESC ,INPH.BILL_MNTH_NUM DESC ) as xRow
    FROM ${DB_STAGE}.INDV_PAY_HST AS INPH
    INNER JOIN ${DB_BASE}.DWR_DEF_CMAX_PAYMENT_METHOD_HIST AS CPTMD
        ON INPH.PMT_METH_TYPE_DESC LIKE CPTMD.PMT_METH
		--AND CAST(CPTMD.EXP_DT AS DATE) = DATE'9999-12-31'
		AND DATE'${DATE_DATE}' BETWEEN CAST(CPTMD.EFFCTV_DT AS DATE) AND CAST(CPTMD.EXP_DT AS DATE)
		AND DATE'${DATE_DATE}' BETWEEN CPTMD.RCRD_STRT_DT AND CPTMD.RCRD_END_DT
    LIMIT 1 OVER(PARTITION BY ACCT_ID ,INPH.SBSCRPN_ID ORDER BY BILL_YR_NUM DESC ,INPH.BILL_MNTH_NUM DESC )
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;

-----------------------------------------------------------
-- 8 Find Payment Method Information for Corporate
-----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.CORP_PMT_METH;
CREATE TABLE ${DB_STAGE}.CORP_PMT_METH AS (
    SELECT CPH.ACCT_ID
      ,CPH.SBSCRPN_ID
      ,CPTMD.SCORE AS PMT_METH_SCORE
      ,ROW_NUMBER() OVER(PARTITION BY ACCT_ID ,CPH.SBSCRPN_ID ORDER BY BILL_YR_NUM DESC ,BILL_MNTH_NUM DESC ) as xRow
    FROM ${DB_STAGE}.CORP_PAY_HST AS CPH
    INNER JOIN ${DB_BASE}.DWR_DEF_CMAX_PAYMENT_METHOD_HIST AS CPTMD
        ON CPH.PMT_METH_TYPE_DESC LIKE CPTMD.PMT_METH
		--AND CAST(CPTMD.EXP_DT AS DATE) = DATE'9999-12-31'
		AND DATE'${DATE_DATE}' BETWEEN CAST(CPTMD.EFFCTV_DT AS DATE) AND CAST(CPTMD.EXP_DT AS DATE)
		AND DATE'${DATE_DATE}' BETWEEN CPTMD.RCRD_STRT_DT AND CPTMD.RCRD_END_DT
    LIMIT 1 OVER(PARTITION BY ACCT_ID ,CPH.SBSCRPN_ID ORDER BY BILL_YR_NUM DESC ,BILL_MNTH_NUM DESC )
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;


-----------------------------------------------------------
-- 9 Find AGE OF USAGE Information for Individual
-----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.INDV_AOU_SCORE;
CREATE TABLE ${DB_STAGE}.INDV_AOU_SCORE AS (
    SELECT INAI.ACCT_ID
          ,INAI.SBSCRPN_ID
          ,CAOU.SCORE AS AOU_SCORE
    FROM ${DB_STAGE}.INDV_ACCT_INFO AS INAI
    INNER JOIN ${DB_BASE}.DWR_DEF_CMAX_AOU_HIST AS CAOU
        ON INAI.AOU BETWEEN CAOU.MIN_AOU_MNTH AND CAOU.MAX_AOU_MNTH 
		AND DATE'${DATE_DATE}' BETWEEN CAOU.RCRD_STRT_DT AND CAOU.RCRD_END_DT
    WHERE CAOU.CUST_TYPE = 'Individual'
    --AND CAST(EXP_DT AS DATE) = DATE'9999-12-31'
	AND DATE'${DATE_DATE}' BETWEEN CAST(CAOU.EFFCTV_DT AS DATE) AND CAST(CAOU.EXP_DT AS DATE)
    AND DATE'${DATE_DATE}' > INAI.SWITCH_ON_DATE + INTERVAL '3 MONTH'  --- AOU more than 3 months -- Q102715_Revise credit segment
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;

-----------------------------------------------------------
-- 10 Find AGE OF USAGE Information for Corporate
-----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.CORP_AOU_SCORE;
CREATE TABLE ${DB_STAGE}.CORP_AOU_SCORE as (
    SELECT CPAI.ACCT_ID
          ,CPAI.SBSCRPN_ID
          ,CAOU.SCORE AS AOU_SCORE
    FROM ${DB_STAGE}.CORP_ACCT_INFO AS CPAI
    INNER JOIN ${DB_BASE}.DWR_DEF_CMAX_AOU_HIST AS CAOU
        ON CPAI.AOU BETWEEN CAOU.MIN_AOU_MNTH AND CAOU.MAX_AOU_MNTH 
		AND DATE'${DATE_DATE}' BETWEEN CAOU.RCRD_STRT_DT AND CAOU.RCRD_END_DT
    WHERE CAOU.CUST_TYPE = 'Corporate'
    --AND CAST(CAOU.EXP_DT AS DATE) = DATE'9999-12-31'
	AND DATE'${DATE_DATE}' BETWEEN CAST(CAOU.EFFCTV_DT AS DATE) AND CAST(CAOU.EXP_DT AS DATE)
    AND DATE'${DATE_DATE}' > CPAI.SWITCH_ON_DATE + INTERVAL '6 MONTH' --- AOU more than 6 months -- Q102715_Revise credit segment
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;


-----------------------------------------------------------
-- 11 Find DUNNING GROUP Information for Individual
-----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.INDV_DUNNING_GRP;
CREATE TABLE ${DB_STAGE}.INDV_DUNNING_GRP AS(
    SELECT INAI.ACCT_ID
          ,INAI.SBSCRPN_ID
          ,CDGP.SCORE AS DUNNING_GRP_SCORE
    FROM ${DB_STAGE}.INDV_ACCT_INFO AS INAI
    INNER JOIN ${DB_BASE}.DWR_DEF_CMAX_DUNNING_GROUP_HIST AS CDGP
        ON INAI.ARRRS_PLAN_CD = CDGP.DUNNING_GRP
		AND DATE'${DATE_DATE}' BETWEEN CDGP.RCRD_STRT_DT AND CDGP.RCRD_END_DT
    WHERE CDGP.CUST_TYPE = 'Individual'
    --AND CAST(CDGP.EXP_DT AS DATE) = DATE'9999-12-31'
	AND DATE'${DATE_DATE}' BETWEEN CAST(CDGP.EFFCTV_DT AS DATE) AND CAST(CDGP.EXP_DT AS DATE)
    AND DATE'${DATE_DATE}' > INAI.SWITCH_ON_DATE + INTERVAL '3 MONTH' --- AOU more than 3 months -- Q102715_Revise credit segment
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;


-----------------------------------------------------------
-- 12 Find DUNNING GROUP Information for Corporate
-----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.CORP_DUNNING_GRP;
CREATE TABLE ${DB_STAGE}.CORP_DUNNING_GRP AS(
    SELECT CPAI.ACCT_ID
          ,CPAI.SBSCRPN_ID
          ,CDGP.SCORE AS DUNNING_GRP_SCORE
    FROM ${DB_STAGE}.CORP_ACCT_INFO AS CPAI
    INNER JOIN ${DB_BASE}.DWR_DEF_CMAX_DUNNING_GROUP_HIST AS CDGP
        ON CPAI.ARRRS_PLAN_CD = CDGP.DUNNING_GRP
		AND DATE'${DATE_DATE}' BETWEEN CDGP.RCRD_STRT_DT AND CDGP.RCRD_END_DT
    WHERE CDGP.CUST_TYPE = 'Corporate'
    --AND CAST(CDGP.EXP_DT AS DATE) = DATE'9999-12-31'
	AND DATE'${DATE_DATE}' BETWEEN CAST(CDGP.EFFCTV_DT AS DATE) AND CAST(CDGP.EXP_DT AS DATE)
    AND DATE'${DATE_DATE}' > CPAI.SWITCH_ON_DATE + INTERVAL '6 MONTH' --- AOU more than 6 months -- Q102715_Revise credit segment
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;

-----------------------------------------------------------
-- 13 Find Blacklist Information for ALL
-----------------------------------------------------------

DROP TABLE IF EXISTS ${DB_STAGE}.BLCS_STTS;
CREATE TABLE ${DB_STAGE}.BLCS_STTS AS (
   SELECT DISTINCT CUST_NUMB AS ACCT_ID ,'BLACKLIST AR' AS EVENT_STAT_RSN_NM
   FROM (
       SELECT CUST_NUMB,UBKL_DTTM
       FROM ${DB_ODS}.DWO_CCB_CS_BLCS
       WHERE FILE_DATE = '${DATE_DATE}'
       AND '${DATE_DATE}'::DATE = CAST(BLLS_DTTM AS DATE)
       LIMIT 1 OVER (PARTITION BY CUST_NUMB ORDER BY BLLS_DTTM DESC)
   )X WHERE UBKL_DTTM IS NULL
)SEGMENTED BY HASH(ACCT_ID) ALL NODES;

-----------------------------------------------------------
-- 14 Find Blacklist Information for Individual
-----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.INDV_BLCS_SCORE;
CREATE TABLE ${DB_STAGE}.INDV_BLCS_SCORE AS (
    SELECT INAI.ACCT_ID
          ,INAI.SBSCRPN_ID
          ,BLAR.SCORE AS BLK_LST_SCORE
    FROM ${DB_STAGE}.INDV_ACCT_INFO AS INAI
    INNER JOIN ${DB_STAGE}.BLCS_STTS AS BLCS
        ON INAI.ACCT_ID = BLCS.ACCT_ID
    INNER JOIN ${DB_BASE}.DWR_DEF_CMAX_BLACKLIST_AR_HIST AS BLAR
        ON BLAR.BLACKLIST_AR = BLCS.EVENT_STAT_RSN_NM
		AND DATE'${DATE_DATE}' BETWEEN BLAR.RCRD_STRT_DT AND BLAR.RCRD_END_DT
		--AND CAST(BLAR.EXP_DT AS DATE) = DATE'9999-12-31'
		AND DATE'${DATE_DATE}' BETWEEN CAST(BLAR.EFFCTV_DT AS DATE) AND CAST(BLAR.EXP_DT AS DATE)
    WHERE DATE'${DATE_DATE}' > INAI.SWITCH_ON_DATE + INTERVAL '3 MONTH' --- AOU more than 3 months -- Q102715_Revise credit segment
)SEGMENTED BY HASH(ACCT_ID) ALL NODES;


-----------------------------------------------------------
-- 15 Find Blacklist Information for Corperate
-----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.CORP_BLCS_SCORE;
CREATE TABLE ${DB_STAGE}.CORP_BLCS_SCORE AS (
    SELECT CPAI.ACCT_ID
          ,CPAI.SBSCRPN_ID
          ,BLAR.SCORE AS BLK_LST_SCORE
    FROM ${DB_STAGE}.CORP_ACCT_INFO AS CPAI
    INNER JOIN ${DB_STAGE}.BLCS_STTS AS BLCS
        ON CPAI.ACCT_ID = BLCS.ACCT_ID
    INNER JOIN ${DB_BASE}.DWR_DEF_CMAX_BLACKLIST_AR_HIST AS BLAR
        ON BLAR.BLACKLIST_AR = BLCS.EVENT_STAT_RSN_NM
		AND DATE'${DATE_DATE}' BETWEEN BLAR.RCRD_STRT_DT AND BLAR.RCRD_END_DT
		--AND CAST(BLAR.EXP_DT AS DATE) = DATE'9999-12-31'
		AND DATE'${DATE_DATE}' BETWEEN CAST(BLAR.EFFCTV_DT AS DATE) AND CAST(BLAR.EXP_DT AS DATE)
    WHERE DATE'${DATE_DATE}' > CPAI.SWITCH_ON_DATE + INTERVAL '6 MONTH' --- AOU more than 6 months -- Q102715_Revise credit segment
)SEGMENTED BY HASH(ACCT_ID) ALL NODES;


-----------------------------------------------------------
-- 16 Find Total Credit Score for Individual
-----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.TTL_INDV_CRDT_SCORE;
CREATE TABLE ${DB_STAGE}.TTL_INDV_CRDT_SCORE AS (
    SELECT INDV_INFO.SBSCRPN_ID
          ,INDV_INFO.ACCT_ID
          ,ZEROIFNULL(TTL_INPAY.TTL_PAY_HIST_SCORE) +
           ZEROIFNULL(INDV_AS.AOU_SCORE) +
           ZEROIFNULL(INDV_PM.PMT_METH_SCORE) +
           COALESCE(INDV_DG.DUNNING_GRP_SCORE,-100) +
           ZEROIFNULL(INDV_BS.BLK_LST_SCORE) AS CRDT_SCORE
    FROM ${DB_STAGE}.INDV_ACCT_INFO AS INDV_INFO
    LEFT JOIN ${DB_STAGE}.TTL_INDV_PAY_HST AS TTL_INPAY
        ON INDV_INFO.SBSCRPN_ID = TTL_INPAY.SBSCRPN_ID
        AND INDV_INFO.ACCT_ID = TTL_INPAY.ACCT_ID
    LEFT JOIN ${DB_STAGE}.INDV_AOU_SCORE AS INDV_AS
        ON INDV_INFO.SBSCRPN_ID = INDV_AS.SBSCRPN_ID
        AND INDV_INFO.ACCT_ID = INDV_AS.ACCT_ID
    LEFT JOIN ${DB_STAGE}.INDV_DUNNING_GRP AS INDV_DG
        ON INDV_INFO.SBSCRPN_ID = INDV_DG.SBSCRPN_ID
        AND INDV_INFO.ACCT_ID = INDV_DG.ACCT_ID
    LEFT JOIN ${DB_STAGE}.INDV_BLCS_SCORE AS INDV_BS
        ON INDV_INFO.SBSCRPN_ID = INDV_BS.SBSCRPN_ID
        AND INDV_INFO.ACCT_ID = INDV_BS.ACCT_ID
    LEFT JOIN ${DB_STAGE}.INDV_PMT_METH AS INDV_PM
        ON INDV_INFO.SBSCRPN_ID = INDV_PM.SBSCRPN_ID
        AND INDV_INFO.ACCT_ID = INDV_PM.ACCT_ID
    WHERE DATE'${DATE_DATE}' > INDV_INFO.SWITCH_ON_DATE + INTERVAL '3 MONTH' --- AOU more than 3 months -- Q102715_Revise credit segment
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;

-----------------------------------------------------------
-- 17 Find Total Credit Score for Customer
-----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.TTL_CORP_CRDT_SCORE;
CREATE TABLE ${DB_STAGE}.TTL_CORP_CRDT_SCORE AS (
    SELECT CRP_INFO.SBSCRPN_ID
          ,CRP_INFO.ACCT_ID
          ,ZEROIFNULL(TTL_COPAY.TTL_PAY_HIST_SCORE) +
           ZEROIFNULL(CORP_AS.AOU_SCORE) +
           ZEROIFNULL(CORP_PM.PMT_METH_SCORE) +
           COALESCE(CORP_DG.DUNNING_GRP_SCORE, -120) +
           ZEROIFNULL(CORP_BS.BLK_LST_SCORE) AS CRDT_SCORE
    FROM ${DB_STAGE}.CORP_ACCT_INFO AS CRP_INFO
    LEFT JOIN ${DB_STAGE}.TTL_CORP_PAY_HST AS TTL_COPAY
        ON CRP_INFO.SBSCRPN_ID = TTL_COPAY.SBSCRPN_ID
        AND CRP_INFO.ACCT_ID = TTL_COPAY.ACCT_ID
    LEFT JOIN ${DB_STAGE}.CORP_AOU_SCORE AS CORP_AS
        ON CRP_INFO.SBSCRPN_ID = CORP_AS.SBSCRPN_ID
        AND CRP_INFO.ACCT_ID = CORP_AS.ACCT_ID
    LEFT JOIN ${DB_STAGE}.CORP_DUNNING_GRP AS CORP_DG
        ON CRP_INFO.SBSCRPN_ID = CORP_DG.SBSCRPN_ID
        AND CRP_INFO.ACCT_ID = CORP_DG.ACCT_ID
    LEFT JOIN ${DB_STAGE}.CORP_BLCS_SCORE AS CORP_BS
        ON CRP_INFO.SBSCRPN_ID = CORP_BS.SBSCRPN_ID
        AND CRP_INFO.ACCT_ID = CORP_BS.ACCT_ID
    LEFT JOIN ${DB_STAGE}.CORP_PMT_METH AS CORP_PM
        ON CRP_INFO.SBSCRPN_ID = CORP_PM.SBSCRPN_ID
        AND CRP_INFO.ACCT_ID = CORP_PM.ACCT_ID
    WHERE DATE'${DATE_DATE}' > CRP_INFO.SWITCH_ON_DATE + INTERVAL '6 MONTH' --- AOU more than 6 months -- Q102715_Revise credit segment
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;

---------------------------------------------------------------------
-- Find Fraud Information & Calculate Credit Score
---------------------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.VOL_OB_CBS_CR_LMT_CTRL;
CREATE TABLE ${DB_STAGE}.VOL_OB_CBS_CR_LMT_CTRL AS (
    SELECT INAI.ACCT_ID
          ,INAI.SBSCRPN_ID
          ,INAI.AOU
          ,INAI.ACCT_CLASS_CD
          ,INAI.ACCT_CLASS_NM
          ,INAI.COMP_CD
          ,CAST('Credit Segment' AS VARCHAR(25)) AS CR_TYPE
          ,CAST(CASE 
					WHEN SEGMEN_GREEN_FLAG = 'Y' THEN 'Green'
					WHEN /* (SSR.SBSCRPN_STAT_RSN_SRC_CD IS NOT NULL) OR */ (INAI.CI_CRDT_SCORE = 1 AND INAI.DTAC_RWRD_BLUE = 0 AND UPPER(INAI.ARRRS_PLAN_CD) NOT IN ('Silver', 'Premium Value') )
                     THEN 'Red'
                     ELSE
                         CASE WHEN DATE'${DATE_DATE}' > INAI.SWITCH_ON_DATE + INTERVAL '3 MONTH'
                              THEN --- AOU more than 3 months
                                  CASE WHEN TICS.CRDT_SCORE > 50 THEN 'Green'
                                       WHEN TICS.CRDT_SCORE > 36 AND TICS.CRDT_SCORE <= 50 THEN 'Blue'
                                       WHEN TICS.CRDT_SCORE > 15 AND TICS.CRDT_SCORE <= 36 THEN 'Yellow'
                                       WHEN TICS.CRDT_SCORE >= 0 AND TICS.CRDT_SCORE <= 15 THEN 'Red'
                                       WHEN TICS.CRDT_SCORE < 0 THEN 'Other'
                                  END
                              ELSE 'No Color'
                         END
                END
           AS VARCHAR(10)) AS CR_SEG -- Q102715_Revise credit segment
          ,CAST(0 AS INT) AS CMAX_AMT
          ,CAST('' AS VARCHAR(255)) AS NEW_DUNN_GRP
          ,INAI.SCORE
    FROM ${DB_STAGE}.INDV_ACCT_INFO AS INAI
    LEFT JOIN ${DB_STAGE}.TTL_INDV_CRDT_SCORE AS TICS -- Q102715_Revise credit segment
        ON INAI.SBSCRPN_ID  = TICS.SBSCRPN_ID
        AND INAI.ACCT_ID    = TICS.ACCT_ID
    WHERE 1<>1 /*Just create table*/
    /*THIS CASE IS NOT EXIST ON EDW, THNE NOT TRANSFER LOGIC TO AEP*/
    -- IGNORE LOGIC -- LEFT JOIN PDTVREDW.SBSCRPN_STAT_HIST_RSN AS SSHR
    -- IGNORE LOGIC --     ON INAI.SBSCRPN_ID = SSHR.SBSCRPN_ID
    -- IGNORE LOGIC --     AND DATE'${DATE_DATE}' BETWEEN CAST(SSHR.REC_START_DT AS DATE) AND CAST(SSHR.REC_END_DT AS DATE)
    -- IGNORE LOGIC -- LEFT JOIN PDTVREDW.SBSCRPN_STAT_RSN AS SSR
    -- IGNORE LOGIC --     ON SSHR.SBSCRPN_STAT_RSN_CD = SSR.SBSCRPN_STAT_RSN_CD
    -- IGNORE LOGIC --     AND SSR.SBSCRPN_STAT_RSN_SRC_CD IN ('2435', '2436', '2437', '2401', '2403', '2405', '2433', '2434')
    /*END*/
    --WHERE CR_SEG <> 'No Color' -- Q102715_Revise credit segment
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;

--DROP TABLE IF EXISTS ${DB_STAGE}.VOL_OB_CBS_CR_LMT_CTRL;
--CREATE TABLE ${DB_STAGE}.VOL_OB_CBS_CR_LMT_CTRL AS (
--    SELECT *
--    FROM ${DB_STAGE}.VOL_OB_CBS_CR_LMT_CTRL_01
--    WHERE CR_SEG <> 'No Color' AND 1 <> 1
--)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;



-----------------------------------------------------------
-- 18 Fraud & Calculate Credit Score for Individual
-----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.VOL_OB_CBS_CR_LMT_CTRL_02;
CREATE TABLE ${DB_STAGE}.VOL_OB_CBS_CR_LMT_CTRL_02 AS (
    SELECT INAI.ACCT_ID
           ,INAI.SBSCRPN_ID
           ,INAI.AOU
           ,INAI.ACCT_CLASS_CD
           ,INAI.ACCT_CLASS_NM
           ,INAI.COMP_CD
           ,CAST('Credit Segment' AS VARCHAR(25)) AS CR_TYPE
           ,CAST(CASE 
					WHEN SEGMEN_GREEN_FLAG = 'Y' THEN 'Green'
					WHEN /*(SSR.SBSCRPN_STAT_RSN_SRC_CD IS NOT NULL) OR */(INAI.CI_CRDT_SCORE = 1 AND INAI.DTAC_RWRD_BLUE = 0 AND UPPER(INAI.ARRRS_PLAN_CD) NOT IN ('SILVER', 'PREMIUM VALUE') )
                      THEN 'Red'
                      ELSE
                          CASE WHEN DATE'${DATE_DATE}' > ADD_MONTHS(SWITCH_ON_DATE,3)
                               THEN --- AOU more than 3 months
                                   CASE WHEN TICS.CRDT_SCORE > 50 THEN 'Green'
                                        WHEN TICS.CRDT_SCORE > 36 AND TICS.CRDT_SCORE <= 50 THEN 'Blue'
                                        WHEN TICS.CRDT_SCORE > 15 AND TICS.CRDT_SCORE <= 36 THEN 'Yellow'
                                        WHEN TICS.CRDT_SCORE >= 0 AND TICS.CRDT_SCORE <= 15 THEN 'Red'
                                        WHEN TICS.CRDT_SCORE < 0 THEN 'Other'
                                   END
                               ELSE 'No Color'
                          END
                 END
            AS VARCHAR(10)) AS CR_SEG -- Q102715_Revise credit segment
           ,INAI.SCORE
    FROM ${DB_STAGE}.INDV_ACCT_INFO AS INAI
    LEFT JOIN ${DB_STAGE}.TTL_INDV_CRDT_SCORE AS TICS -- Q102715_Revise credit segment
        ON INAI.SBSCRPN_ID = TICS.SBSCRPN_ID
        AND INAI.ACCT_ID = TICS.ACCT_ID
)SEGMENTED BY HASH(ACCT_ID,SBSCRPN_ID) ALL NODES;

INSERT INTO ${DB_STAGE}.VOL_OB_CBS_CR_LMT_CTRL (
        ACCT_ID
       ,SBSCRPN_ID
       ,AOU
       ,ACCT_CLASS_CD
       ,ACCT_CLASS_NM
       ,COMP_CD
       ,CR_TYPE
       ,CR_SEG
       ,SCORE
) SELECT ACCT_ID
       ,SBSCRPN_ID
       ,AOU
       ,ACCT_CLASS_CD
       ,ACCT_CLASS_NM
       ,COMP_CD
       ,CR_TYPE
       ,CR_SEG
       ,SCORE
FROM ${DB_STAGE}.VOL_OB_CBS_CR_LMT_CTRL_02
WHERE CR_SEG <> 'No Color' -- Q102715_Revise credit segment
;

-----------------------------------------------------------
-- 19 Fraud & Calculate Credit Score for Corporate
-----------------------------------------------------------

DROP TABLE IF EXISTS ${DB_STAGE}.VOL_OB_CBS_CR_LMT_CTRL_03;
CREATE TABLE ${DB_STAGE}.VOL_OB_CBS_CR_LMT_CTRL_03 AS (
    SELECT CPAI.ACCT_ID
           ,CPAI.SBSCRPN_ID
           ,CPAI.AOU
           ,CPAI.ACCT_CLASS_CD
           ,CPAI.ACCT_CLASS_NM
           ,CPAI.COMP_CD
           ,'Credit Segment' AS CR_TYPE
           ,CASE 
				WHEN SEGMEN_GREEN_FLAG = 'Y' THEN 'Green'
				WHEN /*SSR.SBSCRPN_STAT_RSN_SRC_CD*/NULL IS NOT NULL THEN 'Red'
                 ELSE
                     CASE WHEN DATE'${DATE_DATE}' > ADD_MONTHS(CPAI.SWITCH_ON_DATE,6) THEN --- AOU more than 6 months
                              CASE WHEN TCCS.CRDT_SCORE > 50 THEN 'Green'
                                   WHEN TCCS.CRDT_SCORE > 36 AND TCCS.CRDT_SCORE <= 50 THEN 'Blue'
                                   WHEN TCCS.CRDT_SCORE > 15 AND TCCS.CRDT_SCORE <= 36 THEN 'Yellow'
                                   WHEN TCCS.CRDT_SCORE >= 0  AND TCCS.CRDT_SCORE <= 15 THEN 'Red'
                                   WHEN TCCS.CRDT_SCORE < 0 THEN 'Other'
                              END
                          ELSE 'No Color'
                     END
            END AS CR_SEG -- Q102715_Revise credit segment
           ,CAST(NULL AS DECIMAL(12,9)) AS SCORE
    FROM ${DB_STAGE}.CORP_ACCT_INFO AS CPAI
    LEFT JOIN ${DB_STAGE}.TTL_CORP_CRDT_SCORE AS TCCS
        ON CPAI.SBSCRPN_ID = TCCS.SBSCRPN_ID
        AND CPAI.ACCT_ID = TCCS.ACCT_ID
)SEGMENTED BY HASH(ACCT_ID,SBSCRPN_ID) ALL NODES;

INSERT INTO ${DB_STAGE}.VOL_OB_CBS_CR_LMT_CTRL (
        ACCT_ID
       ,SBSCRPN_ID
       ,AOU
       ,ACCT_CLASS_CD
       ,ACCT_CLASS_NM
       ,COMP_CD
       ,CR_TYPE
       ,CR_SEG
       ,SCORE)
SELECT ACCT_ID
       ,SBSCRPN_ID
       ,AOU
       ,ACCT_CLASS_CD
       ,ACCT_CLASS_NM
       ,COMP_CD
       ,CR_TYPE
       ,CR_SEG
       ,SCORE
FROM ${DB_STAGE}.VOL_OB_CBS_CR_LMT_CTRL_03
WHERE CR_SEG <> 'No Color';
-------------------------------------------------------------------------------
--3.2 Credit Limit Max
-------------------------------------------------------------------------------
-----------------------------------------------------------
-- 20 For Individual Customer Profile DATA
-----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.INDV_CMAX_PAY_HIST;
CREATE TABLE ${DB_STAGE}.INDV_CMAX_PAY_HIST AS (
SELECT A.ACCT_ID
      ,A.SBSCRPN_ID
      ,SUM(A.INV_AMNT) AS INV_AMNT
      ,SUM(A.IR_USG_AMNT) AS IR_USG_AMNT
      ,SUM(A.NUMB_OF_AMNT) AS NUMB_OF_AMNT
FROM (
      SELECT IVPH.ACCT_ID
            ,IVPH.SBSCRPN_ID
            --,IVPH.BILL_YR_NUM
            --,IVPH.BILL_MNTH_NUM
            ,IVPH.BILL_YMD
            ,IVPH.BILL_STMT_TTL_CHRG_AMT AS INV_AMNT
            ,CASE WHEN IVPH.BILL_STMT_TTL_CHRG_AMT > 0 THEN 1 ELSE 0 END AS NUMB_OF_AMNT
            ,SUM(CASE WHEN UPPER(DCT.CALL_NATION) = 'ROAMING' THEN BSTC.CHRG_AMT ELSE 0 END) AS IR_USG_AMNT
       FROM ${DB_STAGE}.INDV_PAY_HST AS IVPH
       LEFT JOIN ${DB_COMMON}.BILL_A_BILL_CHARGE AS BSTC
            ON IVPH.BILL_STMT_ID = BSTC.INV_ID --HOST_INV_NUM
       LEFT JOIN ${DB_AGG}.DIM_CALL_TYPE AS DCT
            ON DCT.USG_SRVC_PROD_ID = BSTC.USG_SRVC_TYPE_CD /*or RATED_PROD_ID*/
            AND DCT.SRC_FLAG = 'U'
       WHERE BILL_YMD BETWEEN CAST('${DATE_DATE}' AS DATE) - INTERVAL '4 MONTH' AND CAST('${DATE_DATE}' AS DATE) - INTERVAL '1 MONTH'
       GROUP BY 1,2,3,4,5 ) AS A
GROUP BY 1,2
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;

-----------------------------------------------------------
-- 21 For Corporate Customer Profile DATA
-----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.CORP_CMAX_PAY_HIST;
CREATE TABLE ${DB_STAGE}.CORP_CMAX_PAY_HIST AS (
SELECT A.ACCT_ID
      ,A.SBSCRPN_ID
      ,SUM(A.INV_AMNT) AS INV_AMNT
      ,SUM(A.IR_USG_AMNT) AS IR_USG_AMNT
      ,SUM(A.NUMB_OF_AMNT) AS NUMB_OF_AMNT
FROM (
      SELECT CPPH.ACCT_ID
            ,CPPH.SBSCRPN_ID
            ,CPPH.BILL_YR_NUM
            ,CPPH.BILL_MNTH_NUM
            ,CPPH.BILL_YMD
            ,CPPH.BILL_STMT_TTL_CHRG_AMT AS INV_AMNT
            ,CASE WHEN CPPH.BILL_STMT_TTL_CHRG_AMT > 0 THEN 1 ELSE 0 END AS NUMB_OF_AMNT
            ,SUM(CASE WHEN UPPER(DCT.CALL_NATION) = 'ROAMING' THEN BSTC.CHRG_AMT ELSE 0 END) AS IR_USG_AMNT
      FROM ${DB_STAGE}.CORP_PAY_HST AS CPPH
      LEFT JOIN ${DB_COMMON}.BILL_A_BILL_CHARGE AS BSTC
          ON CPPH.BILL_STMT_ID = BSTC.INV_ID /*or HOST_INV_NUM*/
      LEFT JOIN ${DB_AGG}.DIM_CALL_TYPE AS DCT
          ON DCT.USG_SRVC_PROD_ID = BSTC.USG_SRVC_TYPE_CD /*or RATED_PROD_ID*/
          AND DCT.SRC_FLAG = 'U'
      WHERE TO_DATE(CAST(CPPH.BILL_YMD AS CHAR(7))||'-01' ,'YYYY-MM-DD')
            BETWEEN CAST('${DATE_DATE}' AS DATE) - INTERVAL '4 MONTH' AND CAST('${DATE_DATE}' AS DATE) - INTERVAL '1 MONTH'
      GROUP BY 1,2,3,4,5,6) AS A
GROUP BY 1,2
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;
-----------------------------------------------------------
-- 22 For individual Data Amount
-----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.INDV_CMAX_NEW_AMNT;
CREATE TABLE ${DB_STAGE}.INDV_CMAX_NEW_AMNT AS (
SELECT VOCCLC.ACCT_ID
      ,VOCCLC.SBSCRPN_ID
      ,VOCCLC.AOU
      ,VOCCLC.ACCT_CLASS_CD
      ,VOCCLC.ACCT_CLASS_NM
      ,VOCCLC.COMP_CD
      ,VOCCLC.CR_SEG
      ,'Credit Limit Max' AS CR_TYPE
      ,CASE WHEN ICPH.NUMB_OF_AMNT = 0 THEN 0
            ELSE ((ZEROIFNULL(ICPH.INV_AMNT) - ZEROIFNULL(ICPH.IR_USG_AMNT))/ICPH.NUMB_OF_AMNT)
       END AS NEW_AVG_INV_AMNT
FROM ${DB_STAGE}.VOL_OB_CBS_CR_LMT_CTRL AS VOCCLC
INNER JOIN ${DB_STAGE}.INDV_CMAX_PAY_HIST AS ICPH -- Q102715_Revise credit segment
    ON VOCCLC.ACCT_ID = ICPH.ACCT_ID
    AND VOCCLC.SBSCRPN_ID = ICPH.SBSCRPN_ID
    WHERE VOCCLC.ACCT_CLASS_CD = 'I'
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;

INSERT INTO ${DB_STAGE}.VOL_OB_CBS_CR_LMT_CTRL (
        ACCT_ID
       ,SBSCRPN_ID
       ,AOU
       ,ACCT_CLASS_CD
       ,ACCT_CLASS_NM
       ,COMP_CD
       ,CR_TYPE
       ,CMAX_AMT
)SELECT ICNA.ACCT_ID
       ,ICNA.SBSCRPN_ID
       ,ICNA.AOU
       ,ICNA.ACCT_CLASS_CD
       ,ICNA.ACCT_CLASS_NM
       ,ICNA.COMP_CD
       ,ICNA.CR_TYPE
       ,CEIL(((ICNA.NEW_AVG_INV_AMNT * CCTLT.MULTIPLIER)/100)) * 100 AS NEW_AVG_INV_AMNT
FROM ${DB_STAGE}.INDV_CMAX_NEW_AMNT AS ICNA
INNER JOIN ${DB_BASE}.DWR_DEF_CMAX_CREDIT_LIMIT_HIST AS CCTLT
    ON CCTLT.CR_TYPE = ICNA.CR_SEG
    AND ICNA.AOU BETWEEN CCTLT.MIN_AOU_MNTH AND CCTLT.MAX_AOU_MNTH
    AND ICNA.NEW_AVG_INV_AMNT  BETWEEN CCTLT.MIN_INV_AMT AND CCTLT.MAX_INV_MNT
	AND DATE'${DATE_DATE}' BETWEEN CCTLT.RCRD_STRT_DT AND CCTLT.RCRD_END_DT
	--AND CAST(CCTLT.EXP_DT AS DATE) = DATE'9999-12-31'
	AND DATE'${DATE_DATE}' BETWEEN CAST(CCTLT.EFFCTV_DT AS DATE) AND CAST(CCTLT.EXP_DT AS DATE)
WHERE CCTLT.CUST_TYPE = 'Individual'
;

-----------------------------------------------------------
-- 23 For Corperate Data Amount
-----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.CORP_CMAX_NEW_AMNT;
CREATE TABLE ${DB_STAGE}.CORP_CMAX_NEW_AMNT AS (
    SELECT VOCCLC.ACCT_ID
          ,VOCCLC.SBSCRPN_ID
          ,VOCCLC.AOU
          ,VOCCLC.ACCT_CLASS_CD
          ,VOCCLC.ACCT_CLASS_NM
          ,VOCCLC.COMP_CD
          ,VOCCLC.CR_SEG
          ,'Credit Limit Max' AS CR_TYPE
          ,CASE WHEN CCPH.NUMB_OF_AMNT = 0 THEN 0
                ELSE ((ZEROIFNULL(CCPH.INV_AMNT) - ZEROIFNULL(CCPH.IR_USG_AMNT))/CCPH.NUMB_OF_AMNT)
           END AS NEW_AVG_INV_AMNT
    FROM ${DB_STAGE}.VOL_OB_CBS_CR_LMT_CTRL AS VOCCLC
    INNER JOIN ${DB_STAGE}.CORP_CMAX_PAY_HIST AS CCPH -- Q102715_Revise credit segment
        ON VOCCLC.ACCT_ID = CCPH.ACCT_ID
        AND VOCCLC.SBSCRPN_ID = CCPH.SBSCRPN_ID
    WHERE VOCCLC.ACCT_CLASS_CD <> 'I'
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;

INSERT INTO ${DB_STAGE}.VOL_OB_CBS_CR_LMT_CTRL (
        ACCT_ID
       ,SBSCRPN_ID
       ,AOU
       ,ACCT_CLASS_CD
       ,ACCT_CLASS_NM
       ,COMP_CD
       ,CR_TYPE
       ,CMAX_AMT
)SELECT CCNA.ACCT_ID
       ,CCNA.SBSCRPN_ID
       ,CCNA.AOU
       ,CCNA.ACCT_CLASS_CD
       ,CCNA.ACCT_CLASS_NM
       ,CCNA.COMP_CD
       ,'Credit Limit Max' AS CR_TYPE
       ,CEIL(((CCNA.NEW_AVG_INV_AMNT * CCTLT.MULTIPLIER)/100)) * 100 AS NEW_AVG_INV_AMNT
FROM ${DB_STAGE}.CORP_CMAX_NEW_AMNT AS CCNA
INNER JOIN ${DB_BASE}.DWR_DEF_CMAX_CREDIT_LIMIT_HIST AS CCTLT
    ON CCNA.CR_SEG = CCTLT.CR_TYPE
    AND CCNA.AOU BETWEEN CCTLT.MIN_AOU_MNTH AND CCTLT.MAX_AOU_MNTH
    AND CCNA.NEW_AVG_INV_AMNT BETWEEN CCTLT.MIN_INV_AMT AND CCTLT.MAX_INV_MNT
	AND DATE'${DATE_DATE}' BETWEEN CCTLT.RCRD_STRT_DT AND CCTLT.RCRD_END_DT
	--AND CAST(CCTLT.EXP_DT AS DATE) = DATE'9999-12-31'
	AND DATE'${DATE_DATE}' BETWEEN CAST(CCTLT.EFFCTV_DT AS DATE) AND CAST(CCTLT.EXP_DT AS DATE)
    AND CCTLT.CUST_TYPE = 'Corporate' 
;

-------------------------------------------------------------------------------
--3.3 Dunning GROUP
-------------------------------------------------------------------------------
---------------------------------------------------------------------
-- Prepare Customer Profile
---------------------------------------------------------------------
-----------------------------------------------------------
-- 24 For Individual Customer Profile DATA
-----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.INDV_ACCT_INFO_DG_01;
CREATE TABLE ${DB_STAGE}.INDV_ACCT_INFO_DG_01 AS (
SELECT DISTINCT SAP.ACCT_ID
      ,SSP.SBSCRPN_ID
      ,'Individual' AS CUST_TYPE
      ,SAP.ACCT_CLASS_NM
      ,SAP.ACCT_CLASS_CD
      ,SAP.COMP_CD
      ,SAP.BILL_CYC AS BILL_CYC_ID
      ,CASE WHEN TRIM(SSP.SWON_RSN_TYPE_CD) = '45'
            THEN CAST(SSP.PREV_DTAC_SWON_DT AS DATE)
            ELSE CAST(SSP.SWON_DT AS DATE)
       END SWITCH_ON_DATE
      --,ROUND((DATE'${DATE_DATE}' - SWITCH_ON_DATE) / 30.00 ) AS AOU
   --,DPS.PKG_CD
   ,COALESCE(CTR_KG.CRITERIA_VALUE, CASE WHEN upper(DPS.PKG_NM) LIKE '%KNOX%' THEN DPS.PKG_CD END) AS PKG_CD
   ,COALESCE(SSP.PREV_DTAC_SWON_DT,SSP.SWON_DT)  AS xSWON
FROM ${DB_AGG}.SNP_ACCOUNT_POP SAP
INNER JOIN ${DB_AGG}.SNP_SBSCRPN_POP SSP
    ON SAP.ACCT_ID = SSP.ACCT_ID
INNER JOIN ${DB_BASE}.DWR_ACCT_DUNNING_GROUP_HIST AAPH
    ON SAP.ACCT_ID = AAPH.ACCT_ID 
    AND '${DATE_DATE}'::DATE  BETWEEN CAST(AAPH.RCRD_STRT_DT AS DATE) AND CAST(AAPH.RCRD_END_DT AS DATE)
--INNER JOIN ${DB_STAGE}.DC_ACCT_GRP_RELATION AS AAPH
--     ON SAP.ACCT_ID = AAPH.ACCT_ID
LEFT JOIN ${DB_AGG}.DIM_PKG_SPLMNTRY AS DPS
     ON SSP.SBSCRPN_ID = DPS.SBSCRPN_ID
     AND '${DATE_DATE} 23:59:59' BETWEEN DPS.PKG_START_DT AND DPS.PKG_END_DT
     --AND DPS.PKG_NM LIKE '%DV_KnoxGuard%'
LEFT JOIN ${DB_BASE}.DEF_MAST_CRITERIA AS CTR_KG
	ON DPS.PKG_CD = CTR_KG.CRITERIA_VALUE 
	AND CTR_KG.CRITERIA_GROUP = 'Dunning Group' 
	AND CTR_KG.CRITERIA_DESCRIPTION = 'Package KnoxGuard' 
LEFT JOIN ${DB_BASE}.DEF_MAST_CRITERIA AS CTR
	ON AAPH.DUNNING_GROUP_CODE = CTR.CRITERIA_VALUE 
	AND CTR.CRITERIA_GROUP = 'Dunning Group' 
	AND CTR.CRITERIA_DESCRIPTION = 'Exclusion List for Dunning'
WHERE SAP.DAY_ID = DATE'${DATE_DATE}'
AND SSP.DAY_ID = DATE'${DATE_DATE}'
AND SAP.ACCT_CLASS_CD = 'I' -- Individual
AND SSP.SBSCRPN_STAT_NM NOT IN ('Idle','Switch Off','Close')
--AND DATE'${DATE_DATE}'  BETWEEN CAST(AAPH.REC_START_DT AS DATE) AND CAST(AAPH.REC_END_DT AS DATE)
/*AND UPPER(TRIM(AAPH.DUNNING_GROUP_CODE)) NOT IN (
    'VIP - INDIVIDUAL'
    ,'GOLD'
    ,'SILVER'
    ,'PREMIUM VALUE'
    ,'SERVICE CANCELLATION '
    ,'VIP - BUSINESS'
    ,'DIAMOND'
    ,'STAFF'
    ,'SPECIAL SEGMENT'
    ,'INDIVIDUAL TRINET MIGRATION'
    ,'BUSINESS TRINET MIGRATION'
    ,'INDIVIDUAL_SPND30'
    ,'DEVICELOCK_SPND40'
    )
*/
AND CTR.CRITERIA_VALUE IS NULL
AND CASE WHEN DAY('${DATE_DATE}') = 4 THEN 1
         WHEN DAY('${DATE_DATE}') = 8  THEN 2
         WHEN DAY('${DATE_DATE}') = 12 THEN 3
         WHEN DAY('${DATE_DATE}') = 16 THEN 4
         WHEN DAY('${DATE_DATE}') = 20 THEN 5
         WHEN DAY('${DATE_DATE}') = 24 THEN 6
         WHEN DAY('${DATE_DATE}') = 28 THEN 7
    END = SAP.BILL_CYC
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;

DROP TABLE IF EXISTS ${DB_STAGE}.INDV_ACCT_INFO_DG;
CREATE TABLE ${DB_STAGE}.INDV_ACCT_INFO_DG AS (
    SELECT*
        ,ROUND((DATE'${DATE_DATE}' - SWITCH_ON_DATE) / 30.00 ) AS AOU
        --,ROW_NUMBER() OVER(PARTITION BY ACCT_ID ORDER BY xSWON ) as xRow
    FROM ${DB_STAGE}.INDV_ACCT_INFO_DG_01
    LIMIT 1 OVER(PARTITION BY ACCT_ID ORDER BY xSWON, PKG_CD)
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;


-----------------------------------------------------------
-- 25 For Corporate, SME Customer Profile DATA
-----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.CORP_ACCT_INFO_DG_01;
CREATE TABLE ${DB_STAGE}.CORP_ACCT_INFO_DG_01 AS (
SELECT DISTINCT SAP.ACCT_ID
      ,SSP.SBSCRPN_ID
      ,'Corporate' AS CUST_TYPE
      ,SAP.ACCT_CLASS_NM
      ,SAP.ACCT_CLASS_CD
      ,SAP.COMP_CD
      ,SAP.BILL_CYC AS BILL_CYC_ID
      ,CASE WHEN TRIM(SSP.SWON_RSN_TYPE_CD) = '45'  --??????? Postpaid 1800 to 3G ,??????? Postpaid 1800 to 3G (OTA)
            THEN CAST(SSP.PREV_DTAC_SWON_DT AS DATE)
            ELSE CAST(SSP.SWON_DT AS DATE)
       END SWITCH_ON_DATE
      --,ROUND((DATE'${DATE_DATE}' - SWITCH_ON_DATE) / 30.00) AS AOU
      ,CUST.ID_TYPE
      ,CUST.OCCP_CODE
      ,CUST.GRUP_CODE
      ,MAST.CORP_SGMT_SRC_CD AS CUST_SEGMENT_CODE
      ,COALESCE(SSP.PREV_DTAC_SWON_DT,SSP.SWON_DT) AS xSWON
FROM ${DB_AGG}.SNP_ACCOUNT_POP SAP
INNER JOIN ${DB_AGG}.SNP_SBSCRPN_POP SSP
    ON SAP.ACCT_ID = SSP.ACCT_ID
INNER JOIN ${DB_BASE}.DWR_ACCT_DUNNING_GROUP_HIST AAPH
    ON SAP.ACCT_ID = AAPH.ACCT_ID 
    AND '${DATE_DATE}'::DATE  BETWEEN CAST(AAPH.RCRD_STRT_DT AS DATE) AND CAST(AAPH.RCRD_END_DT AS DATE)
--INNER JOIN ${DB_STAGE}.DC_ACCT_GRP_RELATION AS AAPH
--    ON SAP.ACCT_ID = AAPH.ACCT_ID
LEFT JOIN ${DB_BASE}.DWR_CCB_CS_CUST CUST
    ON SAP.ACCT_ID = CUST.CUST_NUMB
LEFT JOIN ${DB_AGG}.MAST_CORP_GRP MAST
    ON CUST.GRUP_CODE = MAST.CORP_GRP_CD
LEFT JOIN ${DB_BASE}.DEF_MAST_CRITERIA AS CTR
	ON AAPH.DUNNING_GROUP_CODE = CTR.CRITERIA_VALUE 
	AND CTR.CRITERIA_GROUP = 'Dunning Group' 
	AND CTR.CRITERIA_DESCRIPTION = 'Exclusion List for Dunning' 
WHERE SAP.DAY_ID = DATE'${DATE_DATE}'
AND SSP.DAY_ID = DATE'${DATE_DATE}'
AND SAP.ACCT_CLASS_CD IN ('C', 'S') -- Corporate, SME
AND SSP.SBSCRPN_STAT_NM NOT IN ('Idle','Switch Off','Close')
--AND DATE'${DATE_DATE}'  BETWEEN CAST(AAPH.REC_START_DT AS DATE) AND CAST(AAPH.REC_END_DT AS DATE)
/*AND UPPER(TRIM(AAPH.DUNNING_GROUP_CODE)) NOT IN (
    'VIP - INDIVIDUAL'
    ,'GOLD'
    ,'SILVER'
    ,'PREMIUM VALUE'
    ,'SERVICE CANCELLATION '
    ,'VIP - BUSINESS'
    ,'DIAMOND'
    ,'STAFF'
    ,'SPECIAL SEGMENT'
    ,'INDIVIDUAL TRINET MIGRATION'
    ,'BUSINESS TRINET MIGRATION'
    ,'BUSINESS ALC'
    ,'BUSINESS EDC'
    ,'INDIVIDUAL_SPND30')
*/
AND CTR.CRITERIA_VALUE IS NULL
AND CASE WHEN DAY('${DATE_DATE}') = 4 THEN 1
         WHEN DAY('${DATE_DATE}') = 8  THEN 2
         WHEN DAY('${DATE_DATE}') = 12 THEN 3
         WHEN DAY('${DATE_DATE}') = 16 THEN 4
         WHEN DAY('${DATE_DATE}') = 20 THEN 5
         WHEN DAY('${DATE_DATE}') = 24 THEN 6
         WHEN DAY('${DATE_DATE}') = 28 THEN 7
    END = SAP.BILL_CYC
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;

DROP TABLE IF EXISTS ${DB_STAGE}.CORP_ACCT_INFO_DG;
CREATE TABLE ${DB_STAGE}.CORP_ACCT_INFO_DG AS (
    SELECT*
        ,ROUND((DATE'${DATE_DATE}' - SWITCH_ON_DATE) / 30.00) AS AOU
        --,ROW_NUMBER() OVER(PARTITION BY ACCT_ID ORDER BY xSWON ) as xRow
    FROM ${DB_STAGE}.CORP_ACCT_INFO_DG_01
    LIMIT 1 OVER(PARTITION BY ACCT_ID ORDER BY xSWON )
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;

---------------------------------------------------------------------
-- Find Number of Suspend 1 WAY BY AR Or 2 WAY BY AR
---------------------------------------------------------------------
-----------------------------------------------------------
-- 26 For Individual see Number of Suspend
-----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.CS_SBSP_PCN;
CREATE TABLE ${DB_STAGE}.CS_SBSP_PCN AS (
    SELECT SBSCRPN_ID,SPND_RESN_CODE,CRTD_DTTM,COUNT(*) AS NO_OF_SPND
    FROM ${DB_BASE}.DWR_CCB_CS_SBSP_PCN
    WHERE SPND_RESN_CODE IN ('2350', '2351', '2352', '2353','2702', '2703', '2704', '2705')
    AND CRTD_DTTM BETWEEN DATE'${DATE_DATE}' - INTERVAL '6 MONTH' AND DATE'${DATE_DATE}'
    GROUP BY SBSCRPN_ID,SPND_RESN_CODE,CRTD_DTTM
)SEGMENTED BY HASH(SBSCRPN_ID) ALL NODES;

DROP TABLE IF EXISTS ${DB_STAGE}.CS_SBSP_PCN_SPDN_COUNT;
CREATE TABLE ${DB_STAGE}.CS_SBSP_PCN_SPDN_COUNT AS (
    SELECT SBSCRPN_ID
      ,SUM(CASE WHEN SPND_RESN_CODE IN ('2350', '2351', '2352', '2353') THEN NO_OF_SPND ELSE 0 END) AS SPND_1WAY
      ,SUM(CASE WHEN SPND_RESN_CODE IN ('2702', '2703', '2704', '2705') THEN NO_OF_SPND ELSE 0 END) AS SPND_2WAY
    FROM ${DB_STAGE}.CS_SBSP_PCN
    WHERE SPND_RESN_CODE IN ('2350', '2351', '2352', '2353','2702', '2703', '2704', '2705')
    GROUP BY SBSCRPN_ID
)SEGMENTED BY HASH(SBSCRPN_ID) ALL NODES;

DROP TABLE IF EXISTS ${DB_STAGE}.INDV_ACCT_INFO_DG2;
CREATE TABLE ${DB_STAGE}.INDV_ACCT_INFO_DG2 AS (
    SELECT IAID.*
          ,COALESCE(SPDN_COUNT.SPND_1WAY,0) AS SPND_1WAY
          ,COALESCE(SPDN_COUNT.SPND_2WAY,0) AS SPND_2WAY
    FROM ${DB_STAGE}.INDV_ACCT_INFO_DG AS IAID
    LEFT JOIN ${DB_STAGE}.CS_SBSP_PCN_SPDN_COUNT SPDN_COUNT
        ON IAID.SBSCRPN_ID =  SPDN_COUNT.SBSCRPN_ID
)SEGMENTED BY HASH(ACCT_ID) ALL NODES;
SELECT ANALYZE_STATISTICS ('${DB_STAGE}.INDV_ACCT_INFO_DG2' ,'ACCT_ID');
-----------------------------------------------------------
-- 27 For Corporate, SME see Number of Suspend
-----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.CORP_ACCT_INFO_DG2;
CREATE TABLE ${DB_STAGE}.CORP_ACCT_INFO_DG2 AS (
    SELECT CAID.*
          ,COALESCE(SPDN_COUNT.SPND_1WAY,0) AS SPND_1WAY
          ,COALESCE(SPDN_COUNT.SPND_2WAY,0) AS SPND_2WAY
    FROM ${DB_STAGE}.CORP_ACCT_INFO_DG AS CAID
    LEFT JOIN ${DB_STAGE}.CS_SBSP_PCN_SPDN_COUNT SPDN_COUNT
        ON CAID.SBSCRPN_ID =  SPDN_COUNT.SBSCRPN_ID
)SEGMENTED BY HASH(ACCT_ID) ALL NODES;
SELECT ANALYZE_STATISTICS ('${DB_STAGE}.CORP_ACCT_INFO_DG2' ,'ACCT_ID');

----------------------------------------------------------------------
-- PAYMENT METHOD (ACCOUNT LEVEL) SEE ON PDOVREDW.CCB_CS_CSPI TABLE
----------------------------------------------------------------------
-----------------------------------------------------------
-- 28 For individual Payment Method (ACCOUNT LEVEL)
-----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.INDV_PMT_INDUE;
CREATE TABLE ${DB_STAGE}.INDV_PMT_INDUE as (
    SELECT
            IAID2.*
           ,BLST.INV_ID as INV_ID
           ,PMT.PMT_ID
           ,TRIM(PMT_ALLC.PMT_FLAG) AS INV_STAT_TYPE_CD
           ,PMT_ALLC.ALLC_PMT_DATE AS PYMNT_DTTM
           ,BLST.INV_DUE_DATE AS INV_DUE_DT
           ,PMT.PMT_MTHD_TYPE_DESC as PMT_METH_TYPE_DESC
           ,PMTT.PMT_METH_TYPE_CLASS_CD

           --,PMT.PMT_MTHD_TYPE_CD as PMT_METH_TYPE_NM
           --,PMT.PMT_MTHD_TYPE_DESC as PMT_METH_TYPE_DESC

           --,ROW_NUMBER() OVER(PARTITION BY IAID2.ACCT_ID ,BLST.INV_ID
           --                       ORDER BY PMT_ALLC.ALLC_PMT_DATE DESC ) as xRow2
    FROM ${DB_STAGE}.INDV_ACCT_INFO_DG2 AS IAID2
    INNER JOIN ${DB_COMMON}.BILL_T_INVOICE AS BLST
        ON IAID2.ACCT_ID = BLST.INV_ACCT_ID
        AND BLST.BILL_MNTH BETWEEN TO_CHAR('${DATE_DATE}'::DATE - INTERVAL '8 MONTH','YYYYMM') AND TO_CHAR('${DATE_DATE}'::DATE - INTERVAL '1 MONTH','YYYYMM')
        AND BLST.INV_TYPE_CD = '0' -- 0=BILL_STMT, 1=NON_BILLG_STMT
        AND CASE
                WHEN DAY('${DATE_DATE}') = 4 THEN 1
                WHEN DAY('${DATE_DATE}') = 8  THEN 2
                WHEN DAY('${DATE_DATE}') = 12 THEN 3
                WHEN DAY('${DATE_DATE}') = 16 THEN 4
                WHEN DAY('${DATE_DATE}') = 20 THEN 5
                WHEN DAY('${DATE_DATE}') = 24 THEN 6
                WHEN DAY('${DATE_DATE}') = 28 THEN 7
            END = BLST.BILL_CYCL
    LEFT JOIN ${DB_AGG}.DAIL_PMT_ALLC PMT_ALLC
        ON BLST.INV_ID = PMT_ALLC.INV_ID
    LEFT JOIN ${DB_COMMON}.PMT_T_PAYMENT_POSPAID_DAILY PMT
        ON PMT_ALLC.PMT_ID = PMT.PMT_ID
        --AND PMT.BUSINESS_DATE = '${DATE_DATE}'
        AND PMT.PMT_CLASS_DESC = 'Postpaid Payment'
        AND CAST(PMT.PMT_DTTM AS DATE) <= DATE'${DATE_DATE}'
    LEFT JOIN ${DB_BASE}.DEF_PMT_METH_TYPE AS PMTT
        ON PMT.PMT_MTHD_TYPE_CD = PMTT.PMT_METH_TYPE_NM
    LIMIT 1 OVER(PARTITION BY IAID2.ACCT_ID,BLST.INV_ID
                     ORDER BY PMT_ALLC.ALLC_PMT_DATE DESC, COALESCE(PMT.RVSL_DTTM , PMT.PMT_DTTM) DESC )
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;

-----------------------------------------------------------
-- 28.1 Get Latest Payment Method for Case Auto Payment
-----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.INDV_PMT_INDUE_AUTO_PAY ;
CREATE TABLE ${DB_STAGE}.INDV_PMT_INDUE_AUTO_PAY AS (
    SELECT ACCT_ID ,SBSCRPN_ID
    FROM ${DB_STAGE}.INDV_PMT_INDUE
    WHERE TRIM(PMT_METH_TYPE_DESC)IN ('Recurring CR','Recurring DD','Recurring RC')
    GROUP BY 1,2
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;

-----------------------------------------------------------
-- 28.2 Sum Payment Method for individual
-----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.INDV_PMT_INDUE2;
CREATE TABLE ${DB_STAGE}.INDV_PMT_INDUE2 AS (
    SELECT ACCT_ID
          ,SBSCRPN_ID
          ,CUST_TYPE
          ,ACCT_CLASS_NM
          ,ACCT_CLASS_CD
          ,COMP_CD
          ,SWITCH_ON_DATE
          ,AOU
          ,SPND_1WAY
          ,SPND_2WAY
          ,PKG_CD
          ,SUM(CASE WHEN PYMNT_DTTM <= INV_DUE_DT AND INV_STAT_TYPE_CD = 'F' THEN 1 ELSE 0 END) AS PMT_INDUE_CNT
    FROM ${DB_STAGE}.INDV_PMT_INDUE AS IPI
    GROUP BY 1,2,3,4,5,6,7,8,9,10,11
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;

-----------------------------------------------------------
-- 29 Insert data for Direct Debit segment
-----------------------------------------------------------
INSERT INTO ${DB_STAGE}.VOL_OB_CBS_CR_LMT_CTRL (
         ACCT_ID
        ,SBSCRPN_ID
        ,AOU
        ,ACCT_CLASS_CD
        ,ACCT_CLASS_NM
        ,COMP_CD
        ,CR_TYPE
        ,NEW_DUNN_GRP
) SELECT IVPI2.ACCT_ID
        ,IVPI2.SBSCRPN_ID
        ,IVPI2.AOU
        ,IVPI2.ACCT_CLASS_CD
        ,IVPI2.ACCT_CLASS_NM
        ,IVPI2.COMP_CD
        ,'Dunning Group' AS CR_TYPE
        ,'Direct Debit' AS NEW_DUNN_GRP
FROM ${DB_STAGE}.INDV_PMT_INDUE2 AS IVPI2
INNER JOIN ${DB_STAGE}.INDV_PMT_INDUE_AUTO_PAY AS IPIAP
ON  IVPI2.ACCT_ID = IPIAP.ACCT_ID
AND IVPI2.SBSCRPN_ID = IPIAP.SBSCRPN_ID
;

-----------------------------------------------------------
-- 29.1 Insert data for Other Segment
-----------------------------------------------------------
INSERT INTO ${DB_STAGE}.VOL_OB_CBS_CR_LMT_CTRL (
         ACCT_ID
        ,SBSCRPN_ID
        ,AOU
        ,ACCT_CLASS_CD
        ,ACCT_CLASS_NM
        ,COMP_CD
        ,CR_TYPE
        ,NEW_DUNN_GRP
)SELECT  IVPI2.ACCT_ID
        ,IVPI2.SBSCRPN_ID
        ,IVPI2.AOU
        ,IVPI2.ACCT_CLASS_CD
        ,IVPI2.ACCT_CLASS_NM
        ,IVPI2.COMP_CD
        ,'Dunning Group' AS CR_TYPE
        ,CNWDG.DUNNING_GRP AS NEW_DUNN_GRP
FROM ${DB_STAGE}.INDV_PMT_INDUE2 AS IVPI2
LEFT JOIN ${DB_BASE}.DWR_DEF_CMAX_NEW_DUNNING_GROUP_HIST AS CNWDG
    ON  IVPI2.AOU BETWEEN MIN_AOU_MNTH AND MAX_AOU_MNTH
    AND IVPI2.SPND_1WAY BETWEEN SPND_1WAY_MIN AND SPND_1WAY_MAX
    AND IVPI2.SPND_2WAY BETWEEN SPND_2WAY_MIN AND SPND_2WAY_MAX
    AND IVPI2.PMT_INDUE_CNT >= COALESCE(FULL_PMT_IN_DUE,0)
    AND CNWDG.CUST_TYPE = 'Individual'
    AND ( CNWDG.PACKAGE  LIKE  ('%''' || IVPI2.PKG_CD || '''%') OR CNWDG.PACKAGE IS NULL )
LEFT JOIN ${DB_STAGE}.INDV_PMT_INDUE_AUTO_PAY AS IPIAP
    ON  IVPI2.ACCT_ID = IPIAP.ACCT_ID
    AND IVPI2.SBSCRPN_ID = IPIAP.SBSCRPN_ID
WHERE 1=1
--CNWDG.EXP_DT = DATE'9999-12-31'
AND DATE'${DATE_DATE}' BETWEEN CAST(CNWDG.EFFCTV_DT AS DATE) AND CAST(CNWDG.EXP_DT AS DATE)
AND DATE'${DATE_DATE}' BETWEEN CNWDG.RCRD_STRT_DT AND CNWDG.RCRD_END_DT
AND IPIAP.ACCT_ID IS NULL
AND CNWDG.DUNNING_GRP <> 'Direct Debit'
LIMIT 1 OVER(PARTITION BY IVPI2.ACCT_ID, IVPI2.SBSCRPN_ID ORDER BY CNWDG.PRIORITY ASC )
;

-----------------------------------------------------------
-- 30 For Corporate Payment Method (ACCOUNT LEVEL)
-----------------------------------------------------------
SELECT ANALYZE_STATISTICS ('${DB_BASE}.DEF_PMT_METH_TYPE' ,'PMT_METH_TYPE_NM');
DROP TABLE IF EXISTS ${DB_STAGE}.CORP_PMT_INDUE;
CREATE TABLE ${DB_STAGE}.CORP_PMT_INDUE AS (
    SELECT
            CRPD2.*
           ,BLST.INV_ID AS INV_ID
           ,PMT.PMT_ID
           ,TRIM(PMT_ALLC.PMT_FLAG) AS INV_STAT_TYPE_CD
           ,PMT_ALLC.ALLC_PMT_DATE  AS PYMNT_DTTM
           ,BLST.INV_DUE_DATE AS INV_DUE_DT
           ,PMT.PMT_MTHD_TYPE_DESC --PMT.PMT_METH_TYPE_DESC
           ,PMTT.PMT_METH_TYPE_CLASS_CD
           --,ROW_NUMBER() OVER(PARTITION BY CRPD2.ACCT_ID,BLST.INV_ID
           --                       ORDER BY PMT_ALLC.ALLC_PMT_DATE DESC ) AS xRow2
    FROM ${DB_STAGE}.CORP_ACCT_INFO_DG2 AS CRPD2
    INNER JOIN ${DB_COMMON}.BILL_T_INVOICE AS BLST
        ON CRPD2.ACCT_ID = BLST.INV_ACCT_ID
        AND BLST.BILL_MNTH BETWEEN TO_CHAR('${DATE_DATE}'::DATE - INTERVAL '11 MONTH','YYYYMM') AND TO_CHAR('${DATE_DATE}'::DATE - INTERVAL '1 MONTH','YYYYMM')
        AND BLST.INV_TYPE_CD = '0' -- 0=BILL_STMT, 1=NON_BILLG_STMT
        AND CASE WHEN DAY('${DATE_DATE}') = 4  THEN 1
                 WHEN DAY('${DATE_DATE}') = 8 THEN 2
                 WHEN DAY('${DATE_DATE}') = 12 THEN 3
                 WHEN DAY('${DATE_DATE}') = 16 THEN 4
                 WHEN DAY('${DATE_DATE}') = 20 THEN 5
                 WHEN DAY('${DATE_DATE}') = 24 THEN 6
                 WHEN DAY('${DATE_DATE}') = 28 THEN 7
            END = BLST.BILL_CYCL
    LEFT JOIN ${DB_AGG}.DAIL_PMT_ALLC PMT_ALLC
        ON BLST.INV_ID = PMT_ALLC.INV_ID
    LEFT JOIN ${DB_COMMON}.PMT_T_PAYMENT_POSPAID_DAILY AS PMT
        ON  PMT_ALLC.PMT_ID = PMT.PMT_ID
        AND PMT.PMT_CLASS_DESC = 'Postpaid Payment'
        AND CAST(PMT.PMT_DTTM AS DATE) <= DATE'${DATE_DATE}'
    LEFT JOIN ${DB_BASE}.DEF_PMT_METH_TYPE AS PMTT
        ON PMT.PMT_MTHD_TYPE_CD = PMTT.PMT_METH_TYPE_NM
    LIMIT 1 OVER(PARTITION BY CRPD2.ACCT_ID,BLST.INV_ID
                     ORDER BY PMT_ALLC.ALLC_PMT_DATE DESC, COALESCE(PMT.RVSL_DTTM , PMT.PMT_DTTM) DESC )
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;

-----------------------------------------------------------
-- 30.1 Get Latest Payment Method for Case Auto Payment
-----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.CORP_PMT_INDUE_AUTO_PAY;
CREATE TABLE ${DB_STAGE}.CORP_PMT_INDUE_AUTO_PAY AS (
    SELECT ACCT_ID, SBSCRPN_ID
    FROM ${DB_STAGE}.CORP_PMT_INDUE
    WHERE TRIM(PMT_MTHD_TYPE_DESC) IN ('Recurring CR','Recurring DD','Recurring RC')
    GROUP BY 1,2
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;

-----------------------------------------------------------
-- 30.2 Sum Payment Method for Corporate
-----------------------------------------------------------
DROP TABLE IF EXISTS ${DB_STAGE}.CORP_PMT_INDUE2 ;
CREATE TABLE ${DB_STAGE}.CORP_PMT_INDUE2 AS (
    SELECT ACCT_ID
          ,SBSCRPN_ID
          ,CUST_TYPE
          ,ACCT_CLASS_NM
          ,ACCT_CLASS_CD
          ,COMP_CD
          ,SWITCH_ON_DATE
          ,AOU
          ,SPND_1WAY
          ,SPND_2WAY
          ,GRUP_CODE
          ,ID_TYPE
          ,OCCP_CODE
          ,CUST_SEGMENT_CODE
          ,SUM(CASE WHEN PYMNT_DTTM <= INV_DUE_DT AND INV_STAT_TYPE_CD = 'F' THEN 1 ELSE 0 END) AS PMT_INDUE_CNT
    FROM ${DB_STAGE}.CORP_PMT_INDUE
    GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14
)SEGMENTED BY HASH(ACCT_ID, SBSCRPN_ID) ALL NODES;

-----------------------------------------------------------
-- 31 Insert data for Direct Debit segment
-----------------------------------------------------------
INSERT INTO ${DB_STAGE}.VOL_OB_CBS_CR_LMT_CTRL (
        ACCT_ID
       ,SBSCRPN_ID
       ,AOU
       ,ACCT_CLASS_CD
       ,ACCT_CLASS_NM
       ,COMP_CD
       ,CR_TYPE
       ,NEW_DUNN_GRP
)
SELECT  CPPI.ACCT_ID
       ,CPPI.SBSCRPN_ID
       ,CPPI.AOU
       ,CPPI.ACCT_CLASS_CD
       ,CPPI.ACCT_CLASS_NM
       ,CPPI.COMP_CD
       ,'Dunning Group' AS CR_TYPE
       ,CASE WHEN CPPI.ACCT_CLASS_CD = 'C' THEN 'LE_Direct Debit' ELSE 'SME_Direct Debit' END AS NEW_DUNN_GRP
FROM ${DB_STAGE}.CORP_PMT_INDUE2 AS CPPI
INNER JOIN ${DB_STAGE}.CORP_PMT_INDUE_AUTO_PAY AS CPIAP
    ON CPPI.ACCT_ID = CPIAP.ACCT_ID
    AND CPPI.SBSCRPN_ID = CPIAP.SBSCRPN_ID
;

-----------------------------------------------------------
-- 31.1 Insert data for Other Segment
-----------------------------------------------------------
INSERT INTO ${DB_STAGE}.VOL_OB_CBS_CR_LMT_CTRL (
        ACCT_ID
       ,SBSCRPN_ID
       ,AOU
       ,ACCT_CLASS_CD
       ,ACCT_CLASS_NM
       ,COMP_CD
       ,CR_TYPE
       ,NEW_DUNN_GRP
)
SELECT  CPPI.ACCT_ID
       ,CPPI.SBSCRPN_ID
       ,CPPI.AOU
       ,CPPI.ACCT_CLASS_CD
       ,CPPI.ACCT_CLASS_NM
       ,CPPI.COMP_CD
       ,'Dunning Group' AS CR_TYPE
       ,CASE WHEN CPIAP.SBSCRPN_ID IS NOT NULL THEN 
				CASE WHEN CPPI.ACCT_CLASS_CD = 'C' THEN 'LE_Direct Debit' ELSE 'SME_Direct Debit' END
            ELSE CNWDG.DUNNING_GRP
        END AS NEW_DUNN_GRP
FROM ${DB_STAGE}.CORP_PMT_INDUE2 AS CPPI
LEFT JOIN ${DB_BASE}.DWR_DEF_CMAX_NEW_DUNNING_GROUP_HIST AS CNWDG
    ON CPPI.AOU BETWEEN MIN_AOU_MNTH AND MAX_AOU_MNTH
    AND CPPI.SPND_1WAY BETWEEN SPND_1WAY_MIN AND SPND_1WAY_MAX
    AND CPPI.SPND_2WAY BETWEEN SPND_2WAY_MIN AND SPND_2WAY_MAX
    AND CNWDG.CUST_TYPE IN  ('Corporate','SME')
    AND ( ( CPPI.GRUP_CODE BETWEEN CNWDG.GROUP_CODE_MIN AND CNWDG.GROUP_CODE_MAX ) OR CNWDG.GROUP_CODE_MIN IS NULL  OR CNWDG.GROUP_CODE_MAX IS NULL)
    AND ( CNWDG.CUSTOMER_SEGMENT LIKE  ('%''' || CPPI.CUST_SEGMENT_CODE || '''%') OR CNWDG.CUSTOMER_SEGMENT IS NULL )
    AND ( CNWDG.ID_TYPE  LIKE  ('%''' || CPPI.ID_TYPE || '''%') OR CNWDG.ID_TYPE IS NULL )
    AND ( CNWDG.OCC_TYPE LIKE  ('%''' || CPPI.OCCP_CODE || '''%') OR CNWDG.OCC_TYPE IS NULL )
	AND UPPER(CPPI.ACCT_CLASS_NM) = UPPER(CNWDG.CUST_TYPE)
LEFT JOIN ${DB_STAGE}.CORP_PMT_INDUE_AUTO_PAY AS CPIAP
    ON CPPI.ACCT_ID = CPIAP.ACCT_ID
    AND CPPI.SBSCRPN_ID = CPIAP.SBSCRPN_ID
WHERE 1=1 --CNWDG.EXP_DT = DATE'9999-12-31'
AND DATE'${DATE_DATE}' BETWEEN CAST(CNWDG.EFFCTV_DT AS DATE) AND CAST(CNWDG.EXP_DT AS DATE)
AND DATE'${DATE_DATE}' BETWEEN CNWDG.RCRD_STRT_DT AND CNWDG.RCRD_END_DT
AND CPIAP.ACCT_ID IS NULL
AND CNWDG.DUNNING_GRP NOT IN ('Direct Debit', 'LE_Direct Debit' , 'SME_Direct Debit')
LIMIT 1 OVER(PARTITION BY CPPI.ACCT_ID, CPPI.SBSCRPN_ID ORDER BY CNWDG.PRIORITY ASC );



-----------------------------------------------------------
-- 31.2 Insert data for Separate Service Cancellation Segment
-----------------------------------------------------------
INSERT INTO ${DB_STAGE}.VOL_OB_CBS_CR_LMT_CTRL (
        ACCT_ID
       ,ACCT_CLASS_CD
       ,ACCT_CLASS_NM
       ,COMP_CD
       ,CR_TYPE
       ,NEW_DUNN_GRP
)
SELECT  DISTINCT SAP.ACCT_ID
       ,SAP.ACCT_CLASS_CD
       ,SAP.ACCT_CLASS_NM
       ,SAP.COMP_CD
       ,'Dunning Group' AS CR_TYPE
       ,CASE WHEN SAP.ACCT_CLASS_CD = 'C' THEN 'LE_Service Cancellation' ELSE 'SME_Service Cancellation' END AS NEW_DUNN_GRP
FROM ${DB_AGG}.SNP_ACCOUNT_POP SAP
INNER JOIN ${DB_AGG}.SNP_SBSCRPN_POP SSP
    ON SAP.ACCT_ID = SSP.ACCT_ID
INNER JOIN ${DB_BASE}.DWR_ACCT_DUNNING_GROUP_HIST AAPH
    ON SAP.ACCT_ID = AAPH.ACCT_ID 
    AND '${DATE_DATE}'::DATE  BETWEEN CAST(AAPH.RCRD_STRT_DT AS DATE) AND CAST(AAPH.RCRD_END_DT AS DATE)
WHERE SAP.DAY_ID = DATE'${DATE_DATE}'
AND SSP.DAY_ID = DATE'${DATE_DATE}'
AND SAP.ACCT_CLASS_CD IN ('C', 'S') -- Corporate, SME
AND SSP.SBSCRPN_STAT_NM NOT IN ('Idle','Switch Off','Close')
AND CASE WHEN DAY('${DATE_DATE}') = 4 THEN 1
         WHEN DAY('${DATE_DATE}') = 8  THEN 2
         WHEN DAY('${DATE_DATE}') = 12 THEN 3
         WHEN DAY('${DATE_DATE}') = 16 THEN 4
         WHEN DAY('${DATE_DATE}') = 20 THEN 5
         WHEN DAY('${DATE_DATE}') = 24 THEN 6
         WHEN DAY('${DATE_DATE}') = 28 THEN 7
    END = SAP.BILL_CYC
AND AAPH.DUNNING_GROUP_CODE = 'Service Cancellation'
;


TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
SELECT
         DISTINCT
		 DATE'${DATE_DATE}'
        ,CASE WHEN EXTRACT(DAY FROM DATE'${DATE_DATE}') = 4  THEN 1
              WHEN EXTRACT(DAY FROM DATE'${DATE_DATE}') = 8  THEN 2
              WHEN EXTRACT(DAY FROM DATE'${DATE_DATE}') = 12 THEN 3
              WHEN EXTRACT(DAY FROM DATE'${DATE_DATE}') = 16 THEN 4
              WHEN EXTRACT(DAY FROM DATE'${DATE_DATE}') = 20 THEN 5
              WHEN EXTRACT(DAY FROM DATE'${DATE_DATE}') = 24 THEN 6
              WHEN EXTRACT(DAY FROM DATE'${DATE_DATE}') = 28 THEN 7
         END AS CYCLE_ID
        ,ACCT_ID
        ,ACCT_CLASS_CD
        ,ACCT_CLASS_NM
        ,COMP_CD
        ,CR_TYPE
        ,CR_SEG
        ,CMAX_AMT
        ,NEW_DUNN_GRP
        ,'BI'
        ,'Revised by BI'
        ,CURRENT_TIMESTAMP AS CRTD_DTTM
        ,SCORE
        ,CAST('${DATE_DATE} 00:00:00' AS TIMESTAMP) AS REC_START_DT
        ,CAST('9999-12-31 23:59:59' AS TIMESTAMP) AS REC_END_DT
        ,'P_SE_OB_CBS_CR_LMT_CTRL_C' AS INS_PROC_NAME
        ,NULL AS INS_TXF_BATCHID
        ,DATE'${DATE_DATE}' AS BUSINESSDATE
FROM ${DB_STAGE}.VOL_OB_CBS_CR_LMT_CTRL;

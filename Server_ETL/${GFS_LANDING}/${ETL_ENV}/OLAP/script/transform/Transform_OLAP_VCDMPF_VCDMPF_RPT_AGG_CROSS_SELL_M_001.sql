/*###1###################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_RPT__001.sql
#  Project         :  Report Automation
#  Process name    :  VCDM_RPT_AGG_SUBS_POST_M
#  Developer       :  Worakarn T.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  EDMRPT.RPT_AGG_CROSS_SELL_M
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDMRPT
#      ${DB_COMMON}   =  EDMACS,EDWOACS
#      ${DATE_DATE}   =  DATA DATE
#  ---------------------------------------------------------------------
#  Change History:
#  Version  Changed By              Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0      Worakarn T.             2025-06-10      Initial Version
#  1.1      Thanaboon S.            2025-07-29      updated condition DWH_PROD_STAT in A,D,E
#  1.2      Thanaboon S.            2025-08-04	    added condition CUST_CTGRY IN ('I','B') and filter exclude tourism and include tourism
#  1.3      Siraphat P.             2025-08-21      add Process_name , add parameters
#  ---------------------------------------------------------------------
########################################################################*/    


/*******************************************************************/
/************************ DATA DTAC + TRUE *************************/
/*******************************************************************/


/******** CUSTOMER IDENTIFICATION ********/
DROP TABLE IF EXISTS TMP_RPT_CS_DIM_IDNT_MAPPING; 
CREATE LOCAL TEMPORARY TABLE TMP_RPT_CS_DIM_IDNT_MAPPING ON COMMIT PRESERVE ROWS AS  
(
    SELECT 
            DISTINCT
            DIM.HASH_IDNT_NBR AS HASH_IDNT_NBR
            ,DIM.CUST_KEY
    FROM ${DB_AGG}.DIM_IDNT_MAPPING DIM
) SEGMENTED BY HASH(CUST_KEY) ALL NODES;


/*******************************************************************/
/******************************* TRUE ******************************/
/*******************************************************************/


/******** TRU_DIM_PROD ********/
DROP TABLE IF EXISTS TMP_RPT_CS_TRU_DIM_PROD; 
CREATE LOCAL TEMPORARY TABLE TMP_RPT_CS_TRU_DIM_PROD ON COMMIT PRESERVE ROWS AS  
(
    SELECT 
            TDP.PROD_KEY
            ,TDP.CUST_KEY
            ,TDP.PROD_TYP_CD
            ,TDP.PROD_CTGRY
            ,TDP.DWH_PROD_STAT
            ,TDP.CUST_ACCT_KEY
            ,TDP.CUST_BAGG_KEY
            ,TDP.PROD_SUB_TYP
            ,TDP.REF_RESRE_NBR
            ,TDP.CUR_PP_NM
    FROM ${DB_ODS}.TRU_DIM_PROD TDP
    --EDMTMP.TMP_TRU_DIM_PROD_PARKEY20250630 TDP
    INNER JOIN ${DB_ODS}.TRU_DIM_PROD_KPI TDPK
    ON  TDP.PROD_KEY = TDPK.PROD_KEY
    WHERE TDP.VC_PAR_KEY = LAST_DAY('${DATE_DATE}'::DATE)
        AND TDPK.VC_PAR_KEY = LAST_DAY('${DATE_DATE}'::DATE)
        AND COALESCE(TDPK.SILENT_STAT,'X') <> 'Y'
        AND DWH_PROD_STAT IN ('A','D','E')
        -- VC_PAR_KEY = LAST_DAY('${DATE_DATE}'::DATE - INTERVAL '1 MONTH') / LAST_DAY(ADD_MONTHS('${DATE_DATE}'::DATE,-1))
        -- VC_PAR_KEY = TO_CHAR('${DATE_DATE}'::DATE,'YYYYMM')
) SEGMENTED BY HASH(CUST_ACCT_KEY,CUST_BAGG_KEY,CUST_KEY) ALL NODES;

/******** TRU_DIM_ACCT ********/
DROP TABLE IF EXISTS TMP_RPT_CS_TRU_DIM_ACCT; 
CREATE LOCAL TEMPORARY TABLE TMP_RPT_CS_TRU_DIM_ACCT ON COMMIT PRESERVE ROWS AS  
(
    SELECT 
            CUST_ACCT_KEY
            ,CASE WHEN CONVERGENCE_CD IS NOT NULL THEN 'Y' ELSE 'N' END AS CVG_FLAG
    FROM ${DB_ODS}.TRU_DIM_ACCT TDA
    --EDMTMP.TMP_TRU_DIM_ACCT_PARKEY20250630 TDA
    WHERE VC_PAR_KEY = LAST_DAY('${DATE_DATE}'::DATE)
) SEGMENTED BY HASH(CUST_ACCT_KEY) ALL NODES;

/******** TRU_DIM_CUST I********/
DROP TABLE IF EXISTS TMP_RPT_CS_TRU_DIM_CUST; 
CREATE LOCAL TEMPORARY TABLE TMP_RPT_CS_TRU_DIM_CUST ON COMMIT PRESERVE ROWS AS  
(
    SELECT 
            CUST_KEY
            ,IDNT_NBR
    FROM ${DB_ODS}.TRU_DIM_CUST TDC
    --EDMTMP.TMP_TRU_DIM_CUST_PARKEY20250630 TDC
    WHERE CUST_CTGRY = 'I'
        AND VC_PAR_KEY = LAST_DAY('${DATE_DATE}'::DATE)
) SEGMENTED BY HASH(CUST_KEY) ALL NODES;

/******** TRU_DIM_CUST I,B********/
DROP TABLE IF EXISTS TMP_RPT_CS_TRU_DIM_CUST_IB; 
CREATE LOCAL TEMPORARY TABLE TMP_RPT_CS_TRU_DIM_CUST_IB ON COMMIT PRESERVE ROWS AS  
(
    SELECT 
            CUST_KEY
            ,IDNT_NBR
    FROM ${DB_ODS}.TRU_DIM_CUST TDC
    --EDMTMP.TMP_TRU_DIM_CUST_PARKEY20250630 TDC
    WHERE CUST_CTGRY IN ('I','B')
        AND VC_PAR_KEY = LAST_DAY('${DATE_DATE}'::DATE)
) SEGMENTED BY HASH(CUST_KEY) ALL NODES;

/******** TRUE VISION ********/
DROP TABLE IF EXISTS TMP_RPT_CS_TRU_TVS; 
CREATE LOCAL TEMPORARY TABLE TMP_RPT_CS_TRU_TVS ON COMMIT PRESERVE ROWS AS  
(
    SELECT 
            IDNT.HASH_IDNT_NBR
            ,COUNT(DISTINCT TDP.PROD_KEY) AS NO_SUBS
    FROM TMP_RPT_CS_TRU_DIM_PROD TDP
    INNER JOIN TMP_RPT_CS_TRU_DIM_CUST_IB TDC 
    ON  TDP.CUST_BAGG_KEY = TDC.CUST_KEY
    -- LEFT JOIN TMP_RPT_CS_TRU_DIM_ACCT TDA 
    -- ON   TDP.CUST_ACCT_KEY = TDA.CUST_ACCT_KEY
    LEFT JOIN TMP_RPT_CS_DIM_IDNT_MAPPING IDNT 
    ON  TDP.CUST_BAGG_KEY = IDNT.CUST_KEY
    WHERE TDP.PROD_TYP_CD = 3
        AND UPPER(TDP.PROD_CTGRY) NOT IN ('OTT-RENTAL','OTT-SOLD','OTT-RENTAL-DSTV')
    GROUP BY 1
) SEGMENTED BY HASH(HASH_IDNT_NBR) ALL NODES;

/******** TRUE ONLINE ********/
DROP TABLE IF EXISTS TMP_RPT_CS_TRU_TOL; 
CREATE LOCAL TEMPORARY TABLE TMP_RPT_CS_TRU_TOL ON COMMIT PRESERVE ROWS AS  
(
    SELECT 
            IDNT.HASH_IDNT_NBR
            ,COUNT(DISTINCT TDP.PROD_KEY) AS NO_SUBS
    FROM TMP_RPT_CS_TRU_DIM_PROD TDP
    INNER JOIN TMP_RPT_CS_TRU_DIM_CUST_IB TDC 
    ON  TDP.CUST_BAGG_KEY = TDC.CUST_KEY
    -- LEFT JOIN TMP_RPT_CS_TRU_DIM_ACCT TDA 
    -- ON   TDP.CUST_ACCT_KEY = TDA.CUST_ACCT_KEY
    LEFT JOIN TMP_RPT_CS_DIM_IDNT_MAPPING IDNT 
    ON  TDP.CUST_BAGG_KEY = IDNT.CUST_KEY
    WHERE TDP.PROD_TYP_CD = 2
        AND TDP.PROD_SUB_TYP IN ('INF','IF','Q','FT','I')
        AND SUBSTR(TDP.REF_RESRE_NBR,1,2) IN ('88','NF','91','96')
    GROUP BY 1
) SEGMENTED BY HASH(HASH_IDNT_NBR) ALL NODES;

/******** TRUE MOBILE POSTPAID ********/
DROP TABLE IF EXISTS TMP_RPT_CS_TRU_MOL_POSTPAID; 
CREATE LOCAL TEMPORARY TABLE TMP_RPT_CS_TRU_MOL_POSTPAID ON COMMIT PRESERVE ROWS AS  
(
    SELECT 
            IDNT.HASH_IDNT_NBR
            ,COUNT(DISTINCT TDP.PROD_KEY) AS NO_SUBS_ALL
            ,COUNT(DISTINCT CASE WHEN TDA.CVG_FLAG = 'Y' THEN TDP.PROD_KEY END) AS NO_SUBS_CVG
            ,COUNT(DISTINCT CASE WHEN TDA.CVG_FLAG <> 'Y' THEN TDP.PROD_KEY END) AS NO_SUBS_EXC_CVG
    FROM TMP_RPT_CS_TRU_DIM_PROD TDP
    INNER JOIN TMP_RPT_CS_TRU_DIM_CUST TDC 
    ON  TDP.CUST_BAGG_KEY = TDC.CUST_KEY
    LEFT JOIN TMP_RPT_CS_DIM_IDNT_MAPPING IDNT 
    ON  TDP.CUST_BAGG_KEY = IDNT.CUST_KEY
    LEFT JOIN TMP_RPT_CS_TRU_DIM_ACCT TDA 
    ON  TDP.CUST_ACCT_KEY = TDA.CUST_ACCT_KEY
    WHERE TDP.PROD_TYP_CD = 1
        AND UPPER(TDP.PROD_CTGRY) = 'POSTPAY'
    GROUP BY 1
) SEGMENTED BY HASH(HASH_IDNT_NBR) ALL NODES;

/******** TRUE MOBILE PREPAID EXC TOUR********/
DROP TABLE IF EXISTS TMP_RPT_CS_TRU_MOL_PREPAID_EXC_TOUR; 
CREATE LOCAL TEMPORARY TABLE TMP_RPT_CS_TRU_MOL_PREPAID_EXC_TOUR ON COMMIT PRESERVE ROWS AS  
(
    SELECT
            IDNT.HASH_IDNT_NBR
            ,COUNT(DISTINCT TDP.PROD_KEY) AS NO_SUBS
    FROM TMP_RPT_CS_TRU_DIM_PROD TDP
    INNER JOIN TMP_RPT_CS_TRU_DIM_CUST TDC 
    ON  TDP.CUST_KEY = TDC.CUST_KEY
    INNER JOIN ${DB_ODS}.TRU_DIM_PREP_PRICE_PLAN TDPPP --************
    ON  TDP.CUR_PP_NM = TDPPP.PP_CODE
    AND UPPER(TDPPP.GP_SIM_TYPE) NOT IN ('INTER SIM','TOURIST SIM','TRAVEL SIM') 
    LEFT JOIN TMP_RPT_CS_DIM_IDNT_MAPPING IDNT 
    ON  TDP.CUST_KEY = IDNT.CUST_KEY
    WHERE TDP.PROD_TYP_CD = 1
        AND UPPER(TDP.PROD_CTGRY) = 'PREPAY'
    GROUP BY 1
) SEGMENTED BY HASH(HASH_IDNT_NBR) ALL NODES;

/******** TRUE MOBILE PREPAID ALL ********/
DROP TABLE IF EXISTS TMP_RPT_CS_TRU_MOL_PREPAID; 
CREATE LOCAL TEMPORARY TABLE TMP_RPT_CS_TRU_MOL_PREPAID ON COMMIT PRESERVE ROWS AS  
(
    SELECT
            IDNT.HASH_IDNT_NBR
            ,COUNT(DISTINCT TDP.PROD_KEY) AS NO_SUBS
    FROM TMP_RPT_CS_TRU_DIM_PROD TDP
    INNER JOIN TMP_RPT_CS_TRU_DIM_CUST TDC 
    ON  TDP.CUST_KEY = TDC.CUST_KEY
    INNER JOIN ${DB_ODS}.TRU_DIM_PREP_PRICE_PLAN TDPPP --************
    ON  TDP.CUR_PP_NM = TDPPP.PP_CODE
    --AND UPPER(TDPPP.GP_SIM_TYPE) NOT IN ('INTER SIM','TOURIST SIM','TRAVEL SIM') 
    -- LEFT JOIN TMP_RPT_CS_TRU_DIM_ACCT TDA 
    -- ON   TDP.CUST_ACCT_KEY = TDA.CUST_ACCT_KEY
    LEFT JOIN TMP_RPT_CS_DIM_IDNT_MAPPING IDNT 
    ON  TDP.CUST_KEY = IDNT.CUST_KEY
    WHERE TDP.PROD_TYP_CD = 1
        AND UPPER(TDP.PROD_CTGRY) = 'PREPAY'
    GROUP BY 1
) SEGMENTED BY HASH(HASH_IDNT_NBR) ALL NODES;


/*******************************************************************/
/******************************* DTAC ******************************/
/*******************************************************************/


/******** DTAC MOBILE EXC TOUR********/
DROP TABLE IF EXISTS TMP_RPT_CS_DTN_MOL_EXC_TOUR; 
CREATE LOCAL TEMPORARY TABLE TMP_RPT_CS_DTN_MOL_EXC_TOUR ON COMMIT PRESERVE ROWS AS  
(
    SELECT 
            IDNT.HASH_IDNT_NBR
            ,COUNT(DISTINCT DSMSA.SUBR_ID) AS NO_SUBS
            ,COUNT(DISTINCT CASE WHEN DSMSA.ACCT_TYPE_CD = 1 THEN DSMSA.SUBR_ID END) AS NO_SUBS_PO
            ,COUNT(DISTINCT CASE WHEN DSMSA.ACCT_TYPE_CD = 0 THEN DSMSA.SUBR_ID END) AS NO_SUBS_PP
    FROM ${DB_ODS}.DTN_SNP_MNTH_SUBR_ANLS DSMSA
    --EDMTMP.TMP_DTN_SNP_MNTH_SUBR_ANLS_PARKEY20250630 DSMSA
    INNER JOIN ${DB_ODS}.DTN_SNP_CUSTOMER DSC
    ON  DSMSA.ACCT_ID = DSC.PARTY_ID
    LEFT JOIN TMP_RPT_CS_DIM_IDNT_MAPPING IDNT 
    ON  DSMSA.ACCT_ID = IDNT.CUST_KEY
    WHERE DSMSA.ACTV_CITRINE_FLG = 'Y'
        -- AND DSMSA.ACCT_CLASS_CD = 'I'
        AND DSC.CUST_TYPE_CD = 'INDIV'
        AND DSMSA.SBSCRPN_CLASS_CD = 'N'
        AND (CASE   WHEN DSMSA.ACCT_TYPE_CD = 1 THEN 1
                    WHEN DSMSA.ACCT_TYPE_CD = 0 AND UPPER(DSMSA.SIM_TYPE) <> 'TOURIST SIM' THEN 1
                    ELSE 0 END) = 1 --1=Postpaid , 0=Prepaid
        AND DSMSA.VC_PAR_KEY = TO_CHAR(LAST_DAY('${DATE_DATE}'::DATE), 'YYYYMM')
        AND DSC.VC_PAR_KEY = LAST_DAY('${DATE_DATE}'::DATE)
    GROUP BY 1
) SEGMENTED BY HASH(HASH_IDNT_NBR) ALL NODES;

/******** DTAC MOBILE ********/
DROP TABLE IF EXISTS TMP_RPT_CS_DTN_MOL; 
CREATE LOCAL TEMPORARY TABLE TMP_RPT_CS_DTN_MOL ON COMMIT PRESERVE ROWS AS  
(
    SELECT 
            IDNT.HASH_IDNT_NBR
            ,COUNT(DISTINCT DSMSA.SUBR_ID) AS NO_SUBS
            ,COUNT(DISTINCT CASE WHEN DSMSA.ACCT_TYPE_CD = 1 THEN DSMSA.SUBR_ID END) AS NO_SUBS_PO
            ,COUNT(DISTINCT CASE WHEN DSMSA.ACCT_TYPE_CD = 0 THEN DSMSA.SUBR_ID END) AS NO_SUBS_PP
    FROM ${DB_ODS}.DTN_SNP_MNTH_SUBR_ANLS DSMSA
    --EDMTMP.TMP_DTN_SNP_MNTH_SUBR_ANLS_PARKEY20250630 DSMSA
    INNER JOIN ${DB_ODS}.DTN_SNP_CUSTOMER DSC
    ON  DSMSA.ACCT_ID = DSC.PARTY_ID
    LEFT JOIN TMP_RPT_CS_DIM_IDNT_MAPPING IDNT 
    ON  DSMSA.ACCT_ID = IDNT.CUST_KEY
    WHERE DSMSA.ACTV_CITRINE_FLG = 'Y'
        -- AND DSMSA.ACCT_CLASS_CD = 'I'
        AND DSC.CUST_TYPE_CD = 'INDIV'
        AND DSMSA.SBSCRPN_CLASS_CD = 'N'
        AND (CASE   WHEN DSMSA.ACCT_TYPE_CD = 1 THEN 1
                    WHEN DSMSA.ACCT_TYPE_CD = 0 THEN 1
                    ELSE 0 END) = 1 --1=Postpaid , 0=Prepaid
        AND DSMSA.VC_PAR_KEY = TO_CHAR(LAST_DAY('${DATE_DATE}'::DATE), 'YYYYMM')
        AND DSC.VC_PAR_KEY = LAST_DAY('${DATE_DATE}'::DATE) 
    GROUP BY 1
) SEGMENTED BY HASH(HASH_IDNT_NBR) ALL NODES;


/*******************************************************************/
/*********** GROUP DATA FROM TRUE AND DTAC ************/
/*******************************************************************/


/******** merge product under the same HASH_IDNT_NBR ********/
DROP TABLE IF EXISTS TMP_RPT_CS_MERGE; 
CREATE LOCAL TEMPORARY TABLE TMP_RPT_CS_MERGE ON COMMIT PRESERVE ROWS AS  
(
    SELECT 
            COALESCE(COALESCE(COALESCE(COALESCE(COALESCE(COALESCE(TRU_PO.HASH_IDNT_NBR,TRU_PP.HASH_IDNT_NBR),TOL.HASH_IDNT_NBR),TVS.HASH_IDNT_NBR),DTN.HASH_IDNT_NBR),DTNE.HASH_IDNT_NBR),TRU_PPE.HASH_IDNT_NBR) 
            AS HASH_IDNT_NBR
            -- ,COALESCE(COALESCE(COALESCE(COALESCE(TRU_PO.PROD_KEY,TRU_PP.PROD_KEY),TOL.PROD_KEY),TVS.PROD_KEY),DTN.PROD_KEY) AS PROD_KEY
            -- ,COALESCE(TRU_PO.CVG_FLAG,NULL) AS TRU_CVG_FLAG
            ,SUM(CASE WHEN TRU_PO.HASH_IDNT_NBR IS NOT NULL THEN TRU_PO.NO_SUBS_ALL ELSE 0 END) AS NO_TRU_TOT_PO
            ,SUM(CASE WHEN TRU_PO.HASH_IDNT_NBR IS NOT NULL THEN TRU_PO.NO_SUBS_CVG ELSE 0 END) AS NO_TRU_PO_CVG
            ,SUM(CASE WHEN TRU_PO.HASH_IDNT_NBR IS NOT NULL THEN TRU_PO.NO_SUBS_EXC_CVG ELSE 0 END) AS NO_TRU_PO_EXC_CVG
            ,SUM(CASE WHEN TRU_PP.HASH_IDNT_NBR IS NOT NULL THEN TRU_PP.NO_SUBS ELSE 0 END) AS NO_TRU_PRE
            ,SUM(CASE WHEN TRU_PPE.HASH_IDNT_NBR IS NOT NULL THEN TRU_PPE.NO_SUBS ELSE 0 END) AS NO_TRU_PRE_EXC
            ,SUM(CASE WHEN TOL.HASH_IDNT_NBR IS NOT NULL THEN TOL.NO_SUBS ELSE 0 END) AS NO_TOL
            ,SUM(CASE WHEN TVS.HASH_IDNT_NBR IS NOT NULL THEN TVS.NO_SUBS ELSE 0 END) AS NO_TVS
            ,SUM(CASE WHEN DTN.HASH_IDNT_NBR IS NOT NULL THEN DTN.NO_SUBS_PO ELSE 0 END) AS NO_DTN_PO
            ,SUM(CASE WHEN DTN.HASH_IDNT_NBR IS NOT NULL THEN DTN.NO_SUBS_PP ELSE 0 END) AS NO_DTN_PRE
            ,SUM(CASE WHEN DTNE.HASH_IDNT_NBR IS NOT NULL THEN DTNE.NO_SUBS_PP ELSE 0 END) AS NO_DTN_PRE_EXC
            -- ,TO_CHAR('${DATE_DATE}'::DATE,'YYYYMM') AS MNTH_ID
    FROM TMP_RPT_CS_TRU_MOL_POSTPAID TRU_PO
    FULL JOIN TMP_RPT_CS_TRU_MOL_PREPAID TRU_PP
    ON  TRU_PO.HASH_IDNT_NBR = TRU_PP.HASH_IDNT_NBR
    FULL JOIN TMP_RPT_CS_TRU_TOL TOL
    ON  TRU_PO.HASH_IDNT_NBR = TOL.HASH_IDNT_NBR
    FULL JOIN TMP_RPT_CS_TRU_TVS TVS 
    ON  TRU_PO.HASH_IDNT_NBR = TVS.HASH_IDNT_NBR
    FULL JOIN TMP_RPT_CS_DTN_MOL DTN
    ON  TRU_PO.HASH_IDNT_NBR = DTN.HASH_IDNT_NBR
    FULL JOIN TMP_RPT_CS_DTN_MOL_EXC_TOUR DTNE
    ON  TRU_PO.HASH_IDNT_NBR = DTNE.HASH_IDNT_NBR
    FULL JOIN TMP_RPT_CS_TRU_MOL_PREPAID_EXC_TOUR TRU_PPE
    ON  TRU_PO.HASH_IDNT_NBR = TRU_PPE.HASH_IDNT_NBR
    GROUP BY 1
) SEGMENTED BY HASH(HASH_IDNT_NBR) ALL NODES;


/******** GROUP CATEGORY DATA ********/
/**************************************/
/* Group Category:
1.Only Product from True (All,Postpaid,Prepaid) Inc.Tourism
2.Only Product from True (All,Postpaid,Prepaid) Exc.Tourism
3.Only Product from True Exclude Convergence (All,Postpaid,Prepaid) Inc.Tourism
4.Only Product from True Exclude Convergence (All,Postpaid,Prepaid) Exc.Tourism
5.Only Product from Dtac (All,Postpaid,Prepaid) Inc.Tourism
6.Only Product from Dtac (All,Postpaid,Prepaid) Exc.Tourism
7.Merge True exc.CVG + Dtac (All,Postpaid,Prepaid) Inc.Tourism
8.Merge True exc.CVG + Dtac (All,Postpaid,Prepaid) Exc.Tourism
9.Merge True All + Dtac (All,Postpaid,Prepaid) Exc.Tourism
10.Merge True All + Dtac (All,Postpaid,Prepaid) Inc.Tourism
*/
/**************************************/
DROP TABLE IF EXISTS TMP_RPT_CS_GRP_DATA; 
CREATE LOCAL TEMPORARY TABLE TMP_RPT_CS_GRP_DATA ON COMMIT PRESERVE ROWS AS  
(
    /**************************************/
    -- 1.Only Product from True (All,Postpaid,Prepaid) Inc.Tourism
    /**************************************/
    -- 1.Only Product from True (All)
    SELECT 
            'TRUE' AS COMPANY
            ,'All' AS ACCT_TYPE
            ,'All+Inc.Tourism' AS GRP_CTGRY
            ,CASE   WHEN (NO_TRU_TOT_PO > 0 OR NO_TRU_PRE > 0) AND NO_TOL > 0 AND NO_TVS > 0 THEN 'TMH&TOL&TVS'
                    WHEN (NO_TRU_TOT_PO > 0 OR NO_TRU_PRE > 0) AND NO_TOL > 0 THEN 'TMH&TOL'
                    WHEN (NO_TRU_TOT_PO > 0 OR NO_TRU_PRE > 0) AND NO_TVS > 0 THEN 'TMH&TVS'
                    WHEN NO_TOL > 0 AND NO_TVS > 0 THEN 'TOL&TVS'
                    WHEN (NO_TRU_TOT_PO > 0 OR NO_TRU_PRE > 0) THEN 'TMH'
                    WHEN NO_TOL > 0 THEN 'TOL'
                    WHEN NO_TVS > 0 THEN 'TVS'
            END AS SUB_GRP_CTGRY
            ,COUNT(DISTINCT HASH_IDNT_NBR) AS NO_IDNT
            ,SUM(NO_TRU_TOT_PO)+SUM(NO_TRU_PRE) AS NO_TELCO
            ,SUM(NO_TOL) AS NO_TOL
            ,SUM(NO_TVS) AS NO_TVS
    FROM TMP_RPT_CS_MERGE
    WHERE NO_TRU_TOT_PO > 0
        OR NO_TRU_PRE > 0
        OR NO_TOL > 0
        OR NO_TVS > 0
    GROUP BY 1,2,3,4
    UNION ALL
    -- 1.Only Product from True (Postpaid)
    SELECT 
            'TRUE' AS COMPANY
            ,'Postpaid' AS ACCT_TYPE
            ,'All+Inc.Tourism' AS GRP_CTGRY
            ,CASE   WHEN NO_TRU_TOT_PO > 0 AND NO_TOL > 0 AND NO_TVS > 0 THEN 'TMH&TOL&TVS'
                    WHEN NO_TRU_TOT_PO > 0 AND NO_TOL > 0 THEN 'TMH&TOL'
                    WHEN NO_TRU_TOT_PO > 0 AND NO_TVS > 0 THEN 'TMH&TVS'
                    WHEN NO_TOL > 0 AND NO_TVS > 0 THEN 'TOL&TVS'
                    WHEN NO_TRU_TOT_PO > 0 THEN 'TMH'
                    WHEN NO_TOL > 0 THEN 'TOL'
                    WHEN NO_TVS > 0 THEN 'TVS'
            END AS SUB_GRP_CTGRY
            ,COUNT(DISTINCT HASH_IDNT_NBR) AS NO_IDNT
            ,SUM(NO_TRU_TOT_PO) AS NO_TELCO
            ,SUM(NO_TOL) AS NO_TOL
            ,SUM(NO_TVS) AS NO_TVS
    FROM TMP_RPT_CS_MERGE
    WHERE NO_TRU_TOT_PO > 0
        OR NO_TOL > 0
        OR NO_TVS > 0
    GROUP BY 1,2,3,4
    UNION ALL
    -- 1.Only Product from True (Prepaid)
    SELECT 
            'TRUE' AS COMPANY
            ,'Prepaid' AS ACCT_TYPE
            ,'All+Inc.Tourism' AS GRP_CTGRY
            ,CASE   WHEN NO_TRU_PRE > 0 AND NO_TOL > 0 AND NO_TVS > 0 THEN 'TMH&TOL&TVS'
                    WHEN NO_TRU_PRE > 0 AND NO_TOL > 0 THEN 'TMH&TOL'
                    WHEN NO_TRU_PRE > 0 AND NO_TVS > 0 THEN 'TMH&TVS'
                    WHEN NO_TOL > 0 AND NO_TVS > 0 THEN 'TOL&TVS'
                    WHEN NO_TRU_PRE > 0 THEN 'TMH'
                    WHEN NO_TOL > 0 THEN 'TOL'
                    WHEN NO_TVS > 0 THEN 'TVS'
            END AS SUB_GRP_CTGRY
            ,COUNT(DISTINCT HASH_IDNT_NBR) AS NO_IDNT
            ,SUM(NO_TRU_PRE) AS NO_TELCO
            ,SUM(NO_TOL) AS NO_TOL
            ,SUM(NO_TVS) AS NO_TVS
    FROM TMP_RPT_CS_MERGE
    WHERE NO_TRU_PRE > 0
        OR NO_TOL > 0
        OR NO_TVS > 0
    GROUP BY 1,2,3,4
    UNION ALL
    /**************************************/
    -- 2.Only Product from True (All,Postpaid,Prepaid) Exc.Tourism
    /**************************************/
    -- 1.Only Product from True (All)
    SELECT 
            'TRUE' AS COMPANY
            ,'All' AS ACCT_TYPE
            ,'All+Exc.Tourism' AS GRP_CTGRY
            ,CASE   WHEN (NO_TRU_TOT_PO > 0 OR NO_TRU_PRE_EXC > 0) AND NO_TOL > 0 AND NO_TVS > 0 THEN 'TMH&TOL&TVS'
                    WHEN (NO_TRU_TOT_PO > 0 OR NO_TRU_PRE_EXC > 0) AND NO_TOL > 0 THEN 'TMH&TOL'
                    WHEN (NO_TRU_TOT_PO > 0 OR NO_TRU_PRE_EXC > 0) AND NO_TVS > 0 THEN 'TMH&TVS'
                    WHEN NO_TOL > 0 AND NO_TVS > 0 THEN 'TOL&TVS'
                    WHEN (NO_TRU_TOT_PO > 0 OR NO_TRU_PRE_EXC > 0) THEN 'TMH'
                    WHEN NO_TOL > 0 THEN 'TOL'
                    WHEN NO_TVS > 0 THEN 'TVS'
            END AS SUB_GRP_CTGRY
            ,COUNT(DISTINCT HASH_IDNT_NBR) AS NO_IDNT
            ,SUM(NO_TRU_TOT_PO)+SUM(NO_TRU_PRE_EXC) AS NO_TELCO
            ,SUM(NO_TOL) AS NO_TOL
            ,SUM(NO_TVS) AS NO_TVS
    FROM TMP_RPT_CS_MERGE
    WHERE NO_TRU_TOT_PO > 0
        OR NO_TRU_PRE_EXC > 0
        OR NO_TOL > 0
        OR NO_TVS > 0
    GROUP BY 1,2,3,4
    UNION ALL
    -- 1.Only Product from True (Postpaid)
    SELECT 
            'TRUE' AS COMPANY
            ,'Postpaid' AS ACCT_TYPE
            ,'All+Exc.Tourism' AS GRP_CTGRY
            ,CASE   WHEN NO_TRU_TOT_PO > 0 AND NO_TOL > 0 AND NO_TVS > 0 THEN 'TMH&TOL&TVS'
                    WHEN NO_TRU_TOT_PO > 0 AND NO_TOL > 0 THEN 'TMH&TOL'
                    WHEN NO_TRU_TOT_PO > 0 AND NO_TVS > 0 THEN 'TMH&TVS'
                    WHEN NO_TOL > 0 AND NO_TVS > 0 THEN 'TOL&TVS'
                    WHEN NO_TRU_TOT_PO > 0 THEN 'TMH'
                    WHEN NO_TOL > 0 THEN 'TOL'
                    WHEN NO_TVS > 0 THEN 'TVS'
            END AS SUB_GRP_CTGRY
            ,COUNT(DISTINCT HASH_IDNT_NBR) AS NO_IDNT
            ,SUM(NO_TRU_TOT_PO) AS NO_TELCO
            ,SUM(NO_TOL) AS NO_TOL
            ,SUM(NO_TVS) AS NO_TVS
    FROM TMP_RPT_CS_MERGE
    WHERE NO_TRU_TOT_PO > 0
        OR NO_TOL > 0
        OR NO_TVS > 0
    GROUP BY 1,2,3,4
    UNION ALL
    -- 1.Only Product from True (Prepaid)
    SELECT 
            'TRUE' AS COMPANY
            ,'Prepaid' AS ACCT_TYPE
            ,'All+Exc.Tourism' AS GRP_CTGRY
            ,CASE   WHEN NO_TRU_PRE_EXC > 0 AND NO_TOL > 0 AND NO_TVS > 0 THEN 'TMH&TOL&TVS'
                    WHEN NO_TRU_PRE_EXC > 0 AND NO_TOL > 0 THEN 'TMH&TOL'
                    WHEN NO_TRU_PRE_EXC > 0 AND NO_TVS > 0 THEN 'TMH&TVS'
                    WHEN NO_TOL > 0 AND NO_TVS > 0 THEN 'TOL&TVS'
                    WHEN NO_TRU_PRE_EXC > 0 THEN 'TMH'
                    WHEN NO_TOL > 0 THEN 'TOL'
                    WHEN NO_TVS > 0 THEN 'TVS'
            END AS SUB_GRP_CTGRY
            ,COUNT(DISTINCT HASH_IDNT_NBR) AS NO_IDNT
            ,SUM(NO_TRU_PRE_EXC) AS NO_TELCO
            ,SUM(NO_TOL) AS NO_TOL
            ,SUM(NO_TVS) AS NO_TVS
    FROM TMP_RPT_CS_MERGE
    WHERE NO_TRU_PRE_EXC > 0
        OR NO_TOL > 0
        OR NO_TVS > 0
    GROUP BY 1,2,3,4
    UNION ALL
    /**************************************/
    -- 3.Only Product from True Exclude Convergence (All,Postpaid,Prepaid) Inc.Tourism
    /**************************************/
    -- 1.Only Product from True Exclude Convergence (All)
    SELECT 
            'TRUE' AS COMPANY
            ,'All' AS ACCT_TYPE
            ,'Exc.CVG+Inc.Tourism' AS GRP_CTGRY
            ,CASE   WHEN (NO_TRU_PO_EXC_CVG > 0 OR NO_TRU_PRE > 0) AND NO_TOL > 0 AND NO_TVS > 0 THEN 'TMH&TOL&TVS'
                    WHEN (NO_TRU_PO_EXC_CVG > 0 OR NO_TRU_PRE > 0) AND NO_TOL > 0 THEN 'TMH&TOL'
                    WHEN (NO_TRU_PO_EXC_CVG > 0 OR NO_TRU_PRE > 0) AND NO_TVS > 0 THEN 'TMH&TVS'
                    WHEN NO_TOL > 0 AND NO_TVS > 0 THEN 'TOL&TVS'
                    WHEN (NO_TRU_PO_EXC_CVG > 0 OR NO_TRU_PRE > 0) THEN 'TMH'
                    WHEN NO_TOL > 0 THEN 'TOL'
                    WHEN NO_TVS > 0 THEN 'TVS'
            END AS SUB_GRP_CTGRY
            ,COUNT(DISTINCT HASH_IDNT_NBR) AS NO_IDNT
            ,SUM(NO_TRU_PO_EXC_CVG)+SUM(NO_TRU_PRE) AS NO_TELCO
            ,SUM(NO_TOL) AS NO_TOL
            ,SUM(NO_TVS) AS NO_TVS
    FROM TMP_RPT_CS_MERGE
    WHERE NO_TRU_PO_EXC_CVG > 0
        OR NO_TRU_PRE > 0
        OR NO_TOL > 0
        OR NO_TVS > 0
    GROUP BY 1,2,3,4
    UNION ALL
    -- 1.Only Product from True Exclude Convergence (Postpaid)
    SELECT 
            'TRUE' AS COMPANY
            ,'Postpaid' AS ACCT_TYPE
            ,'Exc.CVG+Inc.Tourism' AS GRP_CTGRY
            ,CASE   WHEN NO_TRU_PO_EXC_CVG > 0 AND NO_TOL > 0 AND NO_TVS > 0 THEN 'TMH&TOL&TVS'
                    WHEN NO_TRU_PO_EXC_CVG > 0 AND NO_TOL > 0 THEN 'TMH&TOL'
                    WHEN NO_TRU_PO_EXC_CVG > 0 AND NO_TVS > 0 THEN 'TMH&TVS'
                    WHEN NO_TOL > 0 AND NO_TVS > 0 THEN 'TOL&TVS'
                    WHEN NO_TRU_PO_EXC_CVG > 0 THEN 'TMH'
                    WHEN NO_TOL > 0 THEN 'TOL'
                    WHEN NO_TVS > 0 THEN 'TVS'
            END AS SUB_GRP_CTGRY
            ,COUNT(DISTINCT HASH_IDNT_NBR) AS NO_IDNT
            ,SUM(NO_TRU_PO_EXC_CVG) AS NO_TELCO
            ,SUM(NO_TOL) AS NO_TOL
            ,SUM(NO_TVS) AS NO_TVS
    FROM TMP_RPT_CS_MERGE
    WHERE NO_TRU_PO_EXC_CVG > 0
        OR NO_TOL > 0
        OR NO_TVS > 0
    GROUP BY 1,2,3,4
    UNION ALL
    -- 2.Only Product from True Exclude Convergence (Prepaid)
    -- SELECT 
            -- 'TRUE' AS COMPANY
            -- ,'Prepaid' AS ACCT_TYPE
            -- ,'Exc. CVG' AS GRP_CTGRY
            -- ,CASE    WHEN NO_TRU_PRE > 0 AND NO_TOL > 0 AND NO_TVS > 0 THEN 'TMH&TOL&TVS'
                    -- WHEN NO_TRU_PRE > 0 AND NO_TOL > 0 THEN 'TMH&TOL'
                    -- WHEN NO_TRU_PRE > 0 AND NO_TVS > 0 THEN 'TMH&TVS'
                    -- WHEN NO_TOL > 0 AND NO_TVS > 0 THEN 'TOL&TVS'
                    -- WHEN NO_TRU_PRE > 0 THEN 'TMH'
                    -- WHEN NO_TOL > 0 THEN 'TOL'
                    -- WHEN NO_TVS > 0 THEN 'TVS'
            -- END AS SUB_GRP_CTGRY
            -- ,COUNT(DISTINCT HASH_IDNT_NBR) AS NO_IDNT
            -- ,SUM(NO_TRU_PRE) AS NO_TELCO
            -- ,SUM(NO_TOL) AS NO_TOL
            -- ,SUM(NO_TVS) AS NO_TVS
    -- FROM TMP_RPT_CS_MERGE
    -- WHERE NO_TRU_PRE > 0
        -- OR NO_TOL > 0
        -- OR NO_TVS > 0
    -- GROUP BY 1,2,3,4
    -- UNION ALL
    /**************************************/
    -- 4.Only Product from True Exclude Convergence (All,Postpaid,Prepaid) Exc.Tourism
    /**************************************/
    -- 1.Only Product from True Exclude Convergence (All)
    SELECT 
            'TRUE' AS COMPANY
            ,'All' AS ACCT_TYPE
            ,'Exc.CVG+Exc.Tourism' AS GRP_CTGRY
            ,CASE   WHEN (NO_TRU_PO_EXC_CVG > 0 OR NO_TRU_PRE_EXC > 0) AND NO_TOL > 0 AND NO_TVS > 0 THEN 'TMH&TOL&TVS'
                    WHEN (NO_TRU_PO_EXC_CVG > 0 OR NO_TRU_PRE_EXC > 0) AND NO_TOL > 0 THEN 'TMH&TOL'
                    WHEN (NO_TRU_PO_EXC_CVG > 0 OR NO_TRU_PRE_EXC > 0) AND NO_TVS > 0 THEN 'TMH&TVS'
                    WHEN NO_TOL > 0 AND NO_TVS > 0 THEN 'TOL&TVS'
                    WHEN (NO_TRU_PO_EXC_CVG > 0 OR NO_TRU_PRE_EXC > 0) THEN 'TMH'
                    WHEN NO_TOL > 0 THEN 'TOL'
                    WHEN NO_TVS > 0 THEN 'TVS'
            END AS SUB_GRP_CTGRY
            ,COUNT(DISTINCT HASH_IDNT_NBR) AS NO_IDNT
            ,SUM(NO_TRU_PO_EXC_CVG)+SUM(NO_TRU_PRE_EXC) AS NO_TELCO
            ,SUM(NO_TOL) AS NO_TOL
            ,SUM(NO_TVS) AS NO_TVS
    FROM TMP_RPT_CS_MERGE
    WHERE NO_TRU_PO_EXC_CVG > 0
        OR NO_TRU_PRE_EXC > 0
        OR NO_TOL > 0
        OR NO_TVS > 0
    GROUP BY 1,2,3,4
    UNION ALL
    -- 1.Only Product from True Exclude Convergence (Postpaid)
    SELECT 
            'TRUE' AS COMPANY
            ,'Postpaid' AS ACCT_TYPE
            ,'Exc.CVG+Exc.Tourism' AS GRP_CTGRY
            ,CASE   WHEN NO_TRU_PO_EXC_CVG > 0 AND NO_TOL > 0 AND NO_TVS > 0 THEN 'TMH&TOL&TVS'
                    WHEN NO_TRU_PO_EXC_CVG > 0 AND NO_TOL > 0 THEN 'TMH&TOL'
                    WHEN NO_TRU_PO_EXC_CVG > 0 AND NO_TVS > 0 THEN 'TMH&TVS'
                    WHEN NO_TOL > 0 AND NO_TVS > 0 THEN 'TOL&TVS'
                    WHEN NO_TRU_PO_EXC_CVG > 0 THEN 'TMH'
                    WHEN NO_TOL > 0 THEN 'TOL'
                    WHEN NO_TVS > 0 THEN 'TVS'
            END AS SUB_GRP_CTGRY
            ,COUNT(DISTINCT HASH_IDNT_NBR) AS NO_IDNT
            ,SUM(NO_TRU_PO_EXC_CVG) AS NO_TELCO
            ,SUM(NO_TOL) AS NO_TOL
            ,SUM(NO_TVS) AS NO_TVS
    FROM TMP_RPT_CS_MERGE
    WHERE NO_TRU_PO_EXC_CVG > 0
        OR NO_TOL > 0
        OR NO_TVS > 0
    GROUP BY 1,2,3,4
    UNION ALL
    /**************************************/
    -- 5.Only Product from Dtac (All,Postpaid,Prepaid) Inc.Tourism
    /**************************************/
    -- 3.Only Product from Dtac (All)
    SELECT 
            'DTN' AS COMPANY
            ,'All' AS ACCT_TYPE
            ,'All+Inc.Tourism' AS GRP_CTGRY
            ,CASE   WHEN (NO_DTN_PO > 0 OR NO_DTN_PRE > 0) AND NO_TOL > 0 AND NO_TVS > 0 THEN 'DTAC&TOL&TVS'
                    WHEN (NO_DTN_PO > 0 OR NO_DTN_PRE > 0) AND NO_TOL > 0 THEN 'DTAC&TOL'
                    WHEN (NO_DTN_PO > 0 OR NO_DTN_PRE > 0) AND NO_TVS > 0 THEN 'DTAC&TVS'
                    WHEN NO_TOL > 0 AND NO_TVS > 0 THEN 'TOL&TVS'
                    WHEN (NO_DTN_PO > 0 OR NO_DTN_PRE > 0) THEN 'DTAC'
                    WHEN NO_TOL > 0 THEN 'TOL'
                    WHEN NO_TVS > 0 THEN 'TVS'
            END AS SUB_GRP_CTGRY
            ,COUNT(DISTINCT HASH_IDNT_NBR) AS NO_IDNT
            ,SUM(NO_DTN_PO)+SUM(NO_DTN_PRE) AS NO_TELCO
            ,SUM(NO_TOL) AS NO_TOL
            ,SUM(NO_TVS) AS NO_TVS
    FROM TMP_RPT_CS_MERGE
    WHERE NO_DTN_PO > 0
        OR NO_DTN_PRE > 0
        OR NO_TOL > 0
        OR NO_TVS > 0
    GROUP BY 1,2,3,4
    UNION ALL
    -- 3.Only Product from Dtac (Postpaid)
    SELECT 
            'DTN' AS COMPANY
            ,'Postpaid' AS ACCT_TYPE
            ,'All+Inc.Tourism' AS GRP_CTGRY
            ,CASE   WHEN NO_DTN_PO > 0 AND NO_TOL > 0 AND NO_TVS > 0 THEN 'DTAC&TOL&TVS'
                    WHEN NO_DTN_PO > 0 AND NO_TOL > 0 THEN 'DTAC&TOL'
                    WHEN NO_DTN_PO > 0 AND NO_TVS > 0 THEN 'DTAC&TVS'
                    WHEN NO_TOL > 0 AND NO_TVS > 0 THEN 'TOL&TVS'
                    WHEN NO_DTN_PO > 0 THEN 'DTAC'
                    WHEN NO_TOL > 0 THEN 'TOL'
                    WHEN NO_TVS > 0 THEN 'TVS'
            END AS SUB_GRP_CTGRY
            ,COUNT(DISTINCT HASH_IDNT_NBR) AS NO_IDNT
            ,SUM(NO_DTN_PO) AS NO_TELCO
            ,SUM(NO_TOL) AS NO_TOL
            ,SUM(NO_TVS) AS NO_TVS
    FROM TMP_RPT_CS_MERGE
    WHERE NO_DTN_PO > 0
        OR NO_TOL > 0
        OR NO_TVS > 0
    GROUP BY 1,2,3,4
    UNION ALL
    -- 3.Only Product from Dtac (Prepaid)
    SELECT 
            'DTN' AS COMPANY
            ,'Prepaid' AS ACCT_TYPE
            ,'All+Inc.Tourism' AS GRP_CTGRY
            ,CASE   WHEN NO_DTN_PRE > 0 AND NO_TOL > 0 AND NO_TVS > 0 THEN 'DTAC&TOL&TVS'
                    WHEN NO_DTN_PRE > 0 AND NO_TOL > 0 THEN 'DTAC&TOL'
                    WHEN NO_DTN_PRE > 0 AND NO_TVS > 0 THEN 'DTAC&TVS'
                    WHEN NO_TOL > 0 AND NO_TVS > 0 THEN 'TOL&TVS'
                    WHEN NO_DTN_PRE > 0 THEN 'DTAC'
                    WHEN NO_TOL > 0 THEN 'TOL'
                    WHEN NO_TVS > 0 THEN 'TVS'
            END AS SUB_GRP_CTGRY
            ,COUNT(DISTINCT HASH_IDNT_NBR) AS NO_IDNT
            ,SUM(NO_DTN_PRE) AS NO_TELCO
            ,SUM(NO_TOL) AS NO_TOL
            ,SUM(NO_TVS) AS NO_TVS
    FROM TMP_RPT_CS_MERGE
    WHERE NO_DTN_PRE > 0
        OR NO_TOL > 0
        OR NO_TVS > 0
    GROUP BY 1,2,3,4
    UNION ALL
    /**************************************/
    -- 6.Only Product from Dtac (All,Postpaid,Prepaid) Exc.Tourism
    /**************************************/
    -- 3.Only Product from Dtac (All)
    SELECT 
            'DTN' AS COMPANY
            ,'All' AS ACCT_TYPE
            ,'All+Exc.Tourism' AS GRP_CTGRY
            ,CASE   WHEN (NO_DTN_PO > 0 OR NO_DTN_PRE_EXC > 0) AND NO_TOL > 0 AND NO_TVS > 0 THEN 'DTAC&TOL&TVS'
                    WHEN (NO_DTN_PO > 0 OR NO_DTN_PRE_EXC > 0) AND NO_TOL > 0 THEN 'DTAC&TOL'
                    WHEN (NO_DTN_PO > 0 OR NO_DTN_PRE_EXC > 0) AND NO_TVS > 0 THEN 'DTAC&TVS'
                    WHEN NO_TOL > 0 AND NO_TVS > 0 THEN 'TOL&TVS'
                    WHEN (NO_DTN_PO > 0 OR NO_DTN_PRE_EXC > 0) THEN 'DTAC'
                    WHEN NO_TOL > 0 THEN 'TOL'
                    WHEN NO_TVS > 0 THEN 'TVS'
            END AS SUB_GRP_CTGRY
            ,COUNT(DISTINCT HASH_IDNT_NBR) AS NO_IDNT
            ,SUM(NO_DTN_PO)+SUM(NO_DTN_PRE_EXC) AS NO_TELCO
            ,SUM(NO_TOL) AS NO_TOL
            ,SUM(NO_TVS) AS NO_TVS
    FROM TMP_RPT_CS_MERGE
    WHERE NO_DTN_PO > 0
        OR NO_DTN_PRE_EXC > 0
        OR NO_TOL > 0
        OR NO_TVS > 0
    GROUP BY 1,2,3,4
    UNION ALL
    -- 3.Only Product from Dtac (Postpaid)
    SELECT 
            'DTN' AS COMPANY
            ,'Postpaid' AS ACCT_TYPE
            ,'All+Exc.Tourism' AS GRP_CTGRY
            ,CASE   WHEN NO_DTN_PO > 0 AND NO_TOL > 0 AND NO_TVS > 0 THEN 'DTAC&TOL&TVS'
                    WHEN NO_DTN_PO > 0 AND NO_TOL > 0 THEN 'DTAC&TOL'
                    WHEN NO_DTN_PO > 0 AND NO_TVS > 0 THEN 'DTAC&TVS'
                    WHEN NO_TOL > 0 AND NO_TVS > 0 THEN 'TOL&TVS'
                    WHEN NO_DTN_PO > 0 THEN 'DTAC'
                    WHEN NO_TOL > 0 THEN 'TOL'
                    WHEN NO_TVS > 0 THEN 'TVS'
            END AS SUB_GRP_CTGRY
            ,COUNT(DISTINCT HASH_IDNT_NBR) AS NO_IDNT
            ,SUM(NO_DTN_PO) AS NO_TELCO
            ,SUM(NO_TOL) AS NO_TOL
            ,SUM(NO_TVS) AS NO_TVS
    FROM TMP_RPT_CS_MERGE
    WHERE NO_DTN_PO > 0
        OR NO_TOL > 0
        OR NO_TVS > 0
    GROUP BY 1,2,3,4
    UNION ALL
    -- 3.Only Product from Dtac (Prepaid)
    SELECT 
            'DTN' AS COMPANY
            ,'Prepaid' AS ACCT_TYPE
            ,'All+Exc.Tourism' AS GRP_CTGRY
            ,CASE   WHEN NO_DTN_PRE_EXC > 0 AND NO_TOL > 0 AND NO_TVS > 0 THEN 'DTAC&TOL&TVS'
                    WHEN NO_DTN_PRE_EXC > 0 AND NO_TOL > 0 THEN 'DTAC&TOL'
                    WHEN NO_DTN_PRE_EXC > 0 AND NO_TVS > 0 THEN 'DTAC&TVS'
                    WHEN NO_TOL > 0 AND NO_TVS > 0 THEN 'TOL&TVS'
                    WHEN NO_DTN_PRE_EXC > 0 THEN 'DTAC'
                    WHEN NO_TOL > 0 THEN 'TOL'
                    WHEN NO_TVS > 0 THEN 'TVS'
            END AS SUB_GRP_CTGRY
            ,COUNT(DISTINCT HASH_IDNT_NBR) AS NO_IDNT
            ,SUM(NO_DTN_PRE_EXC) AS NO_TELCO
            ,SUM(NO_TOL) AS NO_TOL
            ,SUM(NO_TVS) AS NO_TVS
    FROM TMP_RPT_CS_MERGE
    WHERE NO_DTN_PRE_EXC > 0
        OR NO_TOL > 0
        OR NO_TVS > 0
    GROUP BY 1,2,3,4
    UNION ALL
    /**************************************/
    -- 7.Merge True exc.CVG + Dtac (All,Postpaid,Prepaid) Inc.Tourism
    /**************************************/
    -- 4.Merge True exc.CVG + Dtac (All)
    SELECT 
            'MERGE' AS COMPANY
            ,'All' AS ACCT_TYPE
            ,'Exc.CVG+Inc.Tourism' AS GRP_CTGRY
            ,CASE   WHEN (NO_DTN_PO > 0 OR NO_DTN_PRE > 0 OR NO_TRU_PO_EXC_CVG > 0 OR NO_TRU_PRE > 0) AND NO_TOL > 0 AND NO_TVS > 0 THEN 'MOBILE&TOL&TVS'
                    WHEN (NO_DTN_PO > 0 OR NO_DTN_PRE > 0 OR NO_TRU_PO_EXC_CVG > 0 OR NO_TRU_PRE > 0) AND NO_TOL > 0 THEN 'MOBILE&TOL'
                    WHEN (NO_DTN_PO > 0 OR NO_DTN_PRE > 0 OR NO_TRU_PO_EXC_CVG > 0 OR NO_TRU_PRE > 0) AND NO_TVS > 0 THEN 'MOBILE&TVS'
                    WHEN NO_TOL > 0 AND NO_TVS > 0 THEN 'TOL&TVS'
                    WHEN (NO_DTN_PO > 0 OR NO_DTN_PRE > 0 OR NO_TRU_PO_EXC_CVG > 0 OR NO_TRU_PRE > 0) THEN 'MOBILE'
                    WHEN NO_TOL > 0 THEN 'TOL'
                    WHEN NO_TVS > 0 THEN 'TVS'
            END AS SUB_GRP_CTGRY
            ,COUNT(DISTINCT HASH_IDNT_NBR) AS NO_IDNT
            ,SUM(NO_DTN_PO)+SUM(NO_DTN_PRE)+SUM(NO_TRU_PO_EXC_CVG)+SUM(NO_TRU_PRE) AS NO_TELCO
            ,SUM(NO_TOL) AS NO_TOL
            ,SUM(NO_TVS) AS NO_TVS
    FROM TMP_RPT_CS_MERGE
    WHERE NO_DTN_PO > 0 OR NO_DTN_PRE > 0
        OR NO_TRU_PO_EXC_CVG > 0 OR NO_TRU_PRE > 0
        OR NO_TOL > 0
        OR NO_TVS > 0
    GROUP BY 1,2,3,4
    UNION ALL
    -- 4.Merge True exc.CVG + Dtac (Postpaid)
    SELECT 
            'MERGE' AS COMPANY
            ,'Postpaid' AS ACCT_TYPE
            ,'Exc.CVG+Inc.Tourism' AS GRP_CTGRY
            ,CASE   WHEN (NO_DTN_PO > 0 OR NO_TRU_PO_EXC_CVG > 0) AND NO_TOL > 0 AND NO_TVS > 0 THEN 'MOBILE&TOL&TVS'
                    WHEN (NO_DTN_PO > 0 OR NO_TRU_PO_EXC_CVG > 0) AND NO_TOL > 0 THEN 'MOBILE&TOL'
                    WHEN (NO_DTN_PO > 0 OR NO_TRU_PO_EXC_CVG > 0) AND NO_TVS > 0 THEN 'MOBILE&TVS'
                    WHEN NO_TOL > 0 AND NO_TVS > 0 THEN 'TOL&TVS'
                    WHEN (NO_DTN_PO > 0 OR NO_TRU_PO_EXC_CVG > 0) THEN 'MOBILE'
                    WHEN NO_TOL > 0 THEN 'TOL'
                    WHEN NO_TVS > 0 THEN 'TVS'
            END AS SUB_GRP_CTGRY
            ,COUNT(DISTINCT HASH_IDNT_NBR) AS NO_IDNT
            ,SUM(NO_DTN_PO)+SUM(NO_TRU_PO_EXC_CVG) AS NO_TELCO
            ,SUM(NO_TOL) AS NO_TOL
            ,SUM(NO_TVS) AS NO_TVS
    FROM TMP_RPT_CS_MERGE
    WHERE NO_DTN_PO > 0
        OR NO_TRU_PO_EXC_CVG > 0
        OR NO_TOL > 0
        OR NO_TVS > 0
    GROUP BY 1,2,3,4
    UNION ALL
    -- 4.Merge True exc.CVG + Dtac (Prepaid)
    SELECT 
            'MERGE' AS COMPANY
            ,'Prepaid' AS ACCT_TYPE
            ,'Exc.CVG+Inc.Tourism' AS GRP_CTGRY
            ,CASE   WHEN (NO_DTN_PRE > 0 OR NO_TRU_PRE > 0) AND NO_TOL > 0 AND NO_TVS > 0 THEN 'MOBILE&TOL&TVS'
                    WHEN (NO_DTN_PRE > 0 OR NO_TRU_PRE > 0) AND NO_TOL > 0 THEN 'MOBILE&TOL'
                    WHEN (NO_DTN_PRE > 0 OR NO_TRU_PRE > 0) AND NO_TVS > 0 THEN 'MOBILE&TVS'
                    WHEN NO_TOL > 0 AND NO_TVS > 0 THEN 'TOL&TVS'
                    WHEN (NO_DTN_PRE > 0 OR NO_TRU_PRE > 0) THEN 'MOBILE'
                    WHEN NO_TOL > 0 THEN 'TOL'
                    WHEN NO_TVS > 0 THEN 'TVS'
            END AS SUB_GRP_CTGRY
            ,COUNT(DISTINCT HASH_IDNT_NBR) AS NO_IDNT
            ,SUM(NO_DTN_PRE)+SUM(NO_TRU_PRE) AS NO_TELCO
            ,SUM(NO_TOL) AS NO_TOL
            ,SUM(NO_TVS) AS NO_TVS
    FROM TMP_RPT_CS_MERGE
    WHERE NO_DTN_PRE > 0
        OR NO_TRU_PRE > 0
        OR NO_TOL > 0
        OR NO_TVS > 0
    GROUP BY 1,2,3,4
    UNION ALL
    /**************************************/
    -- 8.Merge True exc.CVG + Dtac (All,Postpaid,Prepaid) Exc.Tourism
    /**************************************/
    -- 4.Merge True exc.CVG + Dtac (All)
    SELECT 
            'MERGE' AS COMPANY
            ,'All' AS ACCT_TYPE
            ,'Exc.CVG+Exc.Tourism' AS GRP_CTGRY
            ,CASE   WHEN (NO_DTN_PO > 0 OR NO_DTN_PRE_EXC > 0 OR NO_TRU_PO_EXC_CVG > 0 OR NO_TRU_PRE_EXC > 0) AND NO_TOL > 0 AND NO_TVS > 0 THEN 'MOBILE&TOL&TVS'
                    WHEN (NO_DTN_PO > 0 OR NO_DTN_PRE_EXC > 0 OR NO_TRU_PO_EXC_CVG > 0 OR NO_TRU_PRE_EXC > 0) AND NO_TOL > 0 THEN 'MOBILE&TOL'
                    WHEN (NO_DTN_PO > 0 OR NO_DTN_PRE_EXC > 0 OR NO_TRU_PO_EXC_CVG > 0 OR NO_TRU_PRE_EXC > 0) AND NO_TVS > 0 THEN 'MOBILE&TVS'
                    WHEN NO_TOL > 0 AND NO_TVS > 0 THEN 'TOL&TVS'
                    WHEN (NO_DTN_PO > 0 OR NO_DTN_PRE_EXC > 0 OR NO_TRU_PO_EXC_CVG > 0 OR NO_TRU_PRE_EXC > 0) THEN 'MOBILE'
                    WHEN NO_TOL > 0 THEN 'TOL'
                    WHEN NO_TVS > 0 THEN 'TVS'
            END AS SUB_GRP_CTGRY
            ,COUNT(DISTINCT HASH_IDNT_NBR) AS NO_IDNT
            ,SUM(NO_DTN_PO)+SUM(NO_DTN_PRE_EXC)+SUM(NO_TRU_PO_EXC_CVG)+SUM(NO_TRU_PRE_EXC) AS NO_TELCO
            ,SUM(NO_TOL) AS NO_TOL
            ,SUM(NO_TVS) AS NO_TVS
    FROM TMP_RPT_CS_MERGE
    WHERE NO_DTN_PO > 0 OR NO_DTN_PRE_EXC > 0
        OR NO_TRU_PO_EXC_CVG > 0 OR NO_TRU_PRE_EXC > 0
        OR NO_TOL > 0
        OR NO_TVS > 0
    GROUP BY 1,2,3,4
    UNION ALL
    -- 4.Merge True exc.CVG + Dtac (Postpaid)
    SELECT 
            'MERGE' AS COMPANY
            ,'Postpaid' AS ACCT_TYPE
            ,'Exc.CVG+Exc.Tourism' AS GRP_CTGRY
            ,CASE   WHEN (NO_DTN_PO > 0 OR NO_TRU_PO_EXC_CVG > 0) AND NO_TOL > 0 AND NO_TVS > 0 THEN 'MOBILE&TOL&TVS'
                    WHEN (NO_DTN_PO > 0 OR NO_TRU_PO_EXC_CVG > 0) AND NO_TOL > 0 THEN 'MOBILE&TOL'
                    WHEN (NO_DTN_PO > 0 OR NO_TRU_PO_EXC_CVG > 0) AND NO_TVS > 0 THEN 'MOBILE&TVS'
                    WHEN NO_TOL > 0 AND NO_TVS > 0 THEN 'TOL&TVS'
                    WHEN (NO_DTN_PO > 0 OR NO_TRU_PO_EXC_CVG > 0) THEN 'MOBILE'
                    WHEN NO_TOL > 0 THEN 'TOL'
                    WHEN NO_TVS > 0 THEN 'TVS'
            END AS SUB_GRP_CTGRY
            ,COUNT(DISTINCT HASH_IDNT_NBR) AS NO_IDNT
            ,SUM(NO_DTN_PO)+SUM(NO_TRU_PO_EXC_CVG) AS NO_TELCO
            ,SUM(NO_TOL) AS NO_TOL
            ,SUM(NO_TVS) AS NO_TVS
    FROM TMP_RPT_CS_MERGE
    WHERE NO_DTN_PO > 0
        OR NO_TRU_PO_EXC_CVG > 0
        OR NO_TOL > 0
        OR NO_TVS > 0
    GROUP BY 1,2,3,4
    UNION ALL
    -- 4.Merge True exc.CVG + Dtac (Prepaid)
    SELECT 
            'MERGE' AS COMPANY
            ,'Prepaid' AS ACCT_TYPE
            ,'Exc.CVG+Exc.Tourism' AS GRP_CTGRY
            ,CASE   WHEN (NO_DTN_PRE_EXC > 0 OR NO_TRU_PRE_EXC > 0) AND NO_TOL > 0 AND NO_TVS > 0 THEN 'MOBILE&TOL&TVS'
                    WHEN (NO_DTN_PRE_EXC > 0 OR NO_TRU_PRE_EXC > 0) AND NO_TOL > 0 THEN 'MOBILE&TOL'
                    WHEN (NO_DTN_PRE_EXC > 0 OR NO_TRU_PRE_EXC > 0) AND NO_TVS > 0 THEN 'MOBILE&TVS'
                    WHEN NO_TOL > 0 AND NO_TVS > 0 THEN 'TOL&TVS'
                    WHEN (NO_DTN_PRE_EXC > 0 OR NO_TRU_PRE_EXC > 0) THEN 'MOBILE'
                    WHEN NO_TOL > 0 THEN 'TOL'
                    WHEN NO_TVS > 0 THEN 'TVS'
            END AS SUB_GRP_CTGRY
            ,COUNT(DISTINCT HASH_IDNT_NBR) AS NO_IDNT
            ,SUM(NO_DTN_PRE_EXC)+SUM(NO_TRU_PRE_EXC) AS NO_TELCO
            ,SUM(NO_TOL) AS NO_TOL
            ,SUM(NO_TVS) AS NO_TVS
    FROM TMP_RPT_CS_MERGE
    WHERE NO_DTN_PRE_EXC > 0
        OR NO_TRU_PRE_EXC > 0
        OR NO_TOL > 0
        OR NO_TVS > 0
    GROUP BY 1,2,3,4

	UNION ALL
 /**************************************/
    -- 9.Merge True All + Dtac (All,Postpaid,Prepaid) Exc.Tourism
    /**************************************/
    -- 4.Merge True All + Dtac (All)
    SELECT 
            'MERGE' AS COMPANY
            ,'All' AS ACCT_TYPE
            ,'All+Exc.Tourism' AS GRP_CTGRY
            ,CASE   WHEN (NO_DTN_PO > 0 OR NO_DTN_PRE_EXC > 0 OR NO_TRU_TOT_PO > 0 OR NO_TRU_PRE_EXC > 0) AND NO_TOL > 0 AND NO_TVS > 0 THEN 'MOBILE&TOL&TVS'
                    WHEN (NO_DTN_PO > 0 OR NO_DTN_PRE_EXC > 0 OR NO_TRU_TOT_PO > 0 OR NO_TRU_PRE_EXC > 0) AND NO_TOL > 0 THEN 'MOBILE&TOL'
                    WHEN (NO_DTN_PO > 0 OR NO_DTN_PRE_EXC > 0 OR NO_TRU_TOT_PO > 0 OR NO_TRU_PRE_EXC > 0) AND NO_TVS > 0 THEN 'MOBILE&TVS'
                    WHEN NO_TOL > 0 AND NO_TVS > 0 THEN 'TOL&TVS'
                    WHEN (NO_DTN_PO > 0 OR NO_DTN_PRE_EXC > 0 OR NO_TRU_TOT_PO > 0 OR NO_TRU_PRE_EXC > 0) THEN 'MOBILE'
                    WHEN NO_TOL > 0 THEN 'TOL'
                    WHEN NO_TVS > 0 THEN 'TVS'
            END AS SUB_GRP_CTGRY
            ,COUNT(DISTINCT HASH_IDNT_NBR) AS NO_IDNT
            ,SUM(NO_DTN_PO)+SUM(NO_DTN_PRE_EXC)+SUM(NO_TRU_TOT_PO)+SUM(NO_TRU_PRE_EXC) AS NO_TELCO
            ,SUM(NO_TOL) AS NO_TOL
            ,SUM(NO_TVS) AS NO_TVS
    FROM TMP_RPT_CS_MERGE
    WHERE NO_DTN_PO > 0 OR NO_DTN_PRE_EXC > 0
        OR NO_TRU_TOT_PO > 0 OR NO_TRU_PRE_EXC > 0
        OR NO_TOL > 0
        OR NO_TVS > 0
    GROUP BY 1,2,3,4
    UNION ALL
    -- 4.Merge True All + Dtac (Postpaid)
    SELECT 
            'MERGE' AS COMPANY
            ,'Postpaid' AS ACCT_TYPE
            ,'All+Exc.Tourism' AS GRP_CTGRY
            ,CASE   WHEN (NO_DTN_PO > 0 OR NO_TRU_TOT_PO > 0) AND NO_TOL > 0 AND NO_TVS > 0 THEN 'MOBILE&TOL&TVS'
                    WHEN (NO_DTN_PO > 0 OR NO_TRU_TOT_PO > 0) AND NO_TOL > 0 THEN 'MOBILE&TOL'
                    WHEN (NO_DTN_PO > 0 OR NO_TRU_TOT_PO > 0) AND NO_TVS > 0 THEN 'MOBILE&TVS'
                    WHEN NO_TOL > 0 AND NO_TVS > 0 THEN 'TOL&TVS'
                    WHEN (NO_DTN_PO > 0 OR NO_TRU_TOT_PO > 0) THEN 'MOBILE'
                    WHEN NO_TOL > 0 THEN 'TOL'
                    WHEN NO_TVS > 0 THEN 'TVS'
            END AS SUB_GRP_CTGRY
            ,COUNT(DISTINCT HASH_IDNT_NBR) AS NO_IDNT
            ,SUM(NO_DTN_PO)+SUM(NO_TRU_TOT_PO) AS NO_TELCO
            ,SUM(NO_TOL) AS NO_TOL
            ,SUM(NO_TVS) AS NO_TVS
    FROM TMP_RPT_CS_MERGE
    WHERE NO_DTN_PO > 0
        OR NO_TRU_TOT_PO > 0
        OR NO_TOL > 0
        OR NO_TVS > 0
    GROUP BY 1,2,3,4
    UNION ALL
    -- 4.Merge True exc.CVG + Dtac (Prepaid)
    SELECT 
            'MERGE' AS COMPANY
            ,'Prepaid' AS ACCT_TYPE
            ,'All+Exc.Tourism' AS GRP_CTGRY
            ,CASE   WHEN (NO_DTN_PRE_EXC > 0 OR NO_TRU_PRE_EXC > 0) AND NO_TOL > 0 AND NO_TVS > 0 THEN 'MOBILE&TOL&TVS'
                    WHEN (NO_DTN_PRE_EXC > 0 OR NO_TRU_PRE_EXC > 0) AND NO_TOL > 0 THEN 'MOBILE&TOL'
                    WHEN (NO_DTN_PRE_EXC > 0 OR NO_TRU_PRE_EXC > 0) AND NO_TVS > 0 THEN 'MOBILE&TVS'
                    WHEN NO_TOL > 0 AND NO_TVS > 0 THEN 'TOL&TVS'
                    WHEN (NO_DTN_PRE_EXC > 0 OR NO_TRU_PRE_EXC > 0) THEN 'MOBILE'
                    WHEN NO_TOL > 0 THEN 'TOL'
                    WHEN NO_TVS > 0 THEN 'TVS'
            END AS SUB_GRP_CTGRY
            ,COUNT(DISTINCT HASH_IDNT_NBR) AS NO_IDNT
            ,SUM(NO_DTN_PRE_EXC)+SUM(NO_TRU_PRE_EXC) AS NO_TELCO
            ,SUM(NO_TOL) AS NO_TOL
            ,SUM(NO_TVS) AS NO_TVS
    FROM TMP_RPT_CS_MERGE
    WHERE NO_DTN_PRE_EXC > 0
        OR NO_TRU_PRE_EXC > 0
        OR NO_TOL > 0
        OR NO_TVS > 0
    GROUP BY 1,2,3,4
	UNION ALL
    /**************************************/
    -- 10.Merge True All + Dtac (All,Postpaid,Prepaid) Inc.Tourism
    /**************************************/
    -- 4.Merge True All + Dtac (All)
    SELECT 
            'MERGE' AS COMPANY
            ,'All' AS ACCT_TYPE
            ,'All+Inc.Tourism' AS GRP_CTGRY
            ,CASE   WHEN (NO_DTN_PO > 0 OR NO_DTN_PRE > 0 OR NO_TRU_TOT_PO > 0 OR NO_TRU_PRE > 0) AND NO_TOL > 0 AND NO_TVS > 0 THEN 'MOBILE&TOL&TVS'
                    WHEN (NO_DTN_PO > 0 OR NO_DTN_PRE > 0 OR NO_TRU_TOT_PO > 0 OR NO_TRU_PRE > 0) AND NO_TOL > 0 THEN 'MOBILE&TOL'
                    WHEN (NO_DTN_PO > 0 OR NO_DTN_PRE > 0 OR NO_TRU_TOT_PO > 0 OR NO_TRU_PRE > 0) AND NO_TVS > 0 THEN 'MOBILE&TVS'
                    WHEN NO_TOL > 0 AND NO_TVS > 0 THEN 'TOL&TVS'
                    WHEN (NO_DTN_PO > 0 OR NO_DTN_PRE > 0 OR NO_TRU_TOT_PO > 0 OR NO_TRU_PRE > 0) THEN 'MOBILE'
                    WHEN NO_TOL > 0 THEN 'TOL'
                    WHEN NO_TVS > 0 THEN 'TVS'
            END AS SUB_GRP_CTGRY
            ,COUNT(DISTINCT HASH_IDNT_NBR) AS NO_IDNT
            ,SUM(NO_DTN_PO)+SUM(NO_DTN_PRE)+SUM(NO_TRU_TOT_PO)+SUM(NO_TRU_PRE) AS NO_TELCO
            ,SUM(NO_TOL) AS NO_TOL
            ,SUM(NO_TVS) AS NO_TVS
    FROM TMP_RPT_CS_MERGE
    WHERE NO_DTN_PO > 0 OR NO_DTN_PRE > 0
        OR NO_TRU_TOT_PO > 0 OR NO_TRU_PRE > 0
        OR NO_TOL > 0
        OR NO_TVS > 0
    GROUP BY 1,2,3,4
    UNION ALL
    -- 4.Merge True All + Dtac (Postpaid)
    SELECT 
            'MERGE' AS COMPANY
            ,'Postpaid' AS ACCT_TYPE
            ,'All+Inc.Tourism' AS GRP_CTGRY
            ,CASE   WHEN (NO_DTN_PO > 0 OR NO_TRU_TOT_PO > 0) AND NO_TOL > 0 AND NO_TVS > 0 THEN 'MOBILE&TOL&TVS'
                    WHEN (NO_DTN_PO > 0 OR NO_TRU_TOT_PO > 0) AND NO_TOL > 0 THEN 'MOBILE&TOL'
                    WHEN (NO_DTN_PO > 0 OR NO_TRU_TOT_PO > 0) AND NO_TVS > 0 THEN 'MOBILE&TVS'
                    WHEN NO_TOL > 0 AND NO_TVS > 0 THEN 'TOL&TVS'
                    WHEN (NO_DTN_PO > 0 OR NO_TRU_TOT_PO > 0) THEN 'MOBILE'
                    WHEN NO_TOL > 0 THEN 'TOL'
                    WHEN NO_TVS > 0 THEN 'TVS'
            END AS SUB_GRP_CTGRY
            ,COUNT(DISTINCT HASH_IDNT_NBR) AS NO_IDNT
            ,SUM(NO_DTN_PO)+SUM(NO_TRU_TOT_PO) AS NO_TELCO
            ,SUM(NO_TOL) AS NO_TOL
            ,SUM(NO_TVS) AS NO_TVS
    FROM TMP_RPT_CS_MERGE
    WHERE NO_DTN_PO > 0
        OR NO_TRU_TOT_PO > 0
        OR NO_TOL > 0
        OR NO_TVS > 0
    GROUP BY 1,2,3,4
    UNION ALL
    -- 4.Merge True All + Dtac (Prepaid)
    SELECT 
            'MERGE' AS COMPANY
            ,'Prepaid' AS ACCT_TYPE
            ,'All+Inc.Tourism' AS GRP_CTGRY
            ,CASE   WHEN (NO_DTN_PRE > 0 OR NO_TRU_PRE > 0) AND NO_TOL > 0 AND NO_TVS > 0 THEN 'MOBILE&TOL&TVS'
                    WHEN (NO_DTN_PRE > 0 OR NO_TRU_PRE > 0) AND NO_TOL > 0 THEN 'MOBILE&TOL'
                    WHEN (NO_DTN_PRE > 0 OR NO_TRU_PRE > 0) AND NO_TVS > 0 THEN 'MOBILE&TVS'
                    WHEN NO_TOL > 0 AND NO_TVS > 0 THEN 'TOL&TVS'
                    WHEN (NO_DTN_PRE > 0 OR NO_TRU_PRE > 0) THEN 'MOBILE'
                    WHEN NO_TOL > 0 THEN 'TOL'
                    WHEN NO_TVS > 0 THEN 'TVS'
            END AS SUB_GRP_CTGRY
            ,COUNT(DISTINCT HASH_IDNT_NBR) AS NO_IDNT
            ,SUM(NO_DTN_PRE)+SUM(NO_TRU_PRE) AS NO_TELCO
            ,SUM(NO_TOL) AS NO_TOL
            ,SUM(NO_TVS) AS NO_TVS
    FROM TMP_RPT_CS_MERGE
    WHERE NO_DTN_PRE > 0
        OR NO_TRU_PRE > 0
        OR NO_TOL > 0
        OR NO_TVS > 0
    GROUP BY 1,2,3,4
)

/**************************************/
/******** DROP DATA AND INSERT ********/
/**************************************/

--STEP 1 DELETE BEFORE INSERT DATA TO TABLE--
SELECT DROP_PARTITIONS ('${DB_RPT}.RPT_AGG_CROSS_SELL_M',TO_NUMBER(TO_CHAR('${DATE_DATE}'::DATE, 'YYYYMM')),TO_NUMBER(TO_CHAR('${DATE_DATE}'::DATE, 'YYYYMM')));


--STEP 2 INSERT DATA TO TABLE EDWRPT.RPT_AGG_CROSS_SELL--
INSERT INTO ${DB_RPT}.RPT_AGG_CROSS_SELL_M
(
    MNTH_ID
    ,COMPANY
    ,ACCT_TYPE
    ,GRP_CTGRY
    ,SUB_GRP_CTGRY
    ,NO_IDNT
    ,NO_TELCO
    ,NO_TOL
    ,NO_TVS
    ,KEY
    ,'VCDMPF_RPT_AGG_CROSS_SELL_M' AS PROCESS_NAME
    ,VC_DATA_MTH
    ,VC_LOAD_DT
)
(
    SELECT
            TO_NUMBER(TO_CHAR('${DATE_DATE}'::DATE, 'YYYYMM')) AS MNTH_ID
            ,COMPANY
            ,ACCT_TYPE
            ,GRP_CTGRY
            ,SUB_GRP_CTGRY
            ,NO_IDNT
            ,NO_TELCO
            ,NO_TOL
            ,NO_TVS
            ,CASE   WHEN SUB_GRP_CTGRY = 'TVS' THEN 'P001'
                    WHEN SUB_GRP_CTGRY IN ('MOBILE&TVS','TMH&TVS','DTAC&TVS') THEN 'P002'
                    WHEN SUB_GRP_CTGRY IN ('MOBILE','TMH','DTAC') THEN 'P003'
                    WHEN SUB_GRP_CTGRY IN ('MOBILE&TOL','TMH&TOL','DTAC&TOL') THEN 'P004'
                    WHEN SUB_GRP_CTGRY = 'TOL' THEN 'P005'
                    WHEN SUB_GRP_CTGRY = 'TOL&TVS' THEN 'P006'
                    WHEN SUB_GRP_CTGRY IN ('MOBILE&TOL&TVS','TMH&TOL&TVS','DTAC&TOL&TVS') THEN 'P007'
            END AS KEY
            ,TO_NUMBER(TO_CHAR('${DATE_DATE}'::DATE, 'YYYYMM')) AS VC_DATA_MTH
            ,CURRENT_TIMESTAMP AS VC_LOAD_DT
    FROM TMP_RPT_CS_GRP_DATA
    UNION ALL
    SELECT 
            TO_NUMBER(TO_CHAR('${DATE_DATE}'::DATE, 'YYYYMM')) AS MNTH_ID
            ,COMPANY
            ,ACCT_TYPE
            ,GRP_CTGRY
            ,'Total TMH' AS SUB_GRP_CTGRY
            ,SUM(NO_IDNT) AS NO_IDNT
            ,SUM(NO_TELCO) AS NO_TELCO
            ,0 AS NO_TOL
            ,0 AS NO_TVS
            ,'P011' AS KEY
            ,TO_NUMBER(TO_CHAR('${DATE_DATE}'::DATE, 'YYYYMM')) AS VC_DATA_MTH
            ,CURRENT_TIMESTAMP AS VC_LOAD_DT
    FROM TMP_RPT_CS_GRP_DATA
    WHERE SUB_GRP_CTGRY LIKE '%TMH%'
    GROUP BY 1,2,3,4
    UNION ALL
    SELECT 
            TO_NUMBER(TO_CHAR('${DATE_DATE}'::DATE, 'YYYYMM')) AS MNTH_ID
            ,COMPANY
            ,ACCT_TYPE
            ,GRP_CTGRY
            ,'Total DTAC' AS SUB_GRP_CTGRY
            ,SUM(NO_IDNT) AS NO_IDNT
            ,SUM(NO_TELCO) AS NO_TELCO
            ,0 AS NO_TOL
            ,0 AS NO_TVS
            ,'P011' AS KEY
            ,TO_NUMBER(TO_CHAR('${DATE_DATE}'::DATE, 'YYYYMM')) AS VC_DATA_MTH
            ,CURRENT_TIMESTAMP AS VC_LOAD_DT
    FROM TMP_RPT_CS_GRP_DATA
    WHERE SUB_GRP_CTGRY LIKE '%DTAC%'
    GROUP BY 1,2,3,4,5
    UNION ALL
    SELECT 
            TO_NUMBER(TO_CHAR('${DATE_DATE}'::DATE, 'YYYYMM')) AS MNTH_ID
            ,COMPANY
            ,ACCT_TYPE
            ,GRP_CTGRY
            ,'Total MOBILE' AS SUB_GRP_CTGRY
            ,SUM(NO_IDNT) AS NO_IDNT
            ,SUM(NO_TELCO) AS NO_TELCO
            ,0 AS NO_TOL
            ,0 AS NO_TVS
            ,'P011' AS KEY
            ,TO_NUMBER(TO_CHAR('${DATE_DATE}'::DATE, 'YYYYMM')) AS VC_DATA_MTH
            ,CURRENT_TIMESTAMP AS VC_LOAD_DT
    FROM TMP_RPT_CS_GRP_DATA
    WHERE SUB_GRP_CTGRY LIKE '%MOBILE%'
    GROUP BY 1,2,3,4
    UNION ALL
    SELECT 
            TO_NUMBER(TO_CHAR('${DATE_DATE}'::DATE, 'YYYYMM')) AS MNTH_ID
            ,COMPANY
            ,ACCT_TYPE
            ,GRP_CTGRY
            ,'Total TOL' AS SUB_GRP_CTGRY
            ,SUM(NO_IDNT) AS NO_IDNT
            ,0 AS NO_TELCO
            ,SUM(NO_TOL) AS NO_TOL
            ,0 AS NO_TVS
            ,'P012' AS KEY
            ,TO_NUMBER(TO_CHAR('${DATE_DATE}'::DATE, 'YYYYMM')) AS VC_DATA_MTH
            ,CURRENT_TIMESTAMP AS VC_LOAD_DT
    FROM TMP_RPT_CS_GRP_DATA
    WHERE SUB_GRP_CTGRY LIKE '%TOL%'
    GROUP BY 1,2,3,4,5
    UNION ALL
    SELECT 
            TO_NUMBER(TO_CHAR('${DATE_DATE}'::DATE, 'YYYYMM')) AS MNTH_ID
            ,COMPANY
            ,ACCT_TYPE
            ,GRP_CTGRY
            ,'Total TVS' AS SUB_GRP_CTGRY
            ,SUM(NO_IDNT) AS NO_IDNT
            ,0 AS NO_TELCO
            ,0 AS NO_TOL
            ,SUM(NO_TVS) AS NO_TVS
            ,'P013' AS KEY
            ,TO_NUMBER(TO_CHAR('${DATE_DATE}'::DATE, 'YYYYMM')) AS VC_DATA_MTH
            ,CURRENT_TIMESTAMP AS VC_LOAD_DT
    FROM TMP_RPT_CS_GRP_DATA
    WHERE SUB_GRP_CTGRY LIKE '%TVS%'
    GROUP BY 1,2,3,4
)
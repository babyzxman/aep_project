/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_CP_DIM_LIFESTAGE_MONTHLY.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_VCDM_CP_DIM_LIFESTAGE_MONTHLY
#  Developer       :  Nattaya P.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    : EDWACS.CP_DIM_LIFESTAGE_SNAP_MTH
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDWACS
#      ${DB_COMMON}   =  EDWACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Nattaya.P           2024-08-29      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/   

 --STEP 1 DELETE BEFORE INSERT DATA TO TABLE--
SELECT DROP_PARTITIONS ('EDWACS.CP_DIM_LIFESTAGE_SNAP_MTH','${MNTH_ID}'::INT,'${MNTH_ID}'::INT);

 --STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDWACS.CP_DIM_LIFESTAGE_SNAP_MTH(MNTH_ID,PROD_KEY,ACCT_TYPE_CD,FINAL_AGE,LIFESTAGE,OUTG_USER_FLAG,SOURCE,VC_SYN_DATE)

----- TRUE -----------------
WITH TRU_SNP_LIFESTAGE_AGE AS (
    --POSTPAY
    SELECT
        TO_NUMBER(TO_CHAR(ADD_MONTHS('${DATE_DATE}'::DATE,-1), 'YYYYMM')) AS MNTH_ID,
        DP.PROD_KEY,
        DP.REF_RESRE_NBR AS MSISDN,
        DC.IDNT_NBR AS ID_CARD,
        DC.IDNT_TYP,
        1 AS ACCT_TYPE_CD,
        'Mass SIM' AS SIM_TYPE,
        'Y' AS OUTG_USER_FLAG,
        DATEDIFF('year', DC.BRTH_DATE, '${DATE_DATE}'::DATE) AS AGE
    FROM EDWOACS.TRU_DIM_PROD DP
    INNER JOIN EDWOACS.TRU_DIM_ACCT DA 
        ON DP.CUST_ACCT_KEY = DA.CUST_ACCT_KEY
        AND DP.VC_PAR_KEY = DA.VC_PAR_KEY
        AND DA.ACCT_TYP = 'I'
    LEFT JOIN EDWOACS.TRU_DIM_CUST DC
        ON COALESCE(DP.CUST_KEY, DP.CUST_BAGG_KEY) = DC.CUST_KEY
        AND DP.VC_PAR_KEY = DC.VC_PAR_KEY
    WHERE DP.VC_PAR_KEY = LAST_DAY(ADD_MONTHS('${DATE_DATE}'::DATE, -1))
    AND DP.PROD_TYP_CD = 1
    AND DP.DWH_PROD_STAT IN ('A', 'D', 'E')
    AND DP.PROD_CTGRY = 'Postpay'

    UNION ALL

    --PREPAY
    SELECT
        TO_NUMBER(TO_CHAR(ADD_MONTHS('${DATE_DATE}'::DATE, -1), 'YYYYMM')) AS MNTH_ID,
        DP.PROD_KEY,
        DP.REF_RESRE_NBR AS MSISDN,
        DC.IDNT_NBR AS ID_CARD,
        DC.IDNT_TYP,
        0 AS ACCT_TYPE_CD,
        DPO.PROD_OFR_SGMNT || ' SIM' AS SIM_TYPE,
        CASE WHEN KPI.DATA_KB > 0 OR KPI.CALL_OUT > 0 THEN 'Y' ELSE 'N' END AS OUTG_USER_FLAG,
        DATEDIFF('year', DC.BRTH_DATE, '${DATE_DATE}'::DATE) AS AGE
    FROM EDWOACS.TRU_DIM_PROD DP
    LEFT JOIN EDWOACS.TRU_DIM_CUST DC
        ON COALESCE(DP.CUST_KEY, DP.CUST_BAGG_KEY) = DC.CUST_KEY
        AND DP.VC_PAR_KEY = DC.VC_PAR_KEY
    LEFT JOIN EDWOACS.TRU_DIM_PROD_OFFER DPO 
        ON DP.CUR_PP_KEY = DPO.PROD_OFR_KEY
    LEFT JOIN (
    	SELECT * FROM (
        SELECT PROD_KEY, SUM_MKT_ONNET_VOICE_MO_DUR_SEC_L30D + SUM_MKT_OFFNET_VOICE_MO_DUR_SEC_L30D AS CALL_OUT,
               SUM_UPLOAD_VOLUME_KB_L30D + SUM_DOWNLOAD_VOLUME_KB_L30D AS DATA_KB, VC_PAR_KEY,
               ROW_NUMBER() OVER (PARTITION BY PROD_KEY ORDER BY VC_PAR_KEY DESC) ROW_NO
        FROM EDWOACS.TRU_DIM_PROD_KPI 
        WHERE VC_PAR_KEY >= ADD_MONTHS(TRUNC('${DATE_DATE}'::DATE, 'MONTH'), -1)
        AND VC_PAR_KEY < TRUNC('${DATE_DATE}'::DATE, 'MONTH')
        AND PROD_CTGRY = 'Prepay')A
        WHERE ROW_NO = 1
    ) KPI
    ON DP.PROD_KEY = KPI.PROD_KEY
    WHERE DP.VC_PAR_KEY = LAST_DAY(ADD_MONTHS('${DATE_DATE}'::DATE, -1))
    AND DP.PROD_TYP_CD = 1
    AND DP.DWH_PROD_STAT IN ('A', 'D', 'E')
    AND DP.PROD_CTGRY = 'Prepay'
),
TRU_TEMP AS (
    SELECT 
        MNTH_ID,
        PROD_KEY,
        ACCT_TYPE_CD,
        SUB_ACTV.COUNT_SUB_ACTV,
        CASE WHEN (SUB_ACTV.COUNT_SUB_ACTV <= 10 OR SUB_ACTV.COUNT_SUB_ACTV IS NULL) 
             AND TSLA.IDNT_TYP = 'Thai ID' 
             AND (TSLA.AGE BETWEEN 7 AND 100) THEN TSLA.AGE
        END AS FINAL_AGE,
        OUTG_USER_FLAG,
        SIM_TYPE
    FROM TRU_SNP_LIFESTAGE_AGE TSLA
    LEFT JOIN (
        SELECT ID_CARD, COUNT(DISTINCT CASE WHEN OUTG_USER_FLAG = 'Y' THEN PROD_KEY END) AS COUNT_SUB_ACTV 
        FROM TRU_SNP_LIFESTAGE_AGE  
        GROUP BY ID_CARD
    ) SUB_ACTV
    ON TSLA.ID_CARD = SUB_ACTV.ID_CARD
)
SELECT 
    MNTH_ID,
    PROD_KEY,
    ACCT_TYPE_CD,
    FINAL_AGE,
    CASE WHEN ACCT_TYPE_CD = 0 AND SIM_TYPE IN ('Migrant SIM', 'Tourist SIM') THEN SIM_TYPE
         WHEN FINAL_AGE BETWEEN 7 AND 12 THEN '01.Kid'
         WHEN FINAL_AGE BETWEEN 13 AND 17 THEN '02.Teenager'
         WHEN FINAL_AGE BETWEEN 18 AND 24 THEN '03.University'
         WHEN FINAL_AGE BETWEEN 25 AND 34 THEN '04.Start Career'
         WHEN FINAL_AGE BETWEEN 35 AND 44 THEN '05.Professional'
         WHEN FINAL_AGE BETWEEN 45 AND 54 THEN '06.Senior Professional'
         WHEN FINAL_AGE BETWEEN 55 AND 64 THEN '07.Pre-Retire'
         WHEN FINAL_AGE BETWEEN 65 AND 95 THEN '08.Retirement'
         ELSE '09.Unidentify' 
    END AS LIFESTAGE,
    OUTG_USER_FLAG,
    'TRUE' AS SOURCE,
    CURRENT_TIMESTAMP  VC_SYN_DATE
FROM TRU_TEMP

---------------------------------------------------------------------------
UNION ALL
---------------------------------------------------------------------------
----- DTAC -----------------
(
WITH DTN_SUB AS (
    SELECT
        TO_NUMBER(TO_CHAR(ADD_MONTHS('${DATE_DATE}'::DATE, -1), 'YYYYMM')) AS MNTH_ID,
        A.SUBR_ID AS PROD_KEY,
        B.CUST_IDFCN_TYPE_NM AS ID_TYPE,
        B.CUST_IDFCN_NUM AS DTN_IDNT_NBR,
        DATEDIFF(YEAR, B.CUST_BIRTH_DT, '${DATE_DATE}'::DATE) AS AGE,
        A.ACCT_TYPE_CD,
        CASE 
            WHEN A.ACCT_TYPE_CD = 0 THEN A.SIM_TYPE
            ELSE 'Mass SIM'
        END AS SIM_TYPE,
        CASE 
            WHEN A.ACCT_TYPE_CD = 1 OR (A.ACCT_TYPE_CD = 0 AND A.OUTG_USR_FLG = 'Y') THEN 'Y'
            ELSE 'N'
        END AS OUTG_USER_FLAG
    FROM EDWOACS.DTN_SNP_DAIL_SUBR_PROFL A --EDWOACS.DTN_SNP_MNTH_SUBR_ANLS A เดือนยังไม่อัพเดท
    LEFT JOIN EDWOACS.DTN_SNP_CUSTOMER B --EDWOACS.DTN_MNTH_SNP_CUSTOMER B 
        ON A.ACCT_ID = B.PARTY_ID
        AND A.VC_PAR_KEY = B.VC_PAR_KEY
		--AND A.MNTH_ID = B.MNTH_ID
    WHERE A.VC_PAR_KEY = LAST_DAY(ADD_MONTHS('${DATE_DATE}'::DATE, -1))
    AND A.ACCT_TYPE_CD IN (0, 1)
    AND A.CCB_STAT_CD IN ('A', 'S')
    AND A.ACCT_CLASS_CD = 'I'
    AND A.SBSCRPN_CLASS_CD = 'N'
),
DTN_AGE AS (
    SELECT 
        A.*,
        CASE 
            WHEN (B.SUB_ACTV <= 10 OR B.SUB_ACTV IS NULL) 
                 AND A.ID_TYPE = 'บัตรประชาชน' 
                 AND (A.AGE BETWEEN 7 AND 100) THEN A.AGE
        END AS FINAL_AGE
    FROM DTN_SUB A
    LEFT JOIN (
        SELECT DTN_IDNT_NBR, COUNT(DISTINCT CASE WHEN OUTG_USER_FLAG = 'Y' THEN PROD_KEY END) AS SUB_ACTV 
        FROM DTN_SUB 
        GROUP BY DTN_IDNT_NBR
    ) B 
        ON A.DTN_IDNT_NBR = B.DTN_IDNT_NBR
)
SELECT 
    MNTH_ID,
    PROD_KEY,
    ACCT_TYPE_CD,
    FINAL_AGE,
    CASE 
        WHEN ACCT_TYPE_CD = 0 AND SIM_TYPE IN ('Migrant SIM', 'Tourist SIM') THEN SIM_TYPE
        WHEN FINAL_AGE BETWEEN 7 AND 12 THEN '01.Kid'
        WHEN FINAL_AGE BETWEEN 13 AND 17 THEN '02.Teenager'
        WHEN FINAL_AGE BETWEEN 18 AND 24 THEN '03.University'
        WHEN FINAL_AGE BETWEEN 25 AND 34 THEN '04.Start Career'
        WHEN FINAL_AGE BETWEEN 35 AND 44 THEN '05.Professional'
        WHEN FINAL_AGE BETWEEN 45 AND 54 THEN '06.Senior Professional'
        WHEN FINAL_AGE BETWEEN 55 AND 64 THEN '07.Pre-Retire'
        WHEN FINAL_AGE BETWEEN 65 AND 95 THEN '08.Retirement'
        ELSE '09.Unidentify' 
    END AS LIFESTAGE,
    OUTG_USER_FLAG,
    'DTN' AS SOURCE,
    CURRENT_TIMESTAMP  VC_SYN_DATE
FROM DTN_AGE
);
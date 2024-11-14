/*#######################################################################
#  Script          :  Transform_OLAP_VCDM_VCDM_AGG_PREP_GA_SUBS_DAILY.sql
#  Project         :  DTAC - AEP
#  Process name    :  VCDM_AGG_PREP_GA_SUBS_DAILY
#  Developer       :  KIRTTIPHOOM T.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  EDWRPT.AGG_PREP_GA_SUBS_DAILY
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDWACS
#      ${DB_COMMON}   =  EDWACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       KIRTTIPHOOM T.          2024-10-07      Initial             
#  ---------------------------------------------------------------------
########################################################################*/  
 --STEP 1 DELETE BEFORE INSERT DATA TO TABLE--
SELECT DROP_PARTITIONS ('EDMRPT.AGG_DAIL_TOPPING','${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE);

 --STEP 2 INSERT DATA TO TABLE--
INSERT INTO EDMRPT.AGG_DAIL_TOPPING(
    DT ,
    COMPANY ,
    CUST_CTGRY,
    SIM_SEGMENT ,
    SIM_SEGMENT_SUB ,
    SWITCH_ON_DT ,
    AOU ,
    AOU_DAY ,
    REGION ,
    PROVINCE_TH ,
    PROVINCE_TH_KEY ,
    CHANNEL_TYPE ,
    REV_CATEGORY ,
    PERFORM_CHANNEL ,
    CHNL_GRP ,
    CHNL_CAT ,
    CHNL_TYPE ,
    CHNL_SUB_TYPE ,
    TOPPING_BY ,
    CYCL_TYPE ,
    PROD_CAT ,
    PKG_CD ,
    PKG_NM ,
    BENEFIT_PRD_TYPE ,
    BENEFIT_PRD_AMT ,
    BENEFIT_PRD_UNIT ,
    BENEFIT_PRD_AMT_DAY ,
    MSISDN ,
    SBSCRPN_ID ,
    SUBR_ID ,
    NO_TXN ,
    REVN_AMT ,
    VAT_AMT ,
    TOT_SVC_REV_AMT ,
    CASHBACK_AMT ,
    DATA_DT ,
    SNAP_DT
)
(
WITH DPPMSD AS (
    SELECT
        DATA_DT,
        PROD_KEY,
        PROD_CTGRY,
        CUR_SIM_SEGMENT,
        CUR_SIM_SUB_SEGMENT,
        SWITCH_ON_DT,
        AOU_MTH,
        AOU_DAY
    FROM EDWACS.DIM_PROFILE_PROD_MOL_SNAP_D
    WHERE DATA_DT = (SELECT MAX(DATA_DT) FROM EDWACS.DIM_PROFILE_PROD_MOL_SNAP_D)
    AND PROD_CTGRY = 'Prepay'
)
SELECT
    DFDT.DT,
    'DTAC' as COMPANY,
    CASE  
        WHEN DFDT.ACCT_CLASS_CD = 'I' THEN 'Individual'
        WHEN DFDT.ACCT_CLASS_CD = 'C' THEN 'Corporate'
        WHEN DFDT.ACCT_CLASS_CD = 'S' THEN 'SME'
        ELSE 'N/A'
    END as CUST_CTGRY,
    DPPMSD.CUR_SIM_SEGMENT,
    DPPMSD.CUR_SIM_SUB_SEGMENT,
    DPPMSD.SWITCH_ON_DT,
    CASE  
        WHEN COALESCE(DPPMSD.AOU_MTH ,0) <= 1 THEN '01) M1'
        WHEN DPPMSD.AOU_MTH = 2 THEN '02) M2'
        WHEN DPPMSD.AOU_MTH = 3 THEN '03) M3'
        WHEN DPPMSD.AOU_MTH = 4 THEN '04) M4'
        WHEN DPPMSD.AOU_MTH = 5 THEN '05) M5'
        WHEN DPPMSD.AOU_MTH <= 12 THEN '06) M6-M12'
        WHEN DPPMSD.AOU_MTH <= 36 THEN '07) >Y1-Y3'
        ELSE '08) >Y3' 
    END as AOU,
    DPPMSD.AOU_DAY,
    DCM.PP_ZONE_EN as REGION,
    DCM.PROVINCE_TH,
    DCM.PROVINCE_TH||'_'||DCM.AMPHUR_TH||'_'||DCM.TUMBON_TH as PROVINCE_TH_KEY,
    NULL AS CHANNEL_TYPE,
    CASE
    WHEN CASE 
            WHEN CHNL_GRP = 'Sale' AND CHNL_CAT IN ('Others') THEN 'Recurring' 
            WHEN CHNL_CAT IN ('Machine') THEN 'Sale' 
            ELSE CHNL_GRP 
        END = 'Sale' THEN 'Cash'
    WHEN CASE 
            WHEN CHNL_GRP = 'Sale' AND CHNL_CAT IN ('Others') THEN 'Recurring' 
            WHEN CHNL_CAT IN ('Machine') THEN 'Sale' 
            ELSE CHNL_GRP 
        END <> 'Sale' THEN 'Non-Cash'
    END as REV_CATEGORY,
    CASE
    WHEN CHNL_GRP = 'Sale' and CHNL_CAT = 'Retail Sales' then 'Retail Sales'
    WHEN CHNL_GRP = 'Sale' and CHNL_CAT = 'Branded' then 'Branded'
    WHEN ACCT_TYPE = 'Prepaid'  AND CHNL_CAT IN ('Machine') THEN 'Branded' 
    WHEN CHNL_GRP = 'Sale' and CHNL_CAT = 'Call Center' then 'Call Center'
    WHEN CHNL_GRP = 'Sale' and CHNL_CAT = 'Direct Sales' then 'Direct Sales'
    WHEN CHNL_GRP = 'Sale' and CHNL_CAT = 'Whole Sales' then 'Whole Sales'
    WHEN CHNL_GRP = 'Sale' and CHNL_CAT = 'Key Account' then 'Key Account'
    WHEN CHNL_GRP = 'Sale' and CHNL_CAT = 'Modern Trade' then 'Modern Trade'
    WHEN CHNL_GRP = 'Sale' and CHNL_CAT = 'Financial Service' then 'Financial Service'
    ELSE NULL
    END as PERFORM_CHANNEL,
    CASE 
            WHEN CHNL_GRP = 'Sale' AND CHNL_CAT IN ('Others') THEN 'Recurring' 
            WHEN CHNL_CAT IN ('Machine') THEN 'Sale' 
            ELSE CHNL_GRP 
        END as CHNL_GRP, 
    CASE
    WHEN CHNL_GRP = 'Sale' and CHNL_CAT = 'Retail Sales' then 'Retail Sales'
    WHEN CHNL_GRP = 'Sale' and CHNL_CAT = 'Branded' then 'Branded'
    WHEN ACCT_TYPE = 'Prepaid'  AND CHNL_CAT IN ('Machine') THEN 'Branded' 
    WHEN CHNL_GRP = 'Sale' and CHNL_CAT = 'Call Center' then 'Call Center'
    WHEN CHNL_GRP = 'Sale' and CHNL_CAT = 'Direct Sales' then 'Direct Sales'
    WHEN CHNL_GRP = 'Sale' and CHNL_CAT = 'Whole Sales' then 'Whole Sales'
    WHEN CHNL_GRP = 'Sale' and CHNL_CAT = 'Key Account' then 'Key Account'
    WHEN CHNL_GRP = 'Sale' and CHNL_CAT = 'Modern Trade' then 'Modern Trade'
    WHEN CHNL_GRP = 'Sale' and CHNL_CAT = 'Financial Service' then 'Financial Service'
    WHEN CHNL_CAT = 'CMT+CMP' AND CHNL_TYPE = 'USD103MM' THEN  'USSD *222 *500 (CMP CMT)'  --'UMB' 
    WHEN CHNL_GRP = 'Self Service' and CHNL_CAT in ('CMT+CMP' ) then 'USSD *222 *500 (CMP CMT)' -- EXCLUDE UMB
    WHEN CHNL_GRP = 'Self Service' and CHNL_CAT = 'USSD' then 'USSD *103 *104 etc'
    WHEN CHNL_CAT = 'Digital' AND CHNL_TYPE = 'dtac app' THEN 'dtac app' 
    WHEN CHNL_CAT = 'Digital' AND CHNL_SYSTEM = 'Static' THEN 'dtac app' 
    WHEN CHNL_CAT = 'Digital' AND UPPER(CHNL_TYPE) LIKE '%SMS%' THEN 'SMS URL' 
    WHEN CHNL_CAT = 'Digital' AND UPPER(CHNL_TYPE) LIKE '%PROMO-END%' THEN 'SMS URL' 
    WHEN CHNL_CAT = 'Digital' AND UPPER(CHNL_TYPE) LIKE '%SEM%' THEN 'SEM' 
    WHEN CHNL_GRP = 'Self Service' and CHNL_CAT = 'IVR' THEN 'IVR'
    WHEN CHNL_GRP = 'Self Service' and CHNL_CAT = 'Digital' THEN 'Others'
    WHEN CHNL_GRP = 'Recurring' THEN 'Recurring'
    WHEN ACCT_TYPE = 'Prepaid' AND CHNL_GRP = 'Sale' AND CHNL_CAT IN ('Others') THEN 'Recurring' 
    ELSE 'Others'
    END as CHNL_CAT, 
    DFDT.CHNL_TYPE, 
    CASE 
        WHEN CHNL_CAT = 'Digital' AND CHNL_TYPE = 'dtac app' THEN 'DTAC APP' 
        WHEN CHNL_CAT = 'Digital' AND CHNL_SYSTEM = 'Static' THEN 'DTAC APP' 
        WHEN CHNL_CAT = 'Digital' AND UPPER(CHNL_TYPE) LIKE '%SMS%' THEN 'SMS URL' 
        WHEN CHNL_CAT = 'Digital' AND UPPER(CHNL_TYPE) LIKE '%PROMO-END%' THEN 'SMS URL' 
        WHEN CHNL_CAT = 'Digital' AND UPPER(CHNL_TYPE) LIKE '%SEM%' THEN 'SEM' 
        WHEN CHNL_CAT = 'CMT+CMP' AND CHNL_TYPE = 'PDCMPMKT' THEN '*500' 
        WHEN CHNL_CAT = 'CMT+CMP' AND CHNL_TYPE = 'USD103MM' THEN 'UMB' 
        WHEN CHNL_CAT = 'CMT+CMP' AND CHNL_TYPE = 'USSD212'  THEN '*212'
        WHEN CHNL_CAT = 'CMT+CMP' AND CHNL_TYPE = 'USSD222'  THEN '*222' 
        ELSE 'Other' 
        END as CHNL_SUB_TYPE,
    DFDT.TOPPING_BY, 
    DDPD.CYCL_TYPE,
    DDPD.PROD_CAT,
    DFDT.PKG_CD, 
    DFDT.PKG_NM,
    CASE
    WHEN DDPD.BENEFIT_PRD_AMT_DAY<1 THEN 'Hourly'
    WHEN DDPD.BENEFIT_PRD_AMT_DAY<7 THEN 'Daily'
    WHEN DDPD.BENEFIT_PRD_AMT_DAY<30 THEN 'Weekly'
    WHEN DDPD.BENEFIT_PRD_AMT_DAY<365 THEN 'Monthly'
    WHEN DDPD.BENEFIT_PRD_AMT_DAY=365 THEN 'Yearly'
    ELSE 'N/A'
    END as BENEFIT_PRD_TYPE,
    DDPD.BENEFIT_PRD_AMT,
    DDPD.BENEFIT_PRD_UNIT,
    DDPD.BENEFIT_PRD_AMT_DAY,
    DFDT.MSISDN,
    DFDT.SBSCRPN_ID,
    DFDT.SUBR_ID,
    SUM(DFDT.NO_TXN) AS NO_TXN,
    SUM(DFDT.REVN_AMT) AS REVN_AMT, 
    SUM(DFDT.VAT_AMT) AS VAT_AMT,
    SUM(DFDT.REVN_AMT+DFDT.VAT_AMT) as TOT_SVC_REV_AMT,
    NULL as CASHBACK_AMT,
    '${DATE_DATE}'::DATE AS DATA_DT,
    CURRENT_TIMESTAMP AS SNAP_DT
FROM EDWOACS.DTN_FCT_DAIL_TOPPING DFDT 
LEFT JOIN DPPMSD DPPMSD 
ON DFDT.SBSCRPN_ID = DPPMSD.PROD_KEY
LEFT JOIN EDWOACS.DTN_CLSTR_MAST DCM 
ON DFDT.PROVNC_CD = DCM.PROVINCE_CD
AND DFDT.AMPHUR_CD = DCM.AMPHUR_CD
AND DFDT.TMBN_CD = DCM.TUMBON_CD
LEFT JOIN EDWOACS.DTN_DIM_PROD_DIY DDPD 
ON DFDT.PROD_ID = DDPD.PROD_ID
AND DFDT.PKG_SNRO_ID = DDPD.PKG_SNRO_ID
AND DDPD.PROD_ACCT_TYPE = 'PREPAID'
AND DDPD.PROD_ID IS NOT NULL
WHERE DFDT.ACCT_TYPE = 'Prepaid'
AND UPPER(DFDT.PKG_NM) NOT LIKE '%INSTALLMENT%' 
AND UPPER(DFDT.PKG_NM) NOT LIKE '%DV_FINANCING%'
AND DFDT.REVN_AMT <> 0 
AND DFDT.DT = '${DATE_DATE}'::DATE
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30
);
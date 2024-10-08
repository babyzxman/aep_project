/*#######################################################################
#  Script        :  Transform_OLAP_REVN_REVN_DAIL_PERF_PO_TOPPING_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  REVN_DAIL_PERF_PO_TOPPING
#  Team          :  BI
#  Developer     :  Kanokwan R.
#  SA            :  
#  Description   :  Performance Postpaid Topping
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3-DASH
#  Target Table  :  ${DB_AGG_DASH}.DAIL_PERF_PO_TOPPING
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
#  ---------------------------------------------------------------------
#  Change History:
#  Changed By       Date               Descriptions
#  -----------------------------------------------------------
#  02-07-2024   Phornlaphatsiri V.      Create Version 1.0
#  ---------------------------------------------------------------------
########################################################################*/

--## Packge Recurring
CREATE LOCAL TEMP TABLE TEMP_DIM_PROD ON COMMIT PRESERVE ROWS AS
(
SELECT PKG_CD , CYCL_TYPE
FROM ${DB_AGG}.DIM_PROD
WHERE CYCL_TYPE = 'Recurring' 
LIMIT 1 OVER(PARTITION BY PKG_CD ORDER BY PKG_EXPR_DT DESC, BLPD_NM DESC) 
) SEGMENTED BY HASH(PKG_CD) ALL NODES;

--## Device bundle 
CREATE LOCAL TEMP TABLE TEMP_DVC_BUNDLE ON COMMIT PRESERVE ROWS AS ( 
SELECT A.SBSCRPN_ID,'Y' AS DVC_BUNDLE_FLAG
FROM ${DB_AGG}.FCT_DAIL_TOPPING AS A

INNER JOIN ${DB_AGG}.DIM_PKG_SPLMNTRY AS B
ON A.SBSCRPN_ID = B.SBSCRPN_ID

INNER JOIN ${DB_AGG}.CVM_MASTER_DEVICE AS C
ON  B.PKG_CD = C.PKG_CD
AND UPPER(C.BLOCK_TYPE) LIKE UPPER('%DEVICE%')

WHERE 1=1 
AND (UPPER(A.PKG_NM) NOT LIKE '%INSTALLMENT%' AND  UPPER(A.PKG_NM) NOT LIKE '%DV_FINANCING%')
AND A.REVN_AMT <> 0
AND A.DT = DATE'${DATE_DATE}'
AND A.ACCT_TYPE = 'Postpaid'
AND TRIM(B.ACCT_TYPE_NM) = 'Postpaid'
AND B.PKG_CLASS_CD = '30'
AND CAST(B.PKG_START_DT AS DATE) BETWEEN A.DT AND A.DT+ 6
GROUP BY 1,2

) ORDER BY SBSCRPN_ID
SEGMENTED BY HASH(SBSCRPN_ID) ALL NODES;

------------------------------------------------------------------------------------------
-- TOPPING
------------------------------------------------------------------------------------------
-- SELECT DROP_PARTITIONS('${DB_AGG_DASH}.DAIL_PERF_PO_TOPPING', DATE '${DATE_DATE}', 'true');

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
     DAY_ID
	,ACCT_TYPE
    ,ACCT_CLASS_NM
    ,M2M_FLAG
    ,DVC_BUNDLE_FLAG
    ,GROUP_CHANNEL
    ,MAIN_CHANNEL
    ,SUB_CHANNEL
    ,PKG_GRP
    ,VALIDITY
    ,PKG_RECURRING_FLAG
	,CCAATT
    ,REVN_AMNT
    ,REVN_AMNT_AFTER_SHARING
    ,TXN_CNT
    ,BUSINESS_DATE
)
SELECT 
     A.DT AS DAY_ID
	,'Postpaid' AS ACCT_TYPE
    ,CASE A.ACCT_CLASS_CD WHEN 'C' THEN 'Corporate' WHEN 'S' THEN 'SME' ELSE 'Individual' END  AS ACCT_CLASS_NM
    ,COALESCE(A.M2M_FLAG,'N') AS M2M_FLAG
    ,COALESCE(D.DVC_BUNDLE_FLAG,'N')   AS DVC_BUNDLE_FLAG
    ,A.CHNL_GRP AS GROUP_CHANNEL
    ,CASE WHEN A.ACCT_TYPE = 'Postpaid' AND A.CHNL_CAT IN ('Key Account', 'Machine', 'Retail Sales') THEN 'Others' ELSE A.CHNL_CAT END AS MAIN_CHANNEL
    ,CASE WHEN A.CHNL_CAT = 'Digital' AND A.CHNL_TYPE = 'dtac app'              THEN 'DTAC APP'
          WHEN A.CHNL_CAT = 'Digital' AND A.CHNL_SYSTEM = 'Static'              THEN 'DTAC APP'
          WHEN A.CHNL_CAT = 'Digital' AND UPPER(A.CHNL_TYPE) LIKE '%SMS%'       THEN 'SMS URL'
          WHEN A.CHNL_CAT = 'Digital' AND UPPER(A.CHNL_TYPE) LIKE '%PROMO-END%' THEN 'SMS URL'
          WHEN A.CHNL_CAT = 'Digital' AND UPPER(A.CHNL_TYPE) LIKE '%SEM%'       THEN 'SEM'
          WHEN A.CHNL_CAT = 'CMT+CMP' AND A.CHNL_TYPE = 'PDCMPMKT'              THEN '*500'
          WHEN A.CHNL_CAT = 'CMT+CMP' AND A.CHNL_TYPE = 'USD103MM'              THEN 'UMB'
          WHEN A.CHNL_CAT = 'CMT+CMP' AND A.CHNL_TYPE = 'USSD212'               THEN '*212'
          WHEN A.CHNL_CAT = 'CMT+CMP' AND A.CHNL_TYPE = 'USSD222'               THEN '*222'
          WHEN A.CHNL_CAT = 'Branded'                                           THEN A.CHNL_TYPE
          ELSE 'Other'
     END AS SUB_CHANNEL
    ,A.PKG_GRP
    ,A.VALIDITY
    ,CASE WHEN F.CYCL_TYPE = 'Recurring' THEN 'Y' ELSE 'N' END AS PKG_RECURRING_FLAG
	,COALESCE(MAP_LOCN.CCAATT_CD,'100000') AS CCAATT
    ,SUM(A.REVN_AMT) AS REVN_AMNT
    ,SUM( CASE WHEN COALESCE(ACCT_CLASS_CD ,'I' ) = 'I'
               THEN CAST((CAST(Coalesce(A.REVN_AMT,0) AS DECIMAL(20,4)) * (100.000000 - CAST(PO_SHARE.INDI_NON_CPA AS DECIMAL(20,4))) / 100.000000) AS DECIMAL(20,4))
               WHEN ACCT_CLASS_CD = 'S'
               THEN CAST((CAST(COALESCE(A.REVN_AMT,0) AS DECIMAL(20,4)) * (100.000000 - CAST(PO_SHARE.SME_NON_CPA AS DECIMAL(20,4))) / 100.000000) AS DECIMAL(20,4))
               WHEN ACCT_CLASS_CD = 'C'
               THEN CAST((CAST(COALESCE(A.REVN_AMT,0) AS DECIMAL(20,4)) * (100.000000 - CAST(PO_SHARE.CORP_NON_CPA AS DECIMAL(20,4))) / 100.000000) AS DECIMAL(20,4))
          END
        ) AS REVN_AMNT_AFTER_SHARING
    ,SUM(A.NO_TXN) AS TXN_CNT
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM  ${DB_AGG}.FCT_DAIL_TOPPING AS A

LEFT JOIN ${DB_AGG}.MAPP_REV_PO_SHARE AS PO_SHARE
ON A.DT BETWEEN PO_SHARE.START_DATE AND PO_SHARE.END_DATE

LEFT JOIN TEMP_DIM_PROD AS F
ON A.PKG_CD = F.PKG_CD

LEFT JOIN TEMP_DVC_BUNDLE AS D
ON A.SBSCRPN_ID = D.SBSCRPN_ID

LEFT JOIN ${DB_BASE}.DWR_TRU_CCAATT_LOCN_HIST AS MAP_LOCN
	ON UPPER(A.PROVNC_CD) <=> MAP_LOCN.D_PROVINCE_EN
	AND UPPER(A.AMPHUR_CD)   <=> MAP_LOCN.D_AMPHUR_EN
	AND UPPER(A.TMBN_CD)   <=> MAP_LOCN.D_TUMBON_EN
	AND UPPER(CASE WHEN UPPER(A.PROVNC_CD) = 'BUENG KAN' 
					AND UPPER(A.AMPHUR_CD)   = 'MUEANG BUENG KAN' 
					AND UPPER(A.TMBN_CD)   = 'NONG KHENG' 
					THEN 'NON SAWANG' ELSE A.TMBN_CD END) <=> UPPER(MAP_LOCN.D_TUMBON_EN)
	AND   MAP_LOCN.RCRD_END_DT = '9999-12-31 23:59:59'

WHERE (UPPER(A.PKG_NM) NOT LIKE '%INSTALLMENT%' AND UPPER(A.PKG_NM) NOT LIKE '%DV_FINANCING%')
AND A.REVN_AMT <> 0
AND A.DT = DATE'${DATE_DATE}'
AND A.ACCT_TYPE = 'Postpaid'
GROUP BY 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12
;


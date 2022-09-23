/*#######################################################################
#  Script        :  Transform_OLAP_DASH_DASH_DAIL_PERF_PO_REVN_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  DASH_DAIL_PERF_PO_REVN
#  Team          :  BI
#  Developer     :  Kanokwan R.
#  SA            :  
#  Description   :  Performance Postpaid Revenue
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3-DASH
#  Target Table  :  ${DB_AGG_DASH}.DAIL_PERF_PO_REVN
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#      ${DB_AGG_DASH}     =  DTPVTA_DASH
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Kanokwan R.      2022-01-19         Initial Version
#  2.0       Kanokwan R.      2022-08-03         Modify process to get data from DAIL_POP_SUBR_REVN_CLT to DAIL_POP_SUBR_REVN_CLT_TTL 
#  ---------------------------------------------------------------------
########################################################################*/

--Master Region
CREATE LOCAL TEMP TABLE TEMP_CLSTR_MAST  ON COMMIT PRESERVE ROWS AS
(
 SELECT PO_CLSTR_CD
       ,PO_CLSTR_NM
       ,PO_ZONE_CD
       ,CASE WHEN PROVINCE_CD = -2 then 'BMA-East'
             WHEN PROVINCE_CD = -6 then 'NE-1'
             WHEN PROVINCE_CD = -8 then 'BMA-East'
             WHEN PROVINCE_CD = -9 then 'BMA-West'
             WHEN PROVINCE_CD = -11 then 'NE-2'
         ELSE PO_ZONE_EN END AS PO_ZONE_EN
       ,PO_REGION_EN
       ,PROVINCE_CD
       ,PROVINCE_EN
       ,AMPHUR_CD
       ,AMPHUR_EN
       ,TUMBON_CD
       ,TUMBON_EN

FROM ${DB_AGG}.CLSTR_MAST
GROUP BY 1,2,3,4,5,6,7,8,9,10,11
) ORDER BY PROVINCE_CD ,AMPHUR_CD ,TUMBON_CD
SEGMENTED BY HASH(PROVINCE_CD ,AMPHUR_CD ,TUMBON_CD) ALL NODES;

--## Device bundle 
CREATE LOCAL TEMP TABLE TEMP_DVC_BUNDLE ON COMMIT PRESERVE ROWS AS ( 
SELECT A.SBSCRPN_ID

FROM ${DB_AGG}.DAIL_POP_SUBR_REVN_CLT AS A

INNER JOIN ${DB_AGG}.DIM_PKG_SPLMNTRY AS B
ON A.SBSCRPN_ID = B.SBSCRPN_ID

INNER JOIN ${DB_AGG}.CVM_MASTER_DEVICE AS C
ON  B.PKG_CD = C.PKG_CD
AND UPPER(C.BLOCK_TYPE) LIKE UPPER('%DEVICE%')

WHERE 1=1
AND A.DAY_ID  = DATE'${DATE_DATE}'
AND TRIM(B.ACCT_TYPE_NM) = 'Postpaid'
AND B.PKG_CLASS_CD = '30'
AND CAST(B.PKG_START_DT AS DATE) BETWEEN A.DAY_ID AND A.DAY_ID + 6
GROUP BY 1
) ORDER BY SBSCRPN_ID
SEGMENTED BY HASH(SBSCRPN_ID) ALL NODES;

------------------------------------------------------------------------------------------
--##  Revenue Cluster - Postpaid
------------------------------------------------------------------------------------------
CREATE LOCAL TEMP TABLE TEMP_REVN_SUM ON COMMIT PRESERVE ROWS AS
(

SELECT PO_REVN.DAY_ID
      ,CASE PO_REVN.ACCT_CLASS_CD WHEN 'S' THEN 'SME' WHEN 'C' THEN 'Corporate' ELSE 'Individual' END AS ACCT_CLASS_NM
      ,CASE WHEN DVC_BUNDLE.SBSCRPN_ID IS NOT NULL THEN 'Y' ELSE 'N' END DVC_BUNDLE_FLAG
      ,COALESCE(PO_REVN.M2M_FLAG,'N') AS M2M_FLAG
      ,COALESCE(C.PO_ZONE_EN, 'unknown') AS ZONE_EN
      ,COALESCE(C.PROVINCE_EN, 'unknown') AS PROVINCE_EN
      ,COALESCE(C.AMPHUR_EN, 'unknown') AS AMPHUR_EN
      ,COALESCE(C.TUMBON_EN, 'unknown') AS TUMBON_EN
  -- AFTER SHARING
      ,SUM( REVN_AF_SHAR_AMNT ) AS REVN 
  -- FEE REVENUE ## recheck value PO_REVN.CANCEL_FEE_AMNT and view(OTHER_USG_AMNT)
      ,SUM( CASE WHEN COALESCE(PO_REVN.ACCT_CLASS_CD ,'I' ) = 'I'
                 THEN (CAST(COALESCE(PO_REVN.ONETIME_FEE_AMNT,0) + COALESCE(PO_REVN.RCUR_FEE_AMNT,0)  + COALESCE(PO_REVN.OTHER_FEE_AMNT,0) + COALESCE(PO_REVN.CANCEL_FEE_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_REVN.INDI_NON_CPA) / 100))
                 ELSE 0 END + 
            CASE WHEN COALESCE(PO_REVN.ACCT_CLASS_CD ,'I' ) = 'S'
                 THEN (CAST(COALESCE(PO_REVN.ONETIME_FEE_AMNT,0) + COALESCE(PO_REVN.RCUR_FEE_AMNT,0) + COALESCE(PO_REVN.OTHER_FEE_AMNT,0) + COALESCE(PO_REVN.CANCEL_FEE_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_REVN.SME_NON_CPA) / 100))
                 ELSE 0 END +
            CASE WHEN COALESCE(PO_REVN.ACCT_CLASS_CD ,'I' ) = 'C'
                 THEN (CAST(COALESCE(PO_REVN.ONETIME_FEE_AMNT,0) + COALESCE(PO_REVN.RCUR_FEE_AMNT,0) + COALESCE(PO_REVN.OTHER_FEE_AMNT,0) + COALESCE(PO_REVN.CANCEL_FEE_AMNT,0) AS DECIMAL(38,6)) * ((100.000000 - PO_REVN.CORP_NON_CPA) / 100))
                 ELSE 0 END
         ) AS FEE_REVN
  
  -- VOICE USAGE REVENUE
      ,SUM(VC_USG_REVN_AF_SHAR_AMNT) AS VC_USG_REVN
  -- DATA USAGE REVENUE
      ,SUM(DATA_USG_REVN_AF_SHAR_AMNT)  AS DATA_USG_REVN
  -- SMS
      ,SUM(SMS_USG_REVN_AF_SHAR_AMNT)  AS SMS_USG_REVN 
  -- MMS
      ,SUM(MMS_USG_REVN_AF_SHAR_AMNT) AS MMS_USG_REVN
  -- IR/IDD
      ,SUM(IR_USG_REVN_AF_SHAR_AMNT) AS IRIDD_USG_REVN
  -- CPA
      ,SUM(CPA_REVN_AF_SHAR_AMNT) AS CPA_USG_REVN
  -- DOB
      ,SUM(DOB_REVN_AF_SHAR_AMNT) AS DOB_USG_REVN
  -- OTHER USAG
      ,SUM(OTH_REVN_AF_SHAR_AMNT) AS OTH_USG_REVN

FROM ${DB_AGG}.DAIL_POP_SUBR_REVN_CLT_TTL AS PO_REVN

LEFT JOIN TEMP_DVC_BUNDLE AS DVC_BUNDLE
ON  PO_REVN.SBSCRPN_ID = DVC_BUNDLE.SBSCRPN_ID

LEFT JOIN TEMP_CLSTR_MAST AS C
ON  PO_REVN.PROVNC_CD  = C.PROVINCE_CD
AND PO_REVN.AMPHUR_CD  = C.AMPHUR_CD
AND PO_REVN.TMBN_CD    = C.TUMBON_CD

WHERE PO_REVN.DAY_ID  = DATE'${DATE_DATE}'
GROUP BY 1, 2, 3, 4, 5, 6, 7, 8
)
;

------------------------------------------------------------------------------------------
--##  Topping
------------------------------------------------------------------------------------------
CREATE LOCAL TEMP TABLE TEMP_TOPPING_SUM  ON COMMIT PRESERVE ROWS AS
(
SELECT
    DAY_ID
   ,ACCT_CLASS_NM
   ,DVC_BUNDLE_FLAG
   ,M2M_FLAG
   ,ZONE_EN
   ,PROVINCE_EN
   ,AMPHUR_EN
   ,TUMBON_EN
   ,SUM(REVN_AMNT_AFTER_SHARING) AS REVN_AMNT_AFTER_SHARING
FROM ${DB_AGG_DASH}.DAIL_PERF_PO_TOPPING AS A
WHERE A.DAY_ID = DATE'${DATE_DATE}'
GROUP BY 1, 2, 3, 4, 5, 6, 7, 8
)
;

------------------------------------------------------------------------------------------
-- REVENUE
------------------------------------------------------------------------------------------
--SELECT DROP_PARTITIONS('${DB_AGG_DASH}.DAIL_PERF_PO_REVN', DATE '${DATE_DATE}',DATE '${DATE_DATE}', 'true');

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
     DAY_ID
    ,ACCT_CLASS_NM
    ,M2M_FLAG
    ,ZONE_EN
    ,PROVINCE_EN
    ,AMPHUR_EN
    ,TUMBON_EN
    ,DVC_BUNDLE_FLAG
    ,TOTL_REVN_AMNT
    ,MAIN_FEE_REVN_AMNT
    ,TOPPING_FEE_REVN_AMNT
    ,VC_USG_REVN_AMNT
    ,DATA_USG_REVN_AMNT
    ,SMS_USG_REVN_AMNT
    ,MMS_USG_REVN_AMNT
    ,IRIDD_USG_REVN_AMNT
    ,CPA_USG_REVN_AMNT
    ,DOB_USG_REVN_AMNT
    ,OTHER_USG_REVN_AMNT
    ,OTHER_REVN_AMNT
    ,BUSINESS_DATE
)
SELECT 
     A.DAY_ID
    ,A.ACCT_CLASS_NM
    ,A.M2M_FLAG
    ,COALESCE(A.ZONE_EN,'unknown')     AS ZONE_EN
    ,COALESCE(A.PROVINCE_EN,'unknown') AS PROVINCE_EN
    ,COALESCE(A.AMPHUR_EN,'unknown')   AS AMPHUR_EN
    ,COALESCE(A.TUMBON_EN,'unknown')   AS TUMBON_EN
    ,A.DVC_BUNDLE_FLAG
    ,SUM(A.REVN)                                             AS TOTL_REVN_AMNT
    ,SUM(A.FEE_REVN - ZEROIFNULL(B.REVN_AMNT_AFTER_SHARING)) AS MAIN_FEE_REVN_AMNT
    ,SUM(B.REVN_AMNT_AFTER_SHARING)                          AS TOPPING_FEE_REVN_AMNT
    ,SUM(A.VC_USG_REVN)                                      AS VC_USG_REVN_AMNT
    ,SUM(A.DATA_USG_REVN)                                    AS DATA_USG_REVN_AMNT
    ,SUM(A.SMS_USG_REVN)                                     AS SMS_USG_REVN_AMNT
    ,SUM(A.MMS_USG_REVN)                                     AS MMS_USG_REVN_AMNT
    ,SUM(A.IRIDD_USG_REVN)                                   AS IRIDD_USG_REVN_AMNT
    ,SUM(A.CPA_USG_REVN)                                     AS CPA_USG_REVN_AMNT
    ,SUM(A.DOB_USG_REVN)                                     AS DOB_USG_REVN_AMNT
    ,SUM(A.OTH_USG_REVN)                                     AS OTHER_USG_REVN_AMNT
    ,SUM(A.REVN - (ZEROIFNULL(A.FEE_REVN)      + ZEROIFNULL(A.VC_USG_REVN)    + 
                   ZEROIFNULL(A.DATA_USG_REVN) + ZEROIFNULL(A.SMS_USG_REVN)   + 
                   ZEROIFNULL(A.MMS_USG_REVN)  + ZEROIFNULL(A.IRIDD_USG_REVN) + 
                   ZEROIFNULL(A.CPA_USG_REVN)  + ZEROIFNULL(A.DOB_USG_REVN)   + 
                   ZEROIFNULL(A.OTH_USG_REVN)))              AS OTHER_REVN_AMNT
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM TEMP_REVN_SUM AS A

LEFT JOIN TEMP_TOPPING_SUM AS B
ON  A.DAY_ID          = B.DAY_ID
AND A.ACCT_CLASS_NM   = B.ACCT_CLASS_NM
AND A.DVC_BUNDLE_FLAG = B.DVC_BUNDLE_FLAG
AND A.M2M_FLAG        = B.M2M_FLAG
AND A.ZONE_EN         = B.ZONE_EN
AND A.PROVINCE_EN     = B.PROVINCE_EN
AND A.AMPHUR_EN       = B.AMPHUR_EN
AND A.TUMBON_EN       = B.TUMBON_EN

GROUP BY 1, 2, 3, 4, 5, 6, 7, 8
;


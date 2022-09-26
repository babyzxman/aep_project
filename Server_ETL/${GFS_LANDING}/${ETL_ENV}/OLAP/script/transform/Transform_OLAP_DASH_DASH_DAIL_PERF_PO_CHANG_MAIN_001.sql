/*#######################################################################
#  Script        :  Transform_OLAP_DASH_DASH_DAIL_PERF_PO_CHANG_MAIN_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  DASH_DAIL_PERF_PO_CHANG_MAIN
#  Team          :  BI
#  Developer     :  Kanokwan R.
#  SA            :  
#  Description   :  Performanc Postpaid Change Main
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3-DASH
#  Target Table  :  ${DB_AGG_DASH}.DAIL_PERF_PO_CHANG_MAIN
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
#  Change History:
#  Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  Kanokwan R.      2022-01-19         Initial Version
#  Naruebej H.      2022-06-08         Modified where condition to
#                                         AND   A.UPSL_PKG_TYPE in ( 'Main' ,'Discount Only')
#                                         AND (A.MEASURE_FLAG ISNULL OR A.MEASURE_FLAG = 'Y')
#                                         AND   COALESCE(AGENT_CD,'N/A') not in ('VDTECHM219' ,'CMPROEND')
#  Naruebej H.      2022-09-26         Change Table from ${DB_STAGE_PO}.RET_OMR_POP to ${DB_AGG}.OMR_EXT_RETENTION_CC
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

--Retetion Transactions
CREATE LOCAL TEMP TABLE TEMP_RET_TRX ON COMMIT PRESERVE ROWS AS
(
SELECT A.DAY_ID
      ,A.SUBR_ID
FROM ${DB_AGG}.DAIL_POP_PKG_UPSLL AS A

--INNER JOIN ${DB_STAGE_PO}.RET_OMR_POP AS E
INNER JOIN ${DB_AGG}.OMR_EXT_RETENTION_CC AS E
ON   A.MSISDN = E.SUBR_NUMB
AND  A.ACCT_ID = E.CUST_NUMB
AND  CAST(A.CURR_PKG_APPL_DTTM AS DATE) = CAST(E.RET_DTTM AS DATE)
AND  A.AGENT_CD = E.CRTD_BY
AND (A.CURR_PKG_GRP_CD = E.RET_OFFER_CD1
 OR  A.CURR_PKG_GRP_CD = E.RET_OFFER_CD2
 OR  A.CURR_PKG_GRP_CD = E.RET_OFFER_CD3
 OR  A.CURR_PKG_GRP_CD = E.RET_OFFER_CD4
 OR  A.CURR_PKG_GRP_CD = E.RET_OFFER_CD5
 
 OR  A.TOPPING_PKG_CD = E.RET_OFFER_CD1
 OR  A.TOPPING_PKG_CD = E.RET_OFFER_CD2
 OR  A.TOPPING_PKG_CD = E.RET_OFFER_CD3
 OR  A.TOPPING_PKG_CD = E.RET_OFFER_CD4
 OR  A.TOPPING_PKG_CD = E.RET_OFFER_CD5
 )
AND (RET_TYPE_DESC IN ('MNP Port Out', 
       '151 Request pin') 
      OR RET_TYPE_DESC LIKE 'Switch Off/%MNP')
AND TRIM(UPPER(E.RET_STTS)) IN ('RETAIN')

WHERE  /*A.UPSL_PKG_TYPE = 'Main'
AND A.MEASURE_FLAG = 'Y' */
     A.UPSL_PKG_TYPE in ( 'Main' ,'Discount Only')
AND (A.MEASURE_FLAG ISNULL OR A.MEASURE_FLAG = 'Y')
AND A.DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}' - 1,-1))+1 AND DATE '${DATE_DATE}' - 1
GROUP BY 1,2
)
;

------------------------------------------------------------------------------------------
-- CHANGE MAIN
------------------------------------------------------------------------------------------
--DELETE FROM ${DB_AGG_DASH}.DAIL_PERF_PO_CHANG_MAIN
--WHERE DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}' - 1,-1))+1 AND DATE '${DATE_DATE}' - 1;

SELECT DROP_PARTITIONS('${DB_AGG_DASH}.DAIL_PERF_PO_CHANG_MAIN', LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}' - 1,-1))+1, LAST_DAY(DATE'${DATE_DATE}'), 'true');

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
    ,UPSELL_CHANNEL_TYPE
    ,CHNG_MAIN_GROUP
    ,DVC_BUNDLE_FLAG
    ,RETENTION_FLAG
    ,CHNG_MAIN_REASON
    ,IN_BASKET_FLAG
    ,A2F_UPSELL_NSUBR
    ,A2F_DOWNSELL_NSUBR
    ,A2F_MAINTAIN_NSUBR
    ,A2F_UPSELL_REVN_AMNT
    ,A2F_DOWNSELL_REVN_AMNT
    ,A2F_MAINTAIN_REVN_AMNT
    ,F2F_UPSELL_NSUBR
    ,F2F_DOWNSELL_NSUBR
    ,F2F_MAINTAIN_NSUBR
    ,F2F_UPSELL_REVN_AMNT
    ,F2F_DOWNSELL_REVN_AMNT
    ,F2F_MAINTAIN_REVN_AMNT
    ,BUSINESS_DATE
--  ,EXECUTION_ID
--  ,PROCESS_NAME
--  ,DW_LAST_UPDATE_TIME
) 
SELECT 
     A.DAY_ID
    ,CASE WHEN A.ACCT_CLASS_CD = 'C' THEN 'Corporate'
          WHEN A.ACCT_CLASS_CD = 'S' THEN 'SME'
          ELSE 'Individual'
     END AS ACCT_CLASS_NM
    ,COALESCE(A.M2M_FLAG,'N') AS M2M_FLAG
    ,COALESCE(D.PO_ZONE_EN,'unknown') AS ZONE_EN
    ,COALESCE(D.PROVINCE_EN,'unknown') AS PROVINCE_EN
    ,COALESCE(D.AMPHUR_EN,'unknown') AS AMPHUR_EN
    ,COALESCE(D.TUMBON_EN,'unknown') AS TUMBON_EN
    ,CASE WHEN A.UPSL_CHNL_TYPE IN ('Call Center','dtac Hall','dtac Center(COCO)','dtac Center(FOFO)','Digital') THEN A.UPSL_CHNL_TYPE ELSE 'Others' END AS UPSELL_CHANNEL_TYPE
    ,CASE WHEN A.CHG_MAIN_REASON = 'Promo-End'   THEN 'Promo-End'
          WHEN A.DVC_ACTIVE_FLG  = 'DVC_BUNDLE'  THEN 'Device'
          WHEN A.NICE_NUMBER_fLG = 'NICE_BUNDLE' THEN 'Nice number'
          WHEN A.RETENTION_FLG   = 'Y'           THEN 'Retention'
          WHEN A.IN_BASKET_FLG   = 'Y'           THEN 'IN-Basket'
                                                 ELSE 'Out-Basket'
     END AS CHNG_MAIN_GROUP
    ,CASE WHEN A.DVC_ACTIVE_FLG  = 'DVC_BUNDLE' THEN 'Y' ELSE 'N' END AS DVC_BUNDLE_FLAG
    ,CASE WHEN A.RETENTION_FLG   = 'Y'          THEN 'Y' ELSE 'N' END AS RETENTION_FLAG
    ,CASE WHEN A.DVC_END3M_FLG   = 'Y'          THEN 'Device block end 3M'
          WHEN A.SHELF_RECOMMEND = 'Downsell-Retention' 
            OR E.SUBR_ID IS NOT NULL            THEN 'Non Device block end 3M - Retention'
                                                ELSE 'Non Device block end 3M - Non Retention'
     END AS CHNG_MAIN_REASON
    ,CASE WHEN A.IN_BASKET_FLG = 'Y' THEN 'Y' ELSE 'N' END AS IN_BASKET_FLAG
    
    --A2F
    ,SUM(CASE WHEN   A.A2F_DISCT_INDICATOR = 'Upsell'   AND A.F2F_DISCT_INDICATOR = 'Upsell'                                       THEN 1 ELSE 0 END) AS A2F_UPSELL_NSUBR
    ,SUM(CASE WHEN   A.A2F_DISCT_INDICATOR = 'Downsell'                                                                            THEN 1 ELSE 0 END) AS A2F_DOWNSELL_NSUBR
    ,SUM(CASE WHEN ((A.A2F_DISCT_INDICATOR = 'Upsell'   AND A.F2F_DISCT_INDICATOR <> 'Upsell') OR A.A2F_DISCT_INDICATOR = 'Equal') THEN 1 ELSE 0 END) AS A2F_MAINTAIN_NSUBR
    
    ,SUM(CASE WHEN   A.A2F_DISCT_INDICATOR = 'Upsell'   AND A.F2F_DISCT_INDICATOR = 'Upsell'                                       THEN A.INCNTV_DOM_AVG3_2_FEE_DISCT ELSE 0 END) AS A2F_UPSELL_REVN_AMNT
    ,SUM(CASE WHEN   A.A2F_DISCT_INDICATOR = 'Downsell'                                                                            THEN A.INCNTV_DOM_AVG3_2_FEE_DISCT ELSE 0 END) AS A2F_DOWNSELL_REVN_AMNT
    ,SUM(CASE WHEN ((A.A2F_DISCT_INDICATOR = 'Upsell'   AND A.F2F_DISCT_INDICATOR <> 'Upsell') OR A.A2F_DISCT_INDICATOR = 'Equal') THEN A.INCNTV_DOM_AVG3_2_FEE_DISCT ELSE 0 END) AS A2F_MAINTAIN_REVN_AMNT

    --F2F
    ,SUM(CASE WHEN A.F2F_DISCT_INDICATOR = 'Upsell'   THEN 1 ELSE 0 END) AS F2F_UPSELL_NSUBR
    ,SUM(CASE WHEN A.F2F_DISCT_INDICATOR = 'Downsell' THEN 1 ELSE 0 END) AS F2F_DOWNSELL_NSUBR
    ,SUM(CASE WHEN A.F2F_DISCT_INDICATOR = 'Equal'    THEN 1 ELSE 0 END) AS F2F_MAINTAIN_NSUBR
    
    ,SUM(CASE WHEN A.F2F_DISCT_INDICATOR = 'Upsell'   THEN A.INCNTV_FEE_2_FEE_DISCT ELSE 0 END) AS F2F_UPSELL_REVN_AMNT
    ,SUM(CASE WHEN A.F2F_DISCT_INDICATOR = 'Downsell' THEN A.INCNTV_FEE_2_FEE_DISCT ELSE 0 END) AS F2F_DOWNSELL_REVN_AMNT
    ,SUM(CASE WHEN A.F2F_DISCT_INDICATOR = 'Equal'    THEN A.INCNTV_FEE_2_FEE_DISCT ELSE 0 END) AS F2F_MAINTAIN_REVN_AMNT
    
    ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
--  ,${EXECUTION_ID} AS EXECUTION_ID
--  ,'${PROCESS_NAME}' PROCESS_NAME
--  ,CURRENT_TIMESTAMP(0) AS DW_LAST_UPDATE_TIME

FROM ${DB_AGG}.DAIL_POP_PKG_UPSLL AS A

LEFT JOIN TEMP_CLSTR_MAST AS D
ON  A.PROVINCE_CD = D.PROVINCE_CD
AND A.AMPHUR_CD   = D.AMPHUR_CD
AND A.TUMBON_CD   = D.TUMBON_CD

LEFT JOIN TEMP_RET_TRX AS E
ON  A.DAY_ID  = E.DAY_ID
AND A.SUBR_ID = E.SUBR_ID

WHERE A.DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}' - 1,-1))+1 AND DATE '${DATE_DATE}' - 1
/*AND   A.UPSL_PKG_TYPE = 'Main'
AND   A.MEASURE_FLAG  = 'Y'
AND   COALESCE(AGENT_CD,'N/A') <> 'VDTECHM219'*/
AND   A.UPSL_PKG_TYPE in ( 'Main' ,'Discount Only')
AND (A.MEASURE_FLAG ISNULL OR A.MEASURE_FLAG = 'Y')
AND   COALESCE(AGENT_CD,'N/A') not in ('VDTECHM219' ,'CMPROEND')
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13
;


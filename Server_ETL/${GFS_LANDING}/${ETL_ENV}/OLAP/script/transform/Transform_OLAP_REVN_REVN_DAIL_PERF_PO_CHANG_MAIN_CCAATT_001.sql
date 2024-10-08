/*#######################################################################
#  Script        :  Transform_OLAP_REVN_REVN_DAIL_PERF_PO_CHANG_MAIN_CCAATT_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  REVN_DAIL_PERF_PO_CHANG_MAIN_CCAATT
#  Team          :  BI
#  Developer     :  Ratthanan B.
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

--Retetion Transactions
CREATE LOCAL TEMP TABLE TEMP_RET_TRX ON COMMIT PRESERVE ROWS AS
(
SELECT A.DAY_ID
      ,A.SUBR_ID
FROM ${DB_AGG}.DAIL_POP_PKG_UPSLL AS A

INNER JOIN ${DB_STAGE_PO}.RET_OMR_POP AS E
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
WHERE  A.UPSL_PKG_TYPE in ( 'Main' ,'Discount Only')
AND (A.MEASURE_FLAG ISNULL OR A.MEASURE_FLAG = 'Y')
AND A.DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}' - 1,-1))+1 AND DATE '${DATE_DATE}' - 1
GROUP BY 1,2
);

------------------------------------------------------------------------------------------
-- CHANGE MAIN
------------------------------------------------------------------------------------------
--DELETE FROM ${DB_AGG_DASH}.DAIL_PERF_PO_CHANG_MAIN_CCAATT
--WHERE DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}' - 1,-1))+1 AND DATE '${DATE_DATE}' - 1;

SELECT DROP_PARTITIONS('${DB_AGG_DASH}.DAIL_PERF_PO_CHANG_MAIN_CCAATT', LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}' - 1,-1))+1, LAST_DAY(DATE'${DATE_DATE}'), 'true');

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
     DAY_ID
	,ACCT_TYPE
    ,ACCT_CLASS_NM
    ,M2M_FLAG
    ,UPSELL_CHANNEL_TYPE
    ,CHNG_MAIN_GROUP
    ,DVC_BUNDLE_FLAG
    ,RETENTION_FLAG
    ,CHNG_MAIN_REASON
    ,IN_BASKET_FLAG
	,CCAATT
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
	,'Postpaid' AS ACCT_TYPE
    ,CASE WHEN A.ACCT_CLASS_CD = 'C' THEN 'Corporate'
          WHEN A.ACCT_CLASS_CD = 'S' THEN 'SME'
          ELSE 'Individual'
     END AS ACCT_CLASS_NM
    ,COALESCE(A.M2M_FLAG,'N') AS M2M_FLAG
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
	,COALESCE(MAP_LOCN.CCAATT_CD,'100000') AS CCAATT
    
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
LEFT JOIN TEMP_RET_TRX AS E
	ON  A.DAY_ID  = E.DAY_ID
	AND A.SUBR_ID = E.SUBR_ID
LEFT JOIN ${DB_BASE}.DWR_TRU_CCAATT_LOCN_HIST AS MAP_LOCN
	ON UPPER(A.PROVINCE_CD) <=> MAP_LOCN.D_PROVINCE_EN
	AND UPPER(A.AMPHUR_CD)   <=> MAP_LOCN.D_AMPHUR_EN
	AND UPPER(A.TUMBON_CD)   <=> MAP_LOCN.D_TUMBON_EN
	AND UPPER(CASE WHEN UPPER(A.PROVINCE_CD) = 'BUENG KAN' 
					AND UPPER(A.AMPHUR_CD)   = 'MUEANG BUENG KAN' 
					AND UPPER(A.TUMBON_CD)   = 'NONG KHENG' 
					THEN 'NON SAWANG' ELSE A.TUMBON_CD END) <=> UPPER(MAP_LOCN.D_TUMBON_EN)
	AND   MAP_LOCN.RCRD_END_DT = '9999-12-31 23:59:59'
WHERE A.DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}' - 1,-1))+1 AND DATE '${DATE_DATE}' - 1
AND   A.UPSL_PKG_TYPE in ( 'Main' ,'Discount Only')
AND (A.MEASURE_FLAG ISNULL OR A.MEASURE_FLAG = 'Y')
AND   COALESCE(AGENT_CD,'N/A') not in ('VDTECHM219' ,'CMPROEND')
GROUP BY 1,2,3,4,5,6,7,8,9,10,11
;


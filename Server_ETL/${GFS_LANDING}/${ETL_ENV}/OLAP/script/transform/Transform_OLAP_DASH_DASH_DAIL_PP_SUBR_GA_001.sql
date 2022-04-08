-- ======================================================================================================================
-- Script Name    : Transform_OLAP_DASH_DASH_DAIL_PP_SUBR_GA_001.sql
-- Project        :
-- Area           : Dashboard
-- Source table   : 
-- Target table   : DTPVTA_DASH.DAIL_PP_SUBR_GA
--
-- VARIABLE {DB_RUNNING}   -> VERTICA
-- VARIABLE {DB_STAGE}     -> DTPVTT
-- VARIABLE {DB_ODS}       -> DTPVTO
-- VARIABLE {DB_AGG}       -> DTPVTA
-- VARIABLE {DB_TRG}       -> DTPVTC
-- VARIABLE {DB_COMMON}    -> DTPVTC
-- VARIABLE {DB_BASE}      -> DTPVTB
-- VARIABLE {DB_AGG_DASH}  -> DTPVTA_DASH
--
-- Author         : Sunisa N.
-- Change History :
-- Change Date  Changed By             Change Description
-- -----------  ---------------------  ---------------------------------------------------------------------------------
-- 28-10-2021   Sunisa N.              Create Version 1.0
-- 23-12-2021   Sunisa N.              Add column FRST_PACK_DT , FRST30D_USAG_FLAG
-- 21-02-2022   Sunisa N.              Add column AP1D_AMNT_BAND , AGMT_CHCK_FLAG , ME10_ID_GRP
-- ======================================================================================================================

CREATE LOCAL TEMP TABLE TEMP_PP_SPCL_TYPE ON COMMIT PRESERVE ROWS AS 
(
SELECT NADD.SUBR_ID
      --,COALESCE(DSP.SIM_SPCL_TYPE_CD,SSTH.SPCL_TYPE_CD) AS SIM_SPCL_TYPE_CD
      ,CASE WHEN DSP.SUBR_ID IS NOT NULL THEN DSP.SIM_SPCL_TYPE_CD
            ELSE CASE WHEN SSTH.SPCL_TYPE_CD = '' THEN 'N/A' ELSE SSTH.SPCL_TYPE_CD END
       END AS SIM_SPCL_TYPE_CD
     
FROM  ${DB_AGG}.CLSTR_DAIL_NET_ADD NADD
INNER JOIN ${DB_AGG}.SBSCRPN_LOGIC SL
ON    NADD.SBSCRPN_ID = SL.CURR_SBSCRPN_ID
LEFT  JOIN ${DB_AGG}.DIM_SUBR_PROFL AS DSP
ON    NADD.SUBR_ID = DSP.SUBR_ID
LEFT JOIN ${DB_BASE}.DWR_MSISDN_SIM_SPECIAL_TYPE_HIST AS SSTH
ON    SL.MSISDN = SSTH.MSISDN
AND   COALESCE(SSTH.SPCL_TYPE_CD,'') <> ''
AND   SL.SBSCRPN_START_DT BETWEEN  SSTH.RCRD_STRT_DT AND SSTH.RCRD_END_DT 

WHERE NADD.DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-2))+1 AND DATE '${DATE_DATE}'
AND   ZEROIFNULL(NADD.ACTVN) + ZEROIFNULL(NADD.PORT_IN) > 0
AND   NADD.ACCT_TYPE_CD = 0

LIMIT 1 OVER(PARTITION BY NADD.SUBR_ID ORDER BY SSTH.RCRD_STRT_DT  ASC) 
)
SEGMENTED BY HASH(SUBR_ID) ALL NODES
;
----------------------------------------------------------------------------------------
-- Prepaid GA
----------------------------------------------------------------------------------------
CREATE LOCAL TEMP TABLE TEMP_PP_SUBR_GA ON COMMIT PRESERVE ROWS AS 
(

SELECT CAST(TO_CHAR(NADD.DAY_ID, 'YYYYMM') AS INT) AS SWON_MNTH_ID
      ,NADD.DAY_ID AS SWON_DT
      ,CASE WHEN NADD.ACTVN > 0   THEN 'Sale' 
            WHEN NADD.PORT_IN > 0 THEN 'Port In' 
           --WHEN NADD.PO2PP > 0   THEN 'Post2Pre'
       END AS SWON_TYPE
      ,CLSTR_MAST.ZONE_EN
      ,CLSTR_MAST.CLSTR_NM
      ,CLSTR_MAST.PROVINCE_CD
      ,CLSTR_MAST.PROVINCE_EN
      ,CLSTR_MAST.AMPHUR_CD
      ,CLSTR_MAST.AMPHUR_EN
      ,CLSTR_MAST.TUMBON_CD
      ,CLSTR_MAST.TUMBON_EN
      ,CASE 
            WHEN DSST.SIM_SPCL_TYPE_CD IN ('B84', 'B85') THEN '+ Reward Troop'
            WHEN DSST.SIM_SPCL_TYPE_CD IN ('B86') THEN '+ Virus'
           -- WHEN DSST.SIM_SPCL_TYPE_CD IN ('B95', 'D25') THEN '+ PineApple'
            WHEN DSST.SIM_SPCL_TYPE_CD IN ('B95', 'D25') 
            THEN CASE WHEN PRTNR_CHNL.MAP_PRTNR_CHNL_TYPE = 'Branded' THEN '+ Gift SIM' ELSE '+ PineApple' END        
            WHEN DSST.SIM_SPCL_TYPE_CD IN ('B68') THEN '4G SIM'
            WHEN DSST.SIM_SPCL_TYPE_CD IN ('B99') THEN 'Super 4G'
            WHEN NADD.DAY_ID <= DATE '2017-02-13' AND DSST.SIM_SPCL_TYPE_CD IN ('A48', 'A65') THEN 'Any Net SIM'
            WHEN DSST.SIM_SPCL_TYPE_CD IN ('A48', 'A65', 'A53') THEN 'Go Plern Anynet'
            WHEN DSST.SIM_SPCL_TYPE_CD IN ('B98', 'D24') THEN 'Go Plern'    
            WHEN DSST.SIM_SPCL_TYPE_CD IN ('B45') THEN 'Social Hero'
               
            WHEN UPPER(DSST.SIM_SPCL_TYPE_NM) LIKE '%TOUR%' 
              OR UPPER(DSST.SIM_SPCL_TYPE_NM) LIKE '%FOREIGN%' 
              OR UPPER(DSST.SIM_SPCL_TYPE_NM) LIKE '%HOLIDAY%' 
              OR UPPER(DSST.SIM_SPCL_TYPE_NM) LIKE '%TOURGUIDE%'  
            THEN 'Tourist'
            WHEN DSST.SIM_SPCL_TYPE_NM LIKE '%MM%' 
              OR UPPER(DSST.SIM_SPCL_TYPE_NM) LIKE '%MYANMAR%'  
              OR UPPER(DSST.SIM_SPCL_TYPE_NM) LIKE '%BURMESE%' 
              OR DSST.SIM_SPCL_TYPE_CD IN ('D21', 'D22', 'D23') 
            THEN 'Myanmar'
            WHEN UPPER(DSST.SIM_SPCL_TYPE_NM) LIKE '%LAO%' THEN 'Lao'
            WHEN DSST.SIM_SPCL_TYPE_NM LIKE '%CM%' 
                 OR UPPER(DSST.SIM_SPCL_TYPE_NM) LIKE '%CAMBODIA%' 
                 OR UPPER(DSST.SIM_SPCL_TYPE_NM) LIKE '%KHMER%' 
            THEN  'Cambodia'
            ELSE 'Other Mass' 
       END AS SIM_TYPE      
       
      ,CASE 
            WHEN RTR_INFO.PRTNR_NM LIKE '%Tesco Lotus (Hypermart)%' THEN 'Modern Trade'
            WHEN PRTNR_CHNL.MAP_PRTNR_CHNL_TYPE = 'Retail'  THEN 'Retail Sales'
            WHEN PRTNR_CHNL.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND PRTNR_CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Direct sales' THEN 'Direct Sales'
            WHEN PRTNR_CHNL.MAP_PRTNR_CHNL_TYPE = 'Branded' AND PRTNR_CHNL.MAP_RTR_TYPE = 'dtac center FOFO' THEN 'FOFO'
            WHEN PRTNR_CHNL.MAP_PRTNR_CHNL_TYPE = 'Branded' AND (PRTNR_CHNL.MAP_RTR_TYPE = 'dtac express' OR PRTNR_CHNL.MAP_RTR_TYPE = 'dtac hall')  THEN 'dtac Hall'
            WHEN PRTNR_CHNL.MAP_PRTNR_CHNL_TYPE = 'Branded' AND PRTNR_CHNL.MAP_RTR_TYPE = 'dtac center COCO' THEN 'COCO'
            WHEN PRTNR_CHNL.MAP_PRTNR_CHNL_TYPE = 'Partner' AND PRTNR_CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Wholesales & Alternative' THEN 'Whole Sales'
            WHEN PRTNR_CHNL.MAP_PRTNR_CHNL_TYPE = 'Partner' AND PRTNR_CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'Modern Trade'
            WHEN PRTNR_CHNL.MAP_PRTNR_CHNL_TYPE = 'Partner' AND PRTNR_CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'Key Account'
            ELSE 'Other' 
       END AS CHANNEL
      ,CASE WHEN PRTNR_CHNL.MAP_PRTNR_CHNL_TYPE = 'Retail' THEN 'Retail Sales'
            WHEN DTR_INFO.PRTNR_NM LIKE '%Postpaid Van Project%' THEN 'Postpaid Van'
            WHEN PRTNR_CHNL.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND PRTNR_CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Direct sales' THEN 'Direct Sales'
            --WHEN PRTNR_CHNL.MAP_PRTNR_CHNL_TYPE = 'Branded' AND DTR_INFO.PRTNR_NM LIKE '%Postpaid Van Project%' THEN 'Postpaid Van'
            WHEN PRTNR_CHNL.MAP_PRTNR_CHNL_TYPE = 'Branded' AND PRTNR_CHNL.MAP_RTR_TYPE = 'dtac center FOFO' THEN 'FOFO'
            WHEN PRTNR_CHNL.MAP_PRTNR_CHNL_TYPE = 'Branded' AND (PRTNR_CHNL.MAP_RTR_TYPE = 'dtac express' OR PRTNR_CHNL.MAP_RTR_TYPE = 'dtac hall')  THEN 'dtac Hall'
            WHEN PRTNR_CHNL.MAP_PRTNR_CHNL_TYPE = 'Branded' AND PRTNR_CHNL.MAP_RTR_TYPE = 'dtac center COCO' THEN 'COCO'
            --WHEN PRTNR_CHNL.MAP_PRTNR_CHNL_TYPE = 'Partner' AND PRTNR_CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Wholesales & Alternative' AND DTR_INFO.PRTNR_NM LIKE '%Export%' THEN 'Interwholesale'
            --WHEN PRTNR_CHNL.MAP_PRTNR_CHNL_TYPE = 'Partner' AND PRTNR_CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Wholesales & Alternative' AND (DTR_INFO.PRTNR_NM LIKE '%ธนาคารกสิกร%' OR DTR_INFO.PRTNR_NM LIKE '%DOL_%' OR DTR_INFO.PRTNR_NM LIKE '%แบงคอก เมโทร%' ) THEN 'Alternative'
            --WHEN PRTNR_CHNL.MAP_PRTNR_CHNL_TYPE = 'Partner' AND PRTNR_CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Wholesales & Alternative' THEN 'Local Wholesale'
            WHEN PRTNR_CHNL.MAP_PRTNR_CHNL_TYPE = 'Partner' AND PRTNR_CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Wholesales & Alternative' 
	    THEN CASE WHEN DTR_INFO.PRTNR_NM LIKE 'Export%' THEN 'Interwholesale'
		      WHEN DTR_INFO.PRTNR_NM LIKE 'DOL_%' THEN  'Alternative'  
                      WHEN DTR_INFO.PRTNR_NM IN ('บริษัท ธนาคารกสิกรไทย จำกัด (มหาชน)') THEN  'Alternative' 
		      WHEN DTR_INFO.PRTNR_NM IN ('Local Wholesales_บริษัท เซ็นทรัล เจดี คอมเมิร์ซ จำกัด')  THEN 'Alternative'
		      ELSE 'Local Wholesale'
	         END
            WHEN PRTNR_CHNL.MAP_PRTNR_CHNL_TYPE = 'Partner' AND PRTNR_CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'Modern Trade'
            WHEN PRTNR_CHNL.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND PRTNR_CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Event' THEN 'Key Account'
            WHEN PRTNR_CHNL.MAP_PRTNR_CHNL_TYPE = 'Partner' AND PRTNR_CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'Key Account'
            WHEN DTR_INFO.PRTNR_NM LIKE '%Call Center%' THEN 'Call Center'
            ELSE 'Other' 
       END AS SALE_CHANNEL
       
      ,DTR_INFO.PRTNR_CD AS DTR_CD
      ,DTR_INFO.PRTNR_NM AS DTR_NM
      
      ,RTR_INFO.PRTNR_CD AS RTR_CD
      ,RTR_INFO.PRTNR_NM AS RTR_NM
      
      ,NADD.SUBR_ID
      ,NADD.SBSCRPN_ID

      ,DSST.SIM_SPCL_TYPE_CD AS SPCL_TYPE_CD
      ,DSST.SIM_SPCL_TYPE_NM AS SPCL_TYPE_NM
      
      ,COALESCE(TOURIST_SIM.PROD_PRICE, SIM_PRCE.SIM_PRICE, 0) AS SIM_PROD_PRICE
      ,COALESCE(TOURIST_SIM.SERVICE_REVN_AMT, SIM_PRCE.SRVC_REVN_AMNT, 0) AS SIM_SERVICE_REVN_AMT

FROM  ${DB_AGG}.CLSTR_DAIL_NET_ADD AS NADD
--LEFT  JOIN ${DB_AGG}.DIM_SUBR_PROFL AS DSP 
LEFT  JOIN TEMP_PP_SPCL_TYPE AS DSP
ON    NADD.SUBR_ID = DSP.SUBR_ID
LEFT  JOIN ${DB_AGG}.DIM_SIM_SPCL_TYPE AS DSST 
ON    DSP.SIM_SPCL_TYPE_CD = DSST.SIM_SPCL_TYPE_CD

LEFT  JOIN ${DB_AGG}.ODS_DEF_CLSTR_TOURIST_CODE AS TOURIST_SIM 
ON    DSST.SIM_SPCL_TYPE_CD = TOURIST_SIM.SPCL_TYPE_CD
LEFT  JOIN ${DB_AGG}.IM_SIM_COST_PRICE_MAST_CLSTR AS  SIM_PRCE
ON    DSST.SIM_SPCL_TYPE_CD = SIM_PRCE.SIM_SPCL_TYPE
LEFT  JOIN ${DB_AGG}.CLSTR_DMS_PRTNR_MAPP_CHANNEL AS PRTNR_CHNL 
ON    NADD.RTR_ID = PRTNR_CHNL.PRTNR_ID
LEFT  JOIN ${DB_AGG}.MAST_DMS_PRTNR_INFO AS RTR_INFO
ON    NADD.RTR_ID = RTR_INFO.PRTNR_ID
LEFT  JOIN ${DB_AGG}.MAST_DMS_PRTNR_INFO AS DTR_INFO
ON    NADD.DTR_ID = DTR_INFO.PRTNR_ID
LEFT  JOIN ${DB_AGG}.ODS_DEF_CLSTR_MAST_POPP AS CLSTR_MAST
ON    NADD.PROVNC_CD = CLSTR_MAST.PROVINCE_CD 
AND   NADD.AMPHUR_CD = CLSTR_MAST.AMPHUR_CD 
AND   NADD.TMBN_CD   = CLSTR_MAST.TUMBON_CD
AND   NADD.ACCT_TYPE_CD = CLSTR_MAST.ACCT_TYPE_CD  
AND   CLSTR_MAST.REC_END_DT =  '9999-12-31 23:59:59'

WHERE NADD.DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-2))+1 AND DATE '${DATE_DATE}'
AND   ZEROIFNULL(NADD.ACTVN) + ZEROIFNULL(NADD.PORT_IN) > 0
AND   NADD.ACCT_TYPE_CD = 0

)
SEGMENTED BY HASH(SUBR_ID, SWON_DT) ALL NODES
;


------------------------------------------------------------------------------------------
-- AP 1 days (50B, Any Price) and AP 30 days
------------------------------------------------------------------------------------------

CREATE LOCAL TEMP TABLE TEMP_PP_SUBR_AP ON COMMIT PRESERVE ROWS AS 
(
SELECT 

      GA.SUBR_ID
     ,GA.SWON_DT
     ,MAX(CASE WHEN AP.AP_DT = GA.SWON_DT AND AP.AP_TYPE = 'Topping' AND AP.AP_AMNT >= 50 THEN  'AP 01D'  ELSE '-' END) AS AP_FLAG
     ,MAX(CASE WHEN AP.AP_DT = GA.SWON_DT THEN 1 ELSE 0 END) AS AP1D_ANYPRC_FLAG
     ,SUM(CASE WHEN AP.AP_DT = GA.SWON_DT THEN AP.AP_AMNT ELSE 0 END ) AS AP1D_ANYPRC_AMNT
     ,MAX(CASE WHEN AP.AP_DT BETWEEN GA.SWON_DT AND LAST_DAY(GA.SWON_DT) THEN 1 ELSE 0 END) AS AP30D_INMNTH_FLAG
     ,SUM(CASE WHEN AP.AP_DT BETWEEN GA.SWON_DT AND LAST_DAY(GA.SWON_DT) THEN AP.AP_AMNT ELSE 0 END ) AS AP30D_INMNTH_AMNT
     ,MAX(CASE WHEN AP.AP_DT BETWEEN GA.SWON_DT AND GA.SWON_DT+29 THEN 1 ELSE 0 END) AS AP30D_ROLLNG_FLAG
     ,SUM(CASE WHEN AP.AP_DT BETWEEN GA.SWON_DT AND GA.SWON_DT+29 THEN AP.AP_AMNT ELSE 0 END ) AS AP30D_ROLLNG_AMNT
     ,MAX(1) AS AP30D_ROLLNG_FLG
     ,SUM(AP.AP_AMNT) AS AP1D_ROLLNG_AMNT
FROM  ${DB_AGG_DASH}.DAIL_PP_SUBR_AP AS AP
INNER JOIN  TEMP_PP_SUBR_GA AS GA
ON    AP.SUBR_ID = GA.SUBR_ID 
AND   AP.AP_DT >= GA.SWON_DT  
GROUP BY 1,2
)
SEGMENTED BY HASH(SUBR_ID,SWON_DT) ALL NODES
;

------------------------------------------------------------------------------------------
-- Revenue 30 Day
------------------------------------------------------------------------------------------
CREATE LOCAL TEMP TABLE TEMP_PP_REVN_AFTER ON COMMIT PRESERVE ROWS AS 
(

SELECT
        GA.SUBR_ID
      , GA.SWON_DT
      , SUM(REVN_AF_SHAR) AS REVN_AMNT
FROM  ${DB_AGG}.CLSTR_DAIL_SUBR_PP_REVN_TTL AS REVN
INNER JOIN TEMP_PP_SUBR_GA AS GA
ON    REVN.SUBR_ID = GA.SUBR_ID
AND   REVN.DAY_ID BETWEEN GA.SWON_DT AND GA.SWON_DT + 29

WHERE GA.SWON_DT BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-2))+1 AND DATE '${DATE_DATE}'
GROUP BY 1, 2

) SEGMENTED BY HASH(SUBR_ID,SWON_DT) ALL NODES;


------------------------------------------------------------------------------------------
--Find first package topping
------------------------------------------------------------------------------------------
CREATE LOCAL TEMP TABLE TEMP_PP_GA_SUBR_FRST_PKG ON COMMIT PRESERVE ROWS AS
(
SELECT
       GA.SUBR_ID
      ,GA.SWON_DT
      ,VAS.EVENT_START_DT AS FRST_PACK_DT
      ,DP.PKG_CD AS FRST_PACK_CD
      ,CASE WHEN DP.PKG_CD IN (
                                   '21231564'
                                  ,'21231691'
                                  ,'21231533'
                                  ,'21231775'
                                  ,'21231626'
                                  ,'21231728'
                                  ,'21231782'
                                  ,'21231730'
                                  ,'21231524'
                                  ,'21231339'
                                  ,'21231722'
                                  ,'21231724'
                                  ,'21231687'
                                  ,'21231723'
                                  ,'21231759'
                                  ,'21231774'
                                  ,'21231470'
                                  ,'21231506'
                                  ,'21231534'
                                  ,'21231526'
                                  ,'21231340'
                                  ,'21231613'
                                  ,'21231689'
                                  ,'21231726'
                                  ,'21231783'
                                  ,'21231874'
                                  ,'21231875'
                                  ,'21231790'
                                  ,'21231799'
                                  ,'21231800'
                                  ,'21231853'
                                  ,'21231854'
                                  ,'21231857'
                                  ,'21231858'
                                  ,'21231883'
                                  ,'21231886'
                                  )
             THEN 'Discount Topping'
             ELSE 'Non-discount Topping' END AS FRST_PACK_FLAG
      ,DISC.PACK_DISC_SUB_TYPE AS FRST_PACK_DISC_SUB_TYPE
FROM  ${DB_AGG}.DAIL_VAS_REG AS VAS
INNER JOIN TEMP_PP_SUBR_GA AS GA
ON    VAS.SBSCRPN_ID = GA.SBSCRPN_ID
INNER JOIN ${DB_AGG}.DIM_PROD AS DP
ON    VAS.PKG_PROD_ID = DP.PROD_ID
LEFT  JOIN ${DB_AGG}_ADHOC.CVM_MST_PKG_DISC_TYPE AS DISC
ON    DP.PKG_CD = DISC.PACK_CD
WHERE DP.PKG_CD LIKE '2%'
AND   VAS.PKG_PROD_ID LIKE '022%'
AND   VAS.EVENT_STAT_TYPE_NM = 'S'
AND   VAS.REVN_AMNT > 0.00
AND   CAST(VAS.EVENT_START_DT AS DATE) >= LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-2))+1  
LIMIT 1 OVER (PARTITION BY GA.SUBR_ID,GA.SWON_DT ORDER BY VAS.EVENT_START_DT ASC, VAS.REVN_AMNT DESC , DP.PKG_CD ASC)
) SEGMENTED BY HASH(SUBR_ID,SWON_DT) ALL NODES;


CREATE LOCAL TEMPORARY TABLE TEMP_GA_PP_REG_DOC ON COMMIT PRESERVE ROWS AS (
SELECT
       GA.SUBR_ID
      ,GA.SWON_DT
      ,SUBR.AGMT_CHCK_FLAG 
      --,DFPM.LONG_DESC 
      ,SUBR.AGMT_CHCK_DATE 
      --,IDFPM.LONG_DESC 
FROM  TEMP_PP_SUBR_GA AS GA
INNER JOIN ${DB_BASE}.DWR_CCB_CS_SUBR_PCN AS SUBR
ON   GA.SBSCRPN_ID = SUBR.SBSCRPN_ID
/*
LEFT JOIN ${DB_ODS}.DIM_CCB_CS_DFPM AS DFPM
ON   SUBR.AGMT_CHCK_FLAG = DFPM.VLUE_CHAR
AND  DFPM.DFPM_CODE LIKE 'AGMT_CHCK_FLAG%'
AND  DFPM.FILE_DATE = '${DATE_DATE}'

LEFT JOIN ${DB_BASE}.DWR_CCB_CS_AGMT_ICRS AS ICRS
ON   GA.SBSCRPN_ID = ICRS.SBSCRPN_ID

LEFT JOIN ${DB_ODS}.DIM_CCB_CS_DFPM AS IDFPM
ON   ICRS.INCP_RESN = IDFPM.VLUE_CHAR
AND  IDFPM.DFPM_CODE LIKE '%ICRS%'
AND  IDFPM.FILE_DATE = '${DATE_DATE}
*/
) SEGMENTED BY HASH(SUBR_ID,SWON_DT) ALL NODES;

-----------------------------------------------------------
-- MERGE DATA
-----------------------------------------------------------

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
       SWON_MNTH_ID
      ,SWON_DT
      ,SUBR_ID
      ,SBSCRPN_ID
      ,SWON_TYPE
      ,SIM_TYPE
      ,CHANNEL
      ,SALE_CHANNEL
      ,ZONE_EN
      ,CLSTR_NM
      ,PROVINCE_CD
      ,PROVINCE_EN
      ,AMPHUR_CD
      ,AMPHUR_EN
      ,TUMBON_CD
      ,TUMBON_EN
      ,DTR_CD
      ,DTR_NM
      ,RTR_CD
      ,RTR_NM
      /*
      ,SALE_CD
      ,SALE_NM
      ,ZBH_CD
      ,ZBH_NM
      ,CBH_CD
      ,CBH_NM
      */
      ,SPCL_TYPE_CD
      ,SPCL_TYPE_NM
      ,SIM_PROD_PRICE
      ,SIM_SERVICE_REVN_AMNT
      ,IMEI
      ,ARC_TYPE
      ,USER_TYPE
      ,AP_FLAG
      ,AP1D_AMNT_BAND
      ,AP1D_ANYPRC_FLAG
      ,AP1D_ANYPRC_AMNT
      ,AP1D50_FLAG
      ,AP1D50_AMNT
      ,AP30D_FLAG
      ,AP30D_AMNT
      ,AP30D_ROLLNG_FLAG
      ,AP30D_ROLLNG_AMNT
      ,FRST_PACK_FLAG
      ,FRST_PACK_CD
      ,FRST_PACK_DT
      ,FRST_PACK_DISC_SUB_TYPE
      ,M00_REVN_AMNT
      ,ACTV_PREV_MNTH_ID 
      ,ACTV_PREV_SBSCRPN_ID 
      ,ACTV_PREV_REVN_AMNT 
      ,FRST30D_USAG_FLAG
      ,AGMT_CHCK_FLAG
      ,ME10_ID_GRP
)
SELECT
       GA.SWON_MNTH_ID
      ,GA.SWON_DT
      ,GA.SUBR_ID
      ,GA.SBSCRPN_ID
      ,GA.SWON_TYPE
      ,GA.SIM_TYPE
      ,GA.CHANNEL
      ,GA.SALE_CHANNEL
      ,GA.ZONE_EN
      ,GA.CLSTR_NM
      ,GA.PROVINCE_CD
      ,GA.PROVINCE_EN
      ,GA.AMPHUR_CD
      ,GA.AMPHUR_EN
      ,GA.TUMBON_CD
      ,GA.TUMBON_EN
      ,GA.DTR_CD
      ,GA.DTR_NM
      ,GA.RTR_CD
      ,GA.RTR_NM
      /*
      ,HRCY.RS_CD AS SALE_CD
      ,HRCY.RS_NM AS SALE_NM
      ,HRCY.ZBH_CD 
      ,HRCY.ZBH_NM
      ,HRCY.CBH_CD
      ,HRCY.CBH_NM
      */
      ,GA.SPCL_TYPE_CD
      ,GA.SPCL_TYPE_NM
      ,GA.SIM_PROD_PRICE
      ,GA.SIM_SERVICE_REVN_AMT
      ,TGT.IMEI
      ,TGT.ARC_TYPE
      ,TGT.USER_TYPE
      ,COALESCE(AP.AP_FLAG,'-') AS AP_FLAG
      ,CASE WHEN COALESCE(AP.AP1D_ANYPRC_AMNT,0) <1 THEN '0'					
            WHEN COALESCE(AP.AP1D_ANYPRC_AMNT,0) BETWEEN 1 AND 49.9999 THEN '1-49'					
            WHEN COALESCE(AP.AP1D_ANYPRC_AMNT,0) BETWEEN 50 AND 99.9999 THEN '50-99'					
            WHEN COALESCE(AP.AP1D_ANYPRC_AMNT,0) BETWEEN 100 AND 119.9999 THEN '100-119'					
            WHEN COALESCE(AP.AP1D_ANYPRC_AMNT,0) BETWEEN 120 AND 149.9999 THEN '120-149'					
            WHEN COALESCE(AP.AP1D_ANYPRC_AMNT,0) BETWEEN 150 AND 199.9999 THEN '150-199'					
            WHEN COALESCE(AP.AP1D_ANYPRC_AMNT,0) BETWEEN 200 AND 249.9999 THEN '200-249'					
            WHEN COALESCE(AP.AP1D_ANYPRC_AMNT,0) BETWEEN 250 AND 299.9999 THEN '250-299'    					
            WHEN COALESCE(AP.AP1D_ANYPRC_AMNT,0) >=300 THEN '>=300'					
       END AS AP1D_AMNT_BAND
      ,COALESCE(AP.AP1D_ANYPRC_FLAG,0) AS AP1D_ANYPRC_FLAG
      ,COALESCE(AP.AP1D_ANYPRC_AMNT,0) AS AP1D_ANYPRC_AMNT
      ,CASE WHEN AP.AP1D_ANYPRC_AMNT >= 50 THEN 1 ELSE 0 END AS AP1D50_FLAG
      ,CASE WHEN AP.AP1D_ANYPRC_AMNT >= 50 THEN AP.AP1D_ANYPRC_AMNT ELSE 0 END AS AP1D50_AMNT
      ,COALESCE(AP.AP30D_INMNTH_FLAG,0) AS AP30D_INMNTH_FLAG
      ,COALESCE(AP.AP30D_INMNTH_AMNT,0) AS AP30D_INMNTH_AMNT
      ,COALESCE(AP.AP30D_ROLLNG_FLAG,0) AS AP30D_ROLLNG_FLAG
      ,COALESCE(AP.AP30D_ROLLNG_AMNT,0) AS AP30D_ROLLNG_AMNT
      ,COALESCE(PKG.FRST_PACK_FLAG,'Non Topping') AS FRST_PACK_FLAG
      ,PKG.FRST_PACK_CD 
      ,PKG.FRST_PACK_DT
      ,CASE WHEN PKG.FRST_PACK_FLAG = 'Discount Topping' AND PKG.FRST_PACK_DISC_SUB_TYPE IS NULL THEN 'Other'
            ELSE PKG.FRST_PACK_DISC_SUB_TYPE
       END AS FRST_PACK_DISC_SUB_TYPE
      ,COALESCE(REVN.REVN_AMNT,0) AS M00_REVN_AMNT
      ,TGT.ACTV_PREV_MNTH_ID 
      ,TGT.ACTV_PREV_SBSCRPN_ID 
      ,TGT.ACTV_PREV_REVN_AMNT 
      ,COALESCE(TGT.FRST30D_USAG_FLAG,0) AS FRST30D_USAG_FLAG
      ,REG.AGMT_CHCK_FLAG
      ,TGT.ME10_ID_GRP

FROM  TEMP_PP_SUBR_GA AS GA
LEFT  JOIN TEMP_PP_SUBR_AP AS AP
ON    GA.SUBR_ID = AP.SUBR_ID
AND   GA.SWON_DT = AP.SWON_DT
LEFT  JOIN TEMP_PP_REVN_AFTER AS REVN
ON    GA.SUBR_ID = REVN.SUBR_ID
AND   GA.SWON_DT = REVN.SWON_DT
LEFT  JOIN TEMP_PP_GA_SUBR_FRST_PKG AS PKG
ON    GA.SUBR_ID = PKG.SUBR_ID
AND   GA.SWON_DT = PKG.SWON_DT
LEFT  JOIN ${DB_AGG_DASH}.DAIL_PP_SUBR_GA AS TGT
ON    GA.SUBR_ID = TGT.SUBR_ID
AND   GA.SWON_DT = TGT.SWON_DT
--AND   TGT.BUSINESS_DATE <= DATE '${DATE_DATE}'
/*
LEFT  JOIN ${DB_AGG}.MAST_DRS_SALES_HRCY AS HRCY
ON    GA.RTR_CD = HRCY.DMS_RTR_CD
*/
LEFT  JOIN TEMP_GA_PP_REG_DOC AS REG
ON    GA.SUBR_ID = REG.SUBR_ID
AND   GA.SWON_DT = REG.SWON_DT
WHERE GA.SWON_DT BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-2))+1 AND DATE '${DATE_DATE}';
;

SELECT CASE WHEN COUNT(*) > 0 THEN THROW_ERROR('Failure 9999 : Data Duplicate') END
FROM
(
SELECT SUBR_ID
FROM  ${DB_STAGE}.${RTG_TABLE_NAME}
GROUP BY 1
HAVING COUNT(*)>1
) DUP;

-----------------------------------------------------------
-- CLEAR DATA --
-----------------------------------------------------------
--DELETE FROM ${DB_AGG_DASH}.DAIL_PP_SUBR_GA
--WHERE SWON_DT BETWEEN LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}',-2))+1 AND DATE '${DATE_DATE}';

SELECT DROP_PARTITIONS('${DB_AGG_DASH}.DAIL_PP_SUBR_GA',LAST_DAY(ADD_MONTHS(DATE '${DATE_DATE}', -2))+1,DATE '${DATE_DATE}','true');

-----------------------------------------------------------
-- INSERT TO TARGET TABLE
-----------------------------------------------------------

INSERT INTO ${DB_AGG_DASH}.DAIL_PP_SUBR_GA
(
       SWON_MNTH_ID
      ,SWON_DT
      ,SUBR_ID
      ,SBSCRPN_ID
      ,SWON_TYPE
      ,SIM_TYPE
      ,CHANNEL
      ,SALE_CHANNEL
      ,ZONE_EN                       
      ,CLSTR_NM  
      ,PROVINCE_CD      
      ,PROVINCE_EN
      ,AMPHUR_CD      
      ,AMPHUR_EN       
      ,TUMBON_CD      
      ,TUMBON_EN
      ,DTR_CD
      ,DTR_NM
      ,RTR_CD
      ,RTR_NM
      /*
      ,SALE_CD
      ,SALE_NM
      ,ZBH_CD
      ,ZBH_NM
      ,CBH_CD
      ,CBH_NM
      */
      ,SPCL_TYPE_CD
      ,SPCL_TYPE_NM
      ,SIM_PROD_PRICE
      ,SIM_SERVICE_REVN_AMNT
      ,IMEI
      ,ARC_TYPE
      ,USER_TYPE
      ,AP_FLAG
      ,AP1D_AMNT_BAND
      ,AP1D_ANYPRC_FLAG
      ,AP1D_ANYPRC_AMNT
      ,AP1D50_FLAG
      ,AP1D50_AMNT
      ,AP30D_FLAG
      ,AP30D_AMNT
      ,AP30D_ROLLNG_FLAG
      ,AP30D_ROLLNG_AMNT
      ,FRST_PACK_FLAG
      ,FRST_PACK_CD
      ,FRST_PACK_DT
      ,FRST_PACK_DISC_SUB_TYPE
      ,M00_REVN_AMNT
      ,ACTV_PREV_MNTH_ID 
      ,ACTV_PREV_SBSCRPN_ID 
      ,ACTV_PREV_REVN_AMNT 
      ,FRST30D_USAG_FLAG
      ,AGMT_CHCK_FLAG
      ,ME10_ID_GRP
      ,BUSINESS_DATE
      ,EXECUTION_ID
      ,PROCESS_NAME
      ,DW_LAST_UPDATE_TIME
)
SELECT
       SWON_MNTH_ID
      ,SWON_DT   
      ,SUBR_ID
      ,SBSCRPN_ID
      ,SWON_TYPE
      ,SIM_TYPE
      ,CHANNEL
      ,SALE_CHANNEL
      ,ZONE_EN                       
      ,CLSTR_NM  
      ,PROVINCE_CD      
      ,PROVINCE_EN
      ,AMPHUR_CD      
      ,AMPHUR_EN       
      ,TUMBON_CD      
      ,TUMBON_EN 
      ,DTR_CD                        
      ,DTR_NM                        
      ,RTR_CD                        
      ,RTR_NM                             
      /*
      ,SALE_CD
      ,SALE_NM
      ,ZBH_CD
      ,ZBH_NM
      ,CBH_CD
      ,CBH_NM
      */
      ,SPCL_TYPE_CD
      ,SPCL_TYPE_NM
      ,SIM_PROD_PRICE
      ,SIM_SERVICE_REVN_AMNT
      ,IMEI
      ,ARC_TYPE
      ,USER_TYPE
      ,AP_FLAG
      ,AP1D_AMNT_BAND
      ,AP1D_ANYPRC_FLAG
      ,AP1D_ANYPRC_AMNT
      ,AP1D50_FLAG
      ,AP1D50_AMNT
      ,AP30D_FLAG
      ,AP30D_AMNT
      ,AP30D_ROLLNG_FLAG
      ,AP30D_ROLLNG_AMNT
      ,FRST_PACK_FLAG
      ,FRST_PACK_CD
      ,FRST_PACK_DT
      ,FRST_PACK_DISC_SUB_TYPE
      ,M00_REVN_AMNT
      ,ACTV_PREV_MNTH_ID 
      ,ACTV_PREV_SBSCRPN_ID 
      ,ACTV_PREV_REVN_AMNT 
      ,FRST30D_USAG_FLAG
      ,AGMT_CHCK_FLAG
      ,ME10_ID_GRP
      ,DATE'${DATE_DATE}' AS BUSINESS_DATE
      ,'${EXECUTION_ID}' AS EXECUTION_ID
      ,'${PROCESS_NAME}' AS PROCESS_NAME
      ,CURRENT_TIMESTAMP AS DW_LAST_UPDATE_TIME
FROM  ${DB_STAGE}.${RTG_TABLE_NAME}
;



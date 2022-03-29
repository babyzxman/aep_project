-- ======================================================================================================================
-- Script Name    : Transform_OLAP_SUB_SUB_HOUR_NET_ADD_UPD_001.sql
-- Project        :
-- Area           : Profile
-- Source table   : DTPVTA.CLSTR_DAIL_NET_ADD 
--                : 
-- Target table   : DTPVTA.HOUR_NET_ADD
--                
-- VARIABLE {DB_RUNNING} -> VERTICA
-- VARIABLE {DB_STAGE}   -> DTPVTT
-- VARIABLE {DB_ODS}     -> DTPVTO
-- VARIABLE {DB_AGG}     -> DTPVTA
-- VARIABLE {DB_TRG}     -> DTPVTC
-- VARIABLE {DB_COMMON}  -> DTPVTC
-- VARIABLE {DB_BASE}    -> DTPVTB
--
-- Author         : Sunisa N.
-- Change History :
-- Change Date  Changed By             Change Description
-- -----------  ---------------------  ---------------------------------------------------------------------------------
-- 15-01-2021   Sunisa N.              Create Version 1.0
-- ======================================================================================================================

DROP TABLE IF EXISTS ${DB_STAGE}.HOUR_NET_ADD_UPD_SUB;
CREATE TABLE ${DB_STAGE}.HOUR_NET_ADD_UPD_SUB LIKE ${DB_AGG}.HOUR_NET_ADD INCLUDING PROJECTIONS;

INSERT INTO ${DB_STAGE}.HOUR_NET_ADD_UPD_SUB
(
       DAY_ID
      ,HOUR_ID
      ,SBSCRPN_ID
      ,ACCT_ID
      ,MSISDN
      ,SWTCH_ON_DT
      ,PROVNC_CD
      ,AMPHUR_CD
      ,TMBN_CD
      ,COMP_CD
      ,ACCT_TYPE_CD
      ,ACCT_CLASS_CD
      ,CORP_GRP_CD
      ,SGMT_CD
      ,OFFER_ID
      ,RTR_ID
      ,DTR_ID
      ,CORP_M2M
      ,CHNL
      ,SIM_SPCL_TYPE_CD
      ,ACTVN
      ,PORT_IN
      ,PP2PO
      ,PO2PP
      ,GROSSADD_CHNL
      ,RBH_CD
      ,ZBH_CD
      ,CBH_CD
      ,SELLER
      ,BUSINESS_DATE
      ,EXECUTION_ID
      ,PROCESS_NAME
      ,DW_LAST_UPDATE_TIME
)
SELECT
       SUBR.DAY_ID
      ,SUBR.HOUR_ID
      ,SUBR.SBSCRPN_ID
      ,SL.ACCT_ID
      ,SL.MSISDN
      ,SL.SBSCRPN_START_DT
      ,SUBR.PROVNC_CD
      ,SUBR.AMPHUR_CD
      ,SUBR.TMBN_CD
      ,SUBR.COMP_CD
      ,SUBR.ACCT_TYPE_CD
      ,SUBR.ACCT_CLASS_CD
      ,SUBR.CORP_GRP_CD
      ,SUBR.SGMT_CD
      ,SUBR.OFFER_ID
      ,SUBR.RTR_ID
      ,SUBR.DTR_ID
      ,SUBR.CORP_M2M
      ,SUBR.CHNL
      ,LOCN.SIM_SPCL_TYPE_CD
      ,SUBR.ACTVN
      ,SUBR.PORT_IN
      ,SUBR.PP2PO
      ,SUBR.PO2PP
      ,CASE WHEN SUBR.ACCT_TYPE_CD = 0
            THEN CASE WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Retail'  THEN 'Retail Sales'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Direct sales' THEN 'Direct Sales'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Branded' AND CHNL.MAP_RTR_TYPE = 'dtac center FOFO' THEN 'FOFO'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Branded' AND CHNL.MAP_RTR_TYPE = 'dtac hall'  THEN 'dtac Hall'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Branded' AND CHNL.MAP_RTR_TYPE = 'dtac center COCO' THEN 'COCO'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Branded' AND CHNL.MAP_RTR_TYPE = 'dtac express' THEN 'dtac Express'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Partner' AND CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Wholesales & Alternative' THEN 'Whole Sales'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Partner' AND CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'Modern Trade'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Partner' AND CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'Key Account'
                     ELSE 'Others'
                  END
            WHEN SUBR.ACCT_TYPE_CD = 1
            THEN CASE WHEN SUBR.CHNL = 'Call center' THEN 'Call center'
                      WHEN SUBR.CHNL = 'OnlineMedia'
                        OR SUBR.CHNL = 'OnlineStore' THEN 'Digital'
                      WHEN SUBR.CHNL = 'Online' THEN 'Digital'
                      WHEN SUBR.CHNL = 'SelfService' THEN 'SelfService'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Branded' AND CHNL.MAP_RTR_TYPE = 'dtac center FOFO'  THEN 'FOFO'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Branded' AND CHNL.MAP_RTR_TYPE = 'dtac hall' AND CHNL.MAP_RTR_SUB_TYPE <> 'Postpaid VAN' THEN 'dtac Hall'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Branded' AND CHNL.MAP_RTR_TYPE = 'dtac center COCO' THEN 'COCO'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Branded' AND CHNL.MAP_RTR_TYPE = 'dtac express' THEN 'dtac Express'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Retail'  AND ( UPPER(CHNL.MAP_RTR_SUB_TYPE) LIKE '%BLUE SHOP%' OR UPPER(CHNL.MAP_RTR_SUB_TYPE) in ('FIGHTBACK – BLUE SHOP','FIGHTBACK – SIM WHOLESALES','FIGHTBACK & WIN BACK -  BLUE SHOP','FIGHTBACK & WIN BACK -  SIM WHOLESALES','SIM WHOLESALES','WIN BACK -  BLUE SHOP')) THEN 'Blue Shop'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Branded' AND CHNL.MAP_RTR_TYPE = 'dtac hall' AND CHNL.MAP_RTR_SUB_TYPE = 'Postpaid VAN' THEN 'Postpaid VAN'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND CHNL.MAP_RTR_TYPE = 'Van' AND CHNL.MAP_RTR_SUB_TYPE = 'Van' THEN 'Postpaid VAN'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Event' THEN 'Key Account'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Partner' AND CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'Key Account'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Partner' AND CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'Modern Trade'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'SME' THEN 'SME'
                      WHEN SUBR.SGMT_CD = 3000 THEN 'SME'
                      WHEN SUBR.SGMT_CD = 1000 AND IFNULL(SUBR.CORP_M2M,-1) = 0 THEN 'Corp'
                      WHEN SUBR.SGMT_CD = 1000 AND IFNULL(SUBR.CORP_M2M,-1) = 1 THEN 'Corp M2M'
                      ELSE 'Others'
                END
       END AS GROSSADD_CHNL
      ,CHNL_MGMT.SALES_CODE AS RBH_CD
      ,COALESCE(ZONE_MGMT.SALES_CODE,HRCY.ZBH_CD) AS ZBH_CD
      ,HRCY.CBH_CD
      ,CASE WHEN HRCY.SALES_ROLE = 'BC'  THEN HRCY.DTC_CD
            WHEN HRCY.SALES_ROLE = 'AMG' THEN HRCY.SVH_CD
            ELSE HRCY.RS_CD
       END AS SELLER
      ,SUBR.BUSINESS_DATE
      ,SUBR.EXECUTION_ID
      ,SUBR.PROCESS_NAME
      ,SUBR.DW_LAST_UPDATE_TIME

FROM  ${DB_AGG}.CLSTR_DAIL_NET_ADD SUBR
INNER JOIN ${DB_AGG}.SBSCRPN_LOGIC SL
ON    SUBR.SBSCRPN_ID = SL.CURR_SBSCRPN_ID
LEFT  JOIN ${DB_AGG}.SNP_DAIL_SUBR_LOCN AS LOCN
ON    SUBR.SUBR_ID = LOCN.SUBR_ID
AND   SUBR.DAY_ID = LOCN.DT
LEFT  JOIN ${DB_AGG}.CLSTR_DMS_PRTNR_MAPP_CHANNEL AS CHNL
ON    SUBR.RTR_ID = CHNL.PRTNR_ID
LEFT  JOIN ${DB_AGG}.MAST_DRS_SALES_HRCY_HIST AS HRCY
ON    SUBR.RTR_ID = HRCY.DMS_RTR_CD
AND   CAST('${DATE_DATE}'||' 23:59:59' AS TIMESTAMP(0)) BETWEEN HRCY.RCRD_STRT_DT AND HRCY.RCRD_END_DT
/*
AND   SUBR.DTR_ID = HRCY.DMS_DTR_CD
AND   CASE WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Retail'  THEN 'RS'
           WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Partner' THEN 'SS'
           WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Direct sales' THEN 'SSE'
           WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Branded'
           THEN CASE WHEN CHNL.MAP_RTR_TYPE = 'dtac center FOFO' THEN 'BC' ELSE 'AMG' END
      END = HRCY.SALES_ROLE
*/

LEFT  JOIN ${DB_AGG}.ODS_DEF_CLSTR_MAST_POPP AS MAPP_ZONE
ON    SUBR.PROVNC_CD = MAPP_ZONE.PROVINCE_CD
AND   SUBR.AMPHUR_CD = MAPP_ZONE.AMPHUR_CD
AND   SUBR.TMBN_CD   = MAPP_ZONE.TUMBON_CD
AND   SUBR.ACCT_TYPE_CD = MAPP_ZONE.ACCT_TYPE_CD
AND   CAST(MAPP_ZONE.REC_END_DT AS DATE) = DATE'9999-12-31'
LEFT  JOIN ${DB_AGG}.MANAGEMENT_SALE_PROF AS ZONE_MGMT
ON    MAPP_ZONE.ZONE_EN = ZONE_MGMT.MANAGEMENT_ZONE
AND   ZONE_MGMT.MANAGEMENT_ROLE = 'ZBH'
LEFT  JOIN ${DB_AGG}.MANAGEMENT_SALE_PROF AS CHNL_MGMT
ON    CASE WHEN SUBR.ACCT_TYPE_CD = 0
            THEN CASE WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Retail'  THEN 'Retail Sales'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Direct sales' THEN 'Direct Sales'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Branded' AND CHNL.MAP_RTR_TYPE = 'dtac center FOFO' THEN 'Branded'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Branded' AND CHNL.MAP_RTR_TYPE = 'dtac hall'  THEN 'Branded'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Branded' AND CHNL.MAP_RTR_TYPE = 'dtac center COCO' THEN 'Branded'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Branded' AND CHNL.MAP_RTR_TYPE = 'dtac express' THEN 'Branded'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Partner' AND CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Wholesales & Alternative' THEN 'Whole Sales'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Partner' AND CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'Modern Trade'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Partner' AND CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'Key Account'
                     ELSE 'Others'
                  END
            WHEN SUBR.ACCT_TYPE_CD = 1
            THEN CASE WHEN SUBR.CHNL = 'Call center' THEN 'Call center'
                      WHEN SUBR.CHNL = 'OnlineMedia'
                        OR SUBR.CHNL = 'OnlineStore' THEN 'Digital'
                      WHEN SUBR.CHNL = 'Online' THEN 'Digital'
                      WHEN SUBR.CHNL = 'SelfService' THEN 'SelfService'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Branded' AND CHNL.MAP_RTR_TYPE = 'dtac center FOFO'  THEN 'Branded'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Branded' AND CHNL.MAP_RTR_TYPE = 'dtac hall' AND CHNL.MAP_RTR_SUB_TYPE <> 'Postpaid VAN' THEN 'Branded'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Branded' AND CHNL.MAP_RTR_TYPE = 'dtac center COCO' THEN 'Branded'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Branded' AND CHNL.MAP_RTR_TYPE = 'dtac express' THEN 'Branded'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Retail'  AND ( UPPER(CHNL.MAP_RTR_SUB_TYPE) LIKE '%BLUE SHOP%' OR UPPER(CHNL.MAP_RTR_SUB_TYPE) in ('FIGHTBACK – BLUE SHOP','FIGHTBACK – SIM WHOLESALES','FIGHTBACK & WIN BACK -  BLUE SHOP','FIGHTBACK & WIN BACK -  SIM WHOLESALES','SIM WHOLESALES','WIN BACK -  BLUE SHOP')) THEN 'Retail Sales'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Branded' AND CHNL.MAP_RTR_TYPE = 'dtac hall' AND CHNL.MAP_RTR_SUB_TYPE = 'Postpaid VAN' THEN 'Direct Sales'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND CHNL.MAP_RTR_TYPE = 'Van' AND CHNL.MAP_RTR_SUB_TYPE = 'Van' THEN 'Direct Sales'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Event' THEN 'Key Account'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Partner' AND CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'Key Account'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'Partner' AND CHNL.MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'Modern Trade'
                      WHEN CHNL.MAP_PRTNR_CHNL_TYPE = 'SME' THEN 'SME'
                      WHEN SUBR.SGMT_CD = 3000 THEN 'SME'
                      WHEN SUBR.SGMT_CD = 1000 AND IFNULL(SUBR.CORP_M2M,-1) = 0 THEN 'Corp'
                      WHEN SUBR.SGMT_CD = 1000 AND IFNULL(SUBR.CORP_M2M,-1) = 1 THEN 'Corp M2M'
                      ELSE 'Others'
                END
      END = CHNL_MGMT.MANAGEMENT_CHANNEL
AND   CHNL_MGMT.MANAGEMENT_ROLE = 'RBH'


WHERE DAY_ID BETWEEN DATE '${DATE_DATE}' -10 AND DATE '${DATE_DATE}'
AND  (SUBR.ACTVN = 1 OR SUBR.PORT_IN = 1 OR ADJ_SALE = 1 OR (SUBR.ACCT_TYPE_CD = 1 AND SUBR.PP2PO = 1 ) OR (SUBR.ACCT_TYPE_CD = 0 AND SUBR.PO2PP = 1))
;

SELECT SWAP_PARTITIONS_BETWEEN_TABLES('${DB_STAGE}.HOUR_NET_ADD_UPD_SUB',DATE '${DATE_DATE}' -10,DATE '${DATE_DATE}', '${DB_AGG}.HOUR_NET_ADD')



-- ======================================================================================================================
-- Script Name    : Transform_OLAP_SUB_SUB_MAPP_CO_POP_001.sql
-- Project        :
-- Area           : Profile
-- Source table   : DTPVTO.DIM_CBS_AR_CFG_PARAM_COMP_CODE
-- Target table   : DTPVTA.MAPP_CO_POP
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
-- 29-12-2020   Sunisa N.              Create Version 1.0
-- 02-03-2023   Watcharin KO.          obsolete temp TMP_STR_ADDR
--======================================================================================================================

CREATE LOCAL TEMPORARY TABLE TMP_AR_CFG_PARM_COMP_CD
 ON COMMIT PRESERVE ROWS AS
SELECT DISTINCT
       COMP_CD  AS  CO_PARTY_ID
      ,COMP_CD  AS  CO_PARTY_CD
      ,COMP_CD||'_'||
       CASE WHEN TRIM(AR_CFG_PARM_COMP_CD.CFG_KEY) IN ('ar.system.company.info.dtac','ar.system.company.info.dtac.th','ar.system.company.tax.id.dtac','ar.system.company.addr.dtac', 'ar.system.company.addr.dtac.th') 
            THEN '01'     
   	    WHEN AR_CFG_PARM_COMP_CD.CFG_KEY IN ('ar.system.company.info.dtn','ar.system.company.info.dtn.th','ar.system.company.tax.id.dtn','ar.system.company.addr.dtn', 'ar.system.company.addr.dtn.th') 
   	    THEN '02' 
            WHEN AR_CFG_PARM_COMP_CD.CFG_KEY IN ('ar.system.company.info.paysbuy','ar.system.company.info.paysbuy.th','ar.system.company.tax.id.paysbuy','ar.system.company.addr.paysbuy', 'ar.system.company.addr.paysbuy.th') 
   	    THEN '12' 
       	    WHEN AR_CFG_PARM_COMP_CD.CFG_KEY IN ('ar.system.company.tax.id.clearinghouse','ar.system.company.info.clearinghouse','ar.system.company.info.clearinghouse.th','ar.system.company.addr.clearinghouse', 'ar.system.company.addr.clearinghouse.th') 
   	    THEN '99' 
       END AS PARTY_ID
      ,CASE TRIM(AR_CFG_PARM_COMP_CD.CFG_KEY)
            WHEN 'ar.system.company.addr.dtac' THEN '01' 
            WHEN 'ar.system.company.addr.dtn'  THEN '02' 
            WHEN 'ar.system.company.addr.paysbuy' THEN '12' 
            WHEN 'ar.system.company.addr.clearinghouse' THEN '99' 
       END AS PT_LOCTR_ID_D2
      ,CASE TRIM(AR_CFG_PARM_COMP_CD.CFG_KEY)
            WHEN 'ar.system.company.addr.dtac.th' THEN '01'
            WHEN 'ar.system.company.addr.dtn.th' THEN '02' 
            WHEN 'ar.system.company.addr.paysbuy.th' THEN '12' 
            WHEN 'ar.system.company.addr.clearinghouse.th' THEN '99'
       END AS PT_LOCTR_ID_D3
      ,COALESCE('1',AR_CFG_PARM_COMP_CD.CFG_KEY) AS PARTY_IDFCN_TYPE_CD
      ,AR_CFG_PARM_COMP_CD.CFG_KEY
      ,AR_CFG_PARM_COMP_CD.CFG_DESC
      ,AR_CFG_PARM_COMP_CD.CFG_VALUE
FROM  ${DB_ODS}.DIM_CBS_AR_CFG_PARAM_COMP_CODE AS AR_CFG_PARM_COMP_CD
WHERE FILE_DATE = '${NEXT_DATE_DATE}'::DATE 
SEGMENTED BY HASH (CO_PARTY_ID,CFG_KEY) ALL NODES;

CREATE LOCAL TEMPORARY TABLE TMP_PARTY
 ON COMMIT PRESERVE ROWS AS
SELECT DISTINCT
       IM_AR_CFG_PARM_COMP_CD.PARTY_ID
      ,CASE WHEN IM_AR_CFG_PARM_COMP_CD.CFG_KEY = 'ar.system.company.info.dtac' THEN '01' 
            WHEN IM_AR_CFG_PARM_COMP_CD.CFG_KEY = 'ar.system.company.info.dtn' THEN '02' 
        WHEN IM_AR_CFG_PARM_COMP_CD.CFG_KEY = 'ar.system.company.info.paysbuy' THEN '12' 
        WHEN IM_AR_CFG_PARM_COMP_CD.CFG_KEY = 'ar.system.company.info.clearinghouse' THEN '99' 
       END AS PARTY_SRC_ID
      ,NULL AS PARTY_START_DT
      ,NULL AS LANG_TYPE_CD
      ,'0' AS PARTY_TYPE_CD              
      ,'100'  AS PARTY_INFO_SRC_TYPE_CD  
FROM  TMP_AR_CFG_PARM_COMP_CD AS IM_AR_CFG_PARM_COMP_CD
WHERE IM_AR_CFG_PARM_COMP_CD.CFG_KEY IN ('ar.system.company.info.dtac',  'ar.system.company.info.dtn',  'ar.system.company.info.paysbuy',  'ar.system.company.info.clearinghouse')
SEGMENTED BY HASH (PARTY_ID) ALL NODES;

/*
CREATE LOCAL TEMPORARY TABLE TMP_PARTY_ROLE_HIST
 ON COMMIT PRESERVE ROWS AS
SELECT DISTINCT
       IM_AR_CFG_PARM_COMP_CD.PARTY_ID
      ,'137' AS PARTY_ROLE_TYPE_CD  
      ,NULL AS PARTY_ROLE_START_DTTM
      ,NULL AS PARTY_ROLE_END_DTTM
FROM  TMP_AR_CFG_PARM_COMP_CD AS IM_AR_CFG_PARM_COMP_CD
WHERE IM_AR_CFG_PARM_COMP_CD.CFG_KEY IN ('ar.system.company.info.dtac', 'ar.system.company.info.dtn', 'ar.system.company.info.paysbuy', 'ar.system.company.info.clearinghouse')
SEGMENTED BY HASH (PARTY_ID) ALL NODES;
*/

CREATE LOCAL TEMPORARY TABLE TMP_ORG_NM_HIST
 ON COMMIT PRESERVE ROWS AS
SELECT DISTINCT
       IM_AR_CFG_PARM_COMP_CD.PARTY_ID AS ORG_PARTY_ID
      ,TRIM(IM_AR_CFG_PARM_COMP_CD.CFG_VALUE) AS ORG_NM
      ,NULL AS ORG_NM_DESC
      ,NULL AS ORG_NM_CD
      ,'5' AS NM_TYPE_CD
FROM  TMP_AR_CFG_PARM_COMP_CD AS IM_AR_CFG_PARM_COMP_CD
WHERE IM_AR_CFG_PARM_COMP_CD.CFG_KEY IN ('ar.system.company.info.dtac.th', 'ar.system.company.info.dtn.th', 'ar.system.company.info.paysbuy.th', 'ar.system.company.info.clearinghouse.th')
SEGMENTED BY HASH (ORG_PARTY_ID) ALL NODES;

CREATE LOCAL TEMPORARY TABLE TMP_PARTY_ADDR_HIST
 ON COMMIT PRESERVE ROWS AS
SELECT DISTINCT 
       IM_AR_CFG_PARM_COMP_CD.PARTY_ID
      ,CASE WHEN IM_AR_CFG_PARM_COMP_CD.CFG_KEY IN ('ar.system.company.addr.dtac', 'ar.system.company.addr.dtn', 'ar.system.company.addr.paysbuy', 'ar.system.company.addr.clearinghouse')  
            THEN IM_AR_CFG_PARM_COMP_CD.PT_LOCTR_ID_D2 
  	    WHEN IM_AR_CFG_PARM_COMP_CD.CFG_KEY IN ('ar.system.company.addr.dtac.th', 'ar.system.company.addr.dtn.th', 'ar.system.company.addr.paysbuy.th', 'ar.system.company.addr.clearinghouse.th')  
  	    THEN IM_AR_CFG_PARM_COMP_CD.PT_LOCTR_ID_D3 
       END AS PT_LOCTR_ID
      ,CASE WHEN IM_AR_CFG_PARM_COMP_CD.CFG_KEY IN ('ar.system.company.addr.dtac', 'ar.system.company.addr.dtn', 'ar.system.company.addr.paysbuy', 'ar.system.company.addr.clearinghouse')  
            THEN 'COM_ADDR_E'  
  	    WHEN IM_AR_CFG_PARM_COMP_CD.CFG_KEY IN ('ar.system.company.addr.dtac.th', 'ar.system.company.addr.dtn.th', 'ar.system.company.addr.paysbuy.th', 'ar.system.company.addr.clearinghouse.th')  
  	    THEN 'COM_ADDR_T' 
       END AS LOCTR_USG_CD
      ,IM_AR_CFG_PARM_COMP_CD.CFG_VALUE AS ADDR_LN_1_TXT
FROM  TMP_AR_CFG_PARM_COMP_CD AS IM_AR_CFG_PARM_COMP_CD
WHERE IM_AR_CFG_PARM_COMP_CD.CFG_KEY IN ('ar.system.company.addr.dtac', 'ar.system.company.addr.dtn', 'ar.system.company.addr.paysbuy', 'ar.system.company.addr.clearinghouse','ar.system.company.addr.dtac.th', 'ar.system.company.addr.dtn.th', 'ar.system.company.addr.paysbuy.th', 'ar.system.company.addr.clearinghouse.th')  
AND   IM_AR_CFG_PARM_COMP_CD.CO_PARTY_CD IN ('10','20')
SEGMENTED BY HASH (PARTY_ID) ALL NODES;

--CREATE LOCAL TEMPORARY TABLE TMP_STR_ADDR
-- ON COMMIT PRESERVE ROWS AS
--SELECT DISTINCT
--	   COALESCE(IM_AR_CFG_PARM_COMP_CD.PT_LOCTR_ID_D2,IM_AR_CFG_PARM_COMP_CD.PT_LOCTR_ID_D3) AS STR_ADDR_ID
--	  ,IM_AR_CFG_PARM_COMP_CD.CFG_VALUE AS ADDR_LN_1_TXT
--	  ,NULL AS ADDR_LN_2_TXT
--	  ,NULL AS ADDR_LN_3_TXT
--	  ,NULL AS CARR_RT_TXT
--	  ,NULL AS DWLLNG_TYPE_CD
--	  ,NULL AS CNTRY_ID
--	  ,NULL AS PROVNC_ID
--	  ,NULL AS AMPHUR_ID
--	  ,NULL AS TMBN_ID
--	  ,NULL AS PSTL_ID
--FROM  TMP_AR_CFG_PARM_COMP_CD AS IM_AR_CFG_PARM_COMP_CD
--WHERE 1=1 
--AND (
--      (IM_AR_CFG_PARM_COMP_CD.CFG_KEY IN  ('ar.system.company.addr.dtn.th', 'ar.system.company.addr.paysbuy.th', 'ar.system.company.addr.clearinghouse.th')
--AND   IM_AR_CFG_PARM_COMP_CD.CO_PARTY_CD = '20')
--
--OR   (IM_AR_CFG_PARM_COMP_CD.CFG_KEY IN  ('ar.system.company.addr.dtac.th')
--AND   IM_AR_CFG_PARM_COMP_CD.CO_PARTY_CD = '10')
--    )
--SEGMENTED BY HASH (STR_ADDR_ID) ALL NODES;
 
CREATE LOCAL TEMPORARY TABLE TMP_PARTY_IDFCN_HIST
 ON COMMIT PRESERVE ROWS AS
SELECT  DISTINCT
       IM_AR_CFG_PARM_COMP_CD.PARTY_ID
      ,IM_AR_CFG_PARM_COMP_CD.PARTY_IDFCN_TYPE_CD
      ,IM_AR_CFG_PARM_COMP_CD.CFG_VALUE AS PARTY_IDFCN_NUM
FROM  TMP_AR_CFG_PARM_COMP_CD AS IM_AR_CFG_PARM_COMP_CD
WHERE IM_AR_CFG_PARM_COMP_CD.CFG_KEY IN ('ar.system.company.tax.id.dtac', 'ar.system.company.tax.id.dtn', 'ar.system.company.tax.id.paysbuy', 'ar.system.company.tax.id.clearinghouse')
SEGMENTED BY HASH (PARTY_ID) ALL NODES;

CREATE LOCAL TEMPORARY TABLE TMP_MAPP_CO_POP
 ON COMMIT PRESERVE ROWS AS
SELECT   
       PRT.PARTY_SRC_ID AS COMP_CODE
      ,PRT.PARTY_SRC_ID AS CMNY_CODE
      ,PRT.PARTY_ID AS PARTY_ID
      ,ONH.ORG_NM AS COMP_NAME_THA
      ,PAH.ADDR_LN_1_TXT AS ADDR_1_THA
      ,'N/A' AS ADDR_2_THA
      ,PIH.PARTY_IDFCN_NUM AS TAX_ID
FROM  TMP_PARTY PRT
--LEFT  JOIN TMP_PARTY_ROLE_HIST PRH 
--ON    PRT.PARTY_ID = PRH.PARTY_ID
LEFT  JOIN TMP_ORG_NM_HIST ONH 
ON    PRT.PARTY_ID = ONH.ORG_PARTY_ID
AND   ONH.NM_TYPE_CD = '5'
LEFT  JOIN TMP_PARTY_ADDR_HIST PAH 
ON    PRT.PARTY_ID = PAH.PARTY_ID
AND   PAH.LOCTR_USG_CD = 'COM_ADDR_T'      /* Receipts Company Address Thai */ 
-- LEFT  JOIN TMP_STR_ADDR SA 
-- ON    PAH.PT_LOCTR_ID = SA.STR_ADDR_ID
LEFT  JOIN TMP_PARTY_IDFCN_HIST PIH 
ON    PRT.PARTY_ID = PIH.PARTY_ID
AND   PIH.PARTY_IDFCN_TYPE_CD = '1'        /* Tax ID */ 
WHERE PRT.PARTY_TYPE_CD = '0'              /* Organization */
AND   PRT.PARTY_INFO_SRC_TYPE_CD = '100'   /* CBS*/
--AND   PRH.PARTY_ROLE_TYPE_CD = '137'       /* CBS Payment Company */
SEGMENTED BY HASH (PARTY_ID) ALL NODES; 


---------------------------------------------------------------------------------------------------------
-- INSERT TO TEMP OUTPUT TABLE
---------------------------------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
       COMP_CODE
      ,CMNY_CODE
      ,PARTY_ID
      ,COMP_NAME_THA
      ,ADDR_1_THA
      ,ADDR_2_THA
      ,TAX_ID
      ,BUSINESS_DATE
)
SELECT
       COMP_CODE
      ,CMNY_CODE
      ,PARTY_ID
      ,COMP_NAME_THA
      ,ADDR_1_THA
      ,ADDR_2_THA
      ,TAX_ID
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM  TMP_MAPP_CO_POP ;
 


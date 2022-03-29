-- ======================================================================================================================
-- Script Name    : Transform_OLAP_SCD1_SCD1_DWR_CCB_CS_SUBR_PCN_EXT_001.sql
-- Project        : OLAP - SALES
-- Area           : SALES
-- Source table   : DTPVTO.DIM_DEF_MAP_PARTNER_LOCN
-- Target table   : DTPVTB.DWR_DEF_MAP_PARTNER_LOCN
-- Author         : Sasipin S. 
-- Change History :
-- Change Date    Changed By             Change Description
-- -----------  ---------------------  ---------------------------------------------------------------------------------
-- 19/08/2014 : Create Version 1.0
--======================================================================================================================

---truncate table ${DB_BASE}.DWR_CCB_CS_SUBR_PCN_EXT;

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	SBSCRPN_ID
       ,CUST_NUMB
       ,SUBR_NUMB
       ,ID_TYPE
       ,ID_NUMB
       ,LOAD_DATE
)
SELECT 
	SUBR.SBSCRPN_ID
       , SUBR.CUST_NUMB
       , SUBR.SUBR_NUMB
       , CUST.ID_TYPE
       , CUST.ID_NUMB
       , SUBR.LOAD_DATE
FROM ${DB_BASE}.DWR_CCB_CS_SUBR_PCN   SUBR
INNER JOIN ${DB_BASE}.DWR_CCB_CS_CUST  CUST
	ON SUBR.CUST_NUMB = CUST.CUST_NUMB

WHERE SUBR.SUBR_STTS IN ('A', 'S')
AND  CUST.ID_TYPE = '01'
AND LENGTH(CUST.ID_NUMB) = '13'  ;

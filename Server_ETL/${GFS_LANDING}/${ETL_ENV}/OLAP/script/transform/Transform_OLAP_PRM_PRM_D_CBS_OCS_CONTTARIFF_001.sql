/*******************************************************************************
  Script     : Transform_OLAP_PRM_PRM_D_CBS_OCS_CONTTARIFF_001.sql
  Developer  : Gun T.
  Create date: 09-JUL-2020
  Description:
*******************************************************************************/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
   RECID
  ,APPLYTIME
  ,EXPIRETIME
  ,CONTENTID
  ,SPID
  ,SERVICEID
  ,SERVICETYPE
  ,CONTENTTYPE
  ,TIMESCHEMAID
  ,PRICE
  ,COMP_CD
  ,FILE_ID
  ,FILE_DATE
  ,EXECUTION_ID
  )
SELECT
   RECID
  ,APPLYTIME
  ,EXPIRETIME
  ,CONTENTID
  ,SPID
  ,SERVICEID
  ,SERVICETYPE
  ,CONTENTTYPE
  ,TIMESCHEMAID
  ,PRICE
  ,COMP_CD
  ,FILE_ID
  ,FILE_DATE
  ,${EXECUTION_ID} as EXECUTION_ID
FROM ${DB_ODS}.DIM_CBS_OCS_CONTTARIFF 
WHERE FILE_DATE = '${DATE_ID}'::date;

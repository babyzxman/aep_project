/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_DMS_PARTNER_ADDRESS.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To To maintain transaction partner person.
#
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DEVDB}    =  DTDVTT    ** TO READ FROM T2 TABLE              **
#      ${STGDB}    =  DTDVTT    ** STAGING WORK DB                    **
#      ${TEMPDB}   =  DTDVTT    ** TO CREATE TEMP TABLE               **
#      ${LOGDB}    =  DTDVTL    ** TO INSERT LOG TABLE                **
#      ${TGTDB}    =  DTDVTA    ** TO DELETE/INSERT/UPDATE T3         **
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0		Kanokwan R.	           28-07-2020	   Initial Version

########################################################################
***********************************************************************/

/* -------------------------------------------------------------
 --TRUNCATE => DWR_DMS_PARTNER_ADDRESS_T1
----------------------------------------------------------------*/
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;
/* -------------------------------------------------------------
 --Insert/Update => DWR_DMS_PARTNER_ADDRESS_T1
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
(
ADDRESS_ID
,PARTNER_ID
,ADDRESS_TYPE
,ADDRESS1
,ADDRESS2
,ROAD
,MOO_BAN
,BUILDING
,FLOOR
,SOI
,PROVINCE_ID
,AMPHUR_ID
,TUMBON_ID
,PIN_CODE
,MOBILE_NO
,OFFICE_NO
,FAX_NO
,MALL_TYPE_CODE
,MALL_NAME_CODE
,MALL_LOC
,LATITUDE
,LONGITUDE
,SHIPNG_ADRS_ID
,COUNTRY_CODE
,PARTNER_CODE
,STATE_CODE
,CITY_CODE
,DISTRICT_CODE
,PARTNER_TYPE_ID
,PARTNER_SUBTYPE_ID
,CREATED_BY
,CREATED_DATE
,MODIFIED_BY
,MODIFIED_DATE
,FILE_NAME
,FILE_DATE
,BUSINESS_DATE
--,EXECUTION_ID
--,PROCESS_NAME 
--,DW_LAST_UPDATE_TIME
)
SELECT 
A.ADDRESS_ID AS  ADDRESS_ID
,A.PARTNER_ID AS  PARTNER_ID
,A.ADDRESS_TYPE AS  ADDRESS_TYPE
,A.ADDRESS1 AS  ADDRESS1
,A.ADDRESS2 AS  ADDRESS2
,A.ROAD AS  ROAD
,A.MOO_BAN AS  MOO_BAN
,A.BUILDING AS  BUILDING
,A.FLOOR AS  FLOOR
,A.SOI AS  SOI
,A.PROVINCE_ID AS  PROVINCE_ID
,A.AMPHUR_ID AS  AMPHUR_ID
,A.TUMBON_ID AS  TUMBON_ID
,A.PIN_CODE AS  PIN_CODE
,A.MOBILE_NO AS  MOBILE_NO
,A.OFFICE_NO AS  OFFICE_NO
,A.FAX_NO AS  FAX_NO
,A.MALL_TYPE_CODE AS  MALL_TYPE_CODE
,A.MALL_NAME_CODE AS  MALL_NAME_CODE
,A.MALL_LOC AS  MALL_LOC
,A.LATITUDE AS  LATITUDE
,A.LONGITUDE AS  LONGITUDE
,A.SHIPNG_ADRS_ID AS  SHIPNG_ADRS_ID
,A.COUNTRY_CODE AS  COUNTRY_CODE
,A.PARTNER_CODE AS  PARTNER_CODE
,A.STATE_CODE AS  STATE_CODE
,A.CITY_CODE AS  CITY_CODE
,A.DISTRICT_CODE AS  DISTRICT_CODE
,A.PARTNER_TYPE_ID AS  PARTNER_TYPE_ID
,A.PARTNER_SUBTYPE_ID AS  PARTNER_SUBTYPE_ID
,A.CREATED_BY AS  CREATED_BY
,A.CREATED_DATE AS  CREATED_DATE
,A.MODIFIED_BY AS  MODIFIED_BY
,A.MODIFIED_DATE AS  MODIFIED_DATE
,A.FILE_NAME AS FILE_NAME
,A.FILE_DATE AS FILE_DATE
,'${DATE_DATE}'::DATE AS BUSINESS_DATE
--,${EXECUTION_ID} AS EXECUTION_ID
--,NULL AS PROCESS_NAME /*waiting for config*/
--,NULL AS DW_LAST_UPDATE_TIME /*waiting for config*/

FROM ${DB_ODS}.DIM_DMS_PARTNER_ADDRESS AS A
WHERE FILE_DATE = '${DATE_DATE}'::date;

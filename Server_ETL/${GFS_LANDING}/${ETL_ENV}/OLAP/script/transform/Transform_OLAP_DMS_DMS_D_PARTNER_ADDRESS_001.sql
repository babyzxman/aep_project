/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_DMS_DMS_D_PARTNER_ADDRESS_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTC.DMS_D_PARTNER_ADDRESS
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0		Krailas S.	           06-08-2020	   Initial Version

########################################################################
***********************************************************************/

/* -------------------------------------------------------------
 --TRUNCATE => .D_PARTNER_ADDRESS_TEMP
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.D_PARTNER_ADDRESS_TEMP ;

/* -------------------------------------------------------------
 --Insert/Update => D_PARTNER_ADDRESS_TEMP
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.D_PARTNER_ADDRESS_TEMP (
SELECT P.PARTNER_CODE AS PARTNER_ID
,CASE WHEN A.ADDRESS_TYPE = 'SHOP'   then 'Shop Address'   
      WHEN  A.ADDRESS_TYPE='SHIP' then 'Ship Address' 
      WHEN A.ADDRESS_TYPE='MAIL' then 'Mail Address' 
      WHEN A.ADDRESS_TYPE='INVC' then 'Invoice Address'   
      ELSE 'Other' 
END AS ADDRESS_TYPE
,A.ADDRESS_ID AS LOCATION_ID
,A.ROAD AS ROAD
,A.MOO_BAN AS MOO_BAN
,A.BUILDING AS BUILDING
,A.FLOOR AS FLOOR
,A.SOI AS SOI
,A.TUMBON_ID AS TAMBON_ID
,TA.PHYSICL_LOCTN_CODE AS TAMBON_CODE
,TA.PHYSICL_LOCTN_NAME AS TAMBON_NAME
,A.AMPHUR_ID AS AMPHUR_ID
,AA.PHYSICL_LOCTN_CODE AS AMPHUR_CODE
,AA.PHYSICL_LOCTN_NAME AS AMPHUR_NAME
,A.PROVINCE_ID AS PROVINCE_ID
,PA.PHYSICL_LOCTN_CODE AS PROVINCE_CODE
,PA.PHYSICL_LOCTN_NAME AS PROVINCE_NAME
,PC.PHYSICL_LOCTN_NAME AS POSTCODE
,ZA.PHYSICL_LOCTN_CODE AS ZONE_CODE
,ZA.PHYSICL_LOCTN_NAME AS ZONE_NAME
,A.ADDRESS1 AS ADDRESS_LINE1
,A.ADDRESS2 AS ADDRESS_LINE2
,A.MALL_TYPE_CODE AS MALL_TYPE_CODE
,MALL_T.KEY_VALUE AS MALL_TYPE_NAME
,'${DATE_DATE}'::DATE AS BUSINESS_DATE


FROM  DTPVTB.DWR_DMS_PARTNER_ADDRESS A

	LEFT JOIN  DTPVTB.DWR_DMS_PARTNER_PROFILE P
		ON P.PARTNER_ID = A.PARTNER_ID
		AND P.PARTNER_ID IS NOT NULL 
		AND P.PARTNER_ID <> 0

	LEFT JOIN  ${DB_ODS}.DIM_DMS_GENERAL_MASTER MALL_T
		ON MALL_T.KEY_NAME = 'MALL_TYPE' AND MALL_T.ACTIVE='Y'
		AND A.MALL_TYPE_CODE =  MALL_T.KEY_CODE
		AND MALL_T.FILE_DATE = '${DATE_DATE}'::DATE

	LEFT JOIN ${DB_ODS}.DIM_DMS_PHYSICL_LOCTN_MASTR TA
		ON TA.PHYSICL_LOCTN_TYPE = 'TUMBNS'
		AND A.TUMBON_ID = TA.PHYSICL_LOCTN_ID
		AND TA.FILE_DATE = '${DATE_DATE}'::DATE

	LEFT JOIN ${DB_ODS}.DIM_DMS_PHYSICL_LOCTN_MASTR AA
		ON AA.PHYSICL_LOCTN_TYPE = 'AMPHRS'
		AND A.AMPHUR_ID = AA.PHYSICL_LOCTN_ID
		AND AA.FILE_DATE = '${DATE_DATE}'::DATE

	LEFT JOIN ${DB_ODS}.DIM_DMS_PHYSICL_LOCTN_MASTR PA
		ON PA.PHYSICL_LOCTN_TYPE = 'PROVNC'
		AND A.PROVINCE_ID = PA.PHYSICL_LOCTN_ID
		AND PA.FILE_DATE = '${DATE_DATE}'::DATE

	LEFT JOIN ${DB_ODS}.DIM_DMS_PHYSICL_LOCTN_MASTR PC
		ON PC.PHYSICL_LOCTN_TYPE = 'POSTCD'
		AND A.PIN_CODE = PC.PHYSICL_LOCTN_ID
		AND PC.FILE_DATE = '${DATE_DATE}'::DATE

	LEFT JOIN ${DB_ODS}.DIM_DMS_PHYSICL_LOCTN_MASTR ZA
		ON ZA.PHYSICL_LOCTN_TYPE = 'ZONE'
		AND PA.PARENT_ID = ZA.PHYSICL_LOCTN_ID
		AND ZA.FILE_DATE = '${DATE_DATE}'::DATE );

/* -------------------------------------------------------------
 --TRUNCATE => DTPVTC.DMS_D_PARTNER_ADDRESS
----------------------------------------------------------------*/

/*TRUNCATE TABLE DTPVTC.DMS_D_PARTNER_ADDRESS ;*/

/* -------------------------------------------------------------
 --TRUNCATE => DMS_D_PARTNER_ADDRESS_DMS
----------------------------------------------------------------*/

/*TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;*/

/* -------------------------------------------------------------
 --Insert/Update => DMS_D_PARTNER_ADDRESS_DMS
----------------------------------------------------------------*/


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
(
PARTNER_ID
,ADDRESS_TYPE
,LOCATION_ID
,ROAD
,MOO_BAN
,BUILDING
,FLOOR
,SOI
,TAMBON_ID
,TAMBON_CODE
,TAMBON_NAME
,AMPHUR_ID
,AMPHUR_CODE
,AMPHUR_NAME
,PROVINCE_ID
,PROVINCE_CODE
,PROVINCE_NAME
,POSTCODE
,ZONE_CODE
,ZONE_NAME
,ADDRESS_LINE1
,ADDRESS_LINE2
,MALL_TYPE_CODE
,MALL_TYPE_NAME
,BUSINESS_DATE

)
SELECT PARTNER_ID
,ADDRESS_TYPE
,LOCATION_ID
,ROAD
,MOO_BAN
,BUILDING
,FLOOR
,SOI
,TAMBON_ID
,TAMBON_CODE
,TAMBON_NAME
,AMPHUR_ID
,AMPHUR_CODE
,AMPHUR_NAME
,PROVINCE_ID
,PROVINCE_CODE
,PROVINCE_NAME
,POSTCODE
,ZONE_CODE
,ZONE_NAME
,ADDRESS_LINE1
,ADDRESS_LINE2
,MALL_TYPE_CODE
,MALL_TYPE_NAME
,BUSINESS_DATE


FROM ${DB_STAGE}.D_PARTNER_ADDRESS_TEMP ;
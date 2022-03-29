/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_DMS_DMS_D_LOGICAL_ADDRESS_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTC.DMS_D_LOGICAL_ADDRESS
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
#  1.0		Krailas S.	           04-08-2020	   Initial Version

########################################################################
***********************************************************************/

/* -------------------------------------------------------------
 --CREATE TEMP  => D_LOGICAL_ADDRESS_TEMP
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE D_LOGICAL_ADDRESS_TEMP
ON COMMIT PRESERVE ROWS AS 
SELECT L.LOGCL_LOCTN_ID AS LOGICAL_ID
	,L.LOGCL_LOCTN_CODE AS LOGICAL_CODE
	,L.LOGCL_LOCTN_NAME AS LOGICAL_NAME
	,L.LOGCL_LOCTN_TYPE AS LOGICAL_TYPE_CODE
	,LOC_T.KEY_VALUE AS LOGICAL_TYPE_NAME
	,L.TUMBOON_ID AS LOGICAL_TAMBON_ID
	,TL.PHYSICL_LOCTN_CODE AS LOGICAL_TAMBON_CODE
	,TL.PHYSICL_LOCTN_NAME AS LOGICAL_TAMBON_NAME
	,L.AMPHUR_ID AS LOGICAL_AMPHUR_ID
	,AL.PHYSICL_LOCTN_CODE AS LOGICAL_AMPHUR_CODE
	,AL.PHYSICL_LOCTN_NAME AS LOGICAL_AMPHUR_NAME
	,L.PROVINCE_ID AS LOGICAL_PROVINCE_ID
	,PL.PHYSICL_LOCTN_CODE AS LOGICAL_PROVINCE_CODE
	,PL.PHYSICL_LOCTN_NAME AS LOGICAL_PROVINCE_NAME
	,ZL.PHYSICL_LOCTN_CODE AS LOGICAL_ZONE_CODE
	,ZL.PHYSICL_LOCTN_NAME AS LOGICAL_ZONE_NAME
	,'${DATE_DATE}'::date AS BUSINESS_DATE


FROM DTPVTO.DIM_DMS_LOGCL_LOCTN L
	LEFT JOIN DTPVTO.DIM_DMS_GENERAL_MASTER LOC_T
	ON L.LOGCL_LOCTN_TYPE = LOC_T.KEY_CODE
	AND LOC_T.KEY_NAME = 'LOC_TYPE' AND LOC_T.ACTIVE='Y'
	AND LOC_T.FILE_DATE = '${DATE_DATE}'::date

	LEFT JOIN DTPVTO.DIM_DMS_PHYSICL_LOCTN_MASTR TL
	ON L.TUMBOON_ID = TL.PHYSICL_LOCTN_ID
	AND TL.PHYSICL_LOCTN_TYPE = 'TUMBNS'
	AND TL.FILE_DATE = '${DATE_DATE}'::date

	LEFT JOIN DTPVTO.DIM_DMS_PHYSICL_LOCTN_MASTR AL
	ON L.AMPHUR_ID = AL.PHYSICL_LOCTN_ID
	AND AL.PHYSICL_LOCTN_TYPE = 'AMPHRS'
	AND AL.FILE_DATE = '${DATE_DATE}'::date

	LEFT JOIN DTPVTO.DIM_DMS_PHYSICL_LOCTN_MASTR PL
	ON L.PROVINCE_ID = PL.PHYSICL_LOCTN_ID
	AND PL.PHYSICL_LOCTN_TYPE = 'PROVNC'
	AND PL.FILE_DATE = '${DATE_DATE}'::date

	LEFT JOIN DTPVTO.DIM_DMS_PHYSICL_LOCTN_MASTR ZL
	ON PL.PARENT_ID = ZL.PHYSICL_LOCTN_ID
	AND ZL.PHYSICL_LOCTN_TYPE = 'ZONE'
	AND ZL.FILE_DATE = '${DATE_DATE}'::date

WHERE L.FILE_DATE = '${DATE_DATE}'::date ;

/* -------------------------------------------------------------
 --TRUNCATE => DMS_D_LOGICAL_ADDRESS_DMS
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DMS_D_LOGICAL_ADDRESS_DMS
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
LOGICAL_ID
,LOGICAL_CODE
,LOGICAL_NAME
,LOGICAL_TYPE_CODE
,LOGICAL_TYPE_NAME
,LOGICAL_TAMBON_ID
,LOGICAL_TAMBON_CODE
,LOGICAL_TAMBON_NAME
,LOGICAL_AMPHUR_ID
,LOGICAL_AMPHUR_CODE
,LOGICAL_AMPHUR_NAME
,LOGICAL_PROVINCE_ID
,LOGICAL_PROVINCE_CODE
,LOGICAL_PROVINCE_NAME
,LOGICAL_ZONE_CODE
,LOGICAL_ZONE_NAME
,BUSINESS_DATE

)
SELECT LOGICAL_ID
,LOGICAL_CODE
,LOGICAL_NAME
,LOGICAL_TYPE_CODE
,LOGICAL_TYPE_NAME
,LOGICAL_TAMBON_ID
,LOGICAL_TAMBON_CODE
,LOGICAL_TAMBON_NAME
,LOGICAL_AMPHUR_ID
,LOGICAL_AMPHUR_CODE
,LOGICAL_AMPHUR_NAME
,LOGICAL_PROVINCE_ID
,LOGICAL_PROVINCE_CODE
,LOGICAL_PROVINCE_NAME
,LOGICAL_ZONE_CODE
,LOGICAL_ZONE_NAME
,BUSINESS_DATE

FROM D_LOGICAL_ADDRESS_TEMP ;
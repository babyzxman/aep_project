/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_DMS_DMS_D_SALE_INFO_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTC.DMS_D_SALE_INFO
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
 --CREATE TABLE => DMS_D_SALE_INFO_TEMP
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE DMS_D_SALE_INFO_TEMP ON COMMIT PRESERVE ROWS AS 
SELECT EMP.SALES_ID AS SALE_ID
,EMP.SALES_CODE AS SALE_CODE
,TRIM(EMP.FIRST_TNAME) || ' ' || TRIM(EMP.LAST_TNAME) AS SALE_NAME
,G.KEY_VALUE AS SALE_STATUS
,EMP.EMPLY_ID AS EMP_CODE
,EMP.EMPLY_TYPE AS EMP_TYPE
,S.SALE_HIRRCHY_TYPE AS ROLE_CODE
,S.SALE_HIRRCHY_NAME AS ROLE_NAME
,EMP.START_DT AS START_DATE
,COALESCE(EMP.CREATED_DATE,EMP.MODIFIED_DATE) AS LAST_DATE
,CASE WHEN  S.SALE_HIRRCHY_TYPE  = 'DH'  THEN  'DH' 
	WHEN  S.SALE_HIRRCHY_TYPE  IN ('RM','RMA','UH')  THEN 'RM'
	WHEN  S.SALE_HIRRCHY_TYPE IN  ( 'ZM','AM','AMG','BC','DM','MG')   THEN 'ZM'  
	WHEN  S.SALE_HIRRCHY_TYPE  = 'SS' THEN 'SS'
END AS ROLE_GROUP_CODE

FROM ${DB_ODS}.DIM_DMS_EMPLY_PROFL EMP

	LEFT JOIN ${DB_ODS}.DIM_DMS_SALE_HIRRCHY_MASTR S
	ON EMP.SALES_ROLE_ID = S.SALE_HIRRCHY_ID
	AND S.FILE_DATE = '${DATE_DATE}'::DATE

	LEFT JOIN ${DB_ODS}.DIM_DMS_GENERAL_MASTER G
	ON EMP.STATUS = G.KEY_CODE
	AND G.KEY_NAME = 'PARTNER_STATUS'
	AND G.FILE_DATE = '${DATE_DATE}'::DATE

WHERE EMP.FILE_DATE =  '${DATE_DATE}'::DATE  ;

/* -------------------------------------------------------------
 --TRUNCATE => DMS_D_SALE_INFO_DMS
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DMS_D_SALE_INFO_DMS
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
SALE_ID
,SALE_CODE
,SALE_NAME
,SALE_STATUS
,EMP_CODE
,EMP_TYPE
,ROLE_CODE
,ROLE_NAME
,START_DATE
,LAST_DATE
,ROLE_GROUP_CODE
,BUSINESS_DATE

)
SELECT SALE_ID
,SALE_CODE
,SALE_NAME
,SALE_STATUS
,EMP_CODE
,EMP_TYPE
,ROLE_CODE
,ROLE_NAME
,START_DATE
,LAST_DATE
,ROLE_GROUP_CODE
,'${DATE_DATE}'::DATE AS BUSINESS_DATE


FROM DMS_D_SALE_INFO_TEMP ;
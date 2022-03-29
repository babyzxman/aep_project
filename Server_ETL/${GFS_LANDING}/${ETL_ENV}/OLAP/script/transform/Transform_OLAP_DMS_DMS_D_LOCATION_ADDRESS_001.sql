/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_DMS_DMS_D_LOCATION_ADDRESS_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTC.DMS_D_LOCATION_ADDRESS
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
 -CREATE TEMP => D_LOCATION_ADDRESS_TEMP
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE D_LOCATION_ADDRESS_TEMP
ON COMMIT PRESERVE ROWS AS 
SELECT M.LOC_ID AS LOCATION_ID
	,T.LOC_TYPE AS LOCATION_TYPE
 	,CASE WHEN T.LOC_TYPE IN ( 'TUMBON', 'TUMBNS')  THEN M.LOC_CODE 
 	ELSE M_PAR.LOC_CODE 
 	END AS LOCATION_TAMBON_CODE
 	,CASE WHEN T.LOC_TYPE IN ( 'TUMBON', 'TUMBNS')  THEN M.LOC_NAME 
 	ELSE M_PAR.LOC_NAME 
 	END AS LOCATION_TAMBON_NAME
 	,CASE WHEN T.LOC_TYPE = 'AREA' THEN M.LOC_CODE
 	ELSE M_PAR.LOC_CODE 
 	END AS LOCATION_AREA_CODE
 	,CASE WHEN T.LOC_TYPE = 'AREA' THEN M.LOC_NAME 
 	ELSE M_PAR.LOC_NAME 
 	END AS LOCATION_AREA_NAME
	,'${DATE_DATE}'::DATE AS BUSINESS_DATE


FROM DTPVTO.DIM_DMS_LOCATION_MASTER M
 LEFT JOIN DTPVTO.DIM_DMS_LOCATION_TYPE T 
 ON M.LOC_TYPE_ID = T.LOCATION_TYPE_ID
 AND T.FILE_DATE = '${DATE_DATE}'::date

 LEFT JOIN DTPVTO.DIM_DMS_LOCATION_MASTER M_PAR
 ON M.LOC_PARENT_ID = M_PAR.LOC_ID
 AND M_PAR.FILE_DATE = '${DATE_DATE}'::date

 LEFT JOIN DTPVTO.DIM_DMS_LOCATION_TYPE T_PAR
 ON M_PAR.LOC_TYPE_ID = T_PAR.LOCATION_TYPE_ID
 AND T_PAR.FILE_DATE = '${DATE_DATE}'::date

WHERE M.FILE_DATE = '${DATE_DATE}'::date ;

/* -------------------------------------------------------------
 --TRUNCATE => DMS_D_LOCATION_ADDRESS_DMS
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DMS_D_LOCATION_ADDRESS_DMS
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
(
LOCATION_ID
,LOCATION_TYPE
,LOCATION_TAMBON_CODE
,LOCATION_TAMBON_NAME
,LOCATION_AREA_CODE
,LOCATION_AREA_NAME
,BUSINESS_DATE

)
SELECT LOCATION_ID
,LOCATION_TYPE
,LOCATION_TAMBON_CODE
,LOCATION_TAMBON_NAME
,LOCATION_AREA_CODE
,LOCATION_AREA_NAME
,BUSINESS_DATE

FROM D_LOCATION_ADDRESS_TEMP ;
/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_NW_MAST_CELL_SITE.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain daily master Sale Profile
#
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DEVDB}    =  DTDVTT    ** TO READ FROM T2 TABLE              **
#      ${STGDB}    =  DTDVTT    ** STAGING WORK DB                    **
#      ${TEMPDB}   =  DTDVTT    ** TO CREATE TEMP TABLE               **
#      ${LOGDB}    =  DTDVTL    ** TO INSERT LOG TABLE                **
#      ${TGTDB}    =  DTDVTA    ** TO DELETE/INSERT/UPDATE T3         **
#  ---------------------------------------------------------------------
#  Change History:
#  Version   	Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0  	Sasipin S.          11-09-2020  	Initial Version

########################################################################
***********************************************************************/


/* -------------------------------------------------------------
 --TRUNCATE => DWR_NW_MAST_CELL_SITE
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_NW_MAST_CELL_SITE
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	CELL_ID,
	LAC,
	CI,
	SITE_ID,
	SECTOR_NO,
	SITE_NAME_TH,
	SITE_NAME_EN,
	TUMBON_ID,
	TUMBON_EN,
	TUMBON_TH,
	AMPHUR_ID,
	AMPHUR_EN,
	AMPHUR_TH,
	PROVINCE_ID,
	PROVINCE_EN,
	PROVINCE_TH,
	REGION_EN,
	PCN_CODE,
	DIRECTION,
	MSC,
	NO_OF_TRX,
	STATUS,
	SERVICE_LOC,
	LATITUDE,
	LONGITUDE,
	ONROAD_FLAG,
	ADDRESS_TH,
	PLMN,
	FILE_NAME,
	FILE_DATE,
	BUSINESS_DATE
	--EXECUTION_ID,
	--PROCESS_NAME,
	--DW_LAST_UPDATE_TIME
)

SELECT
	CELL_ID,
	LAC,
	CI,
	SITE_ID,
	COALESCE(SECTOR_NO,'') SECTOR_NO,
	SITE_NAME_TH,
	SITE_NAME_EN,
	TUMBON_ID,
	TUMBON_EN,
	TUMBON_TH,
	AMPHUR_ID,
	AMPHUR_EN,
	AMPHUR_TH,
	PROVINCE_ID,
	PROVINCE_EN,
	PROVINCE_TH,
	REGION_EN,
	PCN_CODE,
	DIRECTION,
	MSC,
	NO_OF_TRX,
	STATUS,
	SERVICE_LOC,
	LATITUDE,
	LONGITUDE,
	ONROAD_FLAG,
	ADDRESS_TH,
	PLMN,
	FILE_NAME,
	FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
	
        --,EXECUTION_ID AS EXECUTION_ID
        --,PROCESS_NAME AS PROCESS_NAME
        --,DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DIM_NW_MAST_CELL_SITE
WHERE CI IS NOT NULL 
AND FILE_DATE = '${DATE_DATE}'::date ;



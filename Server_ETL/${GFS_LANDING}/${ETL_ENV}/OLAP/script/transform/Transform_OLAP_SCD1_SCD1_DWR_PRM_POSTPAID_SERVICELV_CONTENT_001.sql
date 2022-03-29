/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD1_SCD1_DWR_CCB_CS_PMPT_RWRD_001.sql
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
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0  Sasipin  s.           	 21-08-2020    Initial Version

########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => DWR_PRM_POSTPAID_SERVICELV_CONTENT
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_PRM_POSTPAID_SERVICELV_CONTENT 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	CP_ID,
	SERVICEID,
	CONTENTID,
	SERVICETYPE,
	CONTENTTYPE,
	SERVICENAME,
	DESCRIPTION,
	CATEGORY,
	GROUPX,
	TYPEX,
	ALLOWPARTIALCHARGE,
	DTACCOST,
	POSTPAIDSHAREMODE,
	TAXPERCENTAGE,
	PROVIDERCODE1,
	PARTNERLEVEL1,
	SHAREVALUE1,
	PROVIDERCODE2,
	PARTNERLEVEL2,
	SHAREVALUE2,
	PROVIDERCODE3,
	PARTNERLEVEL3,
	SHAREVALUE3,
	PROVIDERCODE4,
	PARTNERLEVEL4,
	SHAREVALUE4,
	PROVIDERCODE5,
	PARTNERLEVEL5,
	SHAREVALUE5,
	PROVIDERCODE6,
	PARTNERLEVEL6,
	SHAREVALUE6,
	PROVIDERCODE7,
	PARTNERLEVEL7,
	SHAREVALUE7,
	PROVIDERCODE8,
	PARTNERLEVEL8,
	SHAREVALUE8,
	PROVIDERCODE9,
	PARTNERLEVEL9,
	SHAREVALUE9,
	PROVIDERCODE10,
	PARTNERLEVEL10,
	SHAREVALUE10,
	CREATED_DTTM,
	CREATEDBY,
	LASTCHANGEDATE_TIME,
	LASTCHANGEBY,
	EFFECTIVE_DTTM,
	EXPIRED_DTTM,
	COMP_CD,
	
	
	FILE_NAME, 
	FILE_DATE,
	BUSINESS_DATE 
	--,EXECUTION_ID,
        --PROCESS_NAME,
        --DW_LAST_UPDATE_TIME
)

SELECT
 	CP_ID,
	SERVICEID,
	CONTENTID,
	SERVICETYPE,
	CONTENTTYPE,
	SERVICENAME,
	DESCRIPTION,
	CATEGORY,
	GROUPX,
	TYPEX,
	ALLOWPARTIALCHARGE,
	DTACCOST,
	POSTPAIDSHAREMODE,
	TAXPERCENTAGE,
	PROVIDERCODE1,
	PARTNERLEVEL1,
	SHAREVALUE1,
	PROVIDERCODE2,
	PARTNERLEVEL2,
	SHAREVALUE2,
	PROVIDERCODE3,
	PARTNERLEVEL3,
	SHAREVALUE3,
	PROVIDERCODE4,
	PARTNERLEVEL4,
	SHAREVALUE4,
	PROVIDERCODE5,
	PARTNERLEVEL5,
	SHAREVALUE5,
	PROVIDERCODE6,
	PARTNERLEVEL6,
	SHAREVALUE6,
	PROVIDERCODE7,
	PARTNERLEVEL7,
	SHAREVALUE7,
	PROVIDERCODE8,
	PARTNERLEVEL8,
	SHAREVALUE8,
	PROVIDERCODE9,
	PARTNERLEVEL9,
	SHAREVALUE9,
	PROVIDERCODE10,
	PARTNERLEVEL10,
	SHAREVALUE10,
	CREATED_DTTM,
	CREATEDBY,
	LASTCHANGEDATE_TIME,
	LASTCHANGEBY,
	EFFECTIVE_DTTM,
	EXPIRED_DTTM,
	COMP_CD, 

	FILE_NAME,
        FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,PMPT.EXECUTION_ID AS EXECUTION_ID
        --,PMPT.PROCESS_NAME AS PROCESS_NAME
        --,PMPT.DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DIM_PRM_POSTPAID_SERVICELV_CONTENT
WHERE FILE_DATE = '${NEXT_DATE_DATE}'::date ;




















































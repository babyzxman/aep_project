/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD1_SCD1_DWR_PHX_CBS_CONTENT_TARIFF_001.sql
#  Team            :  Inteltion
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain daily master Sale Profile
#
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DEVDB}    =  DTPVTT    ** TO READ FROM T2 TABLE              **
#      ${STGDB}    =  DTPVTT    ** STAGING WORK DB                    **
#      ${TEMPDB}   =  DTPVTT    ** TO CREATE TEMP TABLE               **
#      ${LOGDB}    =  DTPVTL    ** TO INSERT LOG TABLE                **
#      ${TGTDB}    =  DTPVTA    ** TO DELETE/INSERT/UPDATE T3         **
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0  Tanaphat T.				 28-02-2025		Initial Version

########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => DWR_PHX_CONTENT_TARIFF
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/*----------------------------------------------------------------
 --PREPARE ALL SOURCE "dim_phx_rbt_content_tariff", "dim_phx_sdp_content_tariff" AND "dim_phx_vrbt_content_tariff"
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_CBS_OCS_CONTTARIFF ON COMMIT PRESERVE ROWS AS
SELECT RBT.*,'RBT' AS SRC_FLAG
FROM ${DB_ODS}.dim_phx_rbt_content_tariff RBT
WHERE FILE_DATE = '${NEXT_DATE_DATE}'::DATE

UNION ALL

SELECT SDP.*,'SDP' AS SRC_FLAG
FROM ${DB_ODS}.dim_phx_sdp_content_tariff SDP
WHERE FILE_DATE = '${NEXT_DATE_DATE}'::DATE

UNION ALL

SELECT VRBT.*,'VRBT' AS SRC_FLAG
FROM ${DB_ODS}.dim_phx_vrbt_content_tariff VRBT
WHERE FILE_DATE = '${NEXT_DATE_DATE}'::DATE;

/* -------------------------------------------------------------
 --Insert/Update => DWR_PHX_CONTENT_TARIFF 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	RECID,
	APPLYTIME,
	EXPIRETIME,
	SPID,
	SERVICEID,
	SERVICETYPE,
	SYSPKEY,
	PRICE,
	FILE_NAME,
    FILE_DATE,
	BUSINESS_DATE
)

SELECT
	RECID,
	APPLYTIME,
	EXPIRETIME,
	SPID,
	SERVICEID,
	SERVICETYPE,
	SYSPKEY,
	PRICE,
	FILE_NAME,
    FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM TEMP_CBS_OCS_CONTTARIFF;


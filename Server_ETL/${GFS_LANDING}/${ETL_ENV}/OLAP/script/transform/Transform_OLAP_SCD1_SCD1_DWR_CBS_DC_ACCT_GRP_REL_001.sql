/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  DWR_CBS_DC_ACCT_GRP_REL.sql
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
#  1.0  	Sasipin S.          09-09-2020  	Initial Version

########################################################################
***********************************************************************/


/* -------------------------------------------------------------
 --TRUNCATE => DWR_CBS_DC_ACCT_GRP_REL
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CBS_DC_ACCT_GRP_REL
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE DWR_CBS_DC_ACCT_GRP_REL ON COMMIT PRESERVE ROWS AS
SELECT  ODS.ACCT_GRP_ID,
        ODS.ACCT_ID,
        ODS.COMP_CD,
        ODS.DUNNING_GROUP_CODE,
        ODS.SHORT_DESC,
        ODS.CREATE_OPER_ID,
        ODS.CREATE_DATE,
        ODS.FILE_NAME,
        ODS.FILE_DATE
FROM ${DB_ODS}.DIM_CBS_DC_ACCT_GRP_RELATION	AS ODS
LEFT JOIN ${DB_BASE}.DWR_CBS_DC_ACCT_GRP_REL	AS SCD
ON 	ODS.ACCT_GRP_ID = SCD.ACCT_GRP_ID
	AND ODS.ACCT_ID = SCD.ACCT_ID
	AND ODS.COMP_CD = SCD.COMP_CD
WHERE ODS.FILE_DATE = '${NEXT_DATE_DATE}'::date 
AND 	((	ODS.DUNNING_GROUP_CODE <> SCD.DUNNING_GROUP_CODE OR 
		COALESCE(ODS.SHORT_DESC,'') <> COALESCE(SCD.SHORT_DESC,'') OR
		COALESCE(ODS.CREATE_OPER_ID,'') <> COALESCE(SCD.CREATE_OPER_ID,'') OR 
		ODS.CREATE_DATE <> SCD.CREATE_DATE
	) 
	OR SCD.ACCT_GRP_ID IS NULL 
	OR SCD.ACCT_ID IS NULL 
	OR SCD.COMP_CD IS NULL) 	
;

/* -------------------------------------------------------------
 --Insert/Update => DWR_CBS_DC_ACCT_GRP_REL
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	ACCT_GRP_ID,
	ACCT_ID,
        COMP_CD,
        DUNNING_GROUP_CODE,
        SHORT_DESC,
        CREATE_OPER_ID,
        CREATE_DATE,
        FILE_NAME,
        FILE_DATE,
	BUSINESS_DATE
	,CUST_NUMB	
	--EXECUTION_ID,
	--PROCESS_NAME,
	--DW_LAST_UPDATE_TIME
)

SELECT
	GR.ACCT_GRP_ID,
	GR.ACCT_ID,
	GR.COMP_CD,
	GR.DUNNING_GROUP_CODE,
	GR.SHORT_DESC,
	GR.CREATE_OPER_ID,
	GR.CREATE_DATE,
	GR.FILE_NAME,
	GR.FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
	,cast(CA.ACCOUNTCODE as integer) AS CUST_NUMB 
	--,EXECUTION_ID AS EXECUTION_IDCCT_GRP_ID,
        --,PROCESS_NAME AS PROCESS_NAME
        --,DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM DWR_CBS_DC_ACCT_GRP_REL as GR
JOIN ${DB_BASE}.DWR_CBS_ACCOUNT  CA
	ON GR.ACCT_ID     =  CA.ACCOUNTKEY
	AND GR.COMP_CD     =  CA.COMP_CD
	AND GR.CREATE_DATE BETWEEN CA.APPLYTIME AND CA.EXPIRETIME
WHERE (CAST(CA.ACCOUNTCODE AS INTEGER) > 0 and CA.ACCOUNTCODE IS NOT NULL);


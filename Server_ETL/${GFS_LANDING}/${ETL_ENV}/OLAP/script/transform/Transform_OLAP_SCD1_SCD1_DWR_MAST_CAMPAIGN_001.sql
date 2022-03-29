/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD1_SCD1_DWR_MAST_CAMPAIGN_001.sql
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
 --TRUNCATE => DWR_MAST_CAMPAIGN
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_MAST_CAMPAIGN 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	 CMPGN_ID
    , CNDTN_ID
    , USSD_CMD
    , CMPGN_NM
    , CMPGN_DESC
    , REDEEM_TYPE_ID
    , REDEEM_TYPE_DESC
    , CMPGN_TYPE_ID
    , CMPGN_TYPE_DESC
    , CMPGN_CAT
    , SUB_CAT_ID
    , SUB_CAT_DESC
    , PRNTR_ID
    , PRNTR_DESC
    , COST_PER_HEAD
    , CMPGN_START_DT
    , CMPGN_EXP_DT
    , SEGMENT_NM
	, FILE_NAME
	, FILE_DATE
	, BUSINESS_DATE
	--,EXECUTION_ID,
        --PROCESS_NAME,
        --DW_LAST_UPDATE_TIME
)

SELECT 	
 CMPGN_ID
    , CNDTN_ID
    , USSD_CMD
    , CMPGN_NM
    , CMPGN_DESC
    , REDEEM_TYPE_ID
    , REDEEM_TYPE_DESC
    , CMPGN_TYPE_ID
    , CMPGN_TYPE_DESC
    , CMPGN_CAT
    , SUB_CAT_ID
    , SUB_CAT_DESC
    , PRNTR_ID
    , PRNTR_DESC
    , COST_PER_HEAD
    , CMPGN_START_DT
    , CMPGN_EXP_DT
    , SEGMENT_NM
	, FILE_NAME 
	, FILE_DATE
	, '${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM ${DB_ODS}.DIM_ESRVC_MAST_CAMPAIGN
WHERE FILE_DATE = '${DATE_DATE}'::DATE;






































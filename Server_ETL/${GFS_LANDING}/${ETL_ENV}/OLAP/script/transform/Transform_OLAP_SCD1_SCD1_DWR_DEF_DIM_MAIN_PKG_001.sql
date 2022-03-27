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
 --TRUNCATE => DWR_DEF_DIM_MAIN_PKG
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_DEF_DIM_MAIN_PKG 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
	PKG_CD,
	PKG_GRP,
	PKG_SEG,
	PKG_CAT,
	PKG_RPT,
	PKG_CALL_DIRCTN_TYPE,
	PKG_TM_PRD_TYPE,
	PKG_SPCL_NUM_TYPE,
	PKG_BUNDLING,
	PKG_CORP_PROD_GRP,
	PKG_CORP_INGRP_TYPE,
	PKG_VC_TYPE,
	PKG_DATA_TYPE,
	PKG_FEE,
	PKG_FEE_NRML,
	PKG_SRVC_BNDL_FLG,
	PKG_DVC_BNDL_FLG,
	SRVC_TYPE,
	BONS_FLG,

	FILE_NAME, 
	FILE_DATE,
	BUSINESS_DATE 
	--,EXECUTION_ID,
        --PROCESS_NAME,
        --DW_LAST_UPDATE_TIME
)

SELECT
	PKG_CD,
	PKG_GRP,
	PKG_SEG,
	PKG_CAT,
	PKG_RPT,
	PKG_CALL_DIRCTN_TYPE,
	PKG_TM_PRD_TYPE,
	PKG_SPCL_NUM_TYPE,
	PKG_BUNDLING,
	PKG_CORP_PROD_GRP,
	PKG_CORP_INGRP_TYPE,
	PKG_VC_TYPE,
	PKG_DATA_TYPE,
	PKG_FEE,
	PKG_FEE_NRML,
	PKG_SRVC_BNDL_FLG,
	PKG_DVC_BNDL_FLG,
	SRVC_TYPE,
	BONS_FLG,  

	FILE_NAME,
        FILE_DATE,
	'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,PMPT.EXECUTION_ID AS EXECUTION_ID
        --,PMPT.PROCESS_NAME AS PROCESS_NAME
        --,PMPT.DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DIM_DEF_DIM_MAIN_PKG
WHERE FILE_DATE = '${DATE_DATE}'::date ;




















































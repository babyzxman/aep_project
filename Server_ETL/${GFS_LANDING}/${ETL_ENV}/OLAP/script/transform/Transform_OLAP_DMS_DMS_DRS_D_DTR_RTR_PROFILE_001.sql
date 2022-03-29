/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_DMS_DRS_D_DTR_RTR_PROFILE_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTC.DRS_D_DTR_RTR_PROFILE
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

#  1.0		Krailas S.	           03-08-2020	   Initial Version

########################################################################
***********************************************************************/

/* -------------------------------------------------------------
 --TRUNCATE => DRS_D_DTR_RTR_PROFILE_DMS
----------------------------------------------------------------*/
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;
/* -------------------------------------------------------------
 --Insert/Update => DRS_D_DTR_RTR_PROFILE_DMS
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
REGION_CODE
,ZONE_CODE
,CLUSTER_CODE
,DTR_ID
,DTR_CODE
,RTR_ID
,RTR_CODE
,DEALER_CODE
,RTR_STATUS
,RS_CODE
,RS_NAME
,RSL_CODE
,RSL_NAME
,BC_CODE
,BC_NAME
,SVH_CODE
,SVH_NAME
,CBH_CODE
,CBH_NAME
,ZBH_CODE
,ZBH_NAME
,BUSINESS_DATE

)
SELECT P.REGION_CODE	AS	REGION_CODE
	,P.ZONE_CODE	AS	ZONE_CODE
	,P.CLUSTER_CODE	AS	CLUSTER_CODE
	,P.DTR_ID	AS	DTR_ID
	,P.DTR_CODE	AS	DTR_CODE
	,P.RTR_ID	AS	RTR_ID
	,P.RTR_CODE	AS	RTR_CODE
	,P.DEALER_CODE	AS	DEALER_CODE
	,P.RTR_STATUS	AS	RTR_STATUS
	,P.RS_CODE	AS	RS_CODE
	,P.RS_NAME	AS	RS_NAME
	,P.RSL_CODE	AS	RSL_CODE
	,P.RSL_NAME	AS	RSL_NAME
	,P.BC_CODE	AS	BC_CODE
	,P.BC_NAME	AS	BC_NAME
	,P.SVH_CODE	AS	SVH_CODE
	,P.SVH_NAME	AS	SVH_NAME
	,P.CBH_CODE	AS	CBH_CODE
	,P.CBH_NAME	AS	CBH_NAME
	,P.ZBH_CODE	AS	ZBH_CODE
	,P.ZBH_NAME	AS	ZBH_NAME
	,'${DATE_DATE}'::date AS BUSINESS_DATE


FROM ${DB_ODS}.DIM_DRS_RTR_PROFILE P

WHERE P.FILE_DATE = '${DATE_DATE}'::date ;

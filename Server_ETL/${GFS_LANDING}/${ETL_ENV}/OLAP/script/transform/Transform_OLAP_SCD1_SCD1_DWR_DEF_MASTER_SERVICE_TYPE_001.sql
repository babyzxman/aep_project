/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD1_SCD1_DWR_DEF_MASTER_SERVICE_TYPE_001.sql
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
#  1.0  Nattawut K.           	 06-01-2022    Initial Version

########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => DWR_DEF_MASTER_GROUP_NAME
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_DEF_MASTER_GROUP_NAME 
----------------------------------------------------------------*/

	
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
pack_cd
,pack_type_grp_desc
,pack_type_desc
,pack_nm
,pack_type
,fxd_pay_bht_mth
,srvc_type
,sub_srvc_type
,prod_grp_lv_1
,prod_grp_lv_2
,prod_grp_lv_3
,package_series
,on_shelf
	
,FILE_NAME
,FILE_DATE
,BUSINESS_DATE 
--,EXECUTION_ID
--,PROCESS_NAME
--,DW_LAST_UPDATE_TIME
)

SELECT
pack_cd
,pack_type_grp_desc
,pack_type_desc
,pack_nm
,pack_type
,fxd_pay_bht_mth
,srvc_type
,sub_srvc_type
,prod_grp_lv_1
,prod_grp_lv_2
,prod_grp_lv_3
,package_series
,on_shelf

,FILE_NAME
,FILE_DATE
,'${DATE_DATE}'::DATE AS BUSINESS_DATE
        --,PMPT.EXECUTION_ID AS EXECUTION_ID
        --,PMPT.PROCESS_NAME AS PROCESS_NAME
        --,PMPT.DW_LAST_UPDATE_TIME AS DW_LAST_UPDATE_TIME
FROM ${DB_ODS}.DIM_DEF_MASTER_SERVICE_TYPE
WHERE FILE_DATE = '${DATE_DATE}'::date ;
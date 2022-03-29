/***********************************************************************
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SUB_DWR_CCB_CS_SPKD_PCN_001.sql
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
#  1.0  Krailas s.            17-08-2020    Initial Version

########################################################################
***********************************************************************/
/* -------------------------------------------------------------
 --TRUNCATE => DTPVTB.DWR_CCB_CS_SPKD_PCN
----------------------------------------------------------------*/

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
 --Insert/Update => DTPVTB.DWR_CCB_CS_SPKD_PCN 
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
file_id
,file_name
,seqn
,cust_numb
,subr_numb
,pkgp_code
,pack_code
,pack_type
,artm_code
,disc_code
,pack_strt_dttm
,pack_end_dttm
,swof_dttm
,expr_flag
,crtd_dttm
,crtd_by
,last_chng_dttm
,last_chng_by
,prov_strt_dttm
,sbscrpn_id
,file_date
,execution_id
,load_date
,load_user
,process_name
)
SELECT
SPKD.file_id AS file_id
,SPKD.file_name AS file_name
,SPKD.seqn AS seqn
,SPKD.cust_numb AS cust_numb
,SPKD.subr_numb AS subr_numb
,SPKD.pkgp_code AS pkgp_code
,SPKD.pack_code AS pack_code
,SPKD.pack_type AS pack_type
,SPKD.artm_code AS artm_code
,SPKD.disc_code AS disc_code
,SPKD.pack_strt_dttm AS pack_strt_dttm
,SPKD.pack_end_dttm AS pack_end_dttm
,SPKD.swof_dttm AS swof_dttm
,SPKD.expr_flag AS expr_flag
,SPKD.crtd_dttm AS crtd_dttm
,SPKD.crtd_by AS crtd_by
,SPKD.last_chng_dttm AS last_chng_dttm
,SPKD.last_chng_by AS last_chng_by
,SPKD.prov_strt_dttm AS prov_strt_dttm
,SPKD.sbscrpn_id AS sbscrpn_id
,SPKD.file_date AS file_date
,SPKD.execution_id AS execution_id
,SPKD.load_date AS load_date
,SPKD.load_user AS load_user
,SPKD.process_name AS process_name

FROM ${DB_ODS}.DWO_CCB_CS_SPKD_PCN SPKD
WHERE FILE_DATE = '${DATE_DATE}'::date ;
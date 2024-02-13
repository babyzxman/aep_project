/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_DIM_DTAC_APP_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  DIM_DTAC_APP
#  Team                 :  BI
#  Developer            :  Ugrite H.
#  SA                   :  Ugrite H.
#  Description          :  USAGE_DIM_DTAC_APP
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPVTA.DIM_DTAC_APP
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
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0     Ugrite H.            2020-10-28         Initial Version
#  1.1     Ugrite H.            2021-05-31         Added step insert and update
#  1.2     Krailas S.           2023-07-03         Added step update CHNL_ID IN ('2100251114','2100251118')
#  ---------------------------------------------------------------------
########################################################################*/

/*coalesce CUST_NUMB*/
DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DIM_DTAC_APP_COAL;
CREATE TABLE ${DB_STAGE}.USAGE_DIM_DTAC_APP_COAL AS
SELECT
                SL.SUBR_ID
                ,CASE WHEN A.CUST_NUMB IS NULL THEN SL.CURR_SBSCRPN_ID
                ELSE CASE WHEN A.SBSCRPN_ID = 9999999999 THEN NULL ELSE A.SBSCRPN_ID END
                    END AS CURR_SBSCRPN_ID
                ,A.SUBR_NUMB
                ,coalesce(A.CUST_NUMB, SL.ACCT_ID) AS CUST_NUMB
                ,A.TRANS_DTTM
                ,A.OS_VERSION
                ,A.APP_VERSION
FROM DTPVTO.DWO_MDD_DTAC_APP_ACCESSLOG AS A
LEFT JOIN ${DB_AGG}.SBSCRPN_LOGIC AS SL
ON A.SUBR_NUMB = SL.MSISDN
AND A.TRANS_DTTM BETWEEN SBSCRPN_START_DT AND SBSCRPN_END_DT
WHERE A.FILE_DATE = '${DATE_DATE}'
AND  ( CHANNEL_ID  is null or CHANNEL_ID <> 2100251119 )
SEGMENTED BY HASH(SUBR_NUMB,CUST_NUMB) ALL NODES KSAFE 1;

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DIM_DTAC_APP_RN;
CREATE TABLE ${DB_STAGE}.USAGE_DIM_DTAC_APP_RN AS
SELECT * FROM (
                SELECT A.SUBR_ID, A.CURR_SBSCRPN_ID, A.CUST_NUMB ,A.SUBR_NUMB ,A.TRANS_DTTM ,A.OS_VERSION ,A.APP_VERSION
                        ,ROW_NUMBER() OVER (PARTITION BY A.CUST_NUMB, A.SUBR_NUMB ORDER BY A.TRANS_DTTM DESC) as ROW_ID
                FROM ${DB_STAGE}.USAGE_DIM_DTAC_APP_COAL AS A
) V WHERE V.ROW_ID = 1
SEGMENTED BY HASH(SUBR_NUMB,CUST_NUMB) ALL NODES KSAFE 1;



------------------------------
---chnl_id in 2100251114 or 2100251118
-----------------------------

/*coalesce CUST_NUMB*/
DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DIM_DTAC_APP_COAL_NEW_CHNL;
CREATE TABLE ${DB_STAGE}.USAGE_DIM_DTAC_APP_COAL_NEW_CHNL AS
SELECT
                SL.SUBR_ID
                ,CASE WHEN A.CUST_NUMB IS NULL THEN SL.CURR_SBSCRPN_ID
                ELSE CASE WHEN A.SBSCRPN_ID = 9999999999 THEN NULL ELSE A.SBSCRPN_ID END
                    END AS CURR_SBSCRPN_ID
                ,A.SUBR_NUMB
                ,coalesce(A.CUST_NUMB, SL.ACCT_ID) AS CUST_NUMB
                ,A.TRANS_DTTM
                ,A.OS_VERSION
                ,A.APP_VERSION
FROM DTPVTO.DWO_MDD_DTAC_APP_ACCESSLOG AS A
LEFT JOIN ${DB_AGG}.SBSCRPN_LOGIC AS SL
ON A.SUBR_NUMB = SL.MSISDN
AND A.TRANS_DTTM BETWEEN SBSCRPN_START_DT AND SBSCRPN_END_DT
WHERE A.FILE_DATE = '${DATE_DATE}'
AND   CHANNEL_ID  in ('2100251114','2100251118')
and (OS_VERSION is not null or APP_VERSION is not null)
SEGMENTED BY HASH(SUBR_NUMB,CUST_NUMB) ALL NODES KSAFE 1;

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DIM_DTAC_APP_RN_NEW_CHNL;
CREATE TABLE ${DB_STAGE}.USAGE_DIM_DTAC_APP_RN_NEW_CHNL AS
SELECT * FROM (
                SELECT A.SUBR_ID, A.CURR_SBSCRPN_ID, A.CUST_NUMB ,A.SUBR_NUMB ,A.TRANS_DTTM ,A.OS_VERSION ,A.APP_VERSION
                        ,ROW_NUMBER() OVER (PARTITION BY A.CUST_NUMB, A.SUBR_NUMB ORDER BY A.TRANS_DTTM DESC) as ROW_ID
                FROM ${DB_STAGE}.USAGE_DIM_DTAC_APP_COAL_NEW_CHNL AS A
) V WHERE V.ROW_ID = 1
SEGMENTED BY HASH(SUBR_NUMB,CUST_NUMB) ALL NODES KSAFE 1;

DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_DIM_DTAC_APP_T01;
CREATE TABLE ${DB_STAGE}.USAGE_DIM_DTAC_APP_T01 AS
SELECT
                DISTINCT A.SUBR_ID
                ,A.CURR_SBSCRPN_ID
                ,A.CUST_NUMB
                ,A.SUBR_NUMB
                ,A.TRANS_DTTM AS LAST_LOG_ON
                ,coalesce(NEW_CHNL.OS_VERSION, A.OS_VERSION) AS OS_VER ---colease
                ,coalesce(NEW_CHNL.APP_VERSION, A.APP_VERSION) AS APP_VER ---colease
                ,20 AS CO_TYPE_CD
                ,CASE WHEN ACCT.TELP_TYPE = 'P' THEN 0 ELSE 1 END AS ACCT_TYPE_CD
FROM ${DB_STAGE}.USAGE_DIM_DTAC_APP_RN AS A
LEFT JOIN ${DB_STAGE}.USAGE_DIM_DTAC_APP_RN_NEW_CHNL AS NEW_CHNL
ON A.CUST_NUMB = NEW_CHNL.CUST_NUMB
AND A.SUBR_NUMB = NEW_CHNL.SUBR_NUMB
LEFT JOIN ${DB_BASE}.DWR_CCB_CS_SUBR_PCN AS ACCT
ON A.CUST_NUMB = ACCT.CUST_NUMB
AND A.SUBR_NUMB = ACCT.SUBR_NUMB
SEGMENTED BY HASH(SUBR_NUMB,CUST_NUMB) ALL NODES KSAFE 1;

--# Update Existing
update /*+ direct */ dtpvta.dim_dtac_app as trg
set
 subr_id = rtg.subr_id
,curr_sbscrpn_id = rtg.curr_sbscrpn_id
,acct_type_cd = rtg.acct_type_cd
,co_type_cd = rtg.co_type_cd
,os_ver = rtg.os_ver
,app_ver = rtg.app_ver
,last_log_on = rtg.last_log_on
,upd_proc_name = '${PROCESS_NAME}'
,business_date = '${DATE_DATE}'::date
,execution_id = ${EXECUTION_ID}::bigint
,process_name = '${PROCESS_NAME}'
from ${DB_STAGE}.USAGE_DIM_DTAC_APP_T01 rtg
where trg.subr_numb = rtg.subr_numb
and   trg.cust_numb = rtg.cust_numb
;

update /*+ direct */ dtpvta.dim_dtac_app as trg
set
os_ver = rtg.os_version
,app_ver = rtg.app_version
,last_log_on = rtg.trans_dttm
,upd_proc_name = '${PROCESS_NAME}'
,business_date = '${DATE_DATE}'::date
,execution_id = ${EXECUTION_ID}::bigint
,process_name = '${PROCESS_NAME}'
from ${DB_STAGE}.USAGE_DIM_DTAC_APP_RN_NEW_CHNL rtg
where trg.subr_numb = rtg.subr_numb
and   trg.cust_numb = rtg.cust_numb
;

--# Insert New
insert /*+ direct */ into ${DB_AGG}.dim_dtac_app (
    subr_id
   ,curr_sbscrpn_id
   ,subr_numb
   ,cust_numb
   ,acct_type_cd
   ,co_type_cd
   ,os_ver
   ,app_ver
   ,frst_log_on
   ,last_log_on
   ,rec_start_dt
   ,rec_end_dt
   ,rec_deleted_flag
   ,ctl_id
   ,ins_proc_name
   ,business_date
   ,execution_id
   ,process_name
)
select
    rtg.subr_id
   ,rtg.curr_sbscrpn_id
   ,rtg.subr_numb
   ,rtg.cust_numb
   ,rtg.acct_type_cd
   ,rtg.co_type_cd
   ,rtg.os_ver
   ,rtg.app_ver 
   ,rtg.last_log_on as frst_log_on
   ,rtg.last_log_on
   ,'${DATE_DATE} 00:00:00'::timestamp(0) as rec_start_dt
   ,'9999-12-31 23:59:59'::timestamp(0)   as rec_end_dt
   ,'0' as rec_deleted_flag
   ,'0' as ctl_id
   ,'${PROCESS_NAME}'       as ins_proc_name
   ,'${DATE_DATE}'::date    as business_date
   ,${EXECUTION_ID}::bigint as execution_id
   ,'USAGE_DIM_DTAC_APP'    as process_name
from ${DB_STAGE}.USAGE_DIM_DTAC_APP_T01 rtg
left join ${DB_AGG}.dim_dtac_app trg
on  trg.subr_numb = rtg.subr_numb
and trg.cust_numb = rtg.cust_numb
where trg.subr_numb is null
and   trg.cust_numb is null
;


#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_Check_ODS_Source.ksh                                        #
# Description    : Check existence of status file                                        #
# Parameter      : 1. MAIN_PROCESS_NAME                                                  # 
#                  2. BUSINESS_DATE                                                      #
#                  3. TABLE_NAME                                                         #
#                  4. CHECK_DATE                                                         #
# Create Date    : 31-AUG-2020                                                           #
# Author         : Puvadee I.                                                            #
# Usage          : Ebiz_OLAP_Check_ODS_Source.ksh <MAIN_PROCESS_NAME> <BUSINESS_DATE> <TABLE_NAME> <CHECK_DATE> #
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

if [ $# -ne 4 ]
then
  echo "usage: Ebiz_OLAP_Check_ODS_Source.ksh <MAIN_PROCESS_NAME> <BUSINESS_DATE> <TABLE_NAME> <CHECK_DATE>"
  exit 1
fi

MAIN_PROCESS_NAME="${1}"
BUSINESS_DATE="${2}"
TABLE_NAME="${3}"
CHECK_DATE="${4}"

FAIL_STATUS="FAIL"
ERR_MSG="VALIDATE TABLE ${TABLE_NAME} (${CHECK_DATE}) FAIL"

SUCCESS_STATUS="SUCCESS"
SUCC_MSG="VALIDATE TABLE ${TABLE_NAME} (${CHECK_DATE}) SUCCESS"

FAIL_FLAG=$(mysql ${MYSQL_DATABASE} -h ${MYSQL_HOST} -u ${MYSQL_USER} -e "
select MAX(case when audit_fail_flag = 0 and (rejection_reason = 'ZeroByte Check Pass' or flag = 'REJECT_OVERRIDE') then 0
                when audit_fail_flag + load_fail_flag > 0 then 1
                when coalesce(source_cnts,-1) <> coalesce(processed_cnts,-2) then 1
                when coalesce(rejected_cnts,1) > 0 then 1
                else 0 end) as fail_flag
from (select a.ctxjob as feed_name
            ,a.merge_file
            ,a.execution_id
            ,a.job_status as audit_job_status
            ,case when a.job_status = 'Success' then 0 else 1 end as audit_fail_flag
            ,a.rejection_reason
            ,a.flag
            ,logt.job_status as log_job_status
            ,case when logt.job_status = 'Success' then 0 else 1 end as load_fail_flag
            ,a.source_cnts
            ,logt.processed_cnts
            ,logt.rejected_cnts
      from (select ctx.ctxjob
                  ,adt.merge_file
                  ,adt.execution_id
                  ,adt.job_status
                  ,adt.rejection_reason
                  ,adt.flag
                  ,sum(adt.source_cnts) as source_cnts
            from  (select distinct ctxjob, ctxkey, ctxval, prep_log.filename as util_filename
                   from aep_context_t as ctx
                   left join t_etl_prepare as prep
                   on   ctx.ctxjob = prep.feed_name
                   and  prep.file_type = 'data'
                   and  prep.file_date = '${CHECK_DATE}'
                   left join t_etl_process_log as prep_log
                   on   prep.feed_name = prep_log.src_entity
                   and  prep.execution_id = prep_log.execution_id
                   and  jobname in ('HDFS_MOVEMENT', 'SPARK_MERGE')
                   where ctx.ctxkey = 'odstable'
                   and   ctx.ctxjob not in ('hp_er_acct_blnc','hp_er_rectify','hp_er_trx','target_subr')
                   and   ctx.ctxval = lower('${TABLE_NAME}')
                  ) ctx
            left join  audit_tbl as adt
            on    ctx.ctxjob = adt.data_type
            and   ctx.util_filename = adt.file_name
            and   adt.data_date = '${CHECK_DATE}'
            and   adt.job_status = 'Success'
            group by 1,2,3,4,5,6
           ) a
      left  join log_tbl as logt
      on    a.ctxjob = logt.src_entity
      and   a.execution_id = logt.execution_id
      and   a.merge_file = logt.filename
      and   logt.job_status = 'Success'
      and   logt.jobname in ('VERTICA_MOVEMENT','ODS_LOAD')
) a" -B --skip-column-names
)

#echo "####### DEBUG: RUN_FLAG: ${RUN_FLAG} #######"
#echo "##### DEBUG: FAIL_FLAG: ${FAIL_FLAG} ####"

if [ ${FAIL_FLAG} -eq 0 ]
then
  echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Check table ${TABLE_NAME} (${CHECK_DATE}) ... completed"
  Func_Insert_Validate_Log ${SUCCESS_STATUS} "${SUCC_MSG}"
else
  echo "[$(date '+%Y-%m-%d %H:%M:%S')]: ERROR: Check table ${TABLE_NAME} (${CHECK_DATE}) ... failed"
  echo "fail flag: $FAIL_FLAG"
  Func_Insert_Validate_Log ${FAIL_STATUS} "${ERR_MSG}"
  exit 1
fi


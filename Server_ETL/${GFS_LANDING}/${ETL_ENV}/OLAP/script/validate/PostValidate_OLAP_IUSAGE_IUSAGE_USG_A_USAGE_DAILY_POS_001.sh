#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_IUSAGE_IUSAGE_USG_A_USAGE_DAILY_POS_001.sh 
# Parameter      :
# Project        :
# Area           : SUsage
# Summary period :
# Author         : Ugrite H.
# Date Created   : 2021-08-31
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PostValidate_OLAP_IUSAGE_IUSAGE_USG_A_USAGE_DAILY_POS_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

DATA_DT=$(date -d "${DATA_DATE}" +'%Y-%m-%d')

SQL_VALIDATE="
select
concat_ws('|',cast(v2.data_dt as string),cast((v1.cnt-v2.cnt) as string),cast(cast((v1.amt-v2.amt)as int) as string)) str
from
(
select data_dt, count(distinct usg_type_cd) as cnt, sum(ntwk_acty_chrg_amt) as amt
from (
select data_dt,usg_type_cd,coalesce(cast(ntwk_acty_chrg_amt as decimal(38,4)),0) as ntwk_acty_chrg_amt
from dtphtc.usg_a_data_usage_daily_pos
where data_dt='${DATA_DT}'
union all
select data_dt,usg_type_cd,coalesce(cast(ntwk_acty_chrg_amt as decimal(38,4)),0) as ntwk_acty_chrg_amt
from dtphtc.usg_a_vce_usage_daily_pos
where data_dt='${DATA_DT}'
union all
select data_dt,usg_type_cd,coalesce(cast(ntwk_acty_chrg_amt as decimal(38,4)),0) as ntwk_acty_chrg_amt
from dtphtc.usg_a_sms_usage_daily_pos
where data_dt='${DATA_DT}'
union all
select data_dt,usg_type_cd,coalesce(cast(ntwk_acty_chrg_amt as decimal(38,4)),0) as ntwk_acty_chrg_amt
from dtphtc.usg_a_mms_usage_daily_pos
where data_dt='${DATA_DT}'
union all
select data_dt,usg_type_cd,coalesce(cast(ntwk_acty_chrg_amt as decimal(38,4)),0) as ntwk_acty_chrg_amt
from dtphtc.usg_a_vas_usage_daily_pos
where data_dt='${DATA_DT}'
union all
select data_dt,srvc_type_cd as usg_type_cd, 0 as ntwk_acty_chrg_amt
from dtphtc.usg_a_non_chrg_usage_daily_pos
where data_dt='${DATA_DT}'
) a
group by 1
) v1
inner join
(select data_dt, count(distinct usg_type_cd) as cnt, sum(coalesce(cast(ntwk_acty_chrg_amt as decimal(38,4)),0)) as amt
from dtphtc.usg_a_usage_daily_pos
where data_dt='${DATA_DT}'
group by 1) v2
on v1.data_dt=v2.data_dt;
"
err_impala=${PATH_LOG}/${AREA}/err_impala_${PROCESS_NAME}_${DATA_DATE}.err; > ${err_impala}
CheckResult=$( impala --quiet -q "${SQL_VALIDATE}" 2>>${err_impala} |tail -2|head -1 |awk '{print $2}' )
diff_cnt=`echo $CheckResult |cut -f2 -d'|'`
diff_amt=`echo $CheckResult |cut -f3 -d'|'`

echo "### Query ### ${SQL_VALIDATE}"
echo "### Check result: ${CheckResult}" 
echo "### Record Diff: ${diff_cnt}" 
echo "### Amount Diff: ${diff_amt}" 

if [ -s $err_impala ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: Impala execute fail, please find log $err_impala"
   exit 1
elif [ "${CheckResult}" == "" ];
then 
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: PostValidate, please check data in target table"
   exit 1
else
   if [ "${diff_cnt}" == "0" ] && [ "${diff_amt}" == "0" ]; 
   then
      echo "[$(date +'%Y-%m-%d %H:%M:%S')]: INFO: PostValidate completed."
   else
      echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: PostValidate, please check data in target table"
      exit 1
   fi
fi

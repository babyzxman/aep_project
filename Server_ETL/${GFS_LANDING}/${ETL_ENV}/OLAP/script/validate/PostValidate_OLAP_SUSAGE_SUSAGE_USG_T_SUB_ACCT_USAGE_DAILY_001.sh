#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_SUSAGE_SUSAGE_USG_T_SUB_ACCT_USAGE_DAILY_001.sh 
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
  echo "usage: ksh PostValidate_OLAP_SUSAGE_SUSAGE_USG_T_SUB_ACCT_USAGE_DAILY_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

DATA_DT=$(date -d "${DATA_DATE}" +'%Y-%m-%d')

SQL_VALIDATE="
refresh dtphtc.USG_T_SUB_ACCT_USAGE_DAILY;

select 
concat_ws('|',cast(v2.data_dt as string),cast(v1.cnt_srv as string),cast(v2.cnt_rec as string)) str
from 
(select data_dt, count(distinct usg_type_cd) as cnt_srv
from dtphtc.USG_T_SUB_ACCT_USAGE_DAILY
where data_dt = '${DATA_DT}'
group by 1) v1
inner join
(select data_dt, count(*) as cnt_rec
from dtphtc.USG_T_SUB_ACCT_USAGE_DAILY
where data_dt = '${DATA_DT}'
group by 1) v2
on v1.data_dt = v2.data_dt;
"

err_impala=${PATH_LOG}/${AREA}/err_impala_${PROCESS_NAME}_${DATA_DATE}.err; > ${err_impala}
CheckResult=$( impala --quiet -q "${SQL_VALIDATE}" 2>>${err_impala} |tail -2|head -1 |awk '{print $2}' )
cnt_srv=`echo $CheckResult |cut -f2 -d'|'`
cnt_rec=`echo $CheckResult |cut -f3 -d'|'`

echo "### Query ### ${SQL_VALIDATE}"
echo "### Check result: ${CheckResult}" 
echo "### Distinct Service : ${cnt_srv}" 
echo "### Total Records: ${cnt_rec}" 

if [ -s $err_impala ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: Impala execute fail, please find log $err_impala"
   exit 1
elif [ "${CheckResult}" == "" ];
then 
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: PostValidate, please check data in target table"
   exit 1
else
   if [ ${cnt_srv} -gt 0 ] && [ ${cnt_rec} -gt 0 ]; 
   then
      echo "[$(date +'%Y-%m-%d %H:%M:%S')]: INFO: PostValidate completed."
   else
      echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: PostValidate, please check data in target table"
      exit 1
   fi
fi

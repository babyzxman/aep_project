#!/bin/bash

RUN_DATE=$1
DATE_DATE=`echo ${RUN_DATE}|awk '{print substr($1,1,4)"-"substr($1,5,2)"-"substr($1,7,2)}'` 

##################################################################################################
# LOAD Config file
##################################################################################################
umask 000 # same like chmod 777
set -o pipefail #capture fail status from previous command during use '|'

HOME_SCRIPT=""
if [ -z ${PATH_ENGINE} ];then # PATH_ENGINE derived from OLAP
    HOME_SCRIPT=$(dirname $0)
else
    HOME_SCRIPT=${PATH_ENGINE}
fi
cd ${HOME_SCRIPT}
. /gfs_landing1/dtac/OLAP/engine/aep_reconcile.conf
##################################################################################################
# DESCRIPTION  : COMMON FUNCTION USE IN SCRIPTS
##################################################################################################
#region
vsql_cmd()
{
    sql_input="${1}"
    echo "${sql_input}" >> ${log_detail} 2>&1
    vsql -h ${VERTICA_DBSERVER} -p ${VERTICA_DBPORT} -d ${VERTICA_DBNAME} -U ${VERTICA_DBUSER} -w ${VERTICA_DBPASS} -At --set "AUTOCOMMIT=on" -c "${sql_input}"
}

impala_cmd()
{
    # "-B" remove table line in ouput
    # "--quiet" Disables verbose output.
    sql_input="${1}"
    impala_option="${2}"
    echo "${sql_input}" >> ${log_detail} 2>&1
    impala-shell -i ${IMPALA_DBSERVER} -u ${IMPALA_DBUSER} -d ${IMPALA_DBNAME} ${impala_option} -q "${sql_input}"
    #impala-shell -i rs-aep-hmn-403:21000 -u impala -d dtphtt -q "SELECT 1"
}

mysql_cmd()
{
    # "-N" option for retrun only query ouput
    sql_input="${1}"
    mysql_option="$2"
    mysql -h ${MYSQL_DBSERVER} -u ${MYSQL_DBUSER} -D ${MYSQL_DBNAME} ${mysql_option} -e "${sql_input}"
    #mysql -h 10.94.166.92 -u aepprod -D aepprod
}

iecho()
{
  echo "$(date +'[%Y-%m-%d][%T]'): $@"
}

##MAIN

iecho "INF: Begin reconcile flow [${RUN_DATE}]"

iecho "INF: Check daily process ..."
while true
do

  iecho "INF: checking FIN_DAIL_OB_PP_PPUS ..."

  MMSG=`mysql_cmd "SELECT COUNT(1) FROM aepprod.audit_tbl_process WHERE process_name='FIN_DAIL_OB_PP_PPUS' AND date_key= DATE '${DATE_DATE}' AND job_status='Success';" "-N" 2>&1`
  #echo ${MMSG}
  if [ ${MMSG} -gt 0 ]
  then
    iecho "INF: Finished daily process with success"
    break
  fi 

done

iecho "INF: Run process [SUB_OB_HOUR_NET_ADD_UPD] ..."
ksh  /gfs_landing1/dtac/OLAP/engine/aep_reconcile_test.sh -job FINANCE_REVENUE -bd ${RUN_DATE}
if [ $? -ne 0 ]
then
  iecho "ERR: reconcile process fail"
  exit 1
fi


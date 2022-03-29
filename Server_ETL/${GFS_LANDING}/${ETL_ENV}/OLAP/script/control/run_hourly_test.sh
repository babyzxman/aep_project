#!/bin/bash

RUN_DATE=$1
RUN_HOUR=`date +%H`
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


iecho()
{
  echo "$(date +'[%Y-%m-%d][%T]'): $@"
}

##MAIN

iecho "INF: Begin hourly flow [${RUN_DATE}]"

VMSG=`vsql -h ${VERTICA_DBSERVER} -p ${VERTICA_DBPORT} -d ${VERTICA_DBNAME} -U ${VERTICA_DBUSER} -w ${VERTICA_DBPASS} -At --set "AUTOCOMMIT=on" -c "SELECT SUM(ACTVN) FROM DTPVTA.HOUR_NET_ADD WHERE DAY_ID = DATE '2021-10-01';" 2>&1`
if [ $? -ne 0 ]
then
  iecho "ERR: get data dttm fail"
  echo "${VMSG}"
  exit 1
fi

MAX_SWON=`echo "${VMSG}"|tail -1`


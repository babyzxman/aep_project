#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_FIN_FIN_OB_HOUR_KPI_RPT_001.sh
# Parameter      : DATE_DATE
# Project        : AEP
# Area           : Finanace
# Summary period : DAILY
# Author         : SASIPIN S.
# Date Created   : 2021-08-26
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_FIN_FIN_OB_HOUR_KPI_RPT_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"
ProcTable="
SCD2_DWR_DEF_CLSTR_MAST_HIST
#FIN_HOURLY_REVN_SUMMARY
"
echo "${ProcTable}"|grep .|grep -v ^#|\
while read Table
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done


if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

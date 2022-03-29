#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_FIN_FIN_CLSTR_DAIL_KEY_KPI_001.sh
# Parameter      : 
# Project        : 
# Area           : Finanace
# Summary period : 
# Author         : Puvadee I.
# Date Created   : 2020-12-23
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_FIN_FIN_CLSTR_DAIL_KEY_KPI_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

ProcTable="
FIN_CLSTR_DAIL_SUBR_PP_REVN
FIN_DAIL_POP_SUBR_REVN_CLT
ERFL_CLSTR_DAIL_PP_HOL
REFILL_CLSTR_DAIL_PP_OTH
REFILL_CLSTR_DAIL_PP_CSHCARD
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

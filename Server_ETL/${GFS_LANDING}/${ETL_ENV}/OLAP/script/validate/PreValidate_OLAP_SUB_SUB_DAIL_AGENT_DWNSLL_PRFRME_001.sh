#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_SUB_SUB_DAIL_AGENT_DWNSLL_PRFRME_001.sh
# Parameter      : 
# Project        : 
# Area           : Sub - Profile
# Summary period : 
# Author         : Kosin Y
# Date Created   : 2021-11-04
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "sub: ksh PreValidate_OLAP_SUB_SUB_DAIL_AGENT_DWNSLL_PRFRME_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

ProcTable="
SUB_DAIL_POP_PKG_UPSLL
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

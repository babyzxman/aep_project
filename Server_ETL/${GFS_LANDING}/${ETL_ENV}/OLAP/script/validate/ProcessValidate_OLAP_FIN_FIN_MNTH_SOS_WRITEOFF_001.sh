#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_FIN_FIN_MNTH_SOS_WRITEOFF_001.sh
# Parameter      : DATE_DATE
# Project        : Dashboard
# Area           : Dashboard
# Summary period : Daily
# Author         : Kanokwan R.
# Date Created   : 2021-08-25 
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_BILL_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_FIN_FIN_MNTH_SOS_WRITEOFF_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2
PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')
CheckFlag="Y"

##-- CHECK Process TABLE FILE_DATE=BUSINESS_DATE
ProcTable="
FIN_POS_A_ADJUSTMENT_DAILY
FIN_PRE_A_ADJUSTMENT_DAILY
FIN_CPA_A_ADJUSTMENT_DAILY
FIN_EXPR_A_ADJUSTMENT_DAILY
FIN_RFND_A_ADJUSTMENT_DAILY
FIN_SOS_A_ADJUSTMENT_DAILY
FIN_EXPK_A_ADJUSTMENT_DAILY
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


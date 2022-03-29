#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_MINING_MINING_BS_SNA_USG_SUM_MNTH_001.sh
# Parameter      :
# Project        :
# Area           : Mining
# Summary period :
# Author         :
# Date Created   : 2021-02-18
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_MINING_MINING_BS_SNA_USG_SUM_MNTH_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"


##########################################################################################
# CHECK SOURCE T2-SCD OR T2-WIPRO OR SEMANTIC.
##########################################################################################
validate_process_list="
MINING_BS_SNA_USG_PROF_MNTH
MINING_BS_USG_TOPMST_INCM_MNTH
MINING_BS_USG_TOPMST_OUTG_MNTH
"
for process_name in ${validate_process_list}
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${process_name} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done
if [ "${CheckFlag}" == "N" ]
then
  exit 1
fi


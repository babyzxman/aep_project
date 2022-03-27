#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_DASH_DASH_CVM_PO_GA_PACK_FEE_001.sh
# Parameter      : 
# Project        : 
# Area           : Dashboard
# Summary period : 
# Author         : Kanokwan R.
# Date Created   : 2021-08-25
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_DASH_DASH_CVM_PO_GA_PACK_FEE_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for CheckProcess in SUB_CLSTR_DAIL_PACK_FEE SCD2_DWR_DEF_CLSTR_PACK_FEE_HIST
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${CheckProcess} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
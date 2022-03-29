#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_ERFL_ERFL_DAIL_HOL_BLNC_001.sh
# Parameter      : 
# Project        : 
# Area           : E-Refill
# Summary period : 
# Author         : Bundit T.
# Date Created   : 2021-02-04
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_ERFL_ERFL_DAIL_HOL_BLNC_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for Table in ERFL_DAIL_ERFLL_TXN SCD1_DWR_ER_PMNT_CHNL SCD1_DWR_DMS_PARTNER_PROFILE ERFL_MAST_DTR_PROF ERFL_MAST_DTR_NODE_PROF ERFL_MAST_RTR_PROF ERFL_MAST_RTR_USER_PROF ERFL_CLSTR_RTR_PROF ERFL_CLSTR_DTR_PROF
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

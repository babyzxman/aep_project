#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_ERFL_ERFL_DAIL_HOL_CROSS_AREA_001.sh
# Parameter      : 
# Project        : 
# Area           : E-Refill
# Summary period : 
# Author         : Bundit T.
# Date Created   : 2021-01-29
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_ERFL_ERFL_DAIL_HOL_CROSS_AREA_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for Table in ERFL_MAST_RTR_PROF DMS_MAST_DMS_PRTNR_INFO DMS_MAST_DMS_PRTNR_HRCY ERFL_DAIL_ERFLL_TXN SUB_SBSCRPN_LOGIC ERFL_MAST_RTR_USER_PROF ERFL_MAST_DTR_PROF USAGE_SNP_DAIL_SUBR_LOCN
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
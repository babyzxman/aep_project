#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_SUB_SUB_SNP_MNTH_SUBR_PROFL_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : Kanokwan R.
# Date Created   : 2020-12-14
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_SUB_SUB_SNP_MNTH_SUBR_PROFL_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for CheckProcess in SUB_SNP_DAIL_SUBR_PROFL SUB_SNP_SBSCRPN_PRP SUB_DIM_SUBR_PROFL SUB_DIM_SIM_SPCL_TYPE SUB_DIM_OFFER SUB_DIM_DVC SUB_MAPP_PACK USAGE_SNP_DAIL_SLNT USAGE_SNP_MNTH_SUBR_LOCN FIN_FMAI_FCT_DAIL_REVN_DETL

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
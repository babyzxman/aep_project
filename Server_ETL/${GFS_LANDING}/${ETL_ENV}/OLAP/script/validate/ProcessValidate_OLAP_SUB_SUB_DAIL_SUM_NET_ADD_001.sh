#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_SUB_SUB_DAIL_SUM_NET_ADD_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : Kanokwan R.
# Date Created   : 2021-02-04
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_SUB_SUB_DAIL_SUM_NET_ADD_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for CheckProcess in SUB_SBSCRPN_LOGIC FIN_DAIL_OB_PP_PPUS SUB_DIM_SUBR_PROFL SUB_DIM_SIM_SPCL_TYPE SUB_CLSTR_DAIL_NET_ADD FIN_CLSTR_DAIL_SUBR_PP_REVN DMS_CLSTR_DMS_PRTNR_MAPP_CHANNEL USAGE_DIM_SUBR_ARC SUB_DIM_SUBR_GA_TYPE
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
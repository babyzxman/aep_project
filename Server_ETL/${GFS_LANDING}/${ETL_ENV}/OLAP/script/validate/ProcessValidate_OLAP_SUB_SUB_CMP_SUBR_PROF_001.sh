#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_SUB_SUB_CMP_SUBR_PROF_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : Kanokwan R.
# Date Created   : 2020-11-26
# Date Modified  : 2021-06-24 : Add process SCD1_DWR_CCB_CS_SPKD_DIY
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_SUB_SUB_CMP_SUBR_PROF_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for CheckProcess in SCD1_DWR_CBS_BLL_OCS_SUBSCRIBER_EXT SCD1_DWR_CCB_CS_SPKD_PCN SCD1_DWR_CCB_CS_SPKD_DIY SCD2_DWR_CBS_EVENTSTORE_SUSP_HIST DWR_CBS_BMP_CBE_SUBSCRIBER DWR_CBS_ACCOUNT DWR_CBS_NUMSERVICE SUB_D_PROFILE_SUBSCRIPTION_DAILY SUB_DIM_SUBR_PROFL SUB_SNP_DAIL_SUBR_PROFL SUB_SBSCRPN_LOGIC SUB_DIM_OFFER PMT_DAIL_PMT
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

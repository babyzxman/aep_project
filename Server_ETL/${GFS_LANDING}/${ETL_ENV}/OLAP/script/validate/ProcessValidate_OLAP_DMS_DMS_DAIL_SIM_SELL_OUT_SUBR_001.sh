#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_DMS_DMS_DAIL_SIM_SELL_OUT_SUBR_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : Krailas S.
# Date Created   : 2020-10-14
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_DMS_DMS_DAIL_SIM_SELL_OUT_SUBR_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"
for Table in DMS_A_ORDER_SELLOUT_DAILY DMS_D_PARTNER_INFO SUB_SBSCRPN_LOGIC SCD1_DWR_DMS_PARTNER_PROFILE SCD1_DWR_CCB_CS_SUBR_PCN
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done


## Check Source Ready CBS
for CheckProcess in SUB_D_PROFILE_DEALER 

do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${CheckProcess} ${PREV_DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done


if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

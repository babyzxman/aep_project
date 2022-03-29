#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_SCD2_SCD2_DWR_PREPAID_STATUS_HIST_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : Krailas S.
# Date Created   : 2020-09-15
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_SCD2_SCD2_DWR_PREPAID_STATUS_HIST_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for Table in DIM_CBS_CBE_ACCOUNT_DYN DWO_CBS_ACCOUNT DWO_CBS_BMP_CBE_SUBSCR DWO_CBS_SUBSCRIBER_DYN DIM_CBS_NUMSERVICE DWO_CBS_BLL_OCS_SUBSCRIBER_EXT
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${NEXT_DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

for Table in SCD2_DWR_PREPAID_STATUS_HIST
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

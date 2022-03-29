#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_SCD1_SCD1_DWR_CBS_AR_CBS_AUTOPAY_REGISTER_LOG_001.sh
# Parameter      : 
# Project        : 
# Area           : SCD1 - PRM
# Summary period : 
# Author         : SASIPIN S.
# Date Created   : 2020-11-24
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_SCD1_SCD1_DWR_CBS_AR_CBS_AUTOPAY_REGISTER_LOG_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for Table in DWO_CBS_AR_CBS_AUTOPAY_REGISTER_LOG
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${NEXT_DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

for Table in SCD1_DWR_CBS_AR_CBS_AUTOPAY_REGISTER_LOG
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

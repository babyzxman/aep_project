#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_DMS_DMS_A_ORDER_SELLIN_DAILY_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : Krailas S.
# Date Created   : 2020-09-14
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_DMS_DMS_A_ORDER_SELLIN_DAILY_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')


## Check Source Ready
CheckFlag="Y"

for Table in DIM_DMS_ORDER_TYPE DWO_DMS_ORDER_HEADER DWO_DMS_ORDER_ITEM
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

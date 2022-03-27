#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_USAGE_USAGE_DIM_DTAC_APP_001.sh
# Parameter      : PROCESS_NAME, DATA_DATE
# Project        : 
# Area           : USAGE
# Summary period : 
# Author         : Ugrite H.
# Date Created   : 2020-10-28
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_USAGE_USAGE_DIM_DTAC_APP_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

#PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
#NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for Table in DWO_MDD_DTAC_APP_ACCESSLOG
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

#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_DMS_DMS_T_SIM_SELL_DAILY_001.sh
# Parameter      : 
# Project        : 
# Area           : DMS
# Summary period : 
# Author         : Paradee L.
# Date Created   : 2021-06-14
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh $(basename $0) <PROCESS_NAME> <DATA_DATE>"
  exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

CheckFlag="Y"
##-- CHECK ODS TABLE FILE_DATE=BUSINESS_DATE+1
for Table in DWO_DCVRY_SELL_ORDER DWO_DMS_MOVEMENT_BY_SN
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

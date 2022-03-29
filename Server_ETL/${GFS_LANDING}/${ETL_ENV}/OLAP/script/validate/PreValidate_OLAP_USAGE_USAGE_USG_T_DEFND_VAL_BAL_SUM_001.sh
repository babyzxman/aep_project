#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_USAGE_USAGE_USG_T_DEFND_VAL_BAL_SUM_001.sh
# Parameter      : 
# Project        : 
# Area           : SCD1 - Subcription 
# Summary period : 
# Author         : Aman M.
# Date Created   : 2020-11-06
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

NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

CheckFlag="Y"
##-- CHECK ODS TABLE FILE_DATE=BUSINESS_DATE+1
for Table in DWO_CBS_TC_ACCOUNT_BALANCE
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${NEXT_DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_DMS_DMS_ODS_DEF_CLSTR_MAST_POPP_001.sh
# Parameter      : 
# Project        : 
# Area           : Sale
# Summary period : 
# Author         : Jenjira L.
# Date Created   : 2021-01-20
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_DMS_DMS_ODS_DEF_CLSTR_MAST_POPP_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for Table in SCD2_DWR_DEF_CLSTR_MAST_HIST
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
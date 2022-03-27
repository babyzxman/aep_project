#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_SCD1_SCD1_DWR_CCB_CS_SUBR_PCN_EXT_001.sh
# Parameter      : 
# Project        : 
# Area           : Campaign
# Summary period : 
# Author         : Maytavee J.
# Date Created   : 2021-02-04
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_SCD1_SCD1_DWR_CCB_CS_SUBR_PCN_EXT_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"
ProcTable="SCD1_DWR_CCB_CS_SUBR_PCN SCD1_DWR_CCB_CS_CUST"


for Table in ${ProcTable}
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

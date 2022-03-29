#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_IIC_IIC_IC_USAGE_DAILY_CDR_001.sh
# Parameter      : 
# Project        : 
# Area           : IC
# Summary period : 
# Author         : Chutima K.
# Date Created   : 2020-12-17
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
 
if [ $# -ne 2 ]
then
  echo "ic: ksh PreValidate_OLAP_IIC_IIC_IC_USAGE_DAILY_CDR_001.sh <PROCESS_NAME> <DATA_DATE>"
fi
 
PROCESS_NAME=$1
DATA_DATE=$2
 
PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')
 
## Check Source Ready
CheckFlag="Y"
 
for Table in IIC_IC_USAGE_DAILY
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


#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_ERFL_ERFL_ERFL_T_EREFILL_TXN_001.sh
# Parameter      : 
# Project        : 
# Area           : E-Refill
# Summary period : 
# Author         : Bundit T.
# Date Created   : 2021-01-21
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_ERFL_ERFL_ERFL_T_EREFILL_TXN_001.sh <PROCESS_NAME> <DATA_DATE>"
  exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"
##-- CHECK ODS TABLE FILE_DATE=BUSINESS_DATE
for Table in DWO_ER_TRANSACTION DWO_ER_RECTIFY DIM_ER_PMNT_CHNL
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

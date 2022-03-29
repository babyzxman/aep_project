#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_REFILL_REFILL_CVM_PP_RFLL_DAIL_001.sh
# Parameter      : 
# Project        : 
# Area           : Refill
# Summary period : 
# Author         : Wilai P.
# Date Created   : 2020-12-09
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_REFILL_REFILL_CVM_PP_RFLL_DAIL_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

##########################################################################################
##-- CHECK PROCESS AS OF BUSINESS DATE
##########################################################################################
for CheckProcess in REFILL_CLSTR_DAIL_PP_CSHCARD REFILL_CLSTR_DAIL_PP_OTH ERFL_CLSTR_DAIL_PP_HOL
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${CheckProcess} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

##########################################################################################
# Check Previous date run completed.
##########################################################################################
for CheckProcess in REFILL_CVM_PP_RFLL_DAIL
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${CheckProcess} ${PREV_DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

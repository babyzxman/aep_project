#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_IREFILL_IREFILL_VOU_REFILL_A_RECHARGE_DAILY_001.sh
# Parameter      : 
# Project        : 
# Area           : Refill
# Summary period : 
# Author         : Wilai P.
# Date Created   : 2020-11-23
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_IREFILL_IREFILL_VOU_REFILL_A_RECHARGE_DAILY_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

##########################################################################################
##-- CHECK PROCESS AS OF BUSINESS DATE
##########################################################################################
#for Table in 
#do
#  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
#  if [ $? -ne 0 ]
#  then
#    CheckFlag="N"
#  fi
#done

##########################################################################################
##-- CHECK PROCESS AS OF BUSINESS DATE
##########################################################################################
for CheckProcess in SCD1_DWR_VMS_GNRT_VOCH SCD1_DWR_VMS_VOCH_TYPE
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${PREV_DATA_DATE} ${CheckProcess} ${PREV_DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

##########################################################################################
# Check Previous date run completed.
##########################################################################################
for CheckProcess in IREFILL_PRELOAD_DWO_VMS_VOUCHER_RECHARGE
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
for CheckProcess in IREFILL_VOU_REFILL_A_RECHARGE_DAILY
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

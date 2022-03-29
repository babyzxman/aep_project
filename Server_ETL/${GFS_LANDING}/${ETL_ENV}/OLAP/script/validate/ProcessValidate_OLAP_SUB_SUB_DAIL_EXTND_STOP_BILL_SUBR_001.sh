#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_SUB_SUB_DAIL_EXTND_STOP_BILL_SUBR_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : Sasipin S. 
# Date Created   : 2021-07-01
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_SUB_SUB_DAIL_EXTND_STOP_BILL_SUBR_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for CheckProcess in SCD1_DWR_CCB_CS_SPKD_PCN SCD2_DWR_CCB_STATUS_HIST SCD2_DWR_DC_TASK_ORDER_HIST SCD1_DWR_CBS_DC_TASK_ORDER SUB_SBSCRPN_LOGIC SCD2_DWR_ACCT_CLASS_HIST SCD2_DWR_ACCT_DUNNING_GROUP_HIST SCD2_DWR_ACCT_BILL_DAY_HIST
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${CheckProcess} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_PMT_PMT_OB_DAIL_DSHOP_RFLL_001.sh
# Parameter      : 
# Project        : 
# Area           : Payment
# Summary period : 
# Author         : Aman.M
# Date Created   : 2020-09-16
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_PMT_PMT_OB_DAIL_DSHOP_RFLL_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

ProcTable="
PMT_EVC_T_PAYMENT_PREPAID_DAILY
PMT_EXT_T_PAYMENT_PREPAID_DAILY
SCD1_DWR_CBS_AR_DIC_TRX_TYPE
"
echo "${ProcTable}"|grep .|grep -v ^#|\
while read Table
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

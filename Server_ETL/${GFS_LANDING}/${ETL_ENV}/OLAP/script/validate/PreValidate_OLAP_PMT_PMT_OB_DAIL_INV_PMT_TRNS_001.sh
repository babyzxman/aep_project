#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_PMT_PMT_OB_DAIL_INV_PMT_TRNS_001.sh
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
  echo "usage: ksh PreValidate_OLAP_PMT_PMT_OB_DAIL_INV_PMT_TRNS_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"
ProcTable="
PMT_ADJ_T_PAYMENT_POSPAID_DAILY
PMT_POS_T_PAYMENT_POSPAID_DAILY
PMT_T_PAYMENT_ALLOC_DAILY
BILL_T_INVOICE
SCD1_DWR_CCB_CS_CUST
SCD1_DWR_CCB_CS_CORP_MAST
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

for Table in PMT_OB_DAIL_INV_PMT_TRNS
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

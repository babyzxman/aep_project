#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_PMT_AR_ADJ_CBS_001.sh
# Parameter      : 
# Project        : 
# Area           : Payment
# Summary period : 
# Author         : Puvadee I.
# Date Created   : 2020-09-29
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_PMT_AR_ADJ_CBS_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for Table in BILL_T_INVOICE BILL_T_INVOICE_LINE PMT_POS_T_PAYMENT_POSPAID_DAILY PMT_ADJ_T_PAYMENT_POSPAID_DAILY SCD1_DWR_CBS_BLL_T_BME_ORGANIZATION SCD1_DWR_CBS_BLL_TS_AUTHFIELD
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

for Table in PMT_AR_ADJ_CBS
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

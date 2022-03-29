#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_PMT_PMT_EVC_T_PAYMENT_PREPAID_DAILY_001.sh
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
  echo "usage: ksh PreValidate_OLAP_PMT_PMT_EVC_T_PAYMENT_PREPAID_DAILY_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATE_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

cbsTable="
DWO_CBS_AR_CUST_EVC_PRINT_SRC
DWO_ER_AR_CUST_EVC_PRINT_SRC
"
echo "${cbsTable}"|grep .|grep -v ^#|\
while read Table
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${NEXT_DATE_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done


ProcTable="
DWR_CBS_ACCOUNT
SCD1_DWR_CCB_CS_DUAL_MAST
DWL_PRIMARY_MSISDN_LKP
SCD1_DWR_CBS_AR_DIC_PAYMENT_METHOD
SCD1_DWR_CBS_BLL_T_BME_OPERATOR
SCD1_DWR_CBS_BLL_T_BME_ORGANIZATION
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


ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${PROCESS_NAME} ${PREV_DATA_DATE}
if [ $? -ne 0 ]
then
  CheckFlag="N"
fi

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

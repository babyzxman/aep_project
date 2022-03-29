#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_PMT_PMT_POS_T_PAYMENT_POSPAID_DAILY_001.sh
# Parameter      : 
# Project        : 
# Area           : Payment
# Summary period : 
# Author         : Aman.M
# Date Created   : 2020-09-16
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_BILL_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_PMT_PMT_POS_T_PAYMENT_POSPAID_DAILY_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATE_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

cbsTable="
DWO_CBS_AR_PAYMENT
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
SCD1_DWR_CBS_AR_LOG_TRX
SCD1_DWR_CBS_AR_CUST_CHEQUE_PAYMENT
SCD1_DWR_CBS_AR_DIC_REASON_CODE
DWR_CBS_ACCOUNT
SCD1_DWR_CCB_CS_DUAL_MAST
DWL_PRIMARY_MSISDN_LKP
SCD1_DWR_CBS_AR_CUST_PRINT_SRC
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


MSG=" 
  - Data source of ${DB_BASE}.DWR_CBS_AR_LOG_TRX on (${DATA_DATE}) is"

## CHECK RECORDS OF DATA
VALID_QUERY=$(echo "

SELECT 
	CASE WHEN COUNT(DISTINCT COMP_CD) < 2 THEN 'N' ELSE 'Y' END AS VALID_FLAG
FROM ${DB_BASE}.DWR_CBS_AR_LOG_TRX   
WHERE BUSINESS_DATE = DATE '${DATA_DATE}'  

")

ksh ${PATH_ENGINE}/Ebiz_OLAP_ValidateSQL.ksh ${PROCESS_NAME} ${DATA_DATE} "${VALID_QUERY}" "${MSG}"
if [ $? -ne 0 ]
then
  CheckFlag="N"
fi


if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

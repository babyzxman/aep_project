#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_PMT_PMT_T_PAYMENT_ALLOC_DETAIL_DAILY_001.sh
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
  echo "usage: ksh PreValidate_OLAP_PMT_PMT_T_PAYMENT_ALLOC_DETAIL_DAILY_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

ProcTable="
SCD1_DWR_CBS_AR_LOG_TRX_DETAIL
SCD1_DWR_CBS_AR_CREDIT_BALANCE
SCD1_DWR_CBS_AR_LOG_TRX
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


MSG2=" 
  - Data source of ${DB_BASE}.DWR_CBS_AR_LOG_TRX_DETAIL on (${DATA_DATE}) is"

## CHECK RECORDS OF DATA
VALID_QUERY2=$(echo "

SELECT 
	CASE WHEN COUNT(DISTINCT COMP_CD) < 2 THEN 'N' ELSE 'Y' END AS VALID_FLAG
FROM ${DB_BASE}.DWR_CBS_AR_LOG_TRX_DETAIL   
WHERE BUSINESS_DATE = DATE '${DATA_DATE}'  

")

ksh ${PATH_ENGINE}/Ebiz_OLAP_ValidateSQL.ksh ${PROCESS_NAME} ${DATA_DATE} "${VALID_QUERY2}" "${MSG2}"
if [ $? -ne 0 ]
then
  CheckFlag="N"
fi


MSG3=" 
  - Data source of ${DB_BASE}.DWR_CBS_AR_CREDIT_BALANCE on (${DATA_DATE}) is"

## CHECK RECORDS OF DATA
VALID_QUERY3=$(echo "

SELECT 
	CASE WHEN COUNT(DISTINCT COMP_CD) < 2 THEN 'N' ELSE 'Y' END AS VALID_FLAG
FROM ${DB_BASE}.DWR_CBS_AR_CREDIT_BALANCE   
WHERE BUSINESS_DATE = DATE '${DATA_DATE}'  

")

ksh ${PATH_ENGINE}/Ebiz_OLAP_ValidateSQL.ksh ${PROCESS_NAME} ${DATA_DATE} "${VALID_QUERY3}" "${MSG3}"
if [ $? -ne 0 ]
then
  CheckFlag="N"
fi


if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

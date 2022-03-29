#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_PMT_PMT_DAIL_PMT_ALLC_001.sh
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
  echo "usage: ksh PreValidate_OLAP_PMT_PMT_DAIL_PMT_ALLC_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

ProcTable="
PMT_T_PAYMENT_ALLOC_DAILY
PMT_POS_T_PAYMENT_POSPAID_DAILY
PMT_ADJ_T_PAYMENT_POSPAID_DAILY
BILL_T_INVOICE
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


PrevTable="
PMT_DAIL_PMT_ALLC
"
echo "${PrevTable}"|grep .|grep -v ^#|\
while read Table
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done



MSG=" 
  - Data source of ${DB_COMMON}.BILL_T_INVOICE on (${DATA_DATE}) is"

## CHECK RECORDS OF DATA
VALID_QUERY=$(echo "

SELECT 
	CASE WHEN TXN > 0 THEN 'N' ELSE 'Y' END AS VALID_FLAG 
FROM 
(
	SELECT 
		ALLC.BUSINESS_DATE
		,COUNT(CASE WHEN INV.INV_ID IS NULL THEN 1 END) AS TXN
	FROM ${DB_COMMON}.PMT_T_PAYMENT_ALLOC_DAILY AS ALLC
	LEFT JOIN ${DB_COMMON}.BILL_T_INVOICE AS INV
		ON ALLC.INV_ID = INV.INV_ID 
	WHERE ALLC.BUSINESS_DATE = DATE '${DATA_DATE}' 
	GROUP BY 1 
 ) AS A ;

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

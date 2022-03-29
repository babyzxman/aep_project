#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_BILL_BILL_OB_MNTH_INV_HIST_001.sh
# Parameter      :
# Project        :
# Area           : Billing
# Summary period :
# Author         : Naruebej H.
# Date Created   : 2020-11-06
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_BILL_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_BILL_BILL_OB_MNTH_INV_HIST_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')
MONTH_ID=$(date -d "${DATA_DATE}" +'%Y%m')

## VALIDATE DATA
MSG="Check the availability of ${DB_AGG}.INV_INFO table in ${MONTH_ID}."
CheckFlag="Y"

VALID_QUERY=$(echo "
SELECT CASE WHEN COUNT(*)=7 THEN 'Y' ELSE 'N' END AS VALID_FLAG
FROM (
SELECT INV_MNTH, BILL_CYCL
FROM ${DB_AGG}.INV_INFO
WHERE INV_MNTH = ${MONTH_ID}
AND INV_RSN_TYPE = 'BLL'
GROUP BY 1,2
) A");

ksh ${PATH_ENGINE}/Ebiz_OLAP_ValidateSQL.ksh ${PROCESS_NAME} ${DATA_DATE} "${VALID_QUERY}" "${MSG}"
if [ $? -ne 0 ]
then
  CheckFlag="N"
fi

MSG="Check the availability of ${DB_COMMON}.BILL_T_INVOICE table in ${MONTH_ID}."

VALID_QUERY=$(echo "
SELECT CASE WHEN COUNT(*)=7 THEN 'Y' ELSE 'N' END AS VALID_FLAG
FROM (
SELECT INV_MNTH, BILL_CYCL
FROM ${DB_COMMON}.BILL_T_INVOICE
WHERE INV_MNTH = ${MONTH_ID}
GROUP BY 1,2
) A");

ksh ${PATH_ENGINE}/Ebiz_OLAP_ValidateSQL.ksh ${PROCESS_NAME} ${DATA_DATE} "${VALID_QUERY}" "${MSG}"
if [ $? -ne 0 ]
then
  CheckFlag="N"
fi

MSG="Check the availability of ${DB_COMMON}.BILL_A_BILL_USAGE_SUMMARY table in ${MONTH_ID}."

VALID_QUERY=$(echo "
SELECT CASE WHEN COUNT(*)=7 THEN 'Y' ELSE 'N' END AS VALID_FLAG
FROM (
SELECT INV_MNTH, BILL_CYCL
FROM ${DB_COMMON}.BILL_A_BILL_USAGE_SUMMARY
WHERE INV_MNTH = ${MONTH_ID}
GROUP BY 1,2
) A");

ksh ${PATH_ENGINE}/Ebiz_OLAP_ValidateSQL.ksh ${PROCESS_NAME} ${DATA_DATE} "${VALID_QUERY}" "${MSG}"
if [ $? -ne 0 ]
then
  CheckFlag="N"
fi

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

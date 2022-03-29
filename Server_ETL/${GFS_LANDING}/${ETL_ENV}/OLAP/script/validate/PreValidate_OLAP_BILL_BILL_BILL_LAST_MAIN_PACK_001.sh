#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_BILL_BILL_BILL_LAST_MAIN_PACK_001.sh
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
  echo "usage: ksh $(basename $0) <PROCESS_NAME> <DATA_DATE>"
  exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

MNTH_ID=$(echo ${DATA_DATE} | cut -c1-6)
PREV_MNTH_ID=$(date -d "${DATA_DATE} - 30 day" +'%Y%m')

CheckFlag="Y"

MSG1="VALIDATE DATA ${DB_COMMON}.BILL_T_INVOICE (BILL_MNTH=${MNTH_ID}, BILL_CYCL=${CycleNo})"

## VALIDATE DATA IS READY
VALID_QUERY1=$(echo "
SELECT 'Y' AS VALID_FLAG
FROM (SELECT BILL_CYCL
      FROM  ${DB_COMMON}.BILL_T_INVOICE
      WHERE BILL_MNTH = ${PREV_MNTH_ID}
      AND   BILL_CYCL = ${CycleNo}
      AND   INV_TYPE_CD = '0'
      LIMIT 1
     ) A
WHERE A.BILL_CYCL = ${CycleNo} ;
")

ksh ${PATH_ENGINE}/Ebiz_OLAP_ValidateSQL.ksh ${PROCESS_NAME} ${DATA_DATE} "${VALID_QUERY1}" "${MSG1}"
if [ $? -ne 0 ]
then
  CheckFlag="N"
fi

MSG2="VALIDATE DATA ${DB_COMMON}.BILL_A_BILL_USAGE_SUMMARY (BILL_MNTH=${MNTH_ID}, BILL_CYCL=${CycleNo})"

## VALIDATE DATA IS READY
VALID_QUERY2=$(echo "
SELECT 'Y' AS VALID_FLAG
FROM (SELECT BILL_CYCL
      FROM  ${DB_COMMON}.BILL_A_BILL_USAGE_SUMMARY
      WHERE BILL_MNTH = ${PREV_MNTH_ID}
      AND   BILL_CYCL = ${CycleNo}
      LIMIT 1
     ) A
WHERE A.BILL_CYCL = ${CycleNo} ;
")

ksh ${PATH_ENGINE}/Ebiz_OLAP_ValidateSQL.ksh ${PROCESS_NAME} ${DATA_DATE} "${VALID_QUERY2}" "${MSG2}"
if [ $? -ne 0 ]
then
  CheckFlag="N"
fi

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

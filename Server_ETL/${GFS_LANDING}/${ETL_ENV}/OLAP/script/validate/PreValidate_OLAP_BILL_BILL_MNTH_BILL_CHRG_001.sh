#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_BILL_BILL_MNTH_BILL_CHRG_001.sh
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

MSG="VALIDATE DATA ${DB_AGG}.MNTH_BILL_CHRG_DETL (BILL_PERD=${PREV_MNTH_ID}, BILL_CYC_ID=${CycleNo})"

## VALIDATE DATA IS READY
VALID_QUERY=$(echo "
SELECT 'Y' AS VALID_FLAG
FROM (SELECT DISTINCT BILL_CYC_ID
      FROM  ${DB_AGG}.MNTH_BILL_CHRG_DETL
      WHERE BILL_PERD = ${PREV_MNTH_ID}
      AND   BILL_CYC_ID = ${CycleNo}
     ) A
WHERE A.BILL_CYC_ID = ${CycleNo} ;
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

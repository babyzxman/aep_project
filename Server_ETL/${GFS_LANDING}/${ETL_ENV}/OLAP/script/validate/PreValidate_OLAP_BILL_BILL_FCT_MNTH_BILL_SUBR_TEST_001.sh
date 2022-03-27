#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_BILL_BILL_FCT_MNTH_BILL_SUBR_001.sh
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

if [ ${CycleNo} -eq 1 ]
then
  MNTH_ID=${PREV_MNTH_ID}
  CycleNo=7
else
  let CycleNo=${CycleNo}-1
fi

CheckFlag="Y"

MSG="VALIDATE DATA ${DB_AGG}.FCT_MNTH_BILL_SUBR (MNTH_ID=${MNTH_ID}, BILL_CYCL=${CycleNo})"

## VALIDATE DATA IS READY
VALID_QUERY=$(echo "
SELECT 'Y' AS VALID_FLAG
FROM (SELECT DISTINCT BILL_CYCL
      FROM  ${DB_AGG}.FCT_MNTH_BILL_SUBR
      WHERE MNTH_ID = ${MNTH_ID}
      AND   BILL_CYCL = ${CycleNo}
     ) A
WHERE A.BILL_CYCL = ${CycleNo} ;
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

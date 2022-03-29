#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_PRM_PRM_MNTH_MFEE_POP_SUM_001.sh
# Parameter      :
# Project        :
# Area           : PRM
# Summary period :
# Author         : Thanyalak S.
# Date Created   : 2021-06-25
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

MSG="VALIDATE DATA ${DB_AGG}.MNTH_MFEE_POP_SUM"

## VALIDATE DATA IS READY
VALID_QUERY=$(echo "
SELECT 'Y' AS VALID_FLAG
FROM (SELECT DISTINCT BILL_CYC_ID
      FROM  ${DB_AGG}.MNTH_MFEE_POP_SUM
      WHERE INV_MNTH = (SELECT CASE WHEN ${CycleNo} = 1 THEN ${PREV_MNTH_ID} ELSE ${MNTH_ID} END)
      AND   BILL_CYC_ID = (SELECT CASE WHEN ${CycleNo} = 1 THEN 7 ELSE ${CycleNo}-1 END)
     ) A
;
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


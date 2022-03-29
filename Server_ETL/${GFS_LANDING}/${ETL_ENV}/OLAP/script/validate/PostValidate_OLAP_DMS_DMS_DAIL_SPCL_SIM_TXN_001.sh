#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_DMS_DMS_DAIL_SPCL_SIM_TXN_001.sh
# Parameter      :
# Project        :
# Area           : DMS
# Summary period :
# Author         : BUNDIT T.
# Date Created   : 2021-02-08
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

MSG="RECONCILE DATA (BILL_PERD=${PREV_MNTH_ID}, BILL_CYC_ID=${CycleNo})"

## RECONCILE DATA
VALID_QUERY=$(echo "
SELECT CASE WHEN ROW_DUP > 1  THEN 'N' ELSE 'Y' END AS VALID_FLAG
FROM (
SELECT INV_ID, SIM_SERIAL, COUNT(*) as ROW_DUP    --> Post Validate
FROM   ${DB_AGG}.DAIL_SPCL_SIM_TXN
GROUP  BY 1,2
) DUPP;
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

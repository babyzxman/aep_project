#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_BILL_BILL_SBSCRBR_INFO_ARTM_STFF_001.sh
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
#PREV_MNTH_ID=$(date -d "${DATA_DATE} - 30 day" +'%Y%m')

CheckFlag="Y"

MSG="VALIDATE DATA ${DB_AGG}.MNTH_BILL_CHRG_DETL (INV_MNTH=${MNTH_ID})"

## VALIDATE DATA IS READY
VALID_QUERY=$(echo "
SELECT CASE WHEN CNT_BILL_CYC = 7 THEN 'Y' ELSE 'N' END AS VALID_FLAG
FROM (SELECT COUNT(DISTINCT BILL_CYC_ID) AS CNT_BILL_CYC
      FROM  ${DB_AGG}.MNTH_BILL_CHRG_DETL
      WHERE INV_MNTH = ${MNTH_ID}
     ) A ;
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

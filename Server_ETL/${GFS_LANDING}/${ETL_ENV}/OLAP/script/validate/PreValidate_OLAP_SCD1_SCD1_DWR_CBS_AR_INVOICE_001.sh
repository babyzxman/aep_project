#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_SCD1_SCD1_DWR_CBS_AR_INVOICE_001.sh
# Parameter      : 
# Project        : 
# Area           : SCD1 - Payment
# Summary period : 
# Author         : Sasipin S 
# Date Created   : 2020-09-23
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_BILL_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_SCD1_SCD1_DWR_CBS_AR_INVOICE_001.sh <PROCESS_NAME> <DATA_DATE>"
  exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')
PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for Table in DWO_CBS_AR_INVOICE
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${NEXT_DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

for Table in SCD1_DWR_CBS_AR_INVOICE
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

MSG="VALIDATE DATA ${DB_ODS}.DWO_CBS_AR_INVOICE - DTAC & DTN (FILE_DATE=${NEXT_DATA_DATE})"
## VALIDATE DATA IS READY
VALID_QUERY=$(echo "
SELECT CASE WHEN N_COMP >= 1 AND MAX_COMP_CD = '20' THEN 'Y' ELSE 'N' END AS VALID_FLAG
FROM (SELECT COUNT(DISTINCT COMP_CD) AS N_COMP, MAX(COMP_CD) AS MAX_COMP_CD
      FROM  ${DB_ODS}.DWO_CBS_AR_INVOICE
      WHERE FILE_DATE = '${NEXT_DATA_DATE}'::DATE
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

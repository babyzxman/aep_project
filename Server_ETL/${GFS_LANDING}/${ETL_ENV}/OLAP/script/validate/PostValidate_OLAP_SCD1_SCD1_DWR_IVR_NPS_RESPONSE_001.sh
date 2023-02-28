#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_SCD1_SCD1_DWR_IVR_NPS_RESPONSE_001.sh
# Parameter      : Process_Name, Data_Date
# Project        : AEP
# Area           : SCD1
# Summary period :
# Author         : Anon Y.
# Date Created   : 2023-02-15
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

CheckFlag="Y"

MSG=" 
  -Source NPS_CALLOUT (${DATA_DATE}) is"

## CHECK RECORDS OF DATA NPS_CALLOUT
VALID_QUERY=$(echo "
SELECT CASE WHEN N_SUB > 0 THEN 'Y' ELSE 'N' END AS VALID_FLAG
FROM (SELECT COUNT(*) AS N_SUB
      FROM  ${DB_ODS}.DWO_IVR_NPS_CALLOUT
      WHERE FILE_DATE = '${DATA_DATE}'::DATE
     ) A ;
")

ksh ${PATH_ENGINE}/Ebiz_OLAP_ValidateSQL.ksh ${PROCESS_NAME} ${DATA_DATE} "${VALID_QUERY}" "${MSG}"
if [ $? -ne 0 ]
then
  CheckFlag="N"
fi

if [ ${CheckFlag} = "N" ]
then
  echo " Check size source file ${DATA_DATE}_NPS_CALLOUT.DAT"
  exit 1
fi


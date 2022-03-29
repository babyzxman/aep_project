#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_FIN_FIN_OB_HOUR_KPI_RPT_001.sh
# Parameter      :
# Project        :
# Area           : FIN
# Summary period :
# Author         : Nattawut K.
# Date Created   : 2022-01-25
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_FIN_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh $(basename $0) <PROCESS_NAME> <DATA_DATE>"
  exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2



CheckFlag="Y"

MSG="RECONCILE DATA PayGo (HOUR_ID=${HOUR_KEY})"
## RECONCILE DATA
VALID_QUERY=$(echo "
SELECT CASE WHEN COUNT(DISTINCT HOUR_ID) >= CAST('${HOUR_KEY}'+1 AS INT) THEN 'Y' ELSE 'N' END AS HOUR_FLAG
FROM DTPVTA.HOURLY_REVN_SUMMARY AS A
WHERE DAY_ID = DATE '${DATA_DATE}'  
AND SRVC_TYPE_GRUP = 'PayGo'
AND A.HOUR_ID BETWEEN 0 AND CAST('${HOUR_KEY}' AS INT);
")

ksh ${PATH_ENGINE}/Ebiz_OLAP_ValidateSQL.ksh ${PROCESS_NAME} ${DATA_DATE} "${VALID_QUERY}" "${MSG}"

if [ $? -ne 0 ]
then
  CheckFlag="N"
fi

MSG_1="RECONCILE DATA Charge (HOUR_ID=${HOUR_KEY})"
## RECONCILE DATA
VALID_QUERY_1=$(echo "
SELECT CASE WHEN COUNT(DISTINCT HOUR_ID) >= CAST('${HOUR_KEY}'+1 AS INT) THEN 'Y' ELSE 'N' END AS HOUR_FLAG
FROM DTPVTA.HOURLY_REVN_SUMMARY AS A
WHERE DAY_ID = DATE '${DATA_DATE}'  
AND SRVC_TYPE_GRUP = 'Charge'
AND A.HOUR_ID BETWEEN 0 AND CAST('${HOUR_KEY}' AS INT) ;
")

ksh ${PATH_ENGINE}/Ebiz_OLAP_ValidateSQL.ksh ${PROCESS_NAME} ${DATA_DATE} "${VALID_QUERY_1}" "${MSG_1}"

if [ $? -ne 0 ]
then
  CheckFlag="N"
fi

MSG_2="RECONCILE DATA Other (HOUR_ID=${HOUR_KEY})"
## RECONCILE DATA
VALID_QUERY_2=$(echo "
SELECT CASE WHEN COUNT(DISTINCT HOUR_ID) >= CAST('${HOUR_KEY}'+1 AS INT) THEN 'Y' ELSE 'N' END AS HOUR_FLAG
FROM DTPVTA.HOURLY_REVN_SUMMARY AS A
WHERE DAY_ID = DATE '${DATA_DATE}'  
AND SRVC_TYPE_GRUP = 'Other'
AND A.HOUR_ID BETWEEN 0 AND CAST('${HOUR_KEY}' AS INT) ;
")

ksh ${PATH_ENGINE}/Ebiz_OLAP_ValidateSQL.ksh ${PROCESS_NAME} ${DATA_DATE} "${VALID_QUERY_2}" "${MSG_2}"

if [ $? -ne 0 ]
then
  CheckFlag="N"
fi

MSG_3="RECONCILE DATA Other (HOUR_ID=${HOUR_KEY})"
## RECONCILE DATA
VALID_QUERY_3=$(echo "
SELECT CASE WHEN COUNT(DISTINCT HOUR_ID) >= CAST('${HOUR_KEY}'+1 AS INT) THEN 'Y' ELSE 'N' END AS HOUR_FLAG
FROM DTPVTA.HOURLY_TOPPING_SUMMARY AS A
WHERE DAY_ID = DATE '${DATA_DATE}'   
AND A.HOUR_ID BETWEEN 0 AND CAST('${HOUR_KEY}' AS INT) ;
")

ksh ${PATH_ENGINE}/Ebiz_OLAP_ValidateSQL.ksh ${PROCESS_NAME} ${DATA_DATE} "${VALID_QUERY_3}" "${MSG_3}"

if [ $? -ne 0 ]
then
  CheckFlag="N"
fi

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_SUB_SUB_OB_CMP_POSTPAID_PROF_001.sh
# Parameter      :
# Project        :
# Area           : SUB
# Summary period :
# Author         : Naruebej H.
# Date Created   : 2021-04-30
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_SUB_Configuration.ksh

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

MSG="CHECK DUPLIDATE OF SUBR_ID VALUE ON ${DB_AGG_MN}.MN_MODEL_ONTOP_PKG_POST TABLE"

## VALIDATE DATA IS READY
VALID_QUERY=$(echo "
SELECT CASE WHEN COUNT(*)>1 THEN 'N' ELSE 'Y' END
FROM (
SELECT I.SUBR_ID
FROM ${DB_AGG_MN}.MN_MODEL_ONTOP_PKG_POST AS I
WHERE I.CRTD_DTTM = (SELECT CAST(MAX(CRTD_DTTM) AS DATE) FROM ${DB_AGG_MN}.MN_MODEL_ONTOP_PKG_POST)
GROUP BY 1
HAVING COUNT(I.SUBR_ID) > 1
) A;
")

ksh ${PATH_ENGINE}/Ebiz_OLAP_ValidateSQL.ksh ${PROCESS_NAME} ${DATA_DATE} "${VALID_QUERY}" "${MSG}"


if [ $? -ne 0 ]
then
  CheckFlag="N"
fi

MSG="CHECK DUPLIDATE OF SUBR_ID VALUE ON ${DB_AGG_MN}.MN_MODEL_NEWBIES_PO TABLE"

## VALIDATE DATA IS READY
VALID_QUERY=$(echo "
SELECT CASE WHEN COUNT(*)>1 THEN 'N' ELSE 'Y' END
FROM (
SELECT I.SUBR_ID
FROM ${DB_AGG_MN}.MN_MODEL_NEWBIES_PO AS I
WHERE I.CRTD_DTTM = (SELECT CAST(MAX(CRTD_DTTM) AS DATE) FROM ${DB_AGG_MN}.MN_MODEL_NEWBIES_PO)
GROUP BY 1
HAVING COUNT(I.SUBR_ID) > 1
) A;
")

ksh ${PATH_ENGINE}/Ebiz_OLAP_ValidateSQL.ksh ${PROCESS_NAME} ${DATA_DATE} "${VALID_QUERY}" "${MSG}"


if [ $? -ne 0 ]
then
  CheckFlag="N"
fi

MSG="CHECK DUPLIDATE OF SUBR_ID VALUE ON ${DB_AGG_MN}.MN_MODEL_PKG_END TABLE"

## VALIDATE DATA IS READY
VALID_QUERY=$(echo "
SELECT CASE WHEN COUNT(*)>1 THEN 'N' ELSE 'Y' END
FROM (
SELECT I.SUBR_ID
FROM ${DB_AGG_MN}.MN_MODEL_PKG_END AS I
WHERE I.CRTD_DTTM = (SELECT CAST(MAX(CRTD_DTTM) AS DATE) FROM ${DB_AGG_MN}.MN_MODEL_PKG_END)
GROUP BY 1
HAVING COUNT(I.SUBR_ID) > 1
) A;
")

#ksh ${PATH_ENGINE}/Ebiz_OLAP_ValidateSQL.ksh ${PROCESS_NAME} ${DATA_DATE} "${VALID_QUERY}" "${MSG}"


if [ $? -ne 0 ]
then
  CheckFlag="N"
fi

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi


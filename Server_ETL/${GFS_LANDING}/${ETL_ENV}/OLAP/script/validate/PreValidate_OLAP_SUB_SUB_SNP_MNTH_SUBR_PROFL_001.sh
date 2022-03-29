#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_SUB_SUB_SNP_MNTH_SUBR_PROFL_001.sh
# Parameter      :
# Project        :
# Area           : Profile
# Summary period :
# Author         : Jenjira L.
# Date Created   : 2021-04-05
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
PREV_MNTH_ID=$(date -d "${DATA_DATE} - 31 day" +'%Y%m')
DT=$(date -d "${DATA_DATE}" +'%Y-%m-%d')

CheckFlag="Y"

## VALIDATE DATA IS READY - DIM_BILL
MSG1="VALIDATE DATA ${DB_AGG}.DIM_BILL (BILL_MTH=${MNTH_ID})"

VALID_QUERY1=$(echo "
SELECT 'Y' AS VALID_FLAG
FROM (SELECT COUNT(DISTINCT BILL_CYC) AS NO_OF_CYC
      FROM  ${DB_AGG}.DIM_BILL
      WHERE BILL_MTH = '${MNTH_ID}'
      AND   INV_TYPE_CD = '0'
     ) A
WHERE A.NO_OF_CYC = 7 ;
")

ksh ${PATH_ENGINE}/Ebiz_OLAP_ValidateSQL.ksh ${PROCESS_NAME} ${DATA_DATE} "${VALID_QUERY1}" "${MSG1}"
if [ $? -ne 0 ]
then
  CheckFlag="N"
fi

## VALIDATE DATA IS READY - FCT_MNTH_BILL
MSG2="VALIDATE DATA ${DB_AGG}.FCT_MNTH_BILL (MNTH_ID=${MNTH_ID})"

VALID_QUERY2=$(echo "
SELECT 'Y' AS VALID_FLAG
FROM (SELECT COUNT(DISTINCT BILL_CYCL) AS NO_OF_CYC
      FROM  ${DB_AGG}.FCT_MNTH_BILL
      WHERE MNTH_ID = '${MNTH_ID}'
      AND   INV_TYPE_CD = '0'
     ) A
WHERE A.NO_OF_CYC = 7 ;
")

ksh ${PATH_ENGINE}/Ebiz_OLAP_ValidateSQL.ksh ${PROCESS_NAME} ${DATA_DATE} "${VALID_QUERY2}" "${MSG2}"
if [ $? -ne 0 ]
then
  CheckFlag="N"
fi

## VALIDATE DATA IS READY - FCT_USG_MNTH
MSG3="VALIDATE DATA ${DB_AGG}.FCT_USG_MNTH (BILL_CYCLE_MNTH = ${PREV_MNTH_ID},DT = ${DT})"

VALID_QUERY3=$(echo "
SELECT 'Y' AS VALID_FLAG
FROM (SELECT COUNT(DISTINCT CYCL) AS NO_OF_CYC
      FROM  ${DB_AGG}.FCT_USG_MNTH
      WHERE BILL_CYCLE_MNTH = '${PREV_MNTH_ID}'
      AND DT = '${DT}'
     ) A
WHERE A.NO_OF_CYC = 7 ;
")

ksh ${PATH_ENGINE}/Ebiz_OLAP_ValidateSQL.ksh ${PROCESS_NAME} ${DATA_DATE} "${VALID_QUERY3}" "${MSG3}"
if [ $? -ne 0 ]
then
  CheckFlag="N"
fi

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

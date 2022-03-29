#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_SUB_SUB_MNTH_CORP_ANLS_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : Kanokwan R.
# Date Created   : 2021-03-11
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_SUB_SUB_MNTH_CORP_ANLS_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

MNTH_ID=$(echo ${DATA_DATE} | cut -c1-6)
PREV_MNTH_ID=$(date -d "${DATA_DATE} - 31 day" +'%Y%m')
DT=$(date -d "${DATA_DATE}" +'%Y-%m-%d')

CheckFlag="Y"

## VALIDATE DATA IS READY - MNTH_BILL_CHRG_DETL
MSG2="VALIDATE DATA DTPVTA.MNTH_BILL_CHRG_DETL (INV_MNTH=${MNTH_ID})"

VALID_QUERY2=$(echo "
SELECT 'Y' AS VALID_FLAG
FROM (SELECT COUNT(DISTINCT BILL_CYC_ID) AS NO_OF_CYC
      FROM  DTPVTA.MNTH_BILL_CHRG_DETL
      WHERE INV_MNTH = '${MNTH_ID}'
     ) A
WHERE A.NO_OF_CYC = 7 ;
")

ksh ${PATH_ENGINE}/Ebiz_OLAP_ValidateSQL.ksh ${PROCESS_NAME} ${DATA_DATE} "${VALID_QUERY2}" "${MSG2}"
if [ $? -ne 0 ]
then
  CheckFlag="N"
fi


## VALIDATE DATA IS READY - FCT_USG_MNTH
MSG3="VALIDATE DATA DTPVTA.FCT_USG_MNTH (BILL_CYCLE_MNTH = ${PREV_MNTH_ID},DT = ${DT})"

VALID_QUERY3=$(echo "
SELECT 'Y' AS VALID_FLAG
FROM (SELECT COUNT(DISTINCT CYCL) AS NO_OF_CYC
      FROM  DTPVTA.FCT_USG_MNTH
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

##-- CHECK ODS TABLE FILE_DATE=BUSINESS_DATE
for Table in DIM_CCB_RD_SLMN
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

##-- CHECK PROCESS AS OF PREVIOUS BUSINESS DATE
#ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${PROCESS_NAME} ${PREV_DATA_DATE}
#if [ $? -ne 0 ]
#then
#  CheckFlag="N"
#fi

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

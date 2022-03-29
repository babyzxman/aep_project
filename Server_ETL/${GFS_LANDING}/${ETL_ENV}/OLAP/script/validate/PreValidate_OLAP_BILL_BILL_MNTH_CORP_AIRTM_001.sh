#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_BILL_BILL_MNTH_CORP_AIRTM_001.sh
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
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh $(basename $0) <PROCESS_NAME> <DATA_DATE>"
  exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2
MONTH_ID=$(date -d "${DATA_DATE}" +'%Y%m')
PREV_MONTH_ID=$(date -d "${DATA_DATE} - 1 months" +'%Y%m')
NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

## -- GET CYCLE NO
Func_Bill_Cycle ${DATA_DATE}
if [ ${BC_CYCLE_NO} -eq 0 ]
then
  echo "ERROR: Invalid CYCLE_NO = ${BC_CYCLE_NO}, Please recheck date parameter"
  exit 1
fi

CYCLE_ID=${BC_CYCLE_NO}

CheckFlag="Y"

##-- CHECK ODS TABLE FILE_DATE=BUSINESS_DATE+1
for Table in DIM_CBS_BLL_OCS_USAGESERVICE DIM_DEF_CBS_USAGESERVICETYPE
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${NEXT_DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

## VALIDATE DATA
MSG="Invoice data Validateion on ${PREV_MONTH_ID} Cycle ${CYCLE_ID}"

VALID_QUERY=$(echo "
SELECT CASE WHEN COUNT(*) > 0 THEN 'Y' ELSE 'N' END
FROM  ${DB_COMMON}.BILL_T_INVOICE AS IV
WHERE IV.BILL_MNTH = ${PREV_MONTH_ID} /* 202009 */
AND   IV.BILL_CYCL = ${CYCLE_ID}  /* 6 */
AND   IV.INV_TYPE_CD = '0'          /* BILLING STATEMENT */
AND   IV.BILL_TYPE_CD IN ('0','1')  /*0:Individual Account, 1:Corporate Account*/
AND   IV.CORP_GRP_NO IS NOT NULL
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

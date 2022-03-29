#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_BILL_BILL_T_INVOICE_ADJUSTMENT_001.sh
# Parameter      : 
# Project        : 
# Area           : Billing
# Summary period : 
# Author         : Paradee L.
# Date Created   : 2020-09-16
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_BILL_BILL_T_INVOICE_ADJUSTMENT_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

CheckFlag="Y"

##-- CHECK PROCESS AS OF BUSINESS DATE
for CheckProcess in SCD1_DWR_CBS_AR_DIC_REASON_CODE SCD1_DWR_CBS_AR_DIC_TRX_TYPE SCD1_DWR_CBS_BLL_T_BME_OPERATOR SCD1_DWR_CBS_BLL_T_BME_ORGANIZATION SCD1_DWR_CCB_CS_DUAL_MAST DWL_PRIMARY_MSISDN_LKP
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${CheckProcess} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

##-- CHECK PROCESS AS OF BUSINESS DATE+1
for CheckProcess in DWR_CBS_ACCOUNT
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${CheckProcess} ${NEXT_DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

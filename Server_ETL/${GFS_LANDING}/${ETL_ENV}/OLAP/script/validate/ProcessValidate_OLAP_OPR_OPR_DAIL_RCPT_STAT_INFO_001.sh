#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_OPR_OPR_DAIL_RCPT_STAT_INFO_001.sh
# Parameter      : 
# Project        : 
# Area           : OPR
# Summary period : 
# Author         : Chusakulchat R.
# Date Created   : 2020-11-16
##########################################################################################
# Change Log
# Dated      : Changed By          Description
# 2021-03-04 : Watcharin Ko.       Initial Version
##########################################################################################

. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_OPR_OPR_DAIL_RCPT_STAT_INFO_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

CheckFlag="Y"


## Check Source Ready
ProcTable="SCD1_DWR_CCB_CS_CUST
SCD1_DWR_CBS_AR_DIC_PAYMENT_METHOD
SCD1_DWR_CBS_AR_CUST_ABB2COMP
SCD1_DWR_CBS_AR_CUST_EVC_PRINT_SRC
SCD1_DWR_CBS_AR_CUST_EXT_PRINT_SRC
SCD1_DWR_CBS_AR_DIC_TRX_TYPE
SCD1_DWR_CBS_AR_LOG_REQUEST
SCD1_DWR_CBS_AR_DIC_CHANNEL
SCD1_DWR_CBS_BLL_TS_AUTHFIELD
SCD1_DWR_CBS_BLL_T_BME_OPERATOR
SCD1_DWR_CBS_BLL_T_BME_ORGANIZATION
"

ProcTable=`echo "${ProcTable}"|grep -v "^#"`

##########################################################################################
##-- CHECK PROCESS AS OF BUSINESS DATE
##########################################################################################

for Table in ${ProcTable}
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

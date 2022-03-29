#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_FIN_FIN_HOURLY_PRE_REVENUE_BY_SERVICE_001.sh
# Parameter      : 
# Project        : 
# Area           : FIN
# Summary period : 
# Author         : SASIPIN S. 
# Date Created   : 2021-06-21
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_BILL_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_FIN_FIN_HOURLY_PRE_REVENUE_BY_SERVICE_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

CheckFlag="Y"

##-- CHECK ODS TABLE FILE_DATE=BUSINESS_DATE+1
for Table in DWO_CBS_CDR_REC DWO_CBS_CDR_SMS DWO_CBS_CDR_MMS DWO_CBS_CDR_DATA DWO_CBS_CDR_CONTENT
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

##-- CHECK PROCESS AS OF PREVIOUS BUSINESS DATE
for Source_process_name in FIN_PRE_A_CHARGE_DAILY 
ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Source_process_name} ${DATA_DATE}
if [ $? -ne 0 ]
then
  CheckFlag="N"
fi


if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

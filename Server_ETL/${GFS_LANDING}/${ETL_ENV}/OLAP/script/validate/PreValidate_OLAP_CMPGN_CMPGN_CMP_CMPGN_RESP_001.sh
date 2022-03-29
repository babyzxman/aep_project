#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_CMPGN_CMPGN_CMP_CMPGN_RESP_001.sh
# Parameter      : 
# Project        : 
# Area           : Campaign
# Summary period : 
# Author         : Sunisa N.
# Date Created   : 2020-12-01
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_CMPGN_CMPGN_CMP_CMPGN_RESP_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

CheckFlag="Y"
##-- CHECK ODS TABLE FILE_DATE=BUSINESS_DATE
OdsTable="DWO_CMP_SIFT_ENG_HISTORY_CONTACTS
DWO_CMP_SIFT_ENG_HISTORY_RESPONSES
DWO_CMP_SIFT_GENRC_REPORTING_DATA
DWO_CMP_SIFT_OFFER_REPORTING_DATA
DIM_CMP_SIFT_OFFER_MASTER
DWO_USSD_ALL_TRANS"

for Table in ${OdsTable}
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

##-- CHECK PROCESS AS OF PREVIOUS BUSINESS DATE
ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${PROCESS_NAME} ${PREV_DATA_DATE}
if [ $? -ne 0 ]
then
  CheckFlag="N"
fi

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi


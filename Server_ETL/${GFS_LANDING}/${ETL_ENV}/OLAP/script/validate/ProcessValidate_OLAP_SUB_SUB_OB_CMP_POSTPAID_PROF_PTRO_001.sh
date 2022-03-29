#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_SUB_OB_CMP_POSTPAID_PROF_001.sh
# Parameter      : 
# Project        : 
# Area           : Billing
# Summary period : 
# Author         : Naruebej H
# Date Created   : 2021-04-30
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh $(basename $0) <PROCESS_NAME> <DATA_DATE>"
  exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

CheckFlag="Y"

# Remove from list on 20210608
# SUB_DIM_DVC
#DMS_DAIL_SELL_OUT_IMEI

PROCESS_LIST="
BILL_DAIL_UNBILL_USG
SUB_SBSCRPN_LOGIC
SUB_SUBR_CNST_STTS
SCD1_DWR_CCB_CS_CSBI
SCD1_DWR_CCB_CS_SUBR_BLOC
SUB_CMP_SUBR_PROF
USAGE_CMP_SUBR_USG
FIN_CMP_SUBR_REVN
SUB_DIM_SUBR_PROFL
"

##-- CHECK ODS TABLE FILE_DATE=BUSINESS_DATE+1
for Table in ${PROCESS_LIST}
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


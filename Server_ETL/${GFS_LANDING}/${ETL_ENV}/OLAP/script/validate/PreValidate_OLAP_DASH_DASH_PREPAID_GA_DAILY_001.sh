#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_DASH_DASH_PREPAID_GA_DAILY_001.sh
# Parameter      : DATE_DATE
# Project        : Dashboard
# Area           : Dashboard
# Summary period : Daily
# Author         : Sasipin S.
# Date Created   : 2021-08-26 
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_BILL_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_DASH_DASH_PREPAID_GA_DAILY_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2
PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')
CheckFlag="Y"

##-- CHECK Process TABLE FILE_DATE=BUSINESS_DATE
ProcTable="
DMS_CLSTR_DMS_PRTNR_MAPP_CHANNEL
DMS_MAST_DMS_PRTNR_INFO
FIN_CLSTR_DAIL_SUBR_PP_REVN
FIN_DAIL_VAS_REG
PKG_DIM_PROD_HRCY
SCD2_DWR_DEF_CLSTR_MAST_HIST
SUB_CLSTR_DAIL_NET_ADD
SUB_DIM_PKG_SPLMNTRY
SUB_DIM_SIM_SPCL_TYPE
SUB_DIM_SUBR_PROFL
SUB_SBSCRPN_LOGIC
SUB_SNP_SBSCRPN_PRP"
echo "${ProcTable}"|grep .|grep -v ^#|\
while read Table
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


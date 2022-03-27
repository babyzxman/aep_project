#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_SUB_SUB_MNTH_CORP_ANLS_001.sh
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
  echo "usage: ksh ProcessValidate_OLAP_SUB_SUB_MNTH_CORP_ANLS_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for Table in SCD1_DWR_CCB_CS_CUST SCD1_DWR_CCB_CS_SUBR_PCN SUB_CORP_CUST_PROF_SB_HNDST SUB_CORP_CUST_PROF SUB_MAST_CORP_GRP SUB_MAPP_PACK SUB_DIM_PKG_SPLMNTRY SUB_SBSCRPN_LOGIC SUB_MNTH_SNP_SBSCRPN_POP SUB_MNTH_SNP_ACCOUNT_POP BILL_INV_INFO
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
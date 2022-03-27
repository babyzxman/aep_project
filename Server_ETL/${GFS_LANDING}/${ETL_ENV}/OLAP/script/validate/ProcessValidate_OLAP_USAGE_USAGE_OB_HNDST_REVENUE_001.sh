#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_USAGE_USAGE_OB_HNDST_REVENUE_001.sh 
# Parameter      : Business Date [YYYYMMDD]
# Project        : 
# Area           : Usage
# Summary period : Daily 
# Author         : Sunisa N.
# Date Created   : 2021-02-21
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_USAGE_USAGE_OB_HNDST_REVENUE_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

CheckFlag="Y"

##-- CHECK PROCESS AS OF BUSINESS DATE
CheckFlag="Y"
ProcTable="SUB_SNP_SBSCRPN_PRP
SUB_SNP_SBSCRPN_POP
SUB_DIM_SBSCRPN_PRP
SUB_DIM_SBSCRPN_POP
SUB_SNP_ACCOUNT_PRP
SUB_SNP_ACCOUNT_POP
USAGE_DAIL_USG_OUT_POP
USAGE_DAIL_USG_OUT_PRP
SCD1_DWR_CCB_CS_CUST
SCD1_DWR_CCB_CS_PTRW_BRTH
"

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

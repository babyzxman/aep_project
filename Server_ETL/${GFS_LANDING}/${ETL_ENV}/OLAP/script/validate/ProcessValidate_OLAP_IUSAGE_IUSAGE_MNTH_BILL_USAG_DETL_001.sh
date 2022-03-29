#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_IUSAGE_IUSAGE_MNTH_BILL_USAG_DETL_001.sh 
# Parameter      : Business Date [YYYYMMDD]
# Project        : 
# Area           : Usage
# Summary period : Daily 
# Author         : Sunisa N.
# Date Created   : 2021-03-17
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_IUSAGE_IUSAGE_MNTH_BILL_USAG_DETL_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

CheckFlag="Y"

##-- CHECK PROCESS AS OF BUSINESS DATE
CheckFlag="Y"
ProcTable="
IUSAGE_USG_A_USAGE_DAILY
SUSAGE_USG_T_SUB_ACCT_USAGE_DAILY
VC2IM_MAPP_POCKET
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


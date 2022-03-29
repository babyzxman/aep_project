#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_OPR_OPR_BACKUP_AGING_01_001.sh
# Parameter      :
# Project        :
# Area           : Subscription
# Summary period :
# Author         : Ploykwan N.
# Date Created   : 2020-11-04
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

EXEC_NAME="$(basename "$(test -L "$0" && readlink "$0" || echo "$0")")"

if [ $# -ne 2 ]
then
echo "usage: ksh ${EXEC_NAME} <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATE_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

##------------------------##
## Check Source Ready     ##
##------------------------##
CheckFlag="Y"

##------------------------##
## Check Proces SCD1 ,T3  ##
## DATE = DATA_DATE       ##
##------------------------##
ProcTable="
SCD1_DWR_CBS_AR_INVOICE
SCD1_DWR_CBS_AR_CREDIT_BALANCE
CBS_ACCOUNT_DTN
SCD1_DWR_CCB_CS_CUST
SCD1_DWR_CCB_CS_DUAL_MAST
SCD1_DWR_CCB_CS_CORP_MAST
"

echo "${ProcTable}"|grep .|grep -v ^#|\
while read Table
do
  
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  
  if [ $? -ne 0 ]; then CheckFlag="N"; fi
  
done

if [ ${CheckFlag} = "N" ]; then exit 1; fi

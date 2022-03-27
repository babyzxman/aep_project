#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_CMPGN_CMPGN_DAIL_CMPGN_TRNS_001.sh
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
  echo "usage: ksh ProcessValidate_OLAP_CMPGN_CMPGN_DAIL_CMPGN_TRNS_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"
ProcTable="
#BILL_BILL_STMT_HEDR 
SUB_SBSCRPN_LOGIC 
CMPGN_CMP_CMPGN_RESP 
CMPGN_CMP_CMPGN_OFFER 
SCD1_DWR_CCB_CS_SPKD_PCN 
SCD1_DWR_CCB_CS_PKGP_PCN
" 

echo "${ProcTable}"|grep -v ^#|grep .|\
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

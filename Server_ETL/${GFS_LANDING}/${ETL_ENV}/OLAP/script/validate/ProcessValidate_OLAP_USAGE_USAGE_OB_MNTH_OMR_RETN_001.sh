#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_USAGE_USAGE_OB_MNTH_OMR_RETN_001.sh 
# Parameter      : Business Date [YYYYMMDD]
# Project        : 
# Area           : Usage
# Summary period : Monthly
# Author         : Sunisa N.
# Date Created   : 2021-02-21
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_USAGE_USAGE_OB_MNTH_OMR_RETN_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

CheckFlag="Y"

##-- CHECK PROCESS AS OF BUSINESS DATE
CheckFlag="Y"
ProcTable="
SUB_SNP_MNTH_SUBR_PROFL
FIN_FCT_MNTH_REVN
REFILL_FCT_DAIL_RFLL
#IUSAGE_FCT_USG_MNTH_CDR
#IUSAGE_FCT_USG_MNTH_BILLED
#BILL_FCT_MNTH_BILL_SUBR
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

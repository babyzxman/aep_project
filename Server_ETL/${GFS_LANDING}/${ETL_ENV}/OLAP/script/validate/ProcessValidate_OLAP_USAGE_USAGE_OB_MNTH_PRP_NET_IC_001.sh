#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_USAGE_USAGE_OB_MNTH_PRP_NET_IC_001.sh 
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
  echo "usage: ksh ProcessValidate_OLAP_USAGE_USAGE_OB_MNTH_PRP_NET_IC_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

CheckFlag="Y"

##-- CHECK PROCESS AS OF BUSINESS DATE
CheckFlag="Y"
ProcTable="
IUSAGE_DAIL_USG_OUT_PRP
IUSAGE_DAIL_USG_INCM
SUB_MNTH_SNP_SBSCRPN_PRP
SUB_SNP_SBSCRPN_PRP
SUB_MAPP_PACK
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

#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_USAGE_USAGE_DIM_SUBR_ARC_001.sh 
# Parameter      : Business Date [YYYYMMDD]
# Project        : 
# Area           : Usage
# Summary period : Daily 
# Author         : Sunisa N.
# Date Created   : 2021-03-10
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_USAGE_USAGE_DIM_SUBR_ARC_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

CheckFlag="Y"

##-- CHECK PROCESS AS OF BUSINESS DATE
CheckFlag="Y"
ProcTable="
SUB_DAIL_NET_ADD_SUBR
SUB_SBSCRPN_LOGIC
SCD2_DWR_MSISDN_SIM_SPECIAL_TYPE_HIST
FIN_FADD_FCT_DAIL_REVN_DETL
FIN_FMAI_FCT_DAIL_REVN_DETL
FIN_FOTH_FCT_DAIL_REVN_DETL
FIN_CHRG_FCT_DAIL_REVN_DETL
IUSAGE_FCT_USG_DAIL
REFILL_FCT_DAIL_RFLL
#DEF_RFLL_TYPE
DMS_MAST_DMS_PRTNR_INFO
DMS_MAST_DMS_PRTNR_HRCY
USAGE_SNP_DAIL_SUBR_LOCN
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

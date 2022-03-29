#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_FIN_FIN_CLSTR_PREDFN_SUMM_PP_001.sh 
# Parameter      : Business Date [YYYYMMDD]
# Project        : 
# Area           : FIN
# Summary period : Daily
# Author         : Sasipin S.
# Date Created   : 2021-05-26
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_FIN_FIN_CLSTR_PREDFN_SUMM_PP_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

CheckFlag="Y"

##-- CHECK PROCESS AS OF BUSINESS DATE
CheckFlag="Y"
ProcTable="
DWR_DIM_USG_SVC_TYPE
ERFL_CLSTR_DAIL_PP_HOL
FIN_CLSTR_DAIL_SALE_PROSERM
IUSAGE_FCT_USG_DAIL
REFILL_CLSTR_DAIL_PP_CSHCARD
REFILL_CLSTR_DAIL_PP_OTH
SCD2_DWR_DEF_CLSTR_MAST_HIST
SUB_CLSTR_DAIL_NET_ADD
SUB_SNP_DAIL_SUBR_PROFL
USAGE_DAIL_DOM_ROAMG
USAGE_SNP_DAIL_SLNT
USAGE_SNP_DAIL_SUBR_LOCN
SUB_SNP_DAIL_SUBR_PROFL_UPD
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

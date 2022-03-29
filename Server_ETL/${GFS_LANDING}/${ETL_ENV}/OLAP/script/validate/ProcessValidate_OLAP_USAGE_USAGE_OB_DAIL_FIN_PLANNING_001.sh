#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_USAGE_USAGE_OB_DAIL_FIN_PLANNING_001.sh 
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
  echo "usage: ksh ProcessValidate_OLAP_USAGE_USAGE_OB_DAIL_FIN_PLANNING_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

CheckFlag="Y"

##-- CHECK PROCESS AS OF BUSINESS DATE
CheckFlag="Y"
ProcTable="SCD2_DWR_DEF_CLSTR_PACK_FEE_HIST
SUB_CLSTR_DAIL_NET_ADD
SUB_CLSTR_DAIL_PACK_FEE
SUB_CVM_PP_ALL_DAIL
SUB_CVM_PP_GA_DAIL 
REFILL_CVM_PP_RFLL_DAIL
FIN_DAIL_REVN_PO
FIN_FADD_FCT_DAIL_REVN_DETL
FIN_FMAI_FCT_DAIL_REVN_DETL
FIN_FOTH_FCT_DAIL_REVN_DETL
FIN_CHRG_FCT_DAIL_REVN_DETL
PKG_DIM_PROD_HRCY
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

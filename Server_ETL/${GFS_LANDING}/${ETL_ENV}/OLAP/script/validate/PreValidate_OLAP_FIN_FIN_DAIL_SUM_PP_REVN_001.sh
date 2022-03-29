#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_FIN_FIN_DAIL_SUM_PP_REVN_001.sh
# Parameter      : 
# Project        : 
# Area           : Finanace
# Summary period : 
# Author         : Puvadee I.
# Date Created   : 2020-12-23
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_FIN_FIN_DAIL_SUM_PP_REVN_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

ProcTable="
SCD2_DWR_DEF_CLSTR_MAST_HIST
SUB_CLSTR_DAIL_NET_ADD
DMS_CLSTR_DMS_PRTNR_MAPP_CHANNEL
DWL_PRIMARY_MSISDN_LKP
#SCD1_DWR_CCB_RD_TELP
SCD2_DWR_MSISDN_SIM_SPECIAL_TYPE_HIST
SUB_DIM_SIM_SPCL_TYPE
FIN_FCT_DAIL_TOPPING
FIN_CLSTR_DAIL_SUBR_PP_REVN
SUB_DIM_SUBR_PROFL
SUB_DIM_SUBR_GA_TYPE
ERFL_CLSTR_DAIL_PP_HOL
REFILL_CLSTR_DAIL_PP_CSHCARD
REFILL_CLSTR_DAIL_PP_OTH
ERFL_MAST_RTR_PROF
ERFL_MAST_DTR_PROF
SCD1_DWR_DEF_MAPP_HOL_CHNL
DMS_CLSTR_DMS_PRTNR_MAPP_CHANNEL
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

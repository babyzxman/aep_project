#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_FIN_FIN_OB_CLSTR_RPRT_AUTO_DET_001.sh
# Parameter      : 
# Project        : 
# Area           : Finanace
# Summary period : 
# Author         : Puvadee I.
# Date Created   : 2021-03-16
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_FIN_FIN_OB_CLSTR_RPRT_AUTO_DET_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATE_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')
## Check Source Ready
CheckFlag="Y"
SrcTable="
DIM_DEF_CLSTR_MAST

"
echo "${SrcTable}"|grep .|grep -v ^#|\
while read Table
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

ProcTable="
SUB_CLSTR_DAIL_NET_ADD
DMS_CLSTR_DMS_PRTNR_MAPP_CHANNEL
SUB_CLSTR_DAIL_PACK_FEE
SCD2_DWR_DEF_CLSTR_PACK_FEE_HIST
ERFL_MAST_RTR_PROF
ERFL_MAST_DTR_PROF
SCD1_DWR_DEF_MAPP_HOL_CHNL
REFILL_CLSTR_DAIL_PP_CSHCARD
REFILL_CLSTR_DAIL_PP_OTH
ERFL_CLSTR_DAIL_PP_HOL
FIN_CLSTR_DAIL_KEY_KPI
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


# ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_DATA_DATE}
# if [ $? -ne 0 ]
# then
#   CheckFlag="N"
# fi


if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

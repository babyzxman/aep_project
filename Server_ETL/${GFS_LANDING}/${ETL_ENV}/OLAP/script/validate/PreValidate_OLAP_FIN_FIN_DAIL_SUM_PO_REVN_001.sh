#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_FIN_FIN_DAIL_SUM_PO_REVN_001.sh
# Parameter      : 
# Project        : 
# Area           : Finanace
# Summary period : 
# Author         : Puvadee I.
# Date Created   : 2021-02-24
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_FIN_FIN_DAIL_SUM_PO_REVN_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATE_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')
## Check Source Ready
CheckFlag="Y"
# SrcTable="
# ...
# "
# echo "${SrcTable}"|grep .|grep -v ^#|\
# while read Table
# do
#   ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
#   if [ $? -ne 0 ]
#   then
#     CheckFlag="N"
#   fi
# done

ProcTable="
SCD2_DWR_DEF_CLSTR_MAST_HIST
SUB_CLSTR_DAIL_NET_ADD
DMS_CLSTR_DMS_PRTNR_MAPP_CHANNEL
SUB_DIM_SUBR_PROFL
SUB_DIM_SIM_SPCL_TYPE
SUB_DIM_SUBR_GA_TYPE
FIN_FCT_DAIL_TOPPING
FIN_DAIL_POP_SUBR_REVN_CLT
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

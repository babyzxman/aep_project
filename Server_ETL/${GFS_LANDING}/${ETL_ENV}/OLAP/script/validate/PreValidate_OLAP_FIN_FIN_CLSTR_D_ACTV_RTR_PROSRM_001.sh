#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_FIN_FIN_CLSTR_D_ACTV_RTR_PROSRM_001.sh
# Parameter      : 
# Project        : 
# Area           : Finanace
# Summary period : 
# Author         : Puvadee I.
# Date Created   : 2021-04-02
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_FIN_FIN_CLSTR_D_ACTV_RTR_PROSRM_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"
# SrcTable="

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

#USAGE_OB_USSD_SELL_D
#DMS_ODS_DEF_CLSTR_MAST_POPP
ProcTable="
ERFL_MAST_RTR_USER_PROF
ERFL_MAST_RTR_PROF
DMS_MAST_DMS_PRTNR_INFO
ERFL_MAST_DTR_PROF
DMS_MAST_DMS_PRTNR_HRCY
DMS_MAST_DMS_PRTNR_ADDR
SCD1_DWR_DMS_PARTNER_PROFILE
SCD1_DWR_DMS_PARTNER_SALES_MAPPING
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

#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_FIN_FIN_POS_3BB_A_CHARGE_DAILY_EXTRNL_001.sh
# Parameter      : 
# Project        : 
# Area           : Finanace
# Summary period : 
# Author         : Kosin Y
# Date Created   : 2021-09-03
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_FIN_FIN_POS_3BB_A_CHARGE_DAILY_EXTRNL_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"
SrcTable="
DIM_DEF_CBS_LOGID
DIM_CCB_SC_USER_CHNL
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
IFIN_POS_A_CHARGE_DAILY
SCD1_DWR_CCB_CS_PKPL_PCN
SCD1_DWR_CCB_CS_DUAL_MAST
SCD1_DWR_CCB_CS_SPKD_PCN
SCD1_DWR_CCB_SC_USER
DWL_PRIMARY_MSISDN_LKP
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

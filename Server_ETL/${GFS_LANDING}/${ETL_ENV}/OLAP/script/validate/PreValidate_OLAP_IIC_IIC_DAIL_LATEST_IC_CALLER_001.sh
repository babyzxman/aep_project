#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_SCD2_SCD2_DWR_DEF_MAPP_CALL_ITEM_HIST_001.sh
# Parameter      : 
# Project        : 
# Area           : SCD2
# Summary period : 
# Author         : Puvadee I. 
# Date Created   : 2020-11-18
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_SCD2_SCD2_DWR_DEF_MAPP_CALL_ITEM_HIST_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
PREV_DATA_2DATE=$(date -d "${DATA_DATE} - 2 day" +'%Y%m%d')
NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

CheckFlag="Y"

##-- CHECK ODS TABLE FILE_DATE=BUSINESS_DATE+1
#for Table in DWB_IC_TRNSCTN
#do
#  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
#  if [ $? -ne 0 ]
#  then
#    CheckFlag="N"
#  fi
#done

##-- CHECK PROCESS AS OF PREVIOUS BUSINESS DATE
ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} IIC_IC_USAGE_DAILY ${PREV_DATA_2DATE}
if [ $? -ne 0 ]
then
  CheckFlag="N"
fi

ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} iic_dail_latest_ic_caller ${PREV_DATA_DATE}
if [ $? -ne 0 ]
then
  CheckFlag="N"
fi

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi



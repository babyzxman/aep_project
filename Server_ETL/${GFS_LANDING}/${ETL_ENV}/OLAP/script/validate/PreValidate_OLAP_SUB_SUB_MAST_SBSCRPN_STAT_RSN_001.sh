#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_SUB_SUB_MAST_SBSCRPN_STAT_RSN_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : Nattawut K.
# Date Created   : 2020-11-26
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_SUB_SUB_MAST_SBSCRPN_STAT_RSN_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

CheckFlag="Y"
##-- CHECK ODS TABLE FILE_DATE=BUSINESS_DATE
for Table in DIM_CCB_CS_SNRS_PCN DIM_CCB_CS_SNRT DIM_CCB_CS_SWON_ANLS DIM_CCB_CS_SFRS_PCN DIM_CCB_CS_SFRT DIM_CCB_CS_SWOF_ANLS DIM_CCB_CS_SPRS_PCN DIM_CCB_CS_RQCD DIM_CCB_CS_RCRS 
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi


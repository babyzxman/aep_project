#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_SUB_SUB_CORP_D_MAST_CORP_GROUP_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : Kanokwan R.
# Date Created   : 2020-10-12
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_SUB_SUB_CORP_D_MAST_CORP_GROUP_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

CheckFlag="Y"
##-- CHECK ODS TABLE FILE_DATE=BUSINESS_DATE
for Table in DIM_CCB_CS_GRUP_PACK DWO_CCB_CS_CORP_MAST DIM_DEF_MASTER_GROUP_NAME DIM_CCB_CS_SUB_BUSS DIM_CCB_CS_CORP_BNTP DIM_CCB_CS_CORP_CSTP DIM_CCB_CS_CORP_SLMN DIM_CCB_CS_CORP_TEAM DIM_CCB_CS_CORP_SGMT DIM_CCB_CS_CORP_CCSV DIM_CCB_CS_CORP_CATG DWO_CCB_CS_SBCT_DETL DIM_CCB_CS_CORP_SBCT      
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


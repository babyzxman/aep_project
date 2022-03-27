#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_DMS_DMS_CLSTR_D_ACTV_RTR_DMS_001.sh
# Parameter      : 
# Project        : 
# Area           : Sale
# Summary period : 
# Author         : Kanokwan R.
# Date Created   : 2021-05-28
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_DMS_DMS_CLSTR_D_ACTV_RTR_DMS_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

for Table in MAP_SSV_DIRECTSALE MAP_PARTNER_LOCN DMS_PRODUCT_MASTER DCVRY_PRODUCT_SKU DMS_PRODCT_GROP
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

##-- CHECK PROCESS AS OF PREVIOUS BUSINESS DATE
##ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${PROCESS_NAME} ${PREV_DATA_DATE}
##if [ $? -ne 0 ]
##then
##  CheckFlag="N"
##fi


if [ ${CheckFlag} = "N" ]
then
  exit 1
fi
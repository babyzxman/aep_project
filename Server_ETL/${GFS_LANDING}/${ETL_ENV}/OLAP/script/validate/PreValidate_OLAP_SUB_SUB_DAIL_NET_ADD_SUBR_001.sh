#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_SUB_SUB_DAIL_NET_ADD_SUBR_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : Sunisa N.
# Date Created   : 2021-01-14
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_SUB_SUB_DAIL_NET_ADD_SUBR_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

CheckFlag="Y"
OdsTable="DWO_CCB_CS_SUBR_PCN
DIM_CCB_CS_SNRS_PCN
DIM_CCB_CS_SNRT
DIM_CCB_CS_SWON_ANLS
DIM_CCB_CS_SFRS_PCN
DIM_CCB_CS_SFRT
DIM_CCB_CS_SWOF_ANLS
DIM_CCB_CS_PKPL_PCN
DWO_CCB_CS_CORP_MAST
DIM_CCB_RD_DEAL_DETL
DIM_CCB_RD_DEAL
DIM_CCB_PY_LOCN
DIM_DEF_CLSTR_MAST
DIM_DEF_MAP_PARTNER_LOCN
DIM_DEF_MAP_SSV_DIRECTSALE
DIM_DEF_MASTER_SERVICE_TYPE
DIM_DEF_MAP_PARTNER_LOCN
DIM_DEF_MASTER_SALES_HIERARCHY"

##-- CHECK ODS TABLE FILE_DATE=BUSINESS_DATE
for Table in ${OdsTable}
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

##-- CHECK PROCESS AS OF PREVIOUS BUSINESS DATE
ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${PROCESS_NAME} ${PREV_DATA_DATE}
if [ $? -ne 0 ]
then
  CheckFlag="N"
fi

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_PKG_PKG_DIM_PROD_DIY_HRCY_001.sh
# Parameter      : 
# Project        : 
# Area           : Package
# Summary period : 
# Author         : Sunisa N.
# Date Created   : 2021-05-13
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_PKG_PKG_DIM_PROD_DIY_HRCY_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

CheckFlag="Y"
##-- CHECK ODS TABLE FILE_DATE=BUSINESS_DATE
OdsTable="DIM_CCB_CS_PKPL_PCN
DIM_CCB_CS_PACK_PDTP
DIM_CCB_CS_PSDT_PCN
DIM_CCB_CS_SRVC_PCN
DIM_DEF_CBS_ACCOUNTTYPE_RANGE
DIM_DEF_MAST_PREPAID0BAHT_PKG
DIM_CCB_CS_SNRO_DIY"

for Table in ${OdsTable}
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

##-- CHECK ODS TABLE FILE_DATE=BUSINESS_DATE+1
OdsTable="DIM_CBS_TS_PRODUCTOFFER
DIM_CBS_TS_PODETAIL
DIM_CBS_TS_PRODUCTSPEC
DIM_CBS_CBE_POLICY
DIM_CBS_PDM_IARTAB
DIM_CBS_PDM_LK_ICP_IR
DIM_CBS_POLICYATTR
DIM_CBS_PRODUCTEXTATTR
DIM_CBS_TS_POEXTATTR
DIM_CBS_REBATEFEESET
DIM_CBS_BILLINGCYCLETPE
DIM_CBS_OCS_ONEOFFFEETREE
DIM_CBS_TS_PRODPRICEPLAN
DIM_CBS_TS_TIERRENTLIST
DIM_CBS_ACCOUNT_TYPE"

for Table in ${OdsTable}
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${NEXT_DATA_DATE}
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


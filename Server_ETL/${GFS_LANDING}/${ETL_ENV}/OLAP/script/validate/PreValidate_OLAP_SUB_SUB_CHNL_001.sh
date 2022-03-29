#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_SUB_SUB_CHNL_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : Sunisa N.
# Date Created   : 2021-02-12
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_SUB_SUB_CHNL_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

CheckFlag="Y"
OdsTable="DIM_CCB_CS_BLSC
DIM_CCB_CS_COMU_CHNL
DIM_CBS_AR_DIC_CHANNEL 
DIM_DMS_CHANNEL_SUBTYPE
DIM_CBS_CODE_DICT   
DIM_BANKGW_CBS_BANK_CODE  
DIM_DEF_CBS_LOGID
DIM_BANKGW_PMNT_CHNL
DWO_ER_RECTIFY
DWO_ER_TRANSACTION  
DIM_ER_PMNT_CHNL
DIM_CMT_OFFERATTRIBUTE 
DIM_CMT_ATTRIBUTEDEF  
DIM_CMT_CAMPAIGNTREATMENT       
DIM_CCB_SC_USER_CHNL"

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
#ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${PROCESS_NAME} ${PREV_DATA_DATE}
#if [ $? -ne 0 ]
#then
#  CheckFlag="N"
#fi

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

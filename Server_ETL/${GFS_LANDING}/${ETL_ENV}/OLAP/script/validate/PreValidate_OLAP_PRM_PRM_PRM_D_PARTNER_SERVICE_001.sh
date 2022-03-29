#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_PRM_PRM_PRM_D_PARTNER_SERVICE_001.sh
# Parameter      : 
# Project        : 
# Area           : PRM
# Summary period : 
# Author         : Aman.M
# Date Created   : 2020-11-02
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_PRM_PRM_PRM_D_PARTNER_SERVICE_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

##########################################################################################
# Check Source T1-ODS.
##########################################################################################
for Table in DIM_PRM_SERVICELV_CONTENT DIM_PRM_POSTPAID_SERVICELV_CONTENT DIM_CBS_OCS_CONTTARIFF DIM_PRM_POSTPAID_SERVICELV_SPECIALNUMBER DIM_PRM_SERVICELV_SPECIALNUMBER DWR_CCB_CS_PKPL_PCN
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

##########################################################################################
# Check Source T2-SCD or T2-Wipro.
##########################################################################################
#for Table in DIM_PRM_SERVICELV_CONTENT DIM_PRM_POSTPAID_SERVICELV_CONTENT DIM_CBS_OCS_CONTTARIFF DIM_PRM_SERVICELV_RENTAL DIM_PRM_POSTPAID_SERVICELV_RENTAL DIM_PRM_POSTPAID_SERVICELV_SPECIALNUMBER DIM_PRM_SERVICELV_SPECIALNUMBER DWR_CCB_CS_PKPL_PCN
#do
#  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
#  if [ $? -ne 0 ]
#  then
#    CheckFlag="N"
#  fi
#done

##########################################################################################
# Check Previous date run completed.
##########################################################################################
for Table in PRM_PRM_D_PARTNER_SERVICE
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

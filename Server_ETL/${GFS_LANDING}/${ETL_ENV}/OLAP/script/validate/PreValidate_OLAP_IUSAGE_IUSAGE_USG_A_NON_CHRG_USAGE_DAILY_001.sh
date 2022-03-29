#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_IUSAGE_IUSAGE_USG_A_NON_CHRG_USAGE_DAILY_001.sh
# Parameter      :
# Project        :
# Area           : IUsage
# Summary period :
# Author         : Thanyalak S.
# Date Created   : 2020-12-12
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_IUSAGE_IUSAGE_USG_A_NON_CHRG_USAGE_DAILY_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

##########################################################################################
# CHECK SOURCE T1-ODS.
##########################################################################################
#for Table in
#do
#  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
#  if [ $? -ne 0 ]
#  then
#    CheckFlag="N"
#  fi
#done

#if [ "${CheckFlag}" == "N" ]
#then
#  exit 1
#fi
##########################################################################################
# CHECK SOURCE T2-SCD OR T2-WIPRO.
##########################################################################################
for Table in VC2IM_DWR_DIM_USG_SVC_TYPE DWR_DIM_USG_SVC_TYPE DWB_NTWRK_RW_WRLSS_DTA_USG DWB_NTWRK_RW_WRLSS_VCE_USG DWL_PRIMARY_MSISDN_LKP DWB_NTWRK_RW_WRLSS_SMS_USG
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ "${CheckFlag}" == "N" ]
then
  exit 1
fi

##########################################################################################
# CHECK PREVIOUS DATE RUN COMPLETED.
##########################################################################################
for Table in IUSAGE_USG_A_NON_CHRG_USAGE_DAILY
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

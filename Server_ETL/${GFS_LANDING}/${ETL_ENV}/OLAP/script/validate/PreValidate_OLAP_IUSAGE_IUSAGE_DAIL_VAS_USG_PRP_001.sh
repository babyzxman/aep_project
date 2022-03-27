#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_IUSAGE_IUSAGE_DAIL_VAS_USG_PRP_001.sh 
# Parameter      : 
# Project        : AEP 
# Area           : IUSAGE
# Summary period : 
# Author         : Gun T. 
# Date Created   : 2020-12-22
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_IUSAGE_IUSAGE_DAIL_VAS_USG_PRP_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

##########################################################################################
# Check Source T1-ODS.
##########################################################################################
#for Table in USG_A_USAGE_DAILY USG_T_SUB_ACCT_USAGE_DAILY DIM_CALL_TYPE NTWK_ACTY_DIRCTN DIM_CO_TYPE SBSCRPN_LOGIC DIM_CBS_TB_COUNTRYDEF
#do
#  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
#  if [ $? -ne 0 ]
#  then
#    CheckFlag="N"
#  fi
#done

##########################################################################################
# Check Source T2-SCD or T2-Wipro.
##########################################################################################
for Table in IUSAGE_USG_A_USAGE_DAILY VC2IM_DIM_CO_TYPE VC2IM_DIM_CALL_TYPE VC2IM_FINANCE_A_RETURN_POCKET_DAILY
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
# Check Previous date run completed.
##########################################################################################
for Table in 
#IUSAGE_DAIL_VAS_USG_PRP 
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_DATA_DATE}
if [ $? -ne 0 ]
then
    CheckFlag="N"
  fi
done

if [ "${CheckFlag}" == "N" ]
then
  exit 1
fi

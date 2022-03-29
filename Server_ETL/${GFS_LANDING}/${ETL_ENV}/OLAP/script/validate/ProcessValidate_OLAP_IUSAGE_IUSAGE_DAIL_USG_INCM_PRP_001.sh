#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_IUSAGE_IUSAGE_DAIL_USG_INCM_PRP_001.sh
# Parameter      : 
# Project        : 
# Area           : Usage
# Summary period : 
# Author         : Ugrite H.
# Date Created   : 2020-11-11
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_IUSAGE_IUSAGE_DAIL_USG_INCM_PRP_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

CheckFlag="Y"

##-- CHECK PROCESS AS OF BUSINESS DATE
for CheckProcess in IUSAGE_USG_A_USAGE_DAILY SUSAGE_USG_T_SUB_ACCT_USAGE_DAILY IIC_IC_USAGE_DAILY DWL_PRIMARY_MSISDN_LKP SCD1_DWR_CCB_CS_SPKD_PCN SUB_ACCT DWB_NTWRK_IC DWR_DIM_USG_SVC_TYPE
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${CheckProcess} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

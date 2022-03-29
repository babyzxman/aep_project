##!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_MINING_MINING_ADS_PP_USG_CNTRY_MNTH_001.sh
# Parameter      :
# Project        :
# Area           : MINING
# Summary period :
# Author         :
# Date Created   : 2021-02-25
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_MINING_MINING_ADS_PP_USG_CNTRY_MNTH_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

#########################################################################################
# CHECK PREVIOUS DATE RUN COMPLETED.
##########################################################################################
#for Table in MINING_ADS_PP_USG_CNTRY_MNTH
#do
# ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_DATA_DATE}
#if [ $? -ne 0 ]
#   then
#     CheckFlag="N"
# fi
#done
if [ ${CheckFlag} = "N" ]
 then
   exit 1
 fi



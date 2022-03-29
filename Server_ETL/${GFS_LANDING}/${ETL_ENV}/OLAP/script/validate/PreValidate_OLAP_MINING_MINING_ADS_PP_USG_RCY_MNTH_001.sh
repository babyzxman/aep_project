#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_MINING_MINING_ADS_PP_USG_RCY_MNTH_001.sh
# Parameter      :
# Project        :
# Area           : Dunning
# Summary period :
# Author         :
# Date Created   : 2021-02-18
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_MINING_MINING_ADS_PP_USG_RCY_MNTH_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

##########################################################################################
# CHECK SOURCE T1-ODS.
##########################################################################################
#THIS PROCESS HAVE NO CHECK# validate_ods_list="
#THIS PROCESS HAVE NO CHECK# DWO_CBS_DC_TASK_ORDER
#THIS PROCESS HAVE NO CHECK# DIM_CBS_DC_ACTION
#THIS PROCESS HAVE NO CHECK# DWO_CBS_DC_TASK_ORDER_ATTR
#THIS PROCESS HAVE NO CHECK# DIM_CBS_DC_OUTSOURCE_COLLECT_AGENCY
#THIS PROCESS HAVE NO CHECK# "
#THIS PROCESS HAVE NO CHECK# for Table in ${validate_ods_list}
#THIS PROCESS HAVE NO CHECK# do
#THIS PROCESS HAVE NO CHECK#   ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
#THIS PROCESS HAVE NO CHECK#     if [ $? -ne 0 ]
#THIS PROCESS HAVE NO CHECK#     then
#THIS PROCESS HAVE NO CHECK#      CheckFlag="N"
#THIS PROCESS HAVE NO CHECK#    fi
#THIS PROCESS HAVE NO CHECK#  done
#THIS PROCESS HAVE NO CHECK# 
#THIS PROCESS HAVE NO CHECK# if [ "${CheckFlag}" == "N" ]
#THIS PROCESS HAVE NO CHECK#  then
#THIS PROCESS HAVE NO CHECK#    exit 1
#THIS PROCESS HAVE NO CHECK# fi

##########################################################################################
# CHECK SOURCE T2-SCD OR T2-WIPRO OR SEMANTIC.
# ksh /gfs_landing1/dtac/OLAP/engine/Ebiz_OLAP_CheckJobs_Status.ksh DUNNING_DAIL_INV_COLLCT 20210217 BILL_A_BILL_CHARGE 20210217
##########################################################################################
validate_process_list="
MINING_BS_USG_RCY_MNTH
MINING_BS_CUST_MNTH
"
for process_name in ${validate_process_list}
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${process_name} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done
if [ "${CheckFlag}" == "N" ]
then
  exit 1
fi
#########################################################################################
# CHECK PREVIOUS DATE RUN COMPLETED.
##########################################################################################
#THIS PROCESS HAVE NO CHECK# for Table in USAGE_DAIL_RCUR_FAIL
#THIS PROCESS HAVE NO CHECK# do
#THIS PROCESS HAVE NO CHECK#   ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_DATA_DATE}
#THIS PROCESS HAVE NO CHECK# if [ $? -ne 0 ]
#THIS PROCESS HAVE NO CHECK# then
#THIS PROCESS HAVE NO CHECK#     CheckFlag="N"
#THIS PROCESS HAVE NO CHECK#   fi
#THIS PROCESS HAVE NO CHECK# done
#THIS PROCESS HAVE NO CHECK#
#THIS PROCESS HAVE NO CHECK# if [ ${CheckFlag} = "N" ]
#THIS PROCESS HAVE NO CHECK# then
#THIS PROCESS HAVE NO CHECK#   exit 1
#THIS PROCESS HAVE NO CHECK# fi



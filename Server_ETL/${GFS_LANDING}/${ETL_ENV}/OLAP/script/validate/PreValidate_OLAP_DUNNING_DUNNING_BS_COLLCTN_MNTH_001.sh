#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_DUNNING_DUNNING_BS_COLLCTN_MNTH_001.sh
# Parameter      :
# Project        :
# Area           : Usage
# Summary period :
# Author         : Khachornpop W.
# Date Created   : 2021-02-10
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_DUNNING_DUNNING_BS_COLLCTN_MNTH_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

##########################################################################################
# CHECK SOURCE T1-ODS.
##########################################################################################
#THIS PROCESS HAVE NO CHECK# for Table in CDR_F_MON_DTN
#THIS PROCESS HAVE NO CHECK# do
#THIS PROCESS HAVE NO CHECK#   ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
#THIS PROCESS HAVE NO CHECK#   if [ $? -ne 0 ]
#THIS PROCESS HAVE NO CHECK#   then
#THIS PROCESS HAVE NO CHECK#     CheckFlag="N"
#THIS PROCESS HAVE NO CHECK#   fi
#THIS PROCESS HAVE NO CHECK# done
#THIS PROCESS HAVE NO CHECK# 
#THIS PROCESS HAVE NO CHECK# if [ "${CheckFlag}" == "N" ]
#THIS PROCESS HAVE NO CHECK# then
#THIS PROCESS HAVE NO CHECK#   exit 1
#THIS PROCESS HAVE NO CHECK# fi

##########################################################################################
# CHECK SOURCE T2-SCD OR T2-WIPRO OR SEMANTIC.
##########################################################################################
validate_process_list="
SCD1_DWR_CBS_DC_TASK_ORDER
DWR_CBS_ACCOUNT
SUB_SBSCRPN_LOGIC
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

#WAIT UNTIL BS_CUST_MNTH GO LIVE ON AEP # for process_name in BS_CUST_MNTH
#WAIT UNTIL BS_CUST_MNTH GO LIVE ON AEP # do
#WAIT UNTIL BS_CUST_MNTH GO LIVE ON AEP #   ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${process_name} ${DATA_DATE}
#WAIT UNTIL BS_CUST_MNTH GO LIVE ON AEP #   if [ $? -ne 0 ]
#WAIT UNTIL BS_CUST_MNTH GO LIVE ON AEP #   then
#WAIT UNTIL BS_CUST_MNTH GO LIVE ON AEP #     CheckFlag="N"
#WAIT UNTIL BS_CUST_MNTH GO LIVE ON AEP #   fi
#WAIT UNTIL BS_CUST_MNTH GO LIVE ON AEP # done
#WAIT UNTIL BS_CUST_MNTH GO LIVE ON AEP # 
#WAIT UNTIL BS_CUST_MNTH GO LIVE ON AEP # if [ "${CheckFlag}" == "N" ]
#WAIT UNTIL BS_CUST_MNTH GO LIVE ON AEP # then
#WAIT UNTIL BS_CUST_MNTH GO LIVE ON AEP #   exit 1
#WAIT UNTIL BS_CUST_MNTH GO LIVE ON AEP # fi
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


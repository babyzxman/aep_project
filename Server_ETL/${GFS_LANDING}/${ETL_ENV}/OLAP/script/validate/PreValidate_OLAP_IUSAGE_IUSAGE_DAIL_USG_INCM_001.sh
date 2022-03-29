#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_IUSAGE_IUSAGE_DAIL_USG_INCM_001.sh
# Parameter      : 
# Project        : 
# Area           : Usage
# Summary period : 
# Author         : Aman M.
# Date Created   : 2021-03-10
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
 
if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_IUSAGE_IUSAGE_DAIL_USG_INCM_001.sh <PROCESS_NAME> <DATA_DATE>"
fi
 
PROCESS_NAME=$1
DATA_DATE=$2
 
PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
 
## Check Source Ready
CheckFlag="Y"
 
##########################################################################################
# CHECK SOURCE T1-ODS.
##########################################################################################
#for Table in ODS_Table
#do
#  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
#  if [ $? -ne 0 ]
#  then
#    CheckFlag="N"
#  fi
#done
#
#if [ "${CheckFlag}" == "N" ]
#then
#  exit 1
#fi

##########################################################################################
# CHECK SOURCE T2-SCD OR T2-WIPRO.
##########################################################################################
for Table in VC2IM_DIM_CALL_TYPE VC2IM_DIM_CO_TYPE IIC_IC_USAGE_DAILY IUSAGE_USG_A_USAGE_DAILY SUSAGE_USG_T_SUB_ACCT_USAGE_DAILY VC2IM_OFFER DWL_PRIMARY_MSISDN_LKP VC2IM_DWR_CCB_CS_SPKD_PCN VC2IM_NTWK VC2IM_DWR_CCB_CS_SUBR_PCN  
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
for Table in IUSAGE_DAIL_USG_INCM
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

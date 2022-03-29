#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_USAGE_USAGE_CLSTR_DAIL_LOCN_SUMM_001.sh
# Parameter      :
# Project        : DTAC - AEP
# Area           : Usage
# Summary period : DAILY
# Author         : Chutima K.
# Date Created   : 2021-03-18
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_USAGE_USAGE_CLSTR_DAIL_LOCN_SUMM_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

##########################################################################################
# CHECK SOURCE T1-ODS.
##########################################################################################
#for Table in Process_name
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
for Table in IUSAGE_CLSTR_DAIL_USG USAGE_SNP_DAIL_SUBR_LOCN SUB_SNP_DAIL_SUBR_PROFL SUB_SNP_DAIL_SUBR_PROFL_UPD SUB_MAST_SBSCRPN_STAT_RSN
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
for Table in USAGE_CLSTR_DAIL_LOCN_SUMM USAGE_SNP_DAIL_SUBR_LOCN SUB_SNP_DAIL_SUBR_PROFL SUB_SNP_DAIL_SUBR_PROFL_UPD IUSAGE_CLSTR_DAIL_USG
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

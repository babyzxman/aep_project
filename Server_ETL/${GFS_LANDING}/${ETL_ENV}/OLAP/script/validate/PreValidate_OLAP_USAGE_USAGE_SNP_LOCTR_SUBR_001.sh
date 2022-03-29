#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_USAGE_USAGE_SNP_LOCTR_SUBR_001.sh
# Parameter      : 
# Project        : 
# Area           : IUSAGE
# Summary period : 
# Author         : Aman.M
# Date Created   : 2020-12-22
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_USAGE_USAGE_SNP_LOCTR_SUBR_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

##########################################################################################
# Check Source T1-ODS.
##########################################################################################
#for Table in 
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
SQL_STATE="select to_char(GREG_DT_DT - 1,'YYYYMMDD') as GREG_DT_DT from DTPVTA.GEOG_CLDR
where upper(DAY_OF_WK_NM) = 'SUNDAY'
and GREG_DT_DT < current_date() 
order by GREG_DT_DT desc
limit 1;"

DATA_DATE1=`vsql -qtc "${SQL_STATE}"`
echo "DATA_DATE1: $DATA_DATE1"

for Table in IUSAGE_BS_USG_CSITE_WEEK_USAGE USAGE_BS_USG_CSITE_WEEK
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE1}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

##########################################################################################
# Check Previous date run completed.
##########################################################################################
PREV_WEEK_DATE=$(date -d "${DATA_DATE1} - 7 day" +'%Y%m%d')
echo "PREV_WEEK_DATE: $PREV_WEEK_DATE"

for Table in USAGE_SNP_LOCTR_SUBR
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_WEEK_DATE}
if [ $? -ne 0 ]
then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

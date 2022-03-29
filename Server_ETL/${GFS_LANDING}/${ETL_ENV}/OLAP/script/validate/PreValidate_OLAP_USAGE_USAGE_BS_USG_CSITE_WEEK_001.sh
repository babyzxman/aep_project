#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_USAGE_USAGE_BS_USG_CSITE_WEEK_001.sh
# Parameter      :
# Project        :
# Area           : USAGE
# Summary period :
# Author         : Thanyalak S.
# Date Created   : 2021-04-22
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_USAGE_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_USAGE_USAGE_BS_USG_CSITE_WEEK_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"
ERROR_MSG=''
IS_COMPLETED='N'
STATR_DT=''
END_DATE=''

### Check data has been completed run entirely month ###
#for Table in USG_A_USAGE_DAILY
#do
#SQL_STATE="
#select count(distinct NTWK_ACTY_START_DT) as NTWK_ACTY_START_DT
#FROM  "${DB_COMMON}"."${Table}" AS NARU
#WHERE NARU.CALL_NATION   IN ('Domestic', 'International')
#  AND NARU.CALL_TYPE_GRP IN ('Voice', 'DATA')
#  AND NARU.process_name like 'cbs%'
#  AND NARU.NTWK_ACTY_START_DT BETWEEN ${PREV_DATE_DATE[7]} AND ${DATE_DATE}
#  AND NARU.DATA_DT            BETWEEN ${PREV_DATE_DATE[7]} AND ${NEXT_DATE_DATE[1]}
#"
#  NO_OF_RCRD=`vsql -qtc "${SQL_STATE}" |awk '{print $1}' | head -1`

#  echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Checking table ${DB_AGG}.${Table} ###"
#  if [ ${DAYS_OF_MNTH} < 7 ]
#  then
#        ERROR_MSG="${ERROR_MSG}[$(date '+%Y-%m-%d %H:%M:%S')]: ERROR:  Pleas check data from table ${DB_AGG}.${Table} did not completed run for entirely months: Total run: ${NO_OF_RCRD} day(s), Expected: ${DAYS_OF_MNTH} days"
#        IS_COMPLETED="${IS_COMPLETED}|N"
#   else
#        IS_COMPLETED="Y"
#  fi
#done

#if [ $( echo "${IS_COMPLETED}" |grep -c N ) -gt 0 ]
#then
#        echo -e ${ERROR_MSG}
#        CheckFlag="N"
#fi

##########################################################################################
# Check Source T1-ODS.
##########################################################################################
#for Table in DWR_IUSAGE_PARTNER_PROFILE OB_REVN_SHRE_LOG_BILL_DTL IUSAGE_D_PRODUCT_SERVICE
#do
#  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
#  if [ $? -ne 0 ]
#  then
#    CheckFlag="N"
#  fi
#done

##########################################################################################
# Check Source T2-SCD or T2-Wipro.
for Table in SUB_SNP_DAIL_SUBR_PROFL SUB_DIM_SUBR_PROFL SUB_SBSCRPN_LOGIC IUSAGE_BS_USG_CSITE_WEEK_USAGE
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

##########################################################################################
# Check Previous date run completed.
##########################################################################################
#for Table in IUSAGE_BS_USG_CSITE_WEEK
#do
#  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_DATA_DATE}
#if [ $? -ne 0 ]
#then
#    CheckFlag="N"
#  fi
#done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi


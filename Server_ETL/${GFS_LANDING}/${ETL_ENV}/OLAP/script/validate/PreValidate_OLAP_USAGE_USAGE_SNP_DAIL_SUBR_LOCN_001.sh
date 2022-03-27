#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_USAGE_USAGE_SNP_DAIL_SUBR_LOCN_001.sh
# Parameter      : 
# Project        : 
# Area           : Usage
# Summary period : 
# Author         : Thanyalak S.
# Date Created   : 2020-11-16
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_USAGE_USAGE_SNP_DAIL_SUBR_LOCN_001.sh <PROCESS_NAME> <DATA_DATE>"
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
#
#if [ "${CheckFlag}" == "N" ]
#then
#  exit 1
#fi

##########################################################################################
# CHECK SOURCE T2-SCD OR T2-WIPRO.
##########################################################################################
SQL_STATE="select to_char(GREG_DT_DT - 1,'YYYYMMDD') as GREG_DT_DT from DTPVTA.GEOG_CLDR
where upper(DAY_OF_WK_NM) = 'SUNDAY'
and GREG_DT_DT < current_date()
order by GREG_DT_DT desc
limit 1;"

DATA_DATE1=`vsql -qtc "${SQL_STATE}"`
echo "DATA_DATE1: $DATA_DATE1"

for Table in USAGE_SNP_LOCTR_SUBR
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE1}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ "${CheckFlag}" == "N" ]
then
  exit 1
fi

for Table in IUSAGE_USG_T_FRST_USE_LOCATION_DAILY SCD1_DWR_CCB_CS_SUBR_PCN SCD2_DWR_ACCT_CLASS_HIST SCD1_DWR_DMS_PARTNER_PROFILE SCD1_DWR_DMS_PARTNER_SALES_MAPPING DWR_MNP_TBL_ORDER_MSISDN DWR_MNP_TBL_PORTIN_ORDER DWR_MNP_TBL_MSISDN_SIM SCD2_DWR_DEF_CLSTR_MAST_HIST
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
for Table in USAGE_SNP_DAIL_SUBR_LOCN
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


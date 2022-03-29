#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_SUB_OB_CMP_PREPAID_PROF_001.sh
# Parameter      : 
# Project        : 
# Area           : Billing
# Summary period : 
# Author         : Naruebej H
# Date Created   : 2021-04-30
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh $(basename $0) <PROCESS_NAME> <DATA_DATE>"
  exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
NEXT_DATA_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

CheckFlag="Y"

# Remove from list on 20210608
# SUB_DIM_DVC    
# USAGE_OB_MNTH_OMR_RETN
PROCESS_LIST="
SUB_DIM_OFFER
PKG_DIM_PROD_HRCY
SUB_DIM_PKG_SPLMNTRY
USAGE_SNP_DAIL_SLNT
SUB_SUBR_CNST_STTS
SUB_CMP_SUBR_PROF
USAGE_CMP_SUBR_USG
FIN_CMP_SUBR_REVN
SUB_DIM_SUBR_PROFL
MINING_MN_MODEL_PP_DROPSTOP_FLG
"

##-- CHECK ODS TABLE FILE_DATE=BUSINESS_DATE+1
for Table in ${PROCESS_LIST}
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done


MNTH_PROCESS_LIST="USAGE_OB_MNTH_OMR_RETN"

for Table in ${MNTH_PROCESS_LIST}
do
  SQL_CMD="select date_format(case when STR_TO_DATE('${DATA_DATE}','%Y%m%d') < STR_TO_DATE(concat(substr('${DATA_DATE}',1,6) ,LPAD(sla_date, 2, 0)),'%Y%m%d') 
             then DATE_SUB(DATE_SUB(STR_TO_DATE('${DATA_DATE}','%Y%m%d'), interval 1 month), interval  DAY(STR_TO_DATE('${DATA_DATE}','%Y%m%d')) day)
             else DATE_SUB(DATE_SUB(STR_TO_DATE('${DATA_DATE}','%Y%m%d'), interval 0 month), interval  DAY(STR_TO_DATE('${DATA_DATE}','%Y%m%d')) day)
          end,'%Y%m%d') as BD
        from aepprod.aep_process ap
        where ap.process_name = '${Table}'
        and sla_date is not null"

  DATA_DATE_OF_MNTH=$(mysql ${MYSQL_DATABASE} -h ${MYSQL_HOST} -u ${MYSQL_USER} -e "${SQL_CMD}" -B --skip-column-names)
  DATA_DATE_OF_MNTH=${DATA_DATE_OF_MNTH:-99991231}

  ksh  ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE_OF_MNTH} ${Table} ${DATA_DATE_OF_MNTH}
 
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi



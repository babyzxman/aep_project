#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_MINING_ProcessValidate_OLAP_MINING_MINING_BS_USG_IDD_CNTRY_MNTH_001.sh
# Parameter      :
# Project        :
# Area           : SUB
# Summary period :
# Author         : Naruebej H.
# Date Created   : 2021-03-20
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

PREV_CURR_DATE=$(date -d "- 1 day" +'%Y%m%d')

CheckFlag="Y"
#PREV_DATE_CYCL=$(vsql -qtc "select case when extract(day from date'${DATA_DATE}')=4 then to_char(add_months(date'${DATA_DATE}',-1),'yyyymm')||'28'  else to_char(date'${DATA_DATE}'-4,'yyyymmdd') end;")

# CHeck Previous cycle completed
#ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${PROCESS_NAME} ${PREV_DATE_CYCL}
#if [ $? -ne 0 ]
#then
# CheckFlag="N"
#fi

##-- CHECK PROCESS AS OF CURRENT_DATE - 1
for CheckProcess in IUSAGE_FCT_IDD_USG MINING_BS_CUST_MNTH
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


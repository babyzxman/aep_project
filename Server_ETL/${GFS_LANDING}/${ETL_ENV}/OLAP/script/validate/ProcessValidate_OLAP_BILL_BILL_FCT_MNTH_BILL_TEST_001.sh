#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_BILL_BILL_FCT_MNTH_BILL_001.sh
# Parameter      :
# Project        :
# Area           : Billing
# Summary period :
# Author         : Naruebej H.
# Date Created   : 2020-11-06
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

##-- CHECK PROCESS AS OF BUSINESS DATE (CYCLE)
for CheckProcess in BILL_BILL_LAST_MAIN_PACK
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${CheckProcess} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

##-- CHECK PROCESS AS OF CURRENT_DATE - 1
for CheckProcess in BILL_A_BILL_CHARGE BILL_A_BILL_USAGE_SUMMARY BILL_T_INVOICE SUB_MAPP_PACK SUB_SBSCRPN_LOGIC DWL_PRIMARY_MSISDN_LKP SCD1_DWR_CCB_CS_SPKD_PCN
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


#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_SUB_SNP_MNTH_SUBR_PROP_001.sh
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
MNTH_ID=$(echo $DATA_DATE | cut -c1-6)
CheckFlag="Y"
#PREV_DATE_CYCL=$(vsql -qtc "select case when extract(day from date'${DATA_DATE}')=4 then to_char(add_months(date'${DATA_DATE}',-1),'yyyymm')||'28'  else to_char(date'${DATA_DATE}'-4,'yyyymmdd') end;")

# CHeck Previous cycle completed
for CheckProcess in BILL_FCT_MNTH_BILL_SUBR USAGE_FCT_USG_MNTH
do
    for CYC_DAY in 04 08 12 16 20 24 28
    do
        ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${MNTH_ID}${CYC_DAY} ${CheckProcess} ${MNTH_ID}${CYC_DAY}
        if [ $? -ne 0 ]
        then
            CheckFlag="N"
        fi
    done
done
##-- CHECK PROCESS AS OF CURRENT_DATE - 1
for CheckProcess in SUB_DIM_SUBR_PROFL FIN_FOTH_FCT_DAIL_REVN_DETL FIN_FADD_FCT_DAIL_REVN_DETL FIN_FMAI_FCT_DAIL_REVN_DETL FIN_CHRG_FCT_DAIL_REVN_DETL REFILL_FCT_DAIL_RFLL  FIN_FCT_MNTH_REVN  USAGE_SNP_DAIL_ACTY SUB_SNP_DAIL_SUBR_PROFL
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


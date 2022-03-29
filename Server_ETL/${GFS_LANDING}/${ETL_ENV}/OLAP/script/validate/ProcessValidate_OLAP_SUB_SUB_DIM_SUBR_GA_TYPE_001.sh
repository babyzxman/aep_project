#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_SUB_SUB_DIM_SUBR_GA_TYPE_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : Nattawut K.
# Date Created   : 2021-02-21
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
#. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_SUB_SUB_DIM_SUBR_GA_TYPE_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2
#Func_Update_PMonth_List ${DATA_DATE}
#PREV_MONTH_LDATE="${PREV_MONTH_LDATE[1]}"
#PREV_MONTH_LDATE=$(echo "${PREV_MONTH_LDATE}" |sed 's/-//g')



#PREV_MNTH=$(date -d "${DATA_DATE} - 1 MONTH" +'%Y%m%d')
#YYYY=$(awk 'BEGIN {$1=substr('"${PREV_MNTH}"', 1, 4);	print $1 }')
#MM=$(awk 'BEGIN {$1=substr('"${PREV_MNTH}"', 5, 2);	print $1 }')
#DAYS_OF_MNTH=$(cal "${MM}" "${YYYY}" |awk 'NF {DAYS = $NF}; END  {print DAYS}')
#PREV_END_DATE="${YYYY}${MM}${DAYS_OF_MNTH}"


## Check Source Ready
CheckFlag="Y"

for Table in SUB_CLSTR_DAIL_NET_ADD SUB_SBSCRPN_LOGIC SUB_SNP_SBSCRPN_POP  SUB_SNP_SBSCRPN_PRP
do 
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

#for Table in SUB_MNTH_SNP_SBSCRPN_PRP SUB_MNTH_SNP_SBSCRPN_POP

#for Table in SUB_MNTH_SNP_SBSCRPN_PRP 
#do 
#  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_MONTH_LDATE}
#  if [ $? -ne 0 ]
##  then
 #   CheckFlag="N"
 # fi
#done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

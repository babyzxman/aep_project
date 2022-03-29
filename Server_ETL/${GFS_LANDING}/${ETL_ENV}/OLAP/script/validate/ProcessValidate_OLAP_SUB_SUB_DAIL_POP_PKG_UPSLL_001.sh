#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_SUB_SUB_DAIL_POP_PKG_UPSLL_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : Nattawut K.
# Date Created   : 2021-03-02
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_SUB_SUB_DAIL_POP_PKG_UPSLL_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_MNTH=$(date -d "${DATA_DATE} - 1 MONTH" +'%Y%m%d')
YYYY=$(awk 'BEGIN {$1=substr('"${PREV_MNTH}"', 1, 4);	print $1 }')
MM=$(awk 'BEGIN {$1=substr('"${PREV_MNTH}"', 5, 2);	print $1 }')
DAYS_OF_MNTH=$(cal "${MM}" "${YYYY}" |awk 'NF {DAYS = $NF}; END  {print DAYS}')
PREV_END_DATE="${YYYY}${MM}${DAYS_OF_MNTH}"


## Check Source Ready
CheckFlag="Y"

for Table in CMPGN_DAIL_CMPGN_TRNS SCD1_DWR_CCB_SC_USER CMPGN_CMP_CMPGN_OFFER SUB_MAPP_PACK SUB_SBSCRPN_LOGIC CMPGN_CMP_CMPGN_CONTACT SUB_DIM_SBSCRPN_POP SCD2_DWR_CCB_STATUS_HIST SCD1_DWR_CCB_CS_SPKD_PCN SCD1_DWR_CCB_CS_PKGP_PCN SUB_DIM_PKG_MAIN SUB_DIM_PKG_SPLMNTRY SUB_DIM_PKG_SPLMNTRY_DEL SCD1_DWR_CCB_CS_SUBR_PCN SUB_MAST_CORP_GRP SCD1_DWR_CCB_CS_RSET_NXCL
do 
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

#for Table in SUB_MNTH_SNP_SBSCRPN_POP SUB_MNTH_SNP_SBSCRPN_PRP
#do 
#  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_END_DATE}
#  if [ $? -ne 0 ]
#  then
#    CheckFlag="N"
#  fi
#done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

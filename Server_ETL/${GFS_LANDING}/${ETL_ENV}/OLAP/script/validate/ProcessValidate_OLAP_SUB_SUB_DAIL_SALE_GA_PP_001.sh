
#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_SUB_SUB_DAIL_SALE_GA_PP_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : KRAILAS S.
# Date Created   : 2021-03-01
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_SUB_SUB_DAIL_SALE_GA_PP_001.sh <PROCESS_NAME> <DATA_DATE>"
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

for Table in DMS_CLSTR_DMS_PRTNR_MAPP_CHANNEL SUB_DAIL_NET_ADD_SUBR SUB_DIM_ADDRESS SUB_DIM_OFFER SUB_DIM_PKG_MAIN USAGE_DIM_SUBR_ARC REFILL_FCT_DAIL_RFLL DMS_MAST_DMS_PRTNR_HRCY DMS_MAST_DMS_PRTNR_INFO DMS_MAST_DRS_SALES_HRCY MNP_OB_MNP_PORT_IN_D USAGE_OB_USSD_SELL_D SUB_SBSCRPN_LOGIC SUB_SNP_ACCOUNT_PRP SUB_SNP_SBSCRPN_PRP SUB_D_PROFILE_DEALER SCD1_DWR_CCB_CS_CUST SCD1_DWR_CCB_CS_PMPT_REGN SCD1_DWR_CCB_CS_SUBR_PCN SCD1_DWR_CCB_PY_LOCN SCD1_DWR_CCB_SC_USER SCD1_DWR_DMS_INVENTORY SCD1_DWR_DMS_PARTNER_PROFILE
do 
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done


if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

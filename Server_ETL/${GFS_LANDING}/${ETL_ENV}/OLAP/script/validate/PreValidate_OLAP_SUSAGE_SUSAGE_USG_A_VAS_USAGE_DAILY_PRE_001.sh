#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_SUSAGE_SUSAGE_USG_A_VAS_USAGE_DAILY_PRE_001.sh
# Parameter      :
# Project        :
# Area           : Usage
# Summary period :
# Author         : Krailas S.
# Date Created   : 2021-08-17
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_SUSAGE_SUSAGE_USG_A_VAS_USAGE_DAILY_PRE_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
CDR_PATH="/gfs/landing/SRC_DATA/CBS/RECONCILE/CDR"
## Check Source Ready
CheckFlag="Y"

##########################################################################################
# CHECK SOURCE T1-ODS vs. T2 - Postpaid VCE
#########################################################################################

CHECK_DATE=$(echo "${DATA_DATE}" |awk 'BEGIN {OFS="-"} {print substr($1,1,4), substr($1,5,2), substr($1,7,2)}')

vSQL_VALIDATE_content="SELECT count(*) as cnt FROM dtphto.dwo_cbs_cdr_content WHERE file_date_p = '${CHECK_DATE}';"
vSQL_VALIDATE_mgr="SELECT count(*) as cnt FROM dtphto.dwo_cbs_cdr_mgr WHERE file_date_p = '${CHECK_DATE}';"

err_impala=${PATH_LOG}/${AREA}/err_impala_${PROCESS_NAME}_${DATA_DATE}.err > ${err_impala}
CheckResult_content=$( impala --quiet -q "${vSQL_VALIDATE_content}" 2>>${err_impala} |tail -2|head -1 |awk '{print $2}' )
CheckCDR_content=$(grep '|content|' ${CDR_PATH}/${DATA_DATE}/CBSCDR.${DATA_DATE}.unl |awk -F'|' '{print $4}')

CheckResult_mgr=$( impala --quiet -q "${vSQL_VALIDATE_mgr}" 2>>${err_impala} |tail -2|head -1 |awk '{print $2}' )
CheckCDR_mgr=$(grep '|mgr|' ${CDR_PATH}/${DATA_DATE}/CBSCDR.${DATA_DATE}.unl |awk -F'|' '{print $4}')

if [ "${CheckResult_content}" == "${CheckCDR_content}" ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: INFO: Validate source (content) ODS table = CBS_CDR_OFM (${DATA_DATE}) : ODS ${CheckResult_content} OFM ${CheckCDR_content}  ... CDR_type : content completed."
elif [ "${CheckResult_content}" <> "${CheckCDR_content}" ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: Validate source (content) ODS table not equal CBS_CDR_OFM (${DATA_DATE}).  ODS ${CheckResult_content} OFM ${CheckCDR_content} CDR_type : content "
   exit 1
elif [ -s $err_impala ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: Impala execute fail, please find log $err_impala"
   exit 1
fi

if [ "${CheckResult_mgr}" == "${CheckCDR_mgr}" ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: INFO: Validate source (mgr) ODS table = CBS_CDR_OFM (${DATA_DATE})  : ODS ${CheckResult_mgr} OFM ${CheckCDR_mgr} ... CDR_type : mgr completed."
elif [ "${CheckResult_mgr}" <> "${CheckCDR_mgr}" ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: Validate source (mgr) ODS table not equal CBS_CDR_OFM (${DATA_DATE}) : ODS ${CheckResult_mgr} OFM ${CheckCDR_mgr} CDR_type : mgr"
   exit 1
elif [ -s $err_impala ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: Impala execute fail, please find log $err_impala"
   exit 1
fi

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

#if [ "${CheckFlag}" == "N" ]
#then
#  exit 1
#fi
##########################################################################################
# CHECK SOURCE T2-SCD OR T2-WIPRO.
##########################################################################################
for Table in  DWL_PRIMARY_MSISDN_LKP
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
#for Table in IUSAGE_USG_A_VCE_USAGE_DAILY_POS
#do
#  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_DATA_DATE}
#if [ $? -ne 0 ]
#then
#    CheckFlag="N"
#  fi
#done

#if [ ${CheckFlag} = "N" ]
#then
#  exit 1
#fi

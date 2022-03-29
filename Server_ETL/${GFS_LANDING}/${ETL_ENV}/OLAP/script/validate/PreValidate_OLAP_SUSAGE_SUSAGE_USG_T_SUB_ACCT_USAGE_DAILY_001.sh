#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_SUSAGE_SUSAGE_USG_T_SUB_ACCT_USAGE_DAILY_001.sh
# Parameter      :
# Project        :
# Area           : SUsage
# Summary period :
# Author         : Krailas S.
# Date Created   : 2021-08-18
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh


if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_SUSAGE_SUSAGE_USG_T_SUB_ACCT_USAGE_DAILY_001.sh <PROCESS_NAME> <DATA_DATE>"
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
vSQL_VALIDATE="
refresh dtphtb.dim_cbs_account_type;
refresh dtphtb.dim_cbs_feeid;
refresh dtphtb.dwl_primary_msisdn_lkp;
refresh dtphtb.dim_ccb_cs_pkpl_pcn;
"
err_impala=${PATH_LOG}/${AREA}/err_impala_${PROCESS_NAME}_${DATA_DATE}.err > ${err_impala}
CheckResult=$( impala --quiet -q "${vSQL_VALIDATE}" 2>>${err_impala} )

if [ -s $err_impala ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: refresh tables."
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: Impala execute fail, please find log $err_impala"
   exit 1
fi

CHECK_DATE=$(echo "${DATA_DATE}" |awk 'BEGIN {OFS="-"} {print substr($1,1,4), substr($1,5,2), substr($1,7,2)}')

for CDR_type in odata data orec rec osms sms omms mms ocontent content mgr
do
vSQL_VALIDATE="SELECT count(*) as cnt FROM dtphto.dwo_cbs_cdr_${CDR_type} WHERE file_date_p = '${CHECK_DATE}';"

CDR_type_unl="|${CDR_type}|"
err_impala=${PATH_LOG}/${AREA}/err_impala_${PROCESS_NAME}_${DATA_DATE}.err > ${err_impala}
CheckResult=$( impala --quiet -q "${vSQL_VALIDATE}" 2>>${err_impala} |tail -2|head -1 |awk '{print $2}' )
CheckCDR=$(grep ${CDR_type_unl} ${CDR_PATH}/${DATA_DATE}/CBSCDR.${DATA_DATE}.unl |awk -F'|' '{print $4}')


if [ "${CheckResult}" == "${CheckCDR}" ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: INFO: Validate source ODS table = CBS_CDR_OFM (${DATA_DATE}) : ODS ${CheckResult} OFM ${CheckCDR} ... CDR_TYPE : ${CDR_type} completed."
elif [ "${CheckResult}" <> "${CheckCDR}" ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: Validate source ODS table not equal CBS_CDR_OFM (${DATA_DATE}): ODS ${CheckResult} OFM ${CheckCDR} CDR_TYPE : ${CDR_type}"
   exit 1
elif [ -s $err_impala ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: Impala execute fail, please find log $err_impala"
   exit 1
fi
done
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
#for Table in IUSAGE_USG_A_VCE_USAGE_DAILY_PRE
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

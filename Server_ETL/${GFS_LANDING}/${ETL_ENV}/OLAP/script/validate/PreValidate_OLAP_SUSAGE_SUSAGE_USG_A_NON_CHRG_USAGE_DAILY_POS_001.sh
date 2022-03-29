#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_SUSAGE_SUSAGE_USG_A_NON_CHRG_USAGE_DAILY_POS_001.sh
# Parameter      :
# Project        :
# Area           : SUsage
# Summary period :
# Author         : Krailas S.
# Date Created   : 2021-08-31
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_SUSAGE_SUSAGE_USG_A_NON_CHRG_USAGE_DAILY_POS_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')


## Check Source Ready
CheckFlag="Y"

##########################################################################################
# CHECK SOURCE T1-ODS vs. T2 - Postpaid VCE
#########################################################################################
vSQL_VALIDATE="
refresh dtphtb.dwl_primary_msisdn_lkp;
refresh dtphtb.dwr_dim_usg_svc_type;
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
for Table in data free ivr
do

if [ ${Table} == 'data' ];
then
	Ntable='ousage'
   JLTable='DATA'
   UsagePath='OUsageData'
elif [ ${Table} == 'free' ];
then
	Ntable='ousage'
   JLTable='NORMAL'
   UsagePath='OUsageFree'
elif [ ${Table} == 'ivr' ];
then
   Ntable='usage'
   JLTable='IVR'
   UsagePath='UsageIVR'
fi

vSQL_VALIDATE="SELECT count(*) as cnt FROM dtphto.dwo_md_${Ntable}_${Table} WHERE file_date_p = '${CHECK_DATE}';"

CDR_PATH="/gfs_landing1/SRC_DATA/CDR/MD/${UsagePath}/${DATA_DATE}"
err_impala=${PATH_LOG}/${AREA}/err_impala_${PROCESS_NAME}_${DATA_DATE}.err > ${err_impala}
CheckResult=$( impala --quiet -q "${vSQL_VALIDATE}" 2>>${err_impala} |tail -2|head -1 |awk '{print $2}' )
CheckCDR=$(awk -F'|' 'BEGIN{SUM=0}{SUM=SUM+$3}END{print SUM}' ${CDR_PATH}/JL??_${JLTable}_${DATA_DATE}_??.txt)

f_ctrl_cnt=`ls ${CDR_PATH}/JL??_${JLTable}_${DATA_DATE}_??.txt |wc -l`
if [ "${f_ctrl_cnt}" == "6" ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: INFO: Validate number of file ctrl == 6 : Completed ..."
else
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: Validate number of file ctrl != 6 : ${CDR_PATH}/JL??_${JLTable}_${DATA_DATE}_??.txt (${f_ctrl_cnt} files)"
   exit 1
fi

if [ ${CheckResult} == ${CheckCDR} ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: INFO: Validate source ODS table = MD_CTRL_F (${DATA_DATE}) : ODS ${CheckResult} MD_CTRL_F ${CheckCDR} ...  CDR_TYPE : ${JLTable} completed."
elif [ ${CheckResult} <> ${CheckCDR} ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: Validate source ODS table not equal MD_CTRL_F (${DATA_DATE}): ODS ${CheckResult} MD_CTRL_F ${CheckCDR} CDR_TYPE : ${JLTable} "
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

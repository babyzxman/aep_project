#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_IUSAGE_IUSAGE_USG_A_VAS_USAGE_DAILY_PRE_001.sh
# Parameter      :
# Project        :
# Area           : IUsage
# Summary period :
# Author         : Thanyalak S.
# Date Created   : 2021-01-18
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_IUSAGE_IUSAGE_USG_A_VAS_USAGE_DAILY_PRE_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

##########################################################################################
# CHECK SOURCE T1-ODS vs. T2 - Prepaid VAS
#########################################################################################
CHECK_DATE=$(echo "${DATA_DATE}" |awk 'BEGIN {OFS="-"} {print substr($1,1,4), substr($1,5,2), substr($1,7,2)}')

vSQL_VALIDATE="
select 
 (case when t2.cnt = ods.cnt then concat_ws('|','Y',concat_ws('=','t2_cnt',cast(t2.cnt as string)),concat_ws('=','ods_cnt',cast(ods.cnt as string))) 
       else concat_ws('|','N',concat_ws('=','t2_cnt',cast(t2.cnt as string)),concat_ws('=','ods_cnt',cast(ods.cnt as string))) end) flag_yn
from (
select data_dt, count(*) as cnt
from (
     SELECT 
     file_date_p data_dt,paytype
     FROM dtphto.DWO_CBS_CDR_CONTENT  -- prepaid
     WHERE file_date_p = '${CHECK_DATE}'
     and resultcode= 0
     and paytype ='0'
     union all
     select
     file_date_p data_dt,paytype
     FROM dtphto.DWO_CBS_CDR_OCONTENT  -- prepaid
     WHERE file_date_p = '${CHECK_DATE}' 
     and resultcode=0
     and paytype ='0'
     union all
     SELECT 
     file_date_p data_dt,paytype
     FROM dtphto.DWO_CBS_CDR_MGR  -- prepaid
     WHERE file_date_p = '${CHECK_DATE}' 
     and resultcode=0
     and paytype ='0'
     and usageservicetype = 3906
     and reasoncode in (5392, 5395, 5396, 5397,5398,5399,5400,5401)
  ) v
  group by 1
 ) as ods
join 
(
    SELECT data_date_p as data_dt, count(*) cnt
    FROM  dtphtb.DWB_NTWRK_VAS_USG
    WHERE data_date_p = '${CHECK_DATE}' 
      AND CHRGD_SUBS_TYP = '0' -- prepaid
    GROUP BY 1
) t2
where t2.data_dt = ods.data_dt;
"
err_impala=${PATH_LOG}/${AREA}/err_impala_${PROCESS_NAME}_${DATA_DATE}.err; > $err_impala
CheckResult=$( impala --quiet -q "${vSQL_VALIDATE}" 2>>$err_impala |tail -2|head -1 |awk '{print $2}' )
CheckFlag=$(echo $CheckResult |cut -f1 -d'|')
if [ "${CheckFlag}" == "Y" ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: INFO: Validate source DWO_CBS_CDR_CONTENT,OCONTENT,MGR = DWB_NTWRK_VAS_USG (${DATA_DATE}) ... completed. $CheckResult"
elif [ "${CheckFlag}" == "N" ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: Validate source DWO_CBS_CDR_CONTENT,OCONTENT,MGR != DWB_NTWRK_VAS_USG (${DATA_DATE}). $CheckResult"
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
for Table in DWB_NTWRK_VAS_USG IUSAGE_USG_T_SUB_ACCT_USAGE_DAILY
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
#for Table in IUSAGE_USG_A_VAS_USAGE_DAILY_PRE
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

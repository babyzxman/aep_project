#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_IUSAGE_IUSAGE_IDD_SUBR_USAG_MYANMAR_001.sh 
# Parameter      : 
# Project        : 
# Area           : Usage
# Summary period : 
# Author         : Ugrite H.
# Date Created   : 2021-05-19
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_IUSAGE_IUSAGE_IDD_SUBR_USAG_MYANMAR_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

##########################################################################################
# Check source - dependency.
##########################################################################################
#for Table in
#do
#  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
#  if [ $? -ne 0 ]
#  then
#    CheckFlag="N"
#  fi
#done

#if [ ${CheckFlag} = "N" ]
#then
#  exit 1
#fi

##-- CHECK PROCESS AS OF BUSINESS DATE
for CheckProcess in IUSAGE_USG_A_USAGE_DAILY SUSAGE_USG_T_SUB_ACCT_USAGE_DAILY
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

##########################################################################################
# Check Previous date run completed.
##########################################################################################
#for Table in
#do
#  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_DATA_DATE}
#if [ $? -ne 0 ]
#then
#    CheckFlag="N"
#  fi
#done
#
#if [ "${CheckFlag}" == "N" ]
#then
#  exit 1
#fi


CHECK_DATE=$(echo "${DATA_DATE}" |awk 'BEGIN {OFS="-"} {print substr($1,1,4), substr($1,5,2), substr($1,7,2)}')

vSQL_VALIDATE="
select
 (case when (t1.cnt_dim_call_type != 0 and t2.cnt_cntry != 0 ) then 'Y' else 'N' end) flag_yn
from(SELECT 			
'${CHECK_DATE}'	AS data_dt,			
count(*) cnt_dim_call_type			
FROM dtphta.dim_call_type				
group by 1			
) AS t1									
join
(
SELECT 
'${CHECK_DATE}'	AS data_dt,			
 count(*) cnt_cntry
FROM dtphta.CNTRY
GROUP BY 1			
) AS t2
where t2.data_dt = t1.data_dt;
"
err_impala=${PATH_LOG}/${AREA}/err_impala_${PROCESS_NAME}_${DATA_DATE}.err; > $err_impala
CheckFlag=$( impala --quiet -q "${vSQL_VALIDATE}" 2>>$err_impala |tail -2|head -1 |awk '{print $2}' )

if [ "${CheckFlag}" == "Y" ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: INFO: Validate source dtphta.dim_call_type, dtphta.cntry > 0 (${DATA_DATE}) ... completed."
elif [ "${CheckFlag}" == "N" ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: Validate source dtphta.dim_call_type, dtphta.cntry < 0 (${DATA_DATE})."
   exit 1
elif [ -s $err_impala ];
then
   echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: Impala execute fail, please find log $err_impala"
   exit 1
fi

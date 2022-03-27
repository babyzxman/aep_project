#!/bin/bash
##########################################################################################
# Script Name    : ProcessValidate_OLAP_SUB_SUB_D_ADDRESS_001.sh
# Parameter      : 
# Project        : 
# Area           : Subscription
# Summary period : 
# Author         : Kanokwan R.
# Date Created   : 2020-11-26
# Date Modified  : 2021-06-24 : Add process SCD1_DWR_CCB_CS_SPKD_DIY
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh ProcessValidate_OLAP_SUB_SUB_D_ADDRESS_001.sh <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"

##for CheckProcess in SCD1_DWR_CBS_BLL_OCS_SUBSCRIBER_EXT SCD1_DWR_CCB_CS_SPKD_PCN SCD1_DWR_CCB_CS_SPKD_DIY SCD2_DWR_CBS_EVENTSTORE_SUSP_HIST DWR_CBS_BMP_CBE_SUBSCRIBER DWR_CBS_ACCOUNT DWR_CBS_NUMSERVICE SUB_D_PROFILE_SUBSCRIPTION_DAILY SUB_DIM_SUBR_PROFL SUB_SNP_DAIL_SUBR_PROFL SUB_SBSCRPN_LOGIC SUB_DIM_OFFER PMT_DAIL_PMT
##do
##  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${CheckProcess} ${DATA_DATE}
##  if [ $? -ne 0 ]
##  then
##    CheckFlag="N"
##  fi
##done




SQL_STATE="SELECT CASE WHEN A = '1' THEN (GREG_MTH_ID||'04')::DATE
        WHEN A = '2' THEN (GREG_MTH_ID||'08')::DATE
        WHEN A = '3' THEN (GREG_MTH_ID||'12')::DATE
        WHEN A = '4' THEN (GREG_MTH_ID||'16')::DATE
        WHEN A = '5' THEN (GREG_MTH_ID||'20')::DATE
        WHEN A = '6' THEN (GREG_MTH_ID||'24')::DATE
        WHEN A = '7' THEN (to_char(GREG_DT_DT::DATE -1 ,'YYYYMM')||'28')::DATE 
       END AS DATE_DATE
FROM (
SELECT CASE WHEN to_char('${DATA_DATE}'::DATE,'YYYYMMDD')::DATE BETWEEN (to_char('${DATA_DATE}'::DATE,'YYYYMM')||'01')::DATE AND (to_char('${DATA_DATE}'::DATE,'YYYYMM')||'08')::DATE  THEN '7'
            WHEN to_char('${DATA_DATE}'::DATE,'YYYYMMDD')::DATE BETWEEN (to_char('${DATA_DATE}'::DATE,'YYYYMM')||'07')::DATE AND (to_char('${DATA_DATE}'::DATE,'YYYYMM')||'12')::DATE THEN '1'
            WHEN to_char('${DATA_DATE}'::DATE,'YYYYMMDD')::DATE BETWEEN (to_char('${DATA_DATE}'::DATE,'YYYYMM')||'11')::DATE AND (to_char('${DATA_DATE}'::DATE,'YYYYMM')||'16')::DATE THEN '2'
            WHEN to_char('${DATA_DATE}'::DATE,'YYYYMMDD')::DATE BETWEEN (to_char('${DATA_DATE}'::DATE,'YYYYMM')||'17')::DATE AND (to_char('${DATA_DATE}'::DATE,'YYYYMM')||'20')::DATE THEN '3'
            WHEN to_char('${DATA_DATE}'::DATE,'YYYYMMDD')::DATE BETWEEN (to_char('${DATA_DATE}'::DATE,'YYYYMM')||'19')::DATE AND (to_char('${DATA_DATE}'::DATE,'YYYYMM')||'24')::DATE THEN '4'
            WHEN to_char('${DATA_DATE}'::DATE,'YYYYMMDD')::DATE BETWEEN (to_char('${DATA_DATE}'::DATE,'YYYYMM')||'23')::DATE AND (to_char('${DATA_DATE}'::DATE,'YYYYMM')||'27')::DATE THEN '5'
            WHEN to_char('${DATA_DATE}'::DATE,'YYYYMMDD')::DATE >= (to_char('${DATA_DATE}'::DATE,'YYYYMM')||'28')::DATE  THEN '6'
            END  AS A
        ,GREG_DT_DT+1 as GREG_DT_DT
        ,to_char(GREG_DT_DT+1,'YYYYMM') as GREG_MTH_ID
from DTPVTA.GEOG_CLDR
WHERE GREG_DT_DT+1 = '${DATA_DATE}'::DATE
order by GREG_DT_DT desc
limit 1)B;
;"

DATA_DATE1=`vsql -qtc "${SQL_STATE}"`
DATA_DATE2=$(date -d "${DATA_DATE1}" +'%Y%m%d')


echo "DATA_DATE1: $DATA_DATE1"
echo DATA_DATE2: $(date -d "${DATA_DATE1}" +'%Y%m%d')


for CheckProcess in PRM_MNTH_POP_SUM PRM_MNTH_MFEE_POP_SUM
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${CheckProcess} ${DATA_DATE2}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

SQL_LAST_MONTH="SELECT (LAST_DAY(ADD_MONTHS('${DATA_DATE}'::DATE,-1))) AS DATE_DATE
FROM DTPVTA.GEOG_CLDR LIMIT 1;"

PREV_MONTH_LDATE=`vsql -qtc "${SQL_LAST_MONTH}"`
PREV_MONTH_LDATE1=$(date -d "${PREV_MONTH_LDATE}" +'%Y%m%d')
echo "PREV_MONTH_LDATE: $PREV_MONTH_LDATE"

for CheckProcess in REFILL_DAIL_PRP_RFLL_7_ELEVEN_1ST
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${CheckProcess} ${PREV_MONTH_LDATE1}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

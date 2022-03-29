#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_ERFL_ERFL_CLSTR_DAIL_PP_HOL_001.sh
# Parameter      :
# Project        :
# Area           : E-REFILL
# Summary period :
# Author         : BUNDIT T.
# Date Created   : 2021-01-29
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_ERFL_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh $(basename $0) <PROCESS_NAME> <DATA_DATE>"
  exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

MNTH_ID=$(echo ${DATA_DATE} | cut -c1-6)
PREV_MNTH_ID=$(date -d "${DATA_DATE} - 30 day" +'%Y%m')

CheckFlag="Y"

MSG="RECONCILE HOL DATA (RFLL_DT=${DATA_DATE})"

## RECONCILE DATA
VALID_QUERY=$(echo "
SELECT CASE WHEN ZEROIFNULL(AMT_HOL_T1) = ZEROIFNULL(AMNT_T3) THEN 'Y' ELSE 'N' END AS FLAG
FROM  (SELECT SUM(AMNT) AS AMT_HOL_T1
       FROM   ${DB_AGG}.DAIL_HOL_SRC_SUM
       WHERE  DAY_ID = DATE '${DATA_DATE}'
       AND ((UPPER(TRX_TYPE) = 'RTR_TOPUP' AND UPPER(FROM_TYPE) = 'RTR' AND UPPER(TO_TYPE) = 'AIRTIME')
            OR (UPPER(TRX_TYPE) IN ('TOPUP_RECTIFY','DTAC_RECTIFY') AND UPPER(FROM_TYPE) = 'AIRTIME' AND UPPER(TO_TYPE) = 'RTR')
            OR (UPPER(TRX_TYPE) = 'WITHDRAW' AND UPPER(FROM_TYPE) = 'RTR' AND UPPER(TO_TYPE) = 'MASTER' 
                AND COALESCE(ORIG_CCUNAME,'') NOT IN ('ePIN','Reverse_ePIN','Rectify_ePIN','JaewWallet','Reverse_JaewWallet','Rectify_JaewWallet'))
            OR (UPPER(TRX_TYPE) = 'WITHDRAW_RECTIFY' AND UPPER(FROM_TYPE) = 'MASTER' AND UPPER(TO_TYPE) = 'RTR' 
                AND COALESCE(ORIG_CCUNAME,'') NOT IN ('ePIN','Reverse_ePIN','Rectify_ePIN','JaewWallet','Reverse_JaewWallet','Rectify_JaewWallet')))
       ) T1_HOL
CROSS JOIN 
       (SELECT COALESCE(SUM(RFLL_HOL_SALE_AMT),0) AS AMNT_T3
        FROM  ${DB_AGG}.CLSTR_DAIL_PP_HOL
        WHERE RFLL_DT = DATE '${DATA_DATE}'
       ) AS TGT;
")

ksh ${PATH_ENGINE}/Ebiz_OLAP_ValidateSQL.ksh ${PROCESS_NAME} ${DATA_DATE} "${VALID_QUERY}" "${MSG}"
if [ $? -ne 0 ]
then
  CheckFlag="N"
fi

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

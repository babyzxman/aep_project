#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_BILL_BILL_MNTH_BILL_RLOR_001.sh
# Parameter      :
# Project        :
# Area           : Billing
# Summary period :
# Author         : Naruebej H.
# Date Created   : 2020-11-06
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_BILL_Configuration.ksh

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

MSG="RECONCILE DATA (BILL_PERD=${PREV_MNTH_ID}, BILL_CYC_ID=${CycleNo})"

## RECONCILE DATA
VALID_QUERY=$(echo "
SELECT MIN(CASE WHEN ABS(TGT.BAL_AMT - SRC.BAL_AMT) > 10 THEN 'N' ELSE 'Y' END) AS VALID_FLAG
FROM (SELECT BILL_PERD
            ,CO_TYPE_CD
            ,BILL_CYC_ID
            ,ACCT_ID
            ,SUM(CAST(BILL_ROLLOVER_BEF_AMT AS DEC(38,6)) 
                 + CAST(BILL_ROLLOVER_AFT_AMT AS DEC(38,6)) 
                 + CAST(BILL_ROLLOVER_ADD_AMT AS DEC(38,6)) 
                 + CAST(BILL_ROLLOVER_USG_AMT AS DEC(38,6)) 
                 + CAST(BILL_ROLLOVER_ADJ_AMT AS DEC(38,6)) 
                 + CAST(BILL_ROLLOVER_BAL_AMT AS DEC(38,6))) AS BAL_AMT
      FROM ${DB_AGG}.MNTH_BILL_RLOR
      WHERE BILL_PERD = '${PREV_MNTH_ID}' 
      AND BILL_CYC_ID = '${CycleNo}'
      GROUP BY 1,2,3,4
     ) AS TGT
FULL JOIN
     (SELECT BDI.BILL_MTH_VAL AS BILL_PERD
            ,DVBS.CO_PARTY_ID AS CO_TYPE_CD
            ,BD.BILL_CYC_ID
            ,DVBS.ACCT_ID
            ,SUM(CAST(BEGIN_BAL_AMT AS DEC(38,6)) 
                 + CAST(END_BAL_AMT AS DEC(38,6)) 
                 + CAST(BAL_ACRD_AMT AS DEC(38,6)) 
                 + CAST(BAL_CONS_AMT AS DEC(38,6)) 
                 + CAST(BAL_ADJ_AMT AS DEC(38,6)) 
                 + CAST(BAL_AMT AS DEC(38,6))) AS BAL_AMT
      FROM  ${DB_COMMON}.USG_T_DEFND_VAL_BAL_SUM AS DVBS
      INNER JOIN ${DB_COMMON}.BILL_D_BILL_DAY_INSTC AS BDI 
      ON    DVBS.BILL_DAY_INSTC_ID = BDI.BILL_DAY_INSTC_ID
      INNER JOIN ${DB_BASE}.DEF_BILL_DAY AS BD 
      ON    BDI.BILL_DAY_ID = BD.BILL_DAY
      WHERE BDI.BILL_MTH_VAL = '${PREV_MNTH_ID}'
      AND   BD.BILL_CYC_ID = '${CycleNo}'
      GROUP BY 1,2,3,4
     ) AS SRC
ON   TGT.BILL_PERD = SRC.BILL_PERD
AND  TGT.CO_TYPE_CD = SRC.CO_TYPE_CD
AND  TGT.ACCT_ID = SRC.ACCT_ID
AND  TGT.BILL_CYC_ID = SRC.BILL_CYC_ID ;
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

#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_USAGE_USAGE_MNTH_BILL_USAG_DETL_001.sh
# Parameter      :
# Project        :
# Area           : Usage
# Summary period :
# Author         : Sunisa N.
# Date Created   : 2021-03-17
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_SUB_Configuration.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh $(basename $0) <PROCESS_NAME> <DATA_DATE>"
  exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

## -- GET CYCLE NO
Func_Bill_Cycle ${DATA_DATE}
if [ ${BC_CYCLE_NO} -eq 0 ]
then
  echo "ERROR: Invalid CYCLE_NO = ${BC_CYCLE_NO}, Please recheck date parameter"
  exit 1
fi

CYCLE_NO=${BC_CYCLE_NO}
PREV_MONTH_ID=$(date -d "${DATA_DATE} - 30 day" +'%Y%m')

CheckFlag="Y"

## VALIDATE DATA
MSG="RECONCILE : SRC IS EQUAL TO TGT"

VALID_QUERY=$(echo "
--------------------------------------------------------------------------
-- PROCESS RECONCILE DATA FROM SOURCE AND TARGET
--------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_SRC_USG
 ON COMMIT PRESERVE ROWS AS
SELECT
      ${PREV_MONTH_ID} AS BILL_PERD
      ,CHRG.CHRGD_SBSCRPN_ID AS CHRG_SBSCRPN_ID
      ,SUM(CAST(ZEROIFNULL(CHRG.AFTR_DISC_AMT) AS DEC(18,4))) AS AFTR_DISC_AMT
FROM  ${DB_STAGE}.USAGE_MNTH_BILL_USAG_DETL AS CHRG
GROUP BY 1,2
SEGMENTED BY HASH (CHRG_SBSCRPN_ID) ALL NODES;

SELECT CAST(COUNT(*) AS BIGINT) FROM VOL_SRC_USG;

CREATE LOCAL TEMPORARY TABLE VOL_RECONCILE
 ON COMMIT PRESERVE ROWS AS
SELECT
       COALESCE(SRC.BILL_PERD, TGT.BILL_PERD) AS BILL_PERD
      ,COALESCE(SRC.CHRG_SBSCRPN_ID, TGT.CHRG_SBSCRPN_ID) AS CHRG_SBSCRPN_ID
      ,SRC.AFTR_DISC_AMT AS SRC_AFTR_DISC_AMT
      ,TGT.AFTR_DISC_AMT AS TGT_AFTR_DISC_AMT
FROM
(
SELECT
       BILL_PERD
      ,CHRG_SBSCRPN_ID
      ,SUM(AFTR_DISC_AMT) AS AFTR_DISC_AMT
FROM  ${DB_TRG}.MNTH_BILL_USAG_DETL
WHERE BILL_PERD = '${PREV_MONTH_ID}'
AND   BILL_CYC_ID = '${CYCLE_NO}'
GROUP BY 1,2
) AS TGT
FULL JOIN
(
SELECT
       BILL_PERD
      ,CHRG_SBSCRPN_ID
      ,AFTR_DISC_AMT
FROM  VOL_SRC_USG
) AS SRC
ON    TGT.BILL_PERD = SRC.BILL_PERD
AND   TGT.CHRG_SBSCRPN_ID = SRC.CHRG_SBSCRPN_ID
WHERE ABS( TGT.AFTR_DISC_AMT - SRC.AFTR_DISC_AMT ) > 10
LIMIT 10 ;

SELECT * FROM VOL_RECONCILE;

SELECT CASE WHEN COUNT(*) > 0 THEN THROW_ERROR('Failure 9999 : SRC IS NOT EQUAL TO TGT') END
FROM VOL_RECONCILE;

DROP TABLE IF EXISTS ${DB_STAGE}.IUSAGE_MNTH_BILL_USAG_DETL;
DROP TABLE IF EXISTS ${DB_STAGE}.USAGE_MNTH_BILL_USAG_DETL;

--------------------------------------------------------------------------
--END PROCESS RECONCILE DATA FROM SOURCE AND TARGET
--------------------------------------------------------------------------

")

## declare an array variable
set -A arr_QUERY "${VALID_QUERY}" 

## now loop through the above array
for EXEC_QUERY in "${arr_QUERY[@]}"
do
    echo "${EXEC_QUERY}"

    cmdSql=$(echo "${EXEC_QUERY}" | sed -z 's/\n/ /g')

    Result_Query=$(vsql -At -c "${cmdSql}" 2>&1 )

    RETURN_CODE=$?

    echo "Result_Query = [${Result_Query}]"

    sleep 1

    if [ ${RETURN_CODE} -ne 0 ]
    then
        echo "ERR: PostValidate is False"
        echo "ERR: $MSG"
        exit 1

    else
        echo "INF: PostValidate is Success"
    fi
    echo "-------------------------------------------------------------"

done

##-- CHECK PROCESS AS OF PREVIOUS BUSINESS DATE
#ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${PROCESS_NAME} ${PREV_DATA_DATE}
#if [ $? -ne 0 ]
#then
#CheckFlag="N"
#fi

if [ ${CheckFlag} = "N" ]
then
    exit 1
fi


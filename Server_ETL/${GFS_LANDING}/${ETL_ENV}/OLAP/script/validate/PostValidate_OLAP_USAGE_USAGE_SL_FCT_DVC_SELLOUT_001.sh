##########################################################################################
# Script Name    : PostValidate_OLAP_USAGE_USAGE_SL_FCT_DVC_SELLOUT_001.sh
# Parameter      :
# Project        :
# Area           : USAGE
# Summary period :
# Author         : Suebsakul A.
# Date Created   : 2025-01-27
##########################################################################################
#. ${HOME}/setpath.sh
#. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PostValidate_OLAP_USAGE_USAGE_SL_FCT_DVC_SELLOUT_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

# PREV_DATA_DATE=$(date -d "${DATE_DATE} - 1 day" +'%Y-%m-%d')

# echo $PREV_DATA_DATE

CheckFlag="Y"

#DTAC_APP     define % more then 99.XX%, Target/Source
#FB_AUTO_FLEX define % more then 15.XX%, Target/Source

VALID_QUERY=$(echo "
SELECT CASE WHEN COUNT(1)>0 THEN 'N' ELSE 'Y' END
FROM (
        SELECT
                DOCUMENT_DT
                ,SUM(SOURCE) AS SUM_SOURCE
                ,SUM(TARGET) AS SUM_TARGET
                ,CASE
                        WHEN SRC = 'DTN'     AND (SUM(TARGET) / SUM(SOURCE) * 100) >= 99 THEN True
                        ELSE False
                END AS PASSED_VERIFY
        FROM (
                SELECT 'DTN' AS SRC, DOCUMENT_DATE as DOCUMENT_DT ,COUNT(*) AS SOURCE, 0 AS TARGET
                FROM ${DB_AGG}.DAIL_SELL_OUT_IMEI
                WHERE DOCUMENT_DATE = '${DATA_DATE}'::DATE
                GROUP BY SRC, DOCUMENT_DATE
                UNION
                SELECT 'DTN' AS SRC , DOCUMENT_DT, 0 AS SOURCE, COUNT(1) AS TARGET
                FROM ${DB_AGG}.SL_FCT_DVC_SELLOUT
                WHERE DOCUMENT_DT = '${DATA_DATE}'::DATE
                GROUP BY SRC, DOCUMENT_DT
        ) T
        GROUP BY
                SRC,DOCUMENT_DT
) VERIFY
WHERE PASSED_VERIFY = False;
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

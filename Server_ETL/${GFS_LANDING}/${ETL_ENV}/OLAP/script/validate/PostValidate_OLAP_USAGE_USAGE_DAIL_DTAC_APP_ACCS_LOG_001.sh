##########################################################################################
# Script Name    : PostValidate_OLAP_USAGE_USAGE_DAIL_DTAC_APP_ACCS_LOG_001.sh
# Parameter      :
# Project        :
# Area           : USAGE
# Summary period :
# Author         : Aman.M
# Date Created   : 2020-11-20
##########################################################################################
#. ${HOME}/setpath.sh
#. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

#if [ $# -ne 2 ]
#then
#  echo "usage: ksh PostValidate_OLAP_USAGE_USAGE_DAIL_DTAC_APP_ACCS_LOG_001.sh <PROCESS_NAME> <DATA_DATE>"
#fi

#PROCESS_NAME=$1
DATE_DATE="$1"


PREV_DATA_DATE=$(date -d "${DATE_DATE} - 1 day" +'%Y-%m-%d')

echo $PREV_DATA_DATE

CheckFlag="Y"

SQL_QUERY= `vsql -qtc "SELECT COUNT(1)
FROM
(
SELECT
        COALESCE(A.AS_OF_DATE, B.AS_OF_DATE) AS AS_OF_DATE
        ,(A.NTRNS) AS PREV_NTRNS
        ,(B.NTRNS) AS CURR_NTRNS
        ,COALESCE(ABS((B.NTRNS - A.NTRNS) / CAST(A.NTRNS AS DEC(18,2))) * 100, 100) AS PERCENT_DIFF
FROM
(
        SELECT
                DATE '${DATE_DATE}' AS AS_OF_DATE
                ,SUM(NTRNS) AS NTRNS
        FROM DTPVTC.DAIL_DTAC_APP_ACCS_LOG
        WHERE DAY_ID = cast('${DATE_DATE}' as timestamp) - 1
) AS A
FULL OUTER JOIN
(
        SELECT
                DATE '${DATE_DATE}' AS AS_OF_DATE
                ,SUM(NTRNS) AS NTRNS
        FROM DTPVTC.DAIL_DTAC_APP_ACCS_LOG
        WHERE DAY_ID = '${DATE_DATE}'
) AS B
        ON A.AS_OF_DATE = B.AS_OF_DATE
WHERE COALESCE(ABS((B.NTRNS - A.NTRNS) / CAST(A.NTRNS AS DEC(18,2))) * 100, 100) < 20 
) AS AA;"|awk '{print $1}' | head -1`

echo "$SQL_QUERY"

if [ "$SQL_QUERY" = 1 ]
then
	echo "aaaaaaa"
fi

if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

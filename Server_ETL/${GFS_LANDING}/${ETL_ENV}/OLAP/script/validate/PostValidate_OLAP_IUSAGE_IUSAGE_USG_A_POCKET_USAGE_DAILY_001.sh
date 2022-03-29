#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_IUSAGE_IUSAGE_USG_A_POCKET_USAGE_DAILY_001.sh
# Parameter      :
# Project        : AEP
# Area           : IUsage
# Summary period :
# Author         : Chutima K.
# Date Created   : 2021-03-30
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_IUSAGE_Configuration.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PostValidate_OLAP_IUSAGE_IUSAGE_USG_A_POCKET_USAGE_DAILY_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

DATA_DT=$(date -d "${DATA_DATE}" +'%Y-%m-%d')

## Check Source Ready
CheckFlag=""

### Check data has been completed run entirely month ###

SQL_STATE="
select DIFF_NTWK_ACTY_CHRG_AMT as diff_amt
from (    
	   SELECT ZEROIFNULL(A.NTWK_ACTY_CHRG_AMT) - ZEROIFNULL(B.NTWK_ACTY_CHRG_AMT) AS DIFF_NTWK_ACTY_CHRG_AMT
		FROM
		(
			   SELECT
					   DATA_DT
					  ,SUM(NTWK_ACTY_CHRG_AMT) AS NTWK_ACTY_CHRG_AMT
			   FROM ${DB_COMMON}.USG_A_USAGE_DAILY WHERE DATA_DT = '${DATA_DT}'
			   AND NTWK_ACTY_CHRG_AMT <> 0
			   GROUP BY 1
		) AS A
		INNER JOIN
		(
		 SELECT
			 DATA_DT
			 ,SUM(A.SUB_ACCT_CHRG_AMT) AS NTWK_ACTY_CHRG_AMT
		 FROM ${DB_COMMON}.USG_A_POCKET_USAGE_DAILY AS A
		 WHERE A.DATA_DT = '${DATA_DT}'
		   AND A.POCK_CD IN ('2000', '2200','3000')
		   AND A.SUB_ACCT_CHRG_AMT <> 0
		 GROUP BY 1
		 ) AS B
		ON A.DATA_DT = B.DATA_DT   
) t
"
echo "### query ### ${SQL_STATE}"

DIFF_AMT=$(impala --quiet -d "${DB_COMMON}" -q "${SQL_STATE}" |tail -2 |head -1|awk -F'|' '{print $2}')

echo "### no of rec ### ${DIFF_AMT}"

if [ ${DIFF_AMT} -gt 1000 ]
then
ERROR_MSG="${ERROR_MSG}### ERROR: Please check different charge amount from table ${DB_COMMON}.USG_A_USAGE_DAILY and ${DB_COMMON}.USG_A_POCKET_USAGE_DAILY "
exit 1
else
echo "### Validate completed ###"
fi

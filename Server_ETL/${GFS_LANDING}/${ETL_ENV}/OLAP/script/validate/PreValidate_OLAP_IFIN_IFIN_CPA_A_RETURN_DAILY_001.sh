#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_IFIN_IFIN_CPA_A_RETURN_DAILY_001.sh
# Parameter      : 
# Project        : 
# Area           : Finanace
# Summary period : 
# Author         : Puvadee I.
# Date Created   : 2020-12-23
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh

if [ $# -ne 2 ]
then
  echo "usage: ksh PreValidate_OLAP_IFIN_IFIN_CPA_A_RETURN_DAILY_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
HDATE_DATE=$(date -d "${DATA_DATE}" +'%Y-%m-%d')

## Check Source Ready
CheckFlag="Y"

SrcTable="
DWO_CBS_CDR_FILL_FEE
DIM_CBS_ACCOUNT_TYPE
DIM_CBS_FEEID
"
echo "${SrcTable}"|grep .|grep -v ^#|\
while read Table
do
  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
  if [ $? -ne 0 ]
  then
    CheckFlag="N"
  fi
done



#Check HOURLY_ID process
hourlyTable="
DWO_CBS_CDR_FILL_FEE
"
echo "${hourlyTable}"|grep .|grep -v ^#|\
while read Table
do
  SQL_STATE="
  SELECT COUNT(*) AS HOURLY_ID
  FROM (  
		SELECT 
			DISTINCT SUBSTR(TIMESTAMPX , 9,2) AS HOURLY_ID
		FROM DTPHTO."${Table}"
		WHERE FILE_DATE = '${HDATE_DATE}'
  ) T"
  
  SQL_DUPSTM="
    SELECT
    CASE WHEN COUNT(*) = 0 THEN 'Y' ELSE 'N' END
    FROM  (
        SELECT
            CONCAT('FILLFEE','_',NVL(CHARGINGPARTYNUMBER,''),'_',NVL(TIMESTAMPX,''),'_',NVL(CAST(SERIALNO AS STRING),'')) AS TXN_KEY_ID
        FROM   DTPHTO."${Table}"
        WHERE   FILE_DATE  = '${HDATE_DATE}'
        GROUP BY 1
        HAVING COUNT(*) > 1
    ) AS T"

err_impala=${PATH_LOG}/${AREA}/err_impala_${PROCESS_NAME}_${DATA_DATE}.err; > $err_impala
CheckResult=$( impala --quiet -q "${SQL_STATE}" 2>>$err_impala |tail -2|head -1 |awk '{print $2}')
NO_OF_RCRD=$(echo $CheckResult |cut -f1 -d'|')

CheckDupResult=$( impala --quiet -q "${SQL_DUPSTM}" 2>>$err_impala |tail -2|head -1 |awk '{print $2}')
DUP_FLG=$(echo $CheckDupResult |cut -f1 -d'|')

  if [ -s $err_impala ];
   then
     echo "[$(date +'%Y-%m-%d %H:%M:%S')]: ERR: Impala execute fail, please find log $err_impala"
     exit 1
  fi

  if [ ${NO_OF_RCRD} -lt 24 ]
  then
	  ERROR_MSG="${ERROR_MSG}[$(date '+%Y-%m-%d %H:%M:%S')]: ERROR:  Please check data from table DTPHTO."${Table}" did not completed run for entirely hourly: Total run: ${NO_OF_RCRD} hourly(s), Expected: 24 hourly\n"
	  IS_COMPLETED="${IS_COMPLETED}|N"
   else
   echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Check Hourly table DTPHTO."${Table}" ... completed"
	  IS_COMPLETED="${IS_COMPLETED}|Y"
  fi

  if [ ${DUP_FLG} = "N" ]
  then
	  ERROR_MSG="${ERROR_MSG}[$(date '+%Y-%m-%d %H:%M:%S')]: ERROR:  Please check table DTPHTO."${Table}" has duplicated data\n"
	  IS_COMPLETED="${IS_COMPLETED}|N"
   else
   echo "[$(date '+%Y-%m-%d %H:%M:%S')]: INFO: Check duplicate table DTPHTO."${Table}" ... completed"
	  IS_COMPLETED="${IS_COMPLETED}|Y"
  fi


done


## Check monthly have entirely data
if [ $( echo "${IS_COMPLETED}" |grep -c N ) -gt 0 ]
then
	echo -e ${ERROR_MSG}
	CheckFlag="N"
fi


if [ ${CheckFlag} = "N" ]
then
  exit 1
fi

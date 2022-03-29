#!/bin/bash
##########################################################################################
# Script Name    : PreValidate_OLAP_IUSAGE_IUSAGE_BS_USG_CSITE_WEEK_USAGE_001.sh
# Parameter      :
# Project        :
# Area           : IUSAGE
# Summary period :
# Author         : Thanyalak S.
# Date Created   : 2021-04-22
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
#. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_IUSAGE_Configuration.ksh

if [ $# -ne 2 ]
then
	echo "usage: ksh PreValidate_OLAP_IUSAGE_IUSAGE_BS_USG_CSITE_WEEK_USAGE_001.sh <PROCESS_NAME> <DATA_DATE>"
fi

PROCESS_NAME=$1
DATA_DATE=$2

PREV_DATA_DATE=$(date -d "${DATA_DATE} - 1 day" +'%Y%m%d')
PREV_DATA_DATE7=$(date -d "${DATA_DATE} - 7 day" +'%Y%m%d')
NEXT_DATE_DATE=$(date -d "${DATA_DATE} + 1 day" +'%Y%m%d')

## Check Source Ready
CheckFlag="Y"
ERROR_MSG=''
IS_COMPLETED='N'
STATR_DT=''
END_DATE=''

### Check data has been completed run entirely month ###
CHECK_DATE=$(echo "${DATA_DATE}" |awk 'BEGIN {OFS="-"} {print substr($1,1,4), substr($1,5,2), substr($1,7,2)}')
CHECK_PREV_DATE=$(echo "${PREV_DATA_DATE7}" |awk 'BEGIN {OFS="-"} {print substr($1,1,4), substr($1,5,2), substr($1,7,2)}')
CHECK_NEXT_DATE=$(echo "${NEXT_DATE_DATE}" |awk 'BEGIN {OFS="-"} {print substr($1,1,4), substr($1,5,2), substr($1,7,2)}')

vSQL_VALIDATE="
select count(distinct NTWK_ACTY_START_DT) as NTWK_ACTY_START_DT
FROM DTPHTC.USG_A_USAGE_DAILY AS NARU
WHERE NARU.CALL_NATION   IN ('Domestic', 'International')
AND NARU.CALL_TYPE_GRP IN ('Voice', 'DATA')
AND NARU.process_name like 'cbs%'
AND NARU.NTWK_ACTY_START_DT BETWEEN '${CHECK_PREV_DATE}' AND '${CHECK_DATE}'
AND NARU.DATA_DT            BETWEEN '${CHECK_PREV_DATE}' AND '${CHECK_NEXT_DATE}'
"
err_impala=${PATH_LOG}/${AREA}/err_impala_${PROCESS_NAME}_${DATA_DATE}.err; > $err_impala
CheckResult=$( impala --quiet -q "${vSQL_VALIDATE}" 2>>$err_impala |tail -2|head -1 |awk '{print $2}' )
NO_OF_RCRD=$(echo $CheckResult |cut -f1 -d'|')

#NO_OF_RCRD=`vsql -qtc "${CheckResult}" |awk '{print $1}' | head -1`

if [ ${NO_OF_RCRD} -le 7 ]
then
   echo "ERROR:  Please check data from table DTPHTC.USG_A_USAGE_DAILY"
        IS_COMPLETED="${IS_COMPLETED}|N"
else
        IS_COMPLETED="Y"
fi
#done

if [ $( echo "${IS_COMPLETED}" |grep -c N ) -gt 0 ]
then
        echo -e ${ERROR_MSG}
        CheckFlag="N"
fi

##########################################################################################
# Check Source T1-ODS.
##########################################################################################
#for Table in DWR_IUSAGE_PARTNER_PROFILE OB_REVN_SHRE_LOG_BILL_DTL IUSAGE_D_PRODUCT_SERVICE
#do
#  ksh ${PATH_ENGINE}/Ebiz_OLAP_Check_ODS_Source.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
#  if [ $? -ne 0 ]
#  then
#    CheckFlag="N"
#  fi
#done

##########################################################################################
# Check Source T2-SCD or T2-Wipro.
#for Table in 
#do
#  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${DATA_DATE}
#  if [ $? -ne 0 ]
#  then
#    CheckFlag="N"
#  fi
#done

##########################################################################################
# Check Previous date run completed.
##########################################################################################
#for Table in IUSAGE_BS_USG_CSITE_WEEK_USAGE
#do
#  ksh ${PATH_ENGINE}/Ebiz_OLAP_CheckJobs_Status.ksh ${PROCESS_NAME} ${DATA_DATE} ${Table} ${PREV_DATA_DATE}
#if [ $? -ne 0 ]
#then
#    CheckFlag="N"
#  fi
#done

if [ ${CheckFlag} = "N" ]
then
exit 1
fi




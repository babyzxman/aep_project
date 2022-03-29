#!/bin/ksh
#=================================================================================================
# SCRIPT NAME  : Export_OB_BM_FRM_REVN.sh
# DESCRIPTION  : Provide the Outbound file of Postpaid subscriber have Platinum Blue privilege by Revenue 
# AUTHOR       : Wasan P.
# CREATED DATE : 2015-07-13
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
# 2017-06-05   : Sunisa N.        - Q101377 : Modify segment name from Premium to Blue Member
# 2019-10-22   : Watcharin Ko.    - Q109301 : Modify segment name from  Blue Member to Platinum Blue
#=================================================================================================


#-- Get Varible Parameter --#
. ~${LOGNAME}/EDW.cfg

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc


TOTAL_ROWS=0

Usage()
{
  echo "usage: ${PROGNAME} [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]"
}

if [ $# -eq 6 ]
then
  PROCESS_NAME=$1
  DB=$2
  TABLE_NAME=$3
  EXPORT_FILE_NAME=$4
  LOG_FILE_EXPORT=$5
  BUSINESSDATE=$6
else
  Usage
  return 9
fi

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Database_Component.inc


# ================================================================================== #
# Export Path Name: /PROD/EDW/OUTPUT/DTAC_REWARD/REGS_LIFECARE                       #                                                                                              #
# Export File Name: BM_FRM_REVN_YYYYMMDD.txt                                   #
# ================================================================================== #

YYYYMMDD=`date +'%Y%m%d'`
OutFileName=BM_FRM_REVN_${YYYYMMDD}.log
FullFileName=${PathName}BM_FRM_REVN_${YYYYMMDD}.txt
EXPORT_FILE_NAME=${FullFileName}

ExpQry="
SELECT 
  COALESCE(CAST(CUST_NUMB AS VARCHAR(255)),'')
  , COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',SUBR_NUMB) AS VARCHAR(255)),'')
  , COALESCE(TRIM(TO_CHAR(ADD_MONTHS(TO_CHAR(('${G_MNTH}'||'01')::DATE,'YYYYMMDD')::DATE , 2), 'MMYYYY')),'')
FROM ${TGTVDB}.MNTH_DTAC_RWRD
WHERE MNTH_ID = '${G_MNTH}'
/*AND SEGMENT = 'Premium'*/
/*AND SEGMENT = 'Blue Member'*/
AND SEGMENT    IN ('Blue Member','Platinum Blue')
AND SGMT_BLUE_FLAG = 'N';
"

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
fi

# ======================================================== #
# Purge files                                                                                                                                                                                    #
# ======================================================== #

StartIdx=$(echo "BM_FRM_REVN_" | wc -c)
PurgeYear=`echo ${YYYYMMDD} | cut -c1-4`
PurgeMonth=`echo ${YYYYMMDD} | cut -c5-6`

MnthDiff=$(expr ${PurgeMonth} - 6)

if [ $(expr ${PurgeMonth} - 6) -lt 1 ]; then
    PurgeYear=$(expr ${PurgeYear} - 1)
	if [ $(expr ${PurgeMonth} - 6 + 12) -lt 10 ]; then
	    PurgeMonth="0$(expr ${PurgeMonth} - 6 + 12)"
	else
        PurgeMonth=$(expr ${PurgeMonth} - 6 + 12)
	fi
else
    PurgeMonth="0$(expr ${PurgeMonth} - 6)"
fi

PurgeYearMnth="${PurgeYear}""${PurgeMonth}"

date "+%Y%m%d" -d "${PurgeYearMnth}01" > /dev/null  2>&1
PurgeYearMnthIsValid=$?

if [ "${PurgeYearMnthIsValid}" -eq "0" ]
then
	cd "${PathName}"
	ListDelFile=`ls -1 BM_FRM_REVN_*.txt | awk '{print $1"|"substr($1, "'"${StartIdx}"'", 6) }'`

	for line in ${ListDelFile}
	do
	  FileName=`echo ${line} | cut -d'|' -f1`
	  FileYearMnth=`echo ${line} | cut -d'|' -f2`
	  
	  date "+%Y%m%d" -d "${FileYearMnth}01" > /dev/null  2>&1
	  FileYearMnthIsValid=$?
	  
	  if [ "${FileYearMnthIsValid}" -eq "0" ] && [ "${FileYearMnth}" -le "${PurgeYearMnth}" ]
	  then
	    rm -f ${PathName}${FileName}
		rc=$?
		if [ "${rc}" -eq "0" ]
		then
		    iecho "INF: DELETE DATA  : "${PathName}${FileName}
		fi	
	  fi
	done
fi

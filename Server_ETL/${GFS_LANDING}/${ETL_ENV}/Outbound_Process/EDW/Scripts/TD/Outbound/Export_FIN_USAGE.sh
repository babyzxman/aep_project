#!/bin/ksh
##################################################################################################
#
# DESCRIPTION             : Export_USAGE.sh
# AUTHOR                  : Wichien S.
# CREATED DATE            : 2015-05-21
# USAGE                   : Q90591 Finance pre-defined report (USAGE)
# @WAIT_PROCESS_NAME      : 
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
# 2021-10-26      Watcharin KO.               Add ACCT_CLASS,M2M
# 2022-10-06      Watcharin KO.               Add BCC mail
# 2023-06-15      Kanokwan R.                 Add column HIGHEST_BAND and Add new file with for data related to 5G only
##################################################################################################

#-- Get Varible Parameter --#
. ~${LOGNAME}/EDW.cfg

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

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
 
ACTIVITY_COUNT=0

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Database_Component.inc



BD_Year=`echo ${BUSINESS_DATE} | cut -c1-4`
BD_Month=`echo ${BUSINESS_DATE} | cut -c6-7`
Output_path=$(dirname "${EXPORT_FILE_NAME}")
Output_file="${Output_path}/USAGE_${BD_Year}${BD_Month}.csv"
FullFileName=`echo "${Output_file}"`
Output_5Gfile="${Output_path}/USAGE_5G_${BD_Year}${BD_Month}.csv"

rm -f ${Output_file}

header_file="MNTH_ID,ACCT_TYPE,ACCT_CLASS,M2M,COMP_CODE,DATA_BAND,HIGHEST_BAND_USED,SUM_MB,NO_SURB"

ExpQry=`echo "
SELECT '${header_file}' AS '';

SELECT
COALESCE(CAST(USG.MNTH_ID AS VARCHAR(50)),'')    || ',' ||
COALESCE(CAST(USG.ACCT_TYPE AS VARCHAR(50)),'')    || ',' ||
COALESCE(CAST(USG.ACCT_CLASS AS VARCHAR(50)),'')    || ',' ||
COALESCE(CAST(CASE WHEN USG.CUST_SRVC_TYPE = 'not M2M' THEN 'non M2M' ELSE USG.CUST_SRVC_TYPE END AS VARCHAR(50)),'') || ',' ||
COALESCE(CAST(USG.COMP_CODE AS VARCHAR(50)),'')    || ',' ||
COALESCE(CAST(USG.DATA_BAND AS VARCHAR(50)),'')    || ',' ||
COALESCE(CAST(USG.HIGHEST_BAND_USED AS VARCHAR(50)),'')    || ',' ||
COALESCE(TO_CHAR(USG.SUM_MB ,'FM999999999990.9990'),'')    || ',' ||
COALESCE(CAST(USG.NO_SURB AS VARCHAR(50)),'')    AS ''
FROM
(
    SELECT
        MNTH_ID,
        CASE ACCT_TYPE_CD WHEN 0 THEN 'PREPAID' WHEN 1 THEN 'POSTPAID' ELSE 'N/A' END AS ACCT_TYPE ,
        CASE ACCT_CLASS_CD WHEN 'I' THEN 'Individual' WHEN 'C' THEN 'Corporate' WHEN 'S' THEN 'SME' ELSE 'Individual' END AS ACCT_CLASS,
        CUST_SRVC_TYPE,
        CASE COMP_CD WHEN 10 THEN 'DTAC' WHEN 20 THEN 'DTN' ELSE 'OTHER' END AS COMP_CODE,
        DATA_BAND,
        CASE ACCT_CLASS_CD WHEN 'I' THEN 1 WHEN 'C' THEN 2 WHEN 'S' THEN 3 ELSE 1 END AS SEQ,
        HIGHEST_BAND AS HIGHEST_BAND_USED,
        SUM(SUM_KB/1024) AS SUM_MB,
        COUNT(DISTINCT SUBR_ID) AS NO_SURB
    FROM ${DB_AGG}.OB_FIN_ACTL_VOL
    WHERE MNTH_ID = '${G_MNTH}'
    AND HIGHEST_BAND_FLAG = 'Y'
    GROUP BY 1,2,3,4,5,6,7,8
)AS USG
ORDER BY ACCT_TYPE DESC,COMP_CODE,CUST_SRVC_TYPE,SEQ ASC;
"`


# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${Output_file}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}
echo $RETURN_CODE
if [ ${RETURN_CODE} -ne 0 ]
then
    if [ ${TOTAL_ROWS} -eq 0 ]
    then
        iecho "Remark: There are no data in selection. ::" | tee -a ${LOGFILE}
        return 9
    else
        iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
        iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
        return 9
    fi
else
    if ! [ -s ${Output_file} ]
    then
        iecho "ERR: File size 0 byte" | tee -a ${LOGFILE}
        return 9
    fi

rm -f ${Output_5Gfile}

header_file_5G="MNTH_ID,ACCT_TYPE,ACCT_CLASS,M2M,COMP_CODE,DATA_BAND,SUM_MB,NO_SURB"

ExpQry5G=`echo "
SELECT '${header_file_5G}' AS '';

SELECT
COALESCE(CAST(USG.MNTH_ID AS VARCHAR(50)),'')    || ',' ||
COALESCE(CAST(USG.ACCT_TYPE AS VARCHAR(50)),'')    || ',' ||
COALESCE(CAST(USG.ACCT_CLASS AS VARCHAR(50)),'')    || ',' ||
COALESCE(CAST(CASE WHEN USG.CUST_SRVC_TYPE = 'not M2M' THEN 'non M2M' ELSE USG.CUST_SRVC_TYPE END AS VARCHAR(50)),'') || ',' ||
COALESCE(CAST(USG.COMP_CODE AS VARCHAR(50)),'')    || ',' ||
COALESCE(CAST(USG.DATA_BAND AS VARCHAR(50)),'')    || ',' ||
COALESCE(TO_CHAR(USG.SUM_MB ,'FM999999999990.9990'),'')    || ',' ||
COALESCE(CAST(USG.NO_SURB AS VARCHAR(50)),'')    AS ''
FROM
(
    SELECT
        VOL.MNTH_ID,
        CASE VOL.ACCT_TYPE_CD WHEN 0 THEN 'PREPAID' WHEN 1 THEN 'POSTPAID' ELSE 'N/A' END AS ACCT_TYPE ,
        CASE VOL.ACCT_CLASS_CD WHEN 'I' THEN 'Individual' WHEN 'C' THEN 'Corporate' WHEN 'S' THEN 'SME' ELSE 'Individual' END AS ACCT_CLASS,
        VOL.CUST_SRVC_TYPE,
        CASE VOL.COMP_CD WHEN 10 THEN 'DTAC' WHEN 20 THEN 'DTN' ELSE 'OTHER' END AS COMP_CODE,
        VOL.DATA_BAND,
        CASE VOL.ACCT_CLASS_CD WHEN 'I' THEN 1 WHEN 'C' THEN 2 WHEN 'S' THEN 3 ELSE 1 END AS SEQ,
        SUM(USG5G.DATA_KB/1024) AS SUM_MB,
        COUNT(DISTINCT VOL.SUBR_ID) AS NO_SURB

    FROM ${DB_AGG}.OB_FIN_ACTL_VOL VOL
    INNER JOIN ${DB_AGG}.DAIL_USG_5G USG5G
    ON VOL.SUBR_ID = USG5G.SUBR_ID
    AND VOL.MNTH_ID = CAST(TO_CHAR(USG5G.CALL_DT,'YYYYMM') AS INT)
    WHERE VOL.MNTH_ID = '${G_MNTH}'
    AND VOL.HIGHEST_BAND_FLAG = 'Y'
    GROUP BY 1,2,3,4,5,6,7
)AS USG
ORDER BY ACCT_TYPE DESC,COMP_CODE,CUST_SRVC_TYPE,SEQ ASC;
"`

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry5G}" -ef "${Output_5Gfile}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}
echo $RETURN_CODE
if [ ${RETURN_CODE} -ne 0 ]
then
    if [ ${TOTAL_ROWS} -eq 0 ]
    then
        iecho "Remark: There are no data in selection. ::" | tee -a ${LOGFILE}
        return 9
    else
        iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
        iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
        return 9
    fi
else
    if ! [ -s ${Output_5Gfile} ]
    then
        iecho "ERR: File size 0 byte" | tee -a ${LOGFILE}
        return 9
    fi

#================ Email =====================
SUBJECT_MAIL="Monthly Finance pre-defined report(USAGE) as of ${BD_Year}-${BD_Month}"
#mutt -s "${SUBJECT_MAIL}" -a ${Output_file} -c ${MAIL_FIN_PRE_DEFINED} < /dev/null

#MAIL_FIN_PRE_DEFINED="manthana.thongkam@dtac.co.th,thanid.thampaisarn@dtac.co.th"
#MAIL_FIN_PRE_DEFINED="watcharin.kn@diserve.co.th"
#MAIL_FIN_PRE_DEFINED_CC="watcharin.kn@diserve.co.th"

echo "SUBJECT : ${SUBJECT_MAIL}" | tee -a ${LOGFILE}
echo "TO : ${MAIL_FIN_PRE_DEFINED}" | tee -a ${LOGFILE}
echo "CC : ${MAIL_FIN_PRE_DEFINED_CC}" | tee -a ${LOGFILE}
echo "BCC : ${MAIL_FIN_PRE_DEFINED_BCC}" | tee -a ${LOGFILE}

cd /gfs_landing1/dtac/OLAP
mutt -s "${SUBJECT_MAIL}" -c "${MAIL_FIN_PRE_DEFINED_CC}" -b "${MAIL_FIN_PRE_DEFINED_BCC}" ${MAIL_FIN_PRE_DEFINED} -a ${Output_file} -a ${Output_5Gfile} < /dev/null

RETURN_CODE=$?
echo $RETURN_CODE

    Purge_file="${Output_path}"
    PurgeLog="$Output_path}/MEDIAN_USAGE_REMOVE_LOG.log"
    PurgeYear=`echo ${BUSINESS_DATE} | cut -c1-4`
    PurgeMonth=`echo ${BUSINESS_DATE} | cut -c6-7`

if [ $(expr ${PurgeMonth} - 4) -lt 1 ]; then
    PurgeYear=$(expr ${PurgeYear} - 1)
    PurgeMonth=$(expr ${PurgeMonth} - 4 + 12)
    Purge_file="${Purge_file}USAGE_${PurgeYear}${PurgeMonth}.csv"
else
    if [ $(expr ${PurgeMonth} - 4) -lt 10 ]; then
        PurgeMonth="0$(expr ${PurgeMonth} - 4)"
        Purge_file="${Purge_file}MEDIAN_${PurgeYear}${PurgeMonth}.csv"
    else
        PurgeMonth=$(expr ${PurgeMonth} - 4)
        Purge_file="${Purge_file}MEDIAN_${PurgeYear}${PurgeMonth}.csv"
    fi
fi

    if [ -f ${Purge_file} ]; then
        rm -f ${Purge_file}
        iecho "${Purge_file} removed." | tee -a ${PurgeLog}
        iecho "SEE REMOVE FILE LOG : ${PurgeLog}"
    fi
    return 0
fi
fi

#!/bin/ksh
##################################################################################################
#
# DESCRIPTION             : Export_MEDIAN.sh
# AUTHOR                  : Wichien S.
# CREATED DATE            : 2015-05-21
# USAGE                   : Q90591 Finance pre-defined report (MEDIAN)
# @WAIT_PROCESS_NAME      : 
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
# 2021-10-26      Watcharin KO.               Add ACCT_CLASS,M2M
# 2022-10-06      Watcharin KO.               Add BCC mail
##################################################################################################

#-- Get Varible Parameter --#
. ~${LOGNAME}/EDW.cfg

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

#-- Get Group Mail --#
. ${TDENV}/EDW/CONF/TD/Group_User.cfg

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
Output_file="${Output_path}/MEDIAN_${BD_Year}${BD_Month}.csv"
FullFileName="${Output_file}"

rm -f ${Output_file}

header_file="MNTH_ID,ACCT_TYPE,ACCT_CLASS,M2M,MEDIAN_MB"

ExpQry=`echo "
SELECT '${header_file}' AS '';

SELECT
COALESCE(CAST(USG.MNTH_ID AS VARCHAR(50)),'')   || ',' ||
COALESCE(CAST(USG.ACCT_TYPE AS VARCHAR(50)),'') || ',' ||
COALESCE(CAST(USG.ACCT_CLASS AS VARCHAR(50)),'') || ',' ||
COALESCE(CAST(CASE WHEN USG.CUST_SRVC_TYPE = 'not M2M' THEN 'non M2M' ELSE USG.CUST_SRVC_TYPE END AS VARCHAR(50)),'') || ',' ||
COALESCE(TO_CHAR(USG.MEDIAN_MB ,'FM9999999990.9990'),'') AS ''
FROM (
   /*Normal Case*/
    SELECT *
    FROM (
         SELECT
            MNTH_ID,
            CASE ACCT_TYPE_CD WHEN 0 THEN 'PREPAID' WHEN 1 THEN 'POSTPAID' ELSE 'N/A' END AS ACCT_TYPE ,
            CASE ACCT_CLASS_CD WHEN 'I' THEN 'Individual' WHEN 'C' THEN 'Corporate' WHEN 'S' THEN 'SME' ELSE 'Individual' END AS ACCT_CLASS,
            CUST_SRVC_TYPE,
            CASE ACCT_CLASS_CD WHEN 'I' THEN 1 WHEN 'C' THEN 2 WHEN 'S' THEN 3 ELSE 4 END AS SEQ,
            1 AS NUM,
            (MEDIAN(SUM_KB) OVER(PARTITION BY MNTH_ID,ACCT_TYPE_CD,ACCT_CLASS_CD,CUST_SRVC_TYPE))/1024 AS MEDIAN_MB
         FROM ${DB_AGG}.OB_FIN_ACTL_VOL
         WHERE MNTH_ID = '${G_MNTH}'
         ) AS T
    GROUP BY 1,2,3,4,5,6,7
    UNION ALL
    SELECT *
    FROM (
         SELECT
            MNTH_ID,
            'ALL' AS ACCT_TYPE ,
            'ALL' AS ACCT_CLASS ,
            'ALL' AS CUST_SRVC_TYPE ,
            2 AS SEQ,
            2 AS NUM,
            (MEDIAN(SUM_KB) OVER(PARTITION BY MNTH_ID))/1024 AS MEDIAN_MB
         FROM ${DB_AGG}.OB_FIN_ACTL_VOL
         WHERE MNTH_ID = '${G_MNTH}'
         ) AS T
    GROUP BY 1,2,3,4,5,6,7
    UNION ALL
   /*Special Case*/
    SELECT *
    FROM (
         SELECT
            MNTH_ID,
            CASE ACCT_TYPE_CD WHEN 0 THEN 'PREPAID' WHEN 1 THEN 'POSTPAID' ELSE 'N/A' END AS ACCT_TYPE ,
            'ALL' AS ACCT_CLASS ,
            'ALL' AS CUST_SRVC_TYPE ,
            5 AS SEQ,
            3 AS NUM,
            (MEDIAN(SUM_KB) OVER(PARTITION BY MNTH_ID,ACCT_TYPE_CD))/1024 AS MEDIAN_MB
         FROM ${DB_AGG}.OB_FIN_ACTL_VOL
         WHERE MNTH_ID = '${G_MNTH}'
         ) AS T
    GROUP BY 1,2,3,4,5,6,7
    UNION ALL
    SELECT *
    FROM (
         SELECT
            MNTH_ID,
            CASE ACCT_TYPE_CD WHEN 0 THEN 'PREPAID' WHEN 1 THEN 'POSTPAID' ELSE 'N/A' END AS ACCT_TYPE ,
            'ALL' AS ACCT_CLASS ,
            CUST_SRVC_TYPE ,
             6 AS SEQ,
            4 AS NUM,
            (MEDIAN(SUM_KB) OVER(PARTITION BY MNTH_ID,CUST_SRVC_TYPE))/1024 AS MEDIAN_MB
         FROM ${DB_AGG}.OB_FIN_ACTL_VOL
         WHERE MNTH_ID = '${G_MNTH}'
         AND ACCT_TYPE_CD = 1
         ) AS T
    GROUP BY 1,2,3,4,5,6,7
    UNION ALL
    SELECT *
    FROM (
         SELECT
            MNTH_ID,
            'All' ACCT_TYPE ,
            'ALL' AS ACCT_CLASS ,
             CUST_SRVC_TYPE ,
            7 AS SEQ,
            5 AS NUM,
            (MEDIAN(SUM_KB) OVER(PARTITION BY MNTH_ID,CUST_SRVC_TYPE))/1024 AS MEDIAN_MB
         FROM ${DB_AGG}.OB_FIN_ACTL_VOL
         WHERE MNTH_ID = '${G_MNTH}'
         AND CUST_SRVC_TYPE = 'not M2M'
         ) AS T
    GROUP BY 1,2,3,4,5,6,7
    UNION ALL
    SELECT *
    FROM (
         SELECT
            MNTH_ID,
            CASE ACCT_TYPE_CD WHEN 0 THEN 'PREPAID' WHEN 1 THEN 'POSTPAID' ELSE 'N/A' END AS ACCT_TYPE ,
            'ALL' AS ACCT_CLASS ,
            CUST_SRVC_TYPE ,
            8 AS SEQ,
            6 AS NUM,
            (MEDIAN(SUM_KB) OVER(PARTITION BY MNTH_ID,CUST_SRVC_TYPE))/1024 AS MEDIAN_MB
         FROM ${DB_AGG}.OB_FIN_ACTL_VOL
         WHERE MNTH_ID = '${G_MNTH}'
         AND ACCT_TYPE_CD = 0
         ) AS T
    GROUP BY 1,2,3,4,5,6,7
    ) AS USG
ORDER BY NUM ASC , ACCT_TYPE DESC ,CASE CUST_SRVC_TYPE WHEN 'All' THEN 3 WHEN 'M2M' THEN 1 ELSE 2 END ASC ,SEQ ASC;
"`

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${Output_file}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}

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

#================ Email =====================
SUBJECT_MAIL="Monthly Finance pre-defined report(MEDIAN) as of ${BD_Year}-${BD_Month}"
#mutt -s "${SUBJECT_MAIL}" -a ${Output_file} -c ${MAIL_FIN_PRE_DEFINED_CC} ${MAIL_FIN_PRE_DEFINED} < /dev/null

#MAIL_FIN_PRE_DEFINED="manthana.thongkam@dtac.co.th, thanid.thampaisarn@dtac.co.th"
#MAIL_FIN_PRE_DEFINED="watcharin.kn@diserve.co.th"
#MAIL_FIN_PRE_DEFINED_CC="watcharin.kn@diserve.co.th"

echo "SUBJECT : ${SUBJECT_MAIL}" | tee -a ${LOGFILE}
echo "TO      : ${MAIL_FIN_PRE_DEFINED}" | tee -a ${LOGFILE}
echo "CC      : ${MAIL_FIN_PRE_DEFINED_CC}" | tee -a ${LOGFILE}
echo "BCC     : ${MAIL_FIN_PRE_DEFINED_BCC}" | tee -a ${LOGFILE}
echo "Output  : ${Output_file}" | tee -a ${LOGFILE}

mutt -s "${SUBJECT_MAIL}" -c "${MAIL_FIN_PRE_DEFINED_CC}" -b "${MAIL_FIN_PRE_DEFINED_BCC}" ${MAIL_FIN_PRE_DEFINED} -a ${Output_file} < /dev/null

RETURN_CODE=$?
echo $RETURN_CODE

# Purge file 
    Purge_file="${Output_file}"

    PurgeLog="$Output_path}/MEDIAN_USAGE_REMOVE_LOG.log"
    PurgeYear=`echo ${BUSINESS_DATE} | cut -c1-4`
    PurgeMonth=`echo ${BUSINESS_DATE} | cut -c6-7`

    if [ $(expr ${PurgeMonth} - 4) -lt 1 ]; then
    PurgeYear=$(expr ${PurgeYear} - 1)
    PurgeMonth=$(expr ${PurgeMonth} - 4 + 12)
    Purge_file="${Purge_file}MEDIAN_${PurgeYear}${PurgeMonth}.csv"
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

    return 0;
fi


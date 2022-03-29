#!/bin/ksh
##################################################################################################
# SCRIPT NAME      :
# DESCRIPTION      : export file to landing zone for commission
# AUTHOR           : Kosin Y
# CREATED DATE     : 2021-04-28
##################################################################################################
# CHANGED REVISION
# 2021-07-07 : Change .sql To .sh and Convert encoding
# Wasin P.	2021-12-20 : adding DTAC ID
##################################################################################################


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
# Export Path Name: /gfs_landing1/OUTPUT/DGT/                                        #
# Export File Name: dtacapp_DAU_YYYYMMDD.csv                                         #
# ================================================================================== #

    ExpQry="
            --Header
            SELECT 
            'DTAC_ID'
            ,'DAY_ID'
            ,'SUBR_ID'
            ,'CURR_SBSCRPN_ID'
            ,'CUST_NUMB'
            ,'ACCT_TYPE'
            ,'REC_START_DT'
            ,'FRST_LOG_ON'
            ,'LAST_LOG_ON'
            ,'TTYPE'
            ,'DATE_DIFF'
            ,'encrypted_MSISDN'
            ;
            
             --DATA
            SELECT 
                COALESCE(TO_CHAR(A.DTAC_ID),'') AS DTAC_ID
                ,COALESCE(TO_CHAR(A.DAY_ID,'YYYY-MM-DD'),'')
                ,COALESCE(TO_CHAR(A.SUBR_ID),'') 
                ,COALESCE(TO_CHAR(A.CURR_SBSCRPN_ID),'') 
                ,COALESCE(TO_CHAR(A.CUST_NUMB),'') 
                ,COALESCE(TO_CHAR(CASE 
                    WHEN A.ACCT_TYPE_CD = 1 THEN 'Postpaid' 
                    WHEN A.ACCT_TYPE_CD = 0 THEN 'Prepaid' 
                    ELSE 'N/A' 
                END),'')  AS ACCT_TYPE
                ,COALESCE(TO_CHAR(Cast(B.REC_START_DT AS DATE),'YYYY-MM-DD'),'')  AS REC_START_DT
                ,COALESCE(TO_CHAR(B.FRST_LOG_ON,'YYYY-MM-DD'),'') 
                ,COALESCE(TO_CHAR(B.LAST_LOG_ON,'YYYY-MM-DD'),'') 
                ,COALESCE(TO_CHAR(CASE 
                    WHEN A.DAY_ID = B.REC_START_DT  AND A.DAY_ID = B.FRST_LOG_ON THEN 'New' 
                    ELSE 'Return' 
                END),'')  AS TTYPE
                ,COALESCE(TO_CHAR(CASE 
                    WHEN A.DAY_ID = B.REC_START_DT AND A.DAY_ID = B.FRST_LOG_ON THEN 0 
                    WHEN (A.DAY_ID - C.DAY_ID) IS NULL THEN 99 
                    ELSE (A.DAY_ID - C.DAY_ID)
                END),'')  AS DATE_DIFF
                ,COALESCE(TO_CHAR(A.SUBR_NUMB),'') 
            FROM ${OLPDB}.DAIL_DTAC_APP_ACCS_LOG AS A 
            LEFT JOIN ${OLPDB}.DIM_DTAC_APP AS B
                ON A.CURR_SBSCRPN_ID = B.CURR_SBSCRPN_ID
            LEFT JOIN  (
                SELECT 
                    CURR_SBSCRPN_ID
                    ,Max(DAY_ID) AS DAY_ID
                FROM ${OLPDB}.DAIL_DTAC_APP_ACCS_LOG 
                WHERE DAY_ID < DATE '${BUSINESSDATE}'
                GROUP BY 1
            ) AS C
                ON A.CURR_SBSCRPN_ID = C.CURR_SBSCRPN_ID
            WHERE A.DAY_ID = DATE '${BUSINESSDATE}'
            AND A.CURR_SBSCRPN_ID IS NOT NULL ; 
    "

    # ======================================================== #
    # Call FastExport Mode for Export data from Teradata table #
    # ======================================================== #
    . ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}.tmp" -lf "${LOG_FILE_EXPORT}"
 
    RETURN_CODE=$?
    TOTAL_ROWS=$(expr ${TOTAL_ROWS:-0} + ${ACTIVITY_COUNT:-0} )

    if [ ${RETURN_CODE} -ne 0 ]
    then
      iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
      iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
      return 9
    fi

    # ======================================================== #
    # Convert character set to unicode #                       #
    # ======================================================== #

    ##for unicode supported version
    #SSH_HOSTNAME="10.94.9.26"   #NICKEL7
    SSH_HOSTNAME="nickel7"
    #SSH_HOSTNAME="10.89.88.205" #NICKEL17
    CURR_USR=$(ps -o user= -p $$ | awk '{print $1}')

    #scp  ${EXPORT_FILE_NAME}.tmp ${CURR_USR}@${SSH_HOSTNAME}:${PathName}
    xfile=$(file ${EXPORT_FILE_NAME}.tmp  | awk '{print $2}')
    iecho $xfile
    # Comment by G-Able disapble ssh remote command iconv to local iconver 2020-09-29
    # ssh ${CURR_USR}@${SSH_HOSTNAME} "iconv -f ISO885911 -t UTF16 ${EXPORT_FILE_NAME}.tmp > ${EXPORT_FILE_NAME}"
    #iconv -f ISO885911 -t UTF16 ${EXPORT_FILE_NAME}.tmp > ${EXPORT_FILE_NAME}

    iconv -f iso-8859-11 -sc -t utf-8 -sc ${EXPORT_FILE_NAME}.tmp > ${EXPORT_FILE_NAME}
    #iconv -f utf-8 -sc -t utf-16 ${EXPORT_FILE_NAME}.utf8 > ${EXPORT_FILE_NAME}
    if [ $? -ne 0 ]
    then
       iecho "ERR: Convert file ${EXPORT_FILE_NAME}.tmp to ${EXPORT_FILE_NAME} failed" | tee -a ${LOGFILE}
       rm -f ${EXPORT_FILE_NAME}.tmp
       #rm - ${EXPORT_FILE_NAME}.utf8
    else
       rm -f ${EXPORT_FILE_NAME}.tmp
       #rm - ${EXPORT_FILE_NAME}.utf8
       #echo "OMR_AnalyticData_POST_${YYYYMM}_${FILE_NO}.txt|${ACTIVITY_COUNT}" > ${EXPORT_CTRL_FILE_NAME}
    fi
ACTIVITY_COUNT=${TOTAL_ROWS}

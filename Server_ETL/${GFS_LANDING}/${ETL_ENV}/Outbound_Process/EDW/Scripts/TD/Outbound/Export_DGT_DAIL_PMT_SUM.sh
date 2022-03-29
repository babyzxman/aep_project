#!/bin/ksh
##################################################################################################
# SCRIPT NAME      :
# DESCRIPTION      : export file to landing zone for commission
# AUTHOR           : Kosin Y
# CREATED DATE     : 2021-04-28
##################################################################################################
# CHANGED REVISION
# 2021-06-22 : Change .sql To .sh and Convert encoding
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
# Export File Name: payment_Other_YYYYMMDD.csv                                       #
# ================================================================================== #

    ExpQry="
            --Header
            SELECT 
            'DTAC_ID'
            ,'PAID_DATE'
            ,'CHANNEL'
            ,'SUB_CHANNEL'
            ,'PMT_BANK_CD'
            ,'PMT_BANK_NM'
            ,'PMT_LOC_NM'
            ,'CHANNEL_GROUP'
            ,'SUBCHANNEL_GROUP'
            ,'TRANSACTIONS'
            ,'USERS'
            ,'PAYMENT_AMOUNT'
            
            ;
            
            --DATA
            SELECT
                 COALESCE(TO_CHAR(NULL),'') AS DTAC_ID 
            	,COALESCE(TO_CHAR(PAID_DATE),'')  
            	,COALESCE(TO_CHAR(CHNL_NM),'')
            	,COALESCE(TO_CHAR(CHNL_DESC),'')
            	,COALESCE(TO_CHAR(PMT_BANK_CD),'')
            	,COALESCE(TO_CHAR(PMT_BANK_NM),'')
            	,COALESCE(TO_CHAR(PMT_LOC_NM),'')
            	,COALESCE(TO_CHAR(CASE 
            		WHEN PMT_BANK_CD = '318' THEN 'Digital'
            		WHEN PMT_BANK_CD = '918' AND CHNL_NM LIKE 'ARGUI%' THEN 'Digital'
            		WHEN upper(CHNL_DESC) =  'DTAC APP' THEN 'Digital' 
            	 	ELSE 'Other'
            	END),'') AS CHANNEL_GROUP
            	,COALESCE(TO_CHAR(CASE 
            		WHEN PMT_BANK_CD = '318' AND CHNL_NM  LIKE 'Mobile App Credit Card%'  THEN 'Payment on app'
            		WHEN PMT_BANK_CD = '318' AND CHNL_NM  LIKE 'Mobile App Debit Card%' THEN 'Payment on app'
            		WHEN PMT_BANK_CD = '318' AND CHNL_NM  LIKE 'Mobile App internet banking%'  THEN 'Payment on app'
            		WHEN CHNL_NM LIKE 'Mobile App Saving Account%' THEN 'Payment on app'
            		WHEN PMT_BANK_CD = '318' AND CHNL_NM   LIKE 'eService Debit Card%'  THEN 'Payment on web'  
            		WHEN PMT_BANK_CD = '318' AND CHNL_NM   LIKE  'Quick pay Credit Card%' THEN 'Payment on web'  
            		WHEN PMT_BANK_CD = '318' AND CHNL_NM   LIKE  'Quick pay Debit Card%'  THEN 'Payment on web'  
            		WHEN PMT_BANK_CD = '318' AND CHNL_NM  LIKE   'eService Credit Card%'  THEN 'Payment on web'  
            		WHEN PMT_BANK_CD = '318' AND CHNL_NM LIKE 'Auto Pay (RC)%' THEN 'AutoPay'  
            		WHEN PMT_BANK_CD = '318' AND CHNL_NM LIKE 'ARGUI%' THEN 'Other digital' 
            		WHEN PMT_BANK_CD = '918' AND CHNL_NM LIKE 'ARGUI%' THEN 'Other digital' 
            		ELSE 'Other' 
            	END),'') AS SUBCHANNEL_GROUP 
            	,COALESCE(TO_CHAR(COUNT(*)),'')
            	,COALESCE(TO_CHAR(COUNT(DISTINCT SBSCRPN_ID)),'')
            	,COALESCE(TO_CHAR(SUM(PAID_AMNT::DECIMAL(18,2))),'')
            FROM ${OLPDB}.DAIL_PMT
            WHERE CAST(PAID_DATE AS DATE) = DATE '${BUSINESSDATE}'  
            GROUP BY 1,2,3,4,5,6,7,8,9 ; 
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

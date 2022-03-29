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
# Export File Name: reward_Other_YYYYMMDD.csv                                        #
# ================================================================================== #

    ExpQry="
            --Header
            SELECT 
            'DTAC_ID'
			,'REDEMP_DT'
            ,'CMPGN_ID'
            ,'CNDTN_ID'
            ,'PROD_RSLT_TYPE'
            ,'USSD_CMD'
            ,'CHNL_CD'
            ,'TEL_TYPE'
            ,'CUST_TYPE'
            ,'ATMPT_NO'
            ,'STAT'
            ,'ERR_DESC'
            ,'CMPGN_DESC'
            ,'REDEEM_TYPE_ID'
            ,'REDEEM_TYPE_DESC'
            ,'CMPGN_TYPE_ID'
            ,'CMPGN_TYPE_DESC'
            ,'SUB_CAT_ID'
            ,'SUB_CAT_DESC'
            ,'PRNTR_ID'
            ,'PRNTR_DESC'
            ,'REDEEM_TRANSACTIONS'
            ,'USER'
            ;
            
            --DATA
             SELECT
                COALESCE(TO_CHAR(null),'') AS DTAC_ID
				,COALESCE(TO_CHAR(A.REDEMP_DT,'YYYY-MM-DD'),'')
            	,COALESCE(TO_CHAR(A.CMPGN_ID),'')
            	,COALESCE(TO_CHAR(A.CNDTN_ID),'')
            	,COALESCE(TO_CHAR(A.PROD_RSLT_TYPE),'')
            	,COALESCE(TO_CHAR(A.USSD_CMD),'')
            	,COALESCE(TO_CHAR(A.CHNL_CD),'')
            	,COALESCE(TO_CHAR(A.TEL_TYPE),'')
            	,COALESCE(TO_CHAR(A.CUST_TYPE),'')
            	,COALESCE(TO_CHAR(A.ATMPT_NO),'')
            	,COALESCE(TO_CHAR(A.STAT),'')
            	,COALESCE(TO_CHAR(A.ERR_DESC),'')
            	,COALESCE(TO_CHAR(B.CMPGN_DESC),'')
            	,COALESCE(TO_CHAR(B.REDEEM_TYPE_ID),'')
            	,COALESCE(TO_CHAR(B.REDEEM_TYPE_DESC),'')
            	,COALESCE(TO_CHAR(B.CMPGN_TYPE_ID),'')
            	,COALESCE(TO_CHAR(B.CMPGN_TYPE_DESC),'')
            	,COALESCE(TO_CHAR(B.SUB_CAT_ID),'')
            	,COALESCE(TO_CHAR(B.SUB_CAT_DESC),'')
            	,COALESCE(TO_CHAR(B.PRNTR_ID),'')
            	,COALESCE(TO_CHAR(B.PRNTR_DESC),'')
            	,COALESCE(TO_CHAR(COUNT(*)),'')
            	,COALESCE(TO_CHAR(COUNT(DISTINCT A.SBSCRPN_ID)),'')
            FROM ${OLPDB}.DAIL_USSD_COUPON_REDEMP AS A 
            LEFT JOIN ${OLPDB}.IM_USSD_MAST_CAMPAIGN AS B
            	ON A.CMPGN_ID = B.CMPGN_ID
            	AND A.CNDTN_ID = B.CNDTN_ID
            	AND A.USSD_CMD = B.USSD_CMD
            WHERE CAST(REDEMP_DT AS DATE) = DATE '${BUSINESSDATE}'
            GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21 ; 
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

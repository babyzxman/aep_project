#!/bin/ksh
##################################################################################################
# SCRIPT NAME      :
# DESCRIPTION      : export file to landing zone for commission
# AUTHOR           : Kosin Y
# CREATED DATE     : 2021-04-28
##################################################################################################
# CHANGED REVISION
# Someone               2021-07-07 : Change .sql To .sh and Convert encoding
# Wasin P.	            2021-12-20 : adding DTAC ID
# Naruebej H.           2022-12-15 : Add Response Code => 'PT.200.001.0004','PT.200.001.0003','PT.200.001.0002','PT.200.001.0001'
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
# Export File Name: MDD_YYYYMMDD.csv                                                 #
# ================================================================================== #

    ExpQry="
            --Header
            SELECT 
            'DTAC_ID'
            ,'DAY_ID'
            ,'SUBR_ID'
            ,'CURR_SBSCRPN_ID'
            ,'MNTH'
            ,'PACK_CODE'
            ,'PACK_NM'
            ,'APP_ID'
            ,'APP_NAME'
            ,'PARTNER_NAME'
            ,'CMP_FLAG'
            ,'RESPONSE_CODE'
            ,'RESPONSE_DESC'
            ,'ACCT_TYPE'
            ,'ACTION'
            ,'PRICE'
            ,'NTRNS'
            ;
             
            --DATA
            SELECT
                COALESCE(TO_CHAR(DTID.DTAC_ID),'') AS DTAC_ID
                ,COALESCE(TO_CHAR(A.DAY_ID,'YYYY-MM-DD'),'')
                ,COALESCE(TO_CHAR(A.SUBR_ID),'')
                ,COALESCE(TO_CHAR(A.CURR_SBSCRPN_ID),'')
                ,COALESCE(To_Char(A.DAY_ID,'YYYYMM'),'') AS MNTH
                ,COALESCE(TO_CHAR(A.PACK_CODE),'')
                ,COALESCE(TO_CHAR(C.PACK_NM),'')
                ,COALESCE(TO_CHAR(B.APP_ID),'')
                ,COALESCE(TO_CHAR(B.APP_NAME),'')
                ,COALESCE(TO_CHAR(B.PARTNER_NAME),'')
                ,COALESCE(TO_CHAR(A.CMP_FLAG),'')
                ,COALESCE(TO_CHAR(A.RESPONSE_CODE),'')
                ,COALESCE(TO_CHAR(CASE WHEN A.RESPONSE_CODE  IN  ('B-UPS-71059' ,'BUPS71059','PT.200.001.0004')  THEN  'Condition fail : Subscriber number suspend by credit limit' 
                      WHEN A.RESPONSE_CODE  IN  ('B-UPS-71058' ,'BUPS71058','PT.200.001.0003')  THEN  'Subscriber number suspend by dunning' 
                      WHEN A.RESPONSE_CODE  IN  ('B-UPS-71057' ,'BUPS71057','PT.200.001.0002')  THEN  'Condition fail : Subscriber number suspend by operator (OM)' 
                      WHEN A.RESPONSE_CODE  IN  ('B-UPS-71043' ,'BUPS71043','PT.200.001.0001')  THEN  'Subscriber number is available of usage less than 90 days'  
                      ELSE A.RESPONSE_DESC 
                END),'') AS RESPONSE_DESC
                ,COALESCE(TO_CHAR(CASE WHEN A.ACCT_TYPE_CD = '1' THEN 'Postpaid' 
                      WHEN A.ACCT_TYPE_CD = '0' THEN 'Prepaid' 
                      ELSE 'Prepaid'
                END),'') AS ACCT_TYPE
                ,COALESCE(TO_CHAR(A.ACTION),'') 
                ,COALESCE(TO_CHAR(CAST(A.PRICE AS INT)),'') AS PRICE
                ,COALESCE(TO_CHAR(Cast(A.NTRNS AS INT)),'') AS NTRNS
            FROM ${OLPDB}.DAIL_MDD_OFFER_LOG AS A 
            LEFT JOIN ${ODSVRDB}.DWR_MDD_APP_MASTER_HIST AS B
                ON A.APP_ID = B.APP_ID 
                AND A.DAY_ID BETWEEN Cast(B.RCRD_STRT_DT AS DATE) AND Cast(B.RCRD_END_DT AS DATE)
            LEFT JOIN ${OLPDB}.MAPP_PACK AS C 
                ON '02'||A.PACK_CODE = C.OFFER_ID 
            LEFT JOIN (SELECT SBSCRPN_ID
                              ,DTACID AS DTAC_ID
                    FROM  ${DB_BASE}.DWR_MDD_DTAC_ID_DAILY_DATA DCID
                    LIMIT 1 OVER(PARTITION BY DCID.SBSCRPN_ID ORDER BY DCID.TIMESTAMP DESC)) AS DTID
            ON DTID.SBSCRPN_ID = A.CURR_SBSCRPN_ID 
            WHERE 1=1
            AND A.DAY_ID = DATE '${BUSINESSDATE}'
             ;
    "
####### process error #########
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

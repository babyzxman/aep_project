#!/bin/ksh
##################################################################################################
# SCRIPT NAME      :
# DESCRIPTION      : export file to landing zone for commission
# AUTHOR           : Kosin Y
# CREATED DATE     : 2021-04-28
##################################################################################################
# CHANGED REVISION
# 2021-07-07 : Change .sql To .sh and Convert encoding
# Wasin P.	2021-12-22 : adding DTAC ID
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
# Export File Name: topping_YYYYMMDD.csv                                             #
# ================================================================================== #

    ExpQry="
            --Header
            SELECT 
            'DTAC_ID'
            ,'DT'
            ,'MNTH'
            ,'SUBR_ID'
            ,'SBSCRPN_ID'
            ,'ACCT_TYPE'
            ,'PKG_CD'
            ,'PKG_NM'
            ,'PKG_GRP'
            ,'SIM_TYPE'
            ,'SALE_TYPE'
            ,'AOU_GRP'
            ,'CHNL_SYSTEM'
            ,'ACCT_CLASS'
            ,'CHNL'
            ,'CHNL_GRP'
            ,'CHNL_CAT'
            ,'SUB_CHNL'
            ,'TOPPING_BY'
            ,'PRTNR_CHNL'
            ,'APP_ID'
            ,'APP_NAME'
            ,'REVN'
            ;
            
            --DATA
            SELECT 
                    COALESCE(TO_CHAR(DTID.DTAC_ID),'') AS DTAC_ID
                    ,COALESCE(TO_CHAR(A.DT,'YYYY-MM-DD'),'')
                    ,COALESCE(TO_CHAR(A.DT ,'YYYYMM'),'') AS MNTH_ID
                    ,COALESCE(TO_CHAR(A.SUBR_ID),'')
                    ,COALESCE(TO_CHAR(A.SBSCRPN_ID),'')
                    ,COALESCE(TO_CHAR(A.ACCT_TYPE),'')
                    ,COALESCE(TO_CHAR(A.PKG_CD),'')
                    ,COALESCE(TO_CHAR(A.PKG_NM),'')
                    ,COALESCE(TO_CHAR(A.PKG_GRP),'')
                    ,COALESCE(TO_CHAR(A.SIM_TYPE),'')
                    ,COALESCE(TO_CHAR(A.SALE_TYPE),'')
                    ,COALESCE(TO_CHAR(A.AOU_GRP),'')
                    ,COALESCE(TO_CHAR(A.CHNL_SYSTEM),'')
                    ,COALESCE(TO_CHAR(CASE 
                        WHEN A.ACCT_CLASS_CD = 'I' THEN 'Indy' 
                        WHEN A.ACCT_CLASS_CD = 'S' THEN 'SME' 
                        WHEN A.ACCT_CLASS_CD = 'C' THEN 'Corporate' 
                        ELSE 'N/A' 
                    END),'') AS ACCT_CLASS
                    ,COALESCE(TO_CHAR(CASE 
                        WHEN A.CHNL_CAT = 'Digital' THEN 'Digital' ELSE 'Other' 
                    END),'') AS  CHNL
                    ,COALESCE(A.CHNL_GRP,'') AS CHNL_GRP
                    ,COALESCE(TO_CHAR(CASE 
                        WHEN A.CHNL_CAT = 'CMT+CMP' THEN 'USSD*222*500' 
                        WHEN A.CHNL_CAT = 'System'  AND A.ACCT_CLASS_CD = 'I'  THEN 'Recurring+Others'
                        WHEN A.CHNL_CAT =  'USSD' AND A.ACCT_CLASS_CD = 'I' THEN 'USSD*103*104' 
                        WHEN A.CHNL_CAT = 'Retail Sales'  AND A.ACCT_CLASS_CD = 'I'  THEN   'Retail Sales'
                        ELSE A.CHNL_CAT 
                    END),'') AS CHNL_CAT
                    ,COALESCE(TO_CHAR(CASE 
                        WHEN A.CHNL_CAT = 'Digital' AND A.PRTNR_CHNL = 'dtac app' AND A.ACCT_CLASS_CD = 'I' THEN 'DTAC APP' 
                        WHEN A.CHNL_CAT = 'Digital' AND A.PRTNR_CHNL IN ( 'ddch','Promo-End','SMS','SMS - Prepaid BTL','SMS Postpaid BTL') AND A.ACCT_CLASS_CD = 'I' THEN 'SMS'
                        WHEN A.CHNL_CAT = 'Digital' AND A.PRTNR_CHNL IN ( 'dtac eservice','dtac web','Online community','SEM') AND A.ACCT_CLASS_CD = 'I' THEN 'WEB'
                        WHEN A.CHNL_CAT = 'Digital' AND A.PRTNR_CHNL IN ( 'dtac online MG','facebook','Line BC') AND A.ACCT_CLASS_CD = 'I' THEN 'SOCIAL MEDIA'
                        WHEN A.CHNL_CAT = 'Digital' AND A.ACCT_CLASS_CD = 'I' AND A.PRTNR_CHNL = 'NA'     THEN 'DTAC APP'       
                        WHEN A.CHNL_CAT = 'Digital' AND A.ACCT_CLASS_CD IN ('I','S','C') AND A.PRTNR_CHNL <>  'NA'   THEN  'Other digital'       
                        WHEN A.CHNL_CAT <> 'Digital' AND A.ACCT_CLASS_CD IN ('I','S','C')  THEN  'N/A'
                        ELSE PRTNR_CHNL 
                    END),'') AS SUB_CHNL
                    ,COALESCE(TO_CHAR(A.TOPPING_BY),'')
                    ,COALESCE(TO_CHAR(A.PRTNR_CHNL),'')
                    ,COALESCE(TO_CHAR(A.MDD_APP_ID),'') AS APP_ID
                    ,COALESCE(TO_CHAR(B.APP_NAME),'')
                    ,COALESCE(TO_CHAR(A.REVN_AMT::DECIMAL(18,4)),'') AS REVN   
                FROM ${OLPDB}.FCT_DAIL_TOPPING AS A
                LEFT JOIN ${ODSVRDB}.DWR_MDD_APP_MASTER_HIST AS B
                    ON A.MDD_APP_ID = B.APP_ID 
                    AND A.CHRG_DTTM BETWEEN B.RCRD_STRT_DT AND B.RCRD_END_DT 
                LEFT JOIN (SELECT SBSCRPN_ID
                              ,DTACID AS DTAC_ID
                    FROM  ${DB_BASE}.DWR_MDD_DTAC_ID_DAILY_DATA DCID
                    LIMIT 1 OVER(PARTITION BY DCID.SBSCRPN_ID ORDER BY DCID.TIMESTAMP DESC)) AS DTID
                ON DTID.SBSCRPN_ID = A.SBSCRPN_ID
                WHERE A.DT = DATE '${BUSINESSDATE}'
                AND A.REVN_AMT <> 0
                AND (
                        Upper(A.PKG_NM) NOT LIKE '%INSTALLMENT%'
                        AND Upper(A.PKG_NM) NOT LIKE '%DV_FINANCING%'
                ); 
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

#!/bin/ksh
##################################################################################################
# SCRIPT NAME      :
# DESCRIPTION      : export file to landing zone for commission
# AUTHOR           : Kosin Y
# CREATED DATE     : 2021-04-28
##################################################################################################
# CHANGED REVISION
# 2021-06-22 : Change .sql To .sh and Convert encoding
# Wasin P.	2021-12-21 : adding DTAC ID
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
# Export File Name: refill_Digital_YYYYMMDD.csv                                      #
# ================================================================================== #

    ExpQry="
            --Header
            SELECT 
            'DTAC_ID'
            ,'SUBR_ID'
            ,'SBSCRPN_ID'
            ,'RFLL_DT'
            ,'REFILL_TYPE'
            ,'PROD_SRC_CD'
            ,'GW_PRTN_NM'
            ,'DTR_CHNL'
            ,'TRADE_CHNL_ID'
            ,'CHANNEL'
            ,'DIGITAL_CHANNEL'
            ,'CHNL_DESC'
            ,'PRTNR_CD'
            ,'PRTNR_NM'
            ,'RFLL_AMT'
            ,'RFLL_UNT'
            ;
            
            --DATA
            SELECT 
                COALESCE(TO_CHAR(A.DTAC_ID),'') AS DTAC_ID 
                ,COALESCE(TO_CHAR(A.SUBR_ID),'') as SUBR_ID
                ,COALESCE(TO_CHAR(A.SBSCRPN_ID),'') as SBSCRPN_ID
                ,COALESCE(TO_CHAR(A.RFLL_DT, 'YYYY-MM-DD'),'') AS RFLL_DT
                ,COALESCE(TO_CHAR(A.REFILL_TYPE),'') AS REFILL_TYPE
                ,COALESCE(TO_CHAR(A.PROD_SRC_CD),'') AS PROD_SRC_CD
                ,COALESCE(TO_CHAR(A.GW_PRTN_NM),'') AS GW_PRTN_NM
                ,COALESCE(TO_CHAR(A.DTR_CHNL),'') AS DTR_CHNL
                ,COALESCE(TO_CHAR(A.TRADE_CHNL_ID),'') AS TRADE_CHNL_ID
                ,COALESCE(TO_CHAR(A.CHANNEL),'') AS CHANNEL
                ,COALESCE(TO_CHAR(A.DIGITAL_CHANNEL),'') AS DIGITAL_CHANNEL
                ,COALESCE(TO_CHAR(A.CHNL_DESC),'') AS CHNL_DESC
                ,COALESCE(TO_CHAR(A.PRTNR_CD),'') AS PRTNR_CD
                ,COALESCE(TO_CHAR(A.PRTNR_NM),'') AS PRTNR_NM
                ,COALESCE(TO_CHAR(SUM(CAST(A.RFLL_AMT AS DECIMAL(20,4)))),'')  AS RFLL_AMT
                ,COALESCE(TO_CHAR(SUM(A.RFLL_UNT)),'') AS RFLL_UNT
            FROM
            ( 
                -- E-Channel --
                SELECT
                    'E-Channel/Other' REFILL_TYPE
                    ,DTID.DTAC_ID
                    ,A.RFLL_DT 
                    ,A.SUBR_ID
                    ,A.SBSCRPN_ID
                    ,B.PROD_SRC_CD
                    ,A.GW_PRTN_NM
                    ,A.DTR_CHNL
                    ,A.GW_PRTN_CD AS PRTNR_CD
                    ,(CASE WHEN TRIM(A.GW_PRTN_NM) = '7-11' THEN ' 7-11' ELSE A.GW_PRTN_NM END) AS PRTNR_NM 
                    ,A.TRADE_CHNL_ID
                    ,E.CHNL_DESC
                    ,CAST(
                        CASE 
                          WHEN COALESCE(( A.DTR_CHNL ),'#') = 'dtac Center' AND B.PROD_SRC_CD = '1707' THEN 'Branded'
                          WHEN COALESCE(( A.DTR_CHNL ),'#') = 'Modern Trade' AND B.PROD_SRC_CD = '1707' THEN 'Modern Trade'
                          WHEN COALESCE(( A.DTR_CHNL ),'#') = 'Other' AND B.PROD_SRC_CD = '1707' THEN 'Financial Service'
                          WHEN COALESCE(( A.DTR_CHNL ),'#') = 'Whole Sales' AND B.PROD_SRC_CD = '1706' THEN 'Whole Sales'
                          ELSE 'Other' END AS VARCHAR(30)
                    ) AS CHANNEL 
                    ,CASE WHEN A.TRADE_CHNL_ID = '1048' THEN 'Mobile App / Web' 
                          WHEN GW_PRTN_NM = 'Omise' THEN 'Omise' 
                          WHEN GW_PRTN_NM = 'KIOSK Cash' THEN 'Other'  
                          WHEN (B.PROD_NM = 'Postpaid top up to prepaid' AND E.CHNL_NM = 'eService Indy Postpaid (ESPO)') THEN 'PO2PP@ES'
                          WHEN GW_PRTN_NM IS NULL OR GW_PRTN_NM = '?' THEN 'Other' 
                          ELSE 'Bank' 
                     END AS DIGITAL_CHANNEL 
                    ,CASE 
                        WHEN (B.PROD_NM = 'Postpaid top up to prepaid' AND E.CHNL_NM = 'eService Indy Postpaid (ESPO)') THEN 'Digital' 
                        WHEN GW_PRTN_NM = 'Omise' THEN 'Digital' 
                        WHEN CHNL_DESC LIKE 'Mobile App Saving Account%' THEN 'Digital' 
                        ELSE 'Other' 
                    END AS CHANNEL_GROUP 
                    ,SUM(A.RFLL_OTH_SALE_AMT) AS RFLL_AMT
                    ,SUM(A.RFLL_OTH_SALE_UNT) AS RFLL_UNT  
                FROM  ${OLPDB}.CLSTR_DAIL_PP_OTH AS A
                LEFT JOIN ${OLPDB}.USAG_SEVE_TYPE AS B
                    ON A.RFLL_PROD_ID=B.PROD_ID 
                LEFT JOIN ${OLPDB}.CHNL AS E
                    ON A.TRADE_CHNL_ID = E.CHNL_ID
                LEFT JOIN (SELECT SBSCRPN_ID
                              ,DTACID AS DTAC_ID
                    FROM  ${DB_BASE}.DWR_MDD_DTAC_ID_DAILY_DATA DCID
                    LIMIT 1 OVER(PARTITION BY DCID.SBSCRPN_ID ORDER BY DCID.TIMESTAMP DESC)) AS DTID
                ON DTID.SBSCRPN_ID = A.SBSCRPN_ID
                WHERE A.RFLL_DT = DATE '${BUSINESSDATE}'  
                GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15
            ) AS A 
            WHERE A.CHANNEL_GROUP = 'Digital' 
            GROUP BY  1,2,3,4,5,6,7,8,9,10,11,12,13,14;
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

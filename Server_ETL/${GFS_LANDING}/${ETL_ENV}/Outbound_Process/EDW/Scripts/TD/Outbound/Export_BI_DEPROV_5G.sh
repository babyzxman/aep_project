#!/bin/ksh
##################################################################################################
#
# DESCRIPTION		: Export_BI_DEPROV_5G.sh
# AUTHOR	        : Nattawut K.
# CREATED DATE		: 2021-05-18
# FILE_NAME			: BI_DEPROV_5G_MMYYYY.txt
#-------------------------------------------------------------------------------------------------
##################################################################################################


############ Get Varible Parameter ##########
. ~${LOGNAME}/EDW.cfg

############ Get Configuration file ##########

##### Get Configuration file #####
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc
. ${TDENV}/EDW/CONF/TD/Database_Component.inc

TOTAL_ROWS=0

#PROGNAME=`basename $0`

Usage()
{
        echo "usage: ${PROGNAME} [Process Name][Database Name] [Table Name] [Export File] [Log File] [Business Date] [Split Rows]"
}

if [ $# -ge 6 ];
then
        PROCESS_NAME=$1
        DB=$2
        TABLE_NAME=$3
        EXPORT_FILE=$4
        LOG_FILE_EXPORT=$5
        BUSINESSDATE=$6
        SplitRows=$7
else
        Usage
        return 9
fi

PathName=$(dirname "${EXPORT_FILE}")

LogTemp="${OutboundLogPath}/LOG_${PROCESS_NAME}.temp"
FileTempA="${OutboundLogPath}/File_${PROCESS_NAME}.temp"



#LOGFILE="${ProcessLogPath}/${PROCESS_NAME}.log"
#LOGFILEOutbound="${OutboundLogPath}/${PROCESS_NAME}.log"


Output_path="/gfs_landing1/OUTPUT/5G"

rm -f ${LogTemp} ${FileTempA}



BD_MNTH=`echo ${BUSINESS_DATE} | cut -c6-7`
BD_YEAR=`echo ${BUSINESS_DATE} | cut -c1-4`
BD_DAY=`echo ${BUSINESS_DATE} | cut -c9-10`
MMYYYY=`echo ${BD_MNTH}${BD_YEAR}`
DATE_DATE=`echo ${BUSINESSDATE}`


#### EXPORT file register_mmyyyy.txt #### 
FileName="BI_DEPROV_5G_${MMYYYY}.txt"
#FullFileName="${Output_path}/${FileName}"
FullFileName=`echo "${EXPORT_FILE}"`
OutLogPath="${Output_path}/LOG/"
iFullLogName="${OutLogPath}BI_DEPROV_5G_${MMYYYY}.ctl"
#iFullLogName="${Output_path}/BI_DEPROV_5G_${MMYYYY}.ctl"


if [ ! -d ${OutLogPath} ]
 then      
 
 iecho "INF: Making directory: ${OutLogPath}"   | tee -a ${LOGFILE}

mkdir ${OutLogPath} 

fi

SCRIPT="
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_PACK_5G;
CREATE TABLE ${DB_STAGE}.TEMP_PACK_5G AS (
SELECT *
FROM ${DB_BASE}.DWR_CCB_CS_SPKD_PCN 
WHERE PACK_CODE IN ('37003012' , '31003915') 
AND PACK_STRT_DTTM::date <= LAST_DAY(ADD_MONTHS('${DATE_DATE}', -1)) -- bd = 20220531
AND COALESCE(PACK_END_DTTM,'9999-12-31 23:59:59') >= TIMESTAMP '${DATE_DATE} 23:59:59'
and  EXPR_FLAG = '0' );

DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_USAGE_5G_PRV; 
CREATE TABLE ${DB_STAGE}.TEMP_USAGE_5G_PRV AS  (
SELECT DISTINCT  USG.SBSCRPN_ID 
FROM ${DB_AGG}.DAIL_USG_5G USG
INNER JOIN ${DB_STAGE}.TEMP_PACK_5G PACK
ON USG.SBSCRPN_ID = PACK.SBSCRPN_ID
WHERE DT BETWEEN LAST_DAY(ADD_MONTHS('${DATE_DATE}', -1)) + 1  AND LAST_DAY('${DATE_DATE}')
);

DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_PACK_5G_T1; 
CREATE TABLE ${DB_STAGE}.TEMP_PACK_5G_T1 AS 
SELECT * 
FROM ${DB_STAGE}.TEMP_PACK_5G
WHERE SBSCRPN_ID NOT IN (select SBSCRPN_ID from ${DB_STAGE}.TEMP_USAGE_5G_PRV );

DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_DVC_5G; 
CREATE TABLE ${DB_STAGE}.TEMP_DVC_5G AS (
SELECT A.SBSCRPN_ID,B.IMEI_RNG
FROM ${DB_STAGE}.TEMP_PACK_5G_T1 A
INNER JOIN ${DB_AGG}.SNP_DAIL_SUBR_PROFL B
ON A.SBSCRPN_ID = B.CURR_SBSCRPN_ID
AND B.BUSINESS_DATE BETWEEN LAST_DAY(ADD_MONTHS('${DATE_DATE}', -1)) + 1  AND LAST_DAY('${DATE_DATE}')
LIMIT 1 OVER(PARTITION BY A.SBSCRPN_ID, B.IMEI_RNG ORDER BY B.CURR_DVC_START_DT ) );

DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_DVC_5G_T1; 
CREATE TABLE ${DB_STAGE}.TEMP_DVC_5G_T1 AS (
SELECT  DISTINCT A.SBSCRPN_ID
FROM ${DB_STAGE}.TEMP_DVC_5G A
INNER JOIN  ${DB_AGG}.DIM_DVC B
ON A.IMEI_RNG= B.IMEI_RNG
AND (DVC_5G_700_CAPABLE = 'Yes' OR DVC_5G_2600_CAPABLE = 'Yes')
);

DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_PACK_5G_T2; 
CREATE TABLE ${DB_STAGE}.TEMP_PACK_5G_T2 AS 
SELECT * 
FROM ${DB_STAGE}.TEMP_PACK_5G_T1
WHERE SBSCRPN_ID NOT IN (select SBSCRPN_ID from ${DB_STAGE}.TEMP_DVC_5G_T1 );

DELETE FROM  ${DB_AGG}.PACK_5G_DEPROV WHERE MNTH_ID = TO_CHAR('${DATE_DATE}'::DATE,'YYYYMM');
INSERT INTO  ${DB_AGG}.PACK_5G_DEPROV  (
MNTH_ID
,CUSTOMER_NUMBER
,SUBSCRIBER_NUMBER
,SUBSCRIBER_ACCOUNT_TYPE
,PACKAGE_CODE
,CREATED_DATE
,CREATED_BY
)
SELECT CAST(TO_CHAR('${DATE_DATE}'::DATE,'YYYYMM')AS INT) AS MNTH_ID
,CUST_NUMB AS CUSTOMER_NUMBER
,SUBR_NUMB AS SUBSCRIBER_NUMBER
,CASE WHEN PACK_CODE = '37003012' THEN 'TEL'
	WHEN PACK_CODE = '31003915' THEN 'PRE'
	END AS SUBSCRIBER_ACCOUNT_TYPE  
,PACK_CODE AS PACKAGE_CODE
,cast('${DATE_DATE} 23:59:59' as TIMESTAMP) AS CREATED_DATE
,'BATCHBI' AS CREATED_BY
FROM ${DB_STAGE}.TEMP_PACK_5G_T2;

"
. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi


ExpQry=`echo "

--Data
SELECT COALESCE(CAST(CUSTOMER_NUMBER AS VARCHAR(255)),'') 
,COALESCE(CAST(${DB_BASE}.SECUREACCESS('AlphaNumeric',SUBSCRIBER_NUMBER ) AS VARCHAR(255)),'')
,COALESCE(CAST(SUBSCRIBER_ACCOUNT_TYPE AS VARCHAR(255)),'')
,COALESCE(CAST(PACKAGE_CODE AS VARCHAR(255)),'')
,COALESCE(CAST(CREATED_DATE AS VARCHAR(255)),'')
,COALESCE(CAST(CREATED_BY AS VARCHAR(255)),'')
FROM ${DB_AGG}.PACK_5G_DEPROV
WHERE MNTH_ID = TO_CHAR('${DATE_DATE}'::DATE,'YYYYMM')
;

"`

rm -f ${FullFileName}

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
#-- Export File --#
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${FullFileName}" -lf "${LOG_FILE_EXPORT}"



RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}
#TOTAL_ROWS_INSERT=${ACTIVITY_COUNT}
#iecho "RETURN CODE = ${RETURN_CODE}"
#iecho "TOTAL ROWS = ${ACTIVITY_COUNT}"

 #===========================================================#
    #                   Copy File                               #
    #   Export Path Name: /${TDENV}/EDW/OUTPUT/CMP/             #
    #===========================================================#
    #  CP_PATH_NAME=${TDENV}/EDW/OUTPUT/CMP
     CP_PATH_NAME=${PathName}
     CP_FILE_NAME=BI_DEPROV_5G_${MMYYYY}.txt
     #cp  ${FullFileName}.tmp ${CP_PATH_NAME}${CP_FILE_NAME}
     #rm -f ${FullFileName}*.tmp

    if [ $? -ne 0 ]
    then
       iecho "ERR: Copy file ${FullFileName}.tmp to ${CP_PATH_NAME}${CP_FILE_NAME} failed" | tee -a ${LOGFILE}
       iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
       return 9
    fi

    FileTempA=${CP_PATH_NAME}List_File_Name.temp
    echo ${FullFileName} >> $FileTempA
    chmod 775 ${FullFileName}

    #===========================================================#
    #              Generate Log File                            #
    #   Export Path Name:          #
    #===========================================================#
     CP_LOG_PATH=${PathName}
     CP_LOG_NAME=${FullFileName%.txt}.ctl


     #echo "$(date +'%Y%m%d%H%M%S') ${PROCESS_NAME} ==> ${FILE_SIZE:-0} bytes Unloaded ${ACTIVITY_COUNT:-0} Records" > ${CP_LOG_NAME}
	 echo "${CP_FILE_NAME}|${ACTIVITY_COUNT:-0} " > ${CP_LOG_NAME}

     if [ $? -ne 0 ]
     then
       iecho "ERR: Generate log file ${CP_LOG_NAME} failed" | tee -a ${LOGFILE}
       iecho "ERR: Export log file Fail" | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
       return 9
     fi

    chmod 775 ${CP_LOG_NAME}
    FileTempB=$CP_LOG_PATH/List_Log_File_Name.temp
    echo ${CP_LOG_NAME} >> $FileTempB

#SCRIPT="DROP TABLE IF EXISTS ${DB_STAGE}.VOL_CMP_POST_CMPGN_PRO CASCADE;"
#. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi

#cat  ${FileTempB} >>  ${FileTempA}

ACTIVITY_COUNT=${TOTAL_ROWS}
FullFileName=`cat ${FileTempA} ${FileTempB} | awk '{print $1}'|sort -u`
iFullLogName=`cat ${FileTempB} | awk '{print $1}'|sort -u`
#echo "${FullFileName}"

rm -f ${FileTempA} ${FileTempB}


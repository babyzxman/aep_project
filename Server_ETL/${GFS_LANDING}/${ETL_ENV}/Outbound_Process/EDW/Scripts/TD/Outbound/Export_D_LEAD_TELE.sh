#!/bin/ksh
##################################################################################################
#
# DESCRIPTION		: Export_D_LEAD_TELE.sh
# AUTHOR	        : Nattawut K.
# CREATED DATE		: 2022-12-20
# FILE_NAME		    : D_LEAD_TELE_<YYYYMMDD>_<HHMMSS>.txt.gpg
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


Output_path="/gfs_landing1/OUTPUT/test"

rm -f ${LogTemp} ${FileTempA}



BD_MNTH=`echo ${BUSINESS_DATE} | cut -c6-7`
BD_YEAR=`echo ${BUSINESS_DATE} | cut -c1-4`
BD_DAY=`echo ${BUSINESS_DATE} | cut -c9-10`
YYYYMMDD=`echo ${BD_YEAR}${BD_MNTH}${BD_DAY}`
HH=`date "+%T"| cut -c1-2`
MM=`date "+%T"| cut -c4-5`
SS=`date "+%T"| cut -c7-8`
HHMMSS=`echo ${HH}${MM}${SS}`

DATE_DATE=`echo ${BUSINESSDATE}`



#### EXPORT file register_mmyyyy.txt #### 
FileName="D_LEAD_TELE_${YYYYMMDD}_${HHMMSS}.txt"
#FullFileName="${Output_path}/${FileName}"
FullFileName=`echo "${Output_path}/${FileName}"`
OutLogPath="${Output_path}/LOG/"
iFullLogName="${OutLogPath}D_LEAD_TELE_${YYYYMMDD}${HHMMSS}.crtl"
#iFullLogName="${Output_path}/D_LEAD_TELE_${YYYYMMDD}_${HHMMSS}.crtl"


if [ ! -d ${OutLogPath} ]
 then      
 
 iecho "INF: Making directory: ${OutLogPath}"   | tee -a ${LOGFILE}

mkdir ${OutLogPath} 

fi

SCRIPT=$(echo "UPDATE DTPVTA.MNTH_FMC_TARGET A
 	SET HAS_TRUE_PRODUCT = B.CHECK_RESULT
 	FROM DTPVTO.D_LEAD_IDCARD_RESULT B
 	WHERE A.ID_NUMB =B.ID_NUMBER
 	AND A.SEND_FLAG = 'Y';
COMMIT;
");

#. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

vsql -qtc "${SCRIPT}" >>  ${LOG_FILE_EXPORT}  2>&1


if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi


ExpQry=`echo "

select 'DREF_ID'
,'DREF_CAMPAIGN_NAME'
,'LEAD_CREATE_DATE'
,'TITLE'
,'NAME'
,'SURNAME'
,'CONTACT_NO1'
,'CONTACT_NO2'
,'BILL_SUB_DISTRICT'
,'BILL_DISTRICT'
,'BILL_PROVINCE'
,'CUST_GRADE'
,'PROPENSITY_BUY'
,'LEAD_CONSENT_STATUS';

--Data
SELECT A.DREF_ID
,A.DREF_CAMPAIGN_NAME 
,A.LEAD_CREATE_DATE
,A.TITLE
,PUBLIC.VoltageSecureAccess(A.NAME USING PARAMETERS config_dfs_path='/voltagesecure/conf',format='PREDEFINED::UNICODE_BASE32K') NAME
,PUBLIC.VoltageSecureAccess(A.SURNAME USING PARAMETERS config_dfs_path='/voltagesecure/conf',format='PREDEFINED::UNICODE_BASE32K') SURNAME
,CONCAT('0',SUBSTRB(VoltageSecureAccess(A.CONTACT_NO1 USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf' ),3))  as CONTACT_NO1
,CASE WHEN SUBSTR(VoltageSecureAccess(A.CONTACT_NO2 USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf' ),1,2) ='66' THEN CONCAT('0',SUBSTRB(VoltageSecureAccess(A.CONTACT_NO2 USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf' ),3))
	ELSE VoltageSecureAccess(A.CONTACT_NO2 USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf' ) END  AS CONTACT_NO2
,A.BILL_SUB_DISTRICT
,A.BILL_DISTRICT
,A.BILL_PROVINCE
,A.CUST_GRADE
,A.PROPENSITY_BUY
,'CONSENTED' as LEAD_CONSENT_STATUS
FROM DTPVTA.MNTH_FMC_TARGET A
INNER JOIN DTPVTO.D_LEAD_IDCARD_RESULT B
ON A.ID_NUMB =B.ID_NUMBER
AND B.CHECK_RESULT = 'N'
WHERE A.SEND_FLAG = 'Y'
AND LEAD_CREATE_DATE = DATE'${DATE_DATE}';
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
iecho "TOTAL ROWS = ${ACTIVITY_COUNT}"

# ======================================================== #
# Convert UTF                                              #
# ======================================================== #
new_file=${FullFileName}.new
iconv -f iso-8859-11 -t UTF-8 ${FullFileName} > ${new_file}  
mv ${new_file} ${FullFileName}

    #===========================================================#
    #                   Copy File                               #
    #   Export Path Name: /${TDENV}/EDW/OUTPUT/test/             #
    #===========================================================#
    # CP_PATH_NAME=${TDENV}/EDW/OUTPUT/test
     CP_PATH_NAME=${PathName}
     CP_FILE_NAME=D_LEAD_TELE_${YYYYMMDD}_${HHMMSS}.txt
     #cp  ${FullFileName}.tmp ${CP_PATH_NAME}${CP_FILE_NAME}
     #rm -f ${FullFileName}*.tmp
	 EN_FILE_NAME=${FullFileName}.gpg
	 
##	gpg --always-trust --output ${EN_FILE_NAME} -r itdp-di@truecorp.co.th --encrypt ${FullFileName}
	gpg --always-trust --output ${EN_FILE_NAME} -r itdp-di@truecorp.co.th --encrypt ${FullFileName}

    if [ $? -ne 0 ]
    then
       iecho "ERR: Copy file ${FullFileName}.tmp to ${CP_PATH_NAME}${CP_FILE_NAME} failed" | tee -a ${LOGFILE}
       iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
       return 9
    fi

    FileTempA=${CP_PATH_NAME}List_File_Name.temp
    echo ${FullFileName}.gpg >> $FileTempA
    chmod 775 ${FullFileName}.gpg
	
 
    #===========================================================#
    #              Generate Log File                            #
    #   Export Path Name:          #
    #===========================================================#
     CP_LOG_PATH=${PathName}
     CP_LOG_NAME=${FullFileName%.txt}.crtl


     #echo "$(date +'%Y%m%d%H%M%S') ${PROCESS_NAME} ==> ${FILE_SIZE:-0} bytes Unloaded ${ACTIVITY_COUNT:-0} Records" > ${CP_LOG_NAME}
	 #echo "${CP_FILE_NAME}|${ACTIVITY_COUNT:-0} " > ${CP_LOG_NAME}
	 #echo file_name|row|sha256sum 
	sha256sum ${EN_FILE_NAME} | head -c 64 > ${CP_LOG_NAME}
	 SHASUM=`cat ${CP_LOG_NAME} | awk '{print $1}'|sort -u`
	Row_rec=$(echo "${ACTIVITY_COUNT}-1"|bc)
	echo "${CP_FILE_NAME}|${Row_rec}|${SHASUM}" > ${CP_LOG_NAME}
	 
	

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
iecho "TOTAL ROWS = ${ACTIVITY_COUNT}"
ACTIVITY_COUNT=${TOTAL_ROWS}
iecho "TOTAL ROWS = ${ACTIVITY_COUNT}"
FullFileName=`cat ${FileTempA} ${FileTempB} | awk '{print $1}'|sort -u`
iFullLogName=`cat ${FileTempB} | awk '{print $1}'|sort -u`
echo "${FullFileName}"

rm -f ${FileTempA} ${FileTempB}



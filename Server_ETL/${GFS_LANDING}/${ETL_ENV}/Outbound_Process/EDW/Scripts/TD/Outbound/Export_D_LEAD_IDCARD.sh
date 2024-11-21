#!/bin/ksh
##################################################################################################
#
# DESCRIPTION		: Export_D_LEAD_IDCARD.sh
# AUTHOR	        : Nattawut K.
# CREATED DATE		: 2022-11-01
# FILE_NAME		: D_LEAD_IDCARD_<YYYYMMDD>_<HHMMSS>.txt.gpg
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



BD_MNTH=`date '+%Y%m%d' | cut -c5-6`
BD_YEAR=`date '+%Y%m%d' | cut -c1-4`
BD_DAY=`date '+%Y%m%d' | cut -c7-8`
YYYYMMDD=`echo ${BD_YEAR}${BD_MNTH}${BD_DAY}`
HH=`date "+%T"| cut -c1-2`
MM=`date "+%T"| cut -c4-5`
SS=`date "+%T"| cut -c7-8`
HHMMSS=`echo ${HH}${MM}${SS}`
DATE_DATE=`echo ${BUSINESSDATE}`
echo ${DATE_DATE}

#### EXPORT file register_mmyyyy.txt #### 
FileName="D_LEAD_IDCARD_${YYYYMMDD}_${HHMMSS}.txt"
#FullFileName="${Output_path}/${FileName}"
FullFileName=`echo "${Output_path}/${FileName}"`
OutLogPath="${Output_path}/LOG/"
iFullLogName="${OutLogPath}D_LEAD_IDCARD_${YYYYMMDD}_${HHMMSS}.crtl"
#iFullLogName="${Output_path}/D_LEAD_IDCARD_${YYYYMMDD}_${HHMMSS}.crtl"


if [ ! -d ${OutLogPath} ]
 then      
 
 iecho "INF: Making directory: ${OutLogPath}"   | tee -a ${LOGFILE}

mkdir ${OutLogPath} 

fi

SCRIPT=$(echo "
UPDATE DTPVTA.MNTH_FMC_TARGET r
   SET SEND_ID_CARD_FLG = 'N'
  WHERE r.BUSINESS_DATE = DATE'${DATE_DATE}';
COMMIT;
");

#. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

vsql -qtc "${SCRIPT}" >>  ${LOG_FILE_EXPORT}  2>&1

SCRIPT_2=$(echo "
DROP TABLE IF EXISTS DTPVTT.MNTH_FMC_TARGET_T1 ;
CREATE TABLE DTPVTT.MNTH_FMC_TARGET_T1 AS 
SELECT DREF_ID
,ID_NUMB 
,'Y' as SEND_ID_CARD_FLG
FROM DTPVTA.MNTH_FMC_TARGET
WHERE BUSINESS_DATE = DATE'${DATE_DATE}'
AND NAME IS NOT NULL
--AND BILL_SUB_DISTRICT IS NOT NULL
LIMIT 1 OVER(PARTITION BY ID_NUMB ORDER BY ACCT_TYPE DESC,CUST_GRADE asc,CONSENT_STATUS DESC);
COMMIT;
");

#. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

vsql -qtc "${SCRIPT_2}" >>  ${LOG_FILE_EXPORT}  2>&1


SCRIPT_3=$(echo "
UPDATE DTPVTA.MNTH_FMC_TARGET r
   SET SEND_ID_CARD_FLG = 'Y'
   FROM DTPVTT.MNTH_FMC_TARGET_T1 n
   WHERE r.DREF_ID = n.DREF_ID
  AND r.BUSINESS_DATE = DATE'${DATE_DATE}';
COMMIT;
");

#. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT_3}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

vsql -qtc "${SCRIPT_3}" >>  ${LOG_FILE_EXPORT}  2>&1




if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi


ExpQry=`echo "

select 'ThaiID';

--Data
SELECT VoltageSecureAccess(ID_NUMB USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf' )  
FROM DTPVTT.MNTH_FMC_TARGET_T1 ;"`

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
     CP_FILE_NAME=D_LEAD_IDCARD_${YYYYMMDD}_${HHMMSS}.txt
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
     CP_LOG_NAME=${EN_FILE_NAME}.ctrl


     #echo "$(date +'%Y%m%d%H%M%S') ${PROCESS_NAME} ==> ${FILE_SIZE:-0} bytes Unloaded ${ACTIVITY_COUNT:-0} Records" > ${CP_LOG_NAME}
	 #echo "${CP_FILE_NAME}|${ACTIVITY_COUNT:-0} " > ${CP_LOG_NAME}
	 #echo file_name|row|sha256sum 
	sha256sum ${EN_FILE_NAME} | head -c 64 > ${CP_LOG_NAME}
	 SHASUM=`cat ${CP_LOG_NAME} | awk '{print $1}'|sort -u`
	Row_rec=$(echo "${ACTIVITY_COUNT}-1"|bc)
	#echo "" > ${CP_LOG_NAME}
	echo "${Row_rec}" > ${CP_LOG_NAME}
	 
	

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



#!/bin/ksh
##################################################################################################
#
# DESCRIPTION		: Export_LBS_CONSENT.sh
# AUTHOR	        : KRAILAS S.
# CREATED DATE		: 2025-01-16
# FILE_NAME             : LBS_CONSENT_<YYYYMMDD>.txt.gpg
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
# 2025-01-16 KRAILAS S.     LBS_CONSENT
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

##PathName=$(dirname "${EXPORT_FILE}")

PathName="/gfs/landing/user/lbssftp/OUTBOUND"

LogTemp="${OutboundLogPath}/LOG_${PROCESS_NAME}.temp"
FileTempA="${OutboundLogPath}/File_${PROCESS_NAME}.temp"



#LOGFILE="${ProcessLogPath}/${PROCESS_NAME}.log"
#LOGFILEOutbound="${OutboundLogPath}/${PROCESS_NAME}.log"


##Output_path="/gfs_landing1/OUTPUT/test"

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
FileName="LBS_CONSENT_${YYYYMMDD}.txt"
#FullFileName="${PathName}/${FileName}"
FullFileName=`echo "${PathName}/${FileName}"`
OutLogPath="${PathName}/LOG/"
iFullLogName="${OutLogPath}LBS_CONSENT_${YYYYMMDD}.log"
#iFullLogName="${PathName}/LBS_CONSENT_${YYYYMMDD}.log"


if [ ! -d ${OutLogPath} ]
 then      
 
 iecho "INF: Making directory: ${OutLogPath}"   | tee -a ${LOGFILE}

mkdir ${OutLogPath} 

fi

SCRIPT=$(echo "");

#. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

vsql -qtc "${SCRIPT}" >>  ${LOG_FILE_EXPORT}  2>&1


if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi


ExpQry=`echo "

select  'Customer_number'
,'Subr_Id'
,'MSISDN'
,'CONSENT_NONTELCO_DTAC_STAT'
,'CONSENT_NONTELCO_AFFILIATE_STAT'
,'DT';

--Data
select Customer_number
,Subr_Id 
,VoltageSecureAccess(A.MSISDN USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf') AS MSISDN
,CONSENT_NONTELCO_DTAC_STAT
,CONSENT_NONTELCO_AFFILIATE_STAT
,DT from (select ACCT_ID as Customer_number
,Subr_Id 
,A.MSISDN
,CONSENT_NONTELCO_DTAC_STAT
,CONSENT_NONTELCO_AFFILIATE_STAT
,DT from dtpvta.snp_dail_subr_profl A
where   A.MSISDN not in (select DISTINCT MSISDN
from dtpvta.snp_dail_subr_profl 
where dt = '${DATE_DATE}'::DATE -1 )
and  A.dt = '${DATE_DATE}'::DATE
 )as a;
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
     CP_FILE_NAME=LBS_CONSENT_${YYYYMMDD}.txt
     #cp  ${FullFileName}.tmp ${CP_PATH_NAME}${CP_FILE_NAME}
     #rm -f ${FullFileName}*.tmp
	 EN_FILE_NAME=${FullFileName}.gpg
	 
	gpg --always-trust --output ${EN_FILE_NAME} -r itdp-di@truecorp.co.th --encrypt ${FullFileName}
	##gpg --always-trust --batch --yes --output ${EN_FILE_NAME} -r itdp-di@truecorp.co.th --encrypt ${FullFileName}
  ##gpg --always-trust --output LBS_CONSENT_${YYYYMMDD}.txt.gpg -r newlbs@truecorp.co.th --encrypt LBS_CONSENT_${YYYYMMDD}.txt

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
     CP_LOG_NAME=${iFullLogName}
	FILE_SIZE=`ls -l ${CP_PATH_NAME}/${CP_FILE_NAME}|awk '{print $5}'`

     
	 #echo "${CP_FILE_NAME}|${ACTIVITY_COUNT:-0} " > ${CP_LOG_NAME}
	 #echo file_name|row|sha256sum 
	#sha256sum ${EN_FILE_NAME} | head -c 64 > ${CP_LOG_NAME}
	 #SHASUM=`cat ${CP_LOG_NAME} | awk '{print $1}'|sort -u`
	Row_rec=$(echo "${ACTIVITY_COUNT}-1"|bc)
	#echo "" > ${CP_LOG_NAME}
	#echo "${CP_FILE_NAME}|${Row_rec}" > ${CP_LOG_NAME}
	 echo "$(date +'%Y%m%d%H%M%S') ${PROCESS_NAME} ==> ${FILE_SIZE:-0} bytes Unloaded ${ACTIVITY_COUNT:-0} Records" > ${CP_LOG_NAME}
	

     if [ $? -ne 0 ]
     then
       iecho "ERR: Generate log file ${CP_LOG_NAME} failed" | tee -a ${LOGFILE}
       iecho "ERR: Export log file Fail" | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
       return 9
     fi

    chmod 775 ${CP_LOG_NAME}
    FileTempB=${CP_LOG_PATH}/List_Log_File_Name.temp
    echo ${CP_LOG_NAME} >> $FileTempB


#SCRIPT="DROP TABLE IF EXISTS ${DB_STAGE}.VOL_CMP_POST_CMPGN_PRO CASCADE;"
#. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi

  # ======================================================== #
  # Send mail                                                #
  # ======================================================== #

      message_body=${OutboundLogPath}/Mail_content_${PROCESS_NAME}.html
    rm -f ${message_body}

# Create HTML for send e-mail
(
echo "<html>"
echo "<body>"
echo "Dear all,"
echo "<br/>"
echo "<p>&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Please kindly see the attached file.</p>"
echo ""
echo "<br/>"
echo "<p>Best Regards,<br/>"
echo "BI Data Management Team.<br/></p>"
echo ""
echo "</body>"
echo "</html>"
) > ${message_body}

echo ${message_body}
    
  mail_to="manthana.thongkam@dtac.co.th"
  #mail_cc="vddserv01@dtac.co.th"
  
  mail_subj="Citrine Outbound KPI : Actual as of ${YYYYMMDD}"
 
  #mutt -e "set content_type=text/html" -s "${mail_subj}" -c "${mail_cc}" -a "${CP_PATH_NAME}/${CP_FILE_NAME}" -- "${mail_to}" < ${message_body} 

#cat  ${FileTempB} >>  ${FileTempA}
iecho "TOTAL ROWS = ${ACTIVITY_COUNT}"
ACTIVITY_COUNT=${TOTAL_ROWS}
iecho "TOTAL ROWS = ${ACTIVITY_COUNT}"
FullFileName=`cat ${FileTempA} ${FileTempB} | awk '{print $1}'|sort -u`
iFullLogName=`cat ${FileTempB} | awk '{print $1}'|sort -u`
echo "${FullFileName}"

rm -f ${FileTempA} ${FileTempB}



#!/bin/ksh 
##################################################################################################
# SCRIPT NAME      : Export_OB_SMS_LONRO_BONUS.sh
# DESCRIPTION      : Run for send SMS about love and roll package 
# AUTHOR           : Teamtip P.
# CREATED DATE     : 2015-04-16
##################################################################################################
# CHANGED REVISION
#-- 2015-05-08  :  Teamtip P.     :  - Add Split file step
#-- 2015-05-11  :  Teamtip P.     :  - Change Business Date from first day to last day
#-- 2015-05-13  :  Teamtip P.     :  - Change Query for get data from database
#-- 2015-05-19  :  Teamtip P.     :  - Change FIX_DATE, idxNum and MaxRound
#-- 2015-05-20  :  Teamtip P.     :  - Change FTP Host 
#-- 2015-06-19  :  Apipa	      :  - Change TimeSlot & Message 
#-- 2015-07-20  :  Apipa	      :  - Change Message 
#-- 2016-01-11  :  Nattapong      :  - Add FullFileName="${EXPORT_FILE_NAME}"
#-- 2019-10-24  :  Watcharin Ko.  :  - Q109301 : Modify segment name from  Blue Member to Platinum Blue Member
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
# Export Path Name: /PROD/EDW/OUTPUT/SMSC                                            #                                                       
# Export File Name: SMS_DAT_SAVING_YYYYMMDDDD_HHMM_[001-999].dat                         #
# ================================================================================== #

YYYYMMDD=`date +'%Y%m%d'`
EXPORT_FILE_NAME=${PathName}SMS_DAT_SAVING_${YYYYMMDD}_1000.export
OutFileName=SMS_DAT_SAVING_${YYYYMMDD}_1000.log


ExpQry="
SELECT 
	    CAST(DTPVTB.SECUREACCESS('AlphaNumeric',MSB.MSISDN) AS VARCHAR(255)) AS MSISDN
	   ,CAST(CASE WHEN SMS_LANG_TYPE_CD='E'  THEN 'E033' ELSE 'T034' END AS VARCHAR(255)) AS MESSAGE_TYPE
	   ,CAST(CASE WHEN SMS_LANG_TYPE_CD= 'E' 
            THEN 'You can redeem your '|| TRIM(READY_REDM_AMT)|| 'baht accumulated device discount bonus from Platinum Blue Member after 12 months from now until '||TRIM(EXP_DT)||' at all dtac service centers. For more information, please call 1678' 
			ELSE 'คุณใช้สิทธิ์ส่วนลดค่าเครื่องจาก Platinum Blue Member สะสมครบ 12 เดือน จำนวน '||TRIM(READY_REDM_AMT)||'บ.ได้แล้วตั้งแต่วันนี้ถึงวันที่ '||TRIM(EXP_DT)||' ใช้สิทธิ์ได้ที่ศูนย์บริการดีแทคทั่วประเทศ สอบถามโทร 1678 ค่ะ'
		END AS VARCHAR(255))  AS MESSAGE_BODY
      , CAST('dtac' AS VARCHAR(4)) AS SENDER
	FROM (	
	    	SELECT 
			A.CURR_SBSCRPN_ID
			,A.MSISDN
			,TO_CHAR(COALESCE(A.READY_REDM_AMT,0)+COALESCE(A.EXP_AMT,0)- COALESCE(B.READY_REDM_AMT,0) ,'9,999,999,999') AS READY_REDM_AMT
			,TO_CHAR(A.BONUS_EXP, 'DD-MM-YY')  AS EXP_DT
			FROM ${TGTVDB}.MNTH_SAVING_BONUS A
			LEFT JOIN   ${TGTVDB}.MNTH_SAVING_BONUS B
			ON A.MSISDN = B.MSISDN
			AND A.SUBR_ID = B.SUBR_ID
			AND ADD_MONTHS( A.DT,-1)  = B.DT
			WHERE A.DT = DATE'${BUSINESSDATE}'  AND  MOD(A.DISC_PERD,12)  = 0
		 )MSB
	LEFT JOIN 
		 (
			SELECT	SBSCRPN_ID,SMS_LANG_TYPE_CD
			FROM ${TODSDB}.SNP_SBSCRPN_POP
			WHERE DAY_ID = DATE'${BUSINESSDATE}'
		  ) AS DSP
	ON	MSB.CURR_SBSCRPN_ID = DSP.SBSCRPN_ID ;
"

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
fi

# ---- test ---- #
#cp ${EXPORT_FILE_NAME} ${EXPORT_FILE_NAME}.ori

# ======================================================== #
# Convert character set to UTF-8                           #
# ======================================================== #

EXPORT_FILE_NAME_TMP=${EXPORT_FILE_NAME}.tmp



iconv -f TIS-620 -t UTF-8 ${EXPORT_FILE_NAME} > ${EXPORT_FILE_NAME_TMP}
if [ $? -ne 0 ]
then
   iecho "ERR: Convert file ${EXPORT_FILE_NAME} failed" | tee -a ${LOGFILE}
fi


cp ${EXPORT_FILE_NAME_TMP} ${EXPORT_FILE_NAME}.utf8
mv ${EXPORT_FILE_NAME_TMP} ${EXPORT_FILE_NAME}
if [ $? -ne 0 ]
then
   iecho "ERR: Move file ${EXPORT_FILE_NAME} failed" | tee -a ${LOGFILE}
   return 1
fi


# ======================================================== #
# Split files                                                                                                                                                                                    #
# ======================================================== #

MaxRowPerFile=20000
DataSumFile=SMS_SUM_SAVING_${YYYYMMDD}_1000.dat

lineMax=`wc -l ${EXPORT_FILE_NAME} | awk '{print $1}'`
#idxNum=9
idxRound=1     
idxRow=0

FullFileName="${EXPORT_FILE_NAME}.utf8"


while [ "${idxRow}" -lt $(echo "${idxRound}*${MaxRowPerFile}"|bc) ] && [ "${idxRow}" -lt "${lineMax}" ]
do
   split1=$(echo "${idxRow}+1"|bc)

   if [ $(echo "${idxRow}+${MaxRowPerFile}"|bc) -ge $(echo "${idxRound}*${MaxRowPerFile}"|bc) ]
   then
      if [ $(echo "${idxRound}*${MaxRowPerFile}"|bc) -ge ${lineMax} ]
      then
         split2=${lineMax}   
      else
         split2=$(echo "${idxRound}*${MaxRowPerFile}"|bc)
      fi
   else
      split2=$(echo "${idxRow}+${MaxRowPerFile}"|bc)
   fi
 
   DataFile="SMS_DAT_SAVING_${YYYYMMDD}_1000_$(printf %03d ${idxRound}).dat"
   
   if [ "${idxRound}" -eq "1" ]
   then
      FullFileName="${PathName}${DataFile}"
   else
      FullFileName="${FullFileName} ${PathName}${DataFile}"
   fi  

   iecho "INF: Spliting ${PathName}${DataFile}" | tee -a ${LOGFILE}                                              
   sed -n "$split1","$split2"p ${EXPORT_FILE_NAME} > ${PathName}${DataFile}
   echo "${DataFile}|$(echo "${split2}-${split1}+1"|bc)" >> ${PathName}${DataSumFile}       

   idxRow=$(echo "${split2}"|bc)
   idxRound=$(expr ${idxRound} + 1)    

done

SyncFile="SMS_SUM_SAVING_${YYYYMMDD}_1000.sync"  
touch ${PathName}${SyncFile}

# ======================================================== #
# Remove temporary files after split files                 #
# ======================================================== #

rm -f ${EXPORT_FILE_NAME}


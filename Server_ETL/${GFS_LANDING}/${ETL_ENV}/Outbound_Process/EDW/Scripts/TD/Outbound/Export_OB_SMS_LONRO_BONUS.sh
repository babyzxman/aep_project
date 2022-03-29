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
#-- 2015-06-19  :  Apipa          :  - Change TimeSlot & Message 
#-- 2015-07-20  :  Apipa          :  - Change Message 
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


# ======================================================================== #
# Query for get data from database							      										 #
# ======================================================================== #

SCRIPT=`echo "
CREATE LOCAL TEMP TABLE VOL_SMS ON COMMIT PRESERVE ROWS  AS  (
   
SELECT 
	    CAST(DTPVTB.SECUREACCESS('AlphaNumeric',A.MSISDN) AS VARCHAR(255)) AS MSISDN
	   ,TRIM(TO_CHAR(A.BALC_AMT,'9,999,999,999'))  AS V_BALC_AMT
	   ,TRIM(TO_CHAR(A.DISC_AMT,'9,999,999,999'))  AS V_DISC_AMT 
	   ,TRIM(TO_CHAR(B.EXP_AMT,'9,999,999,999')) AS V_EXP_AMT
	   ,TRIM(TO_CHAR(A.READY_REDM_AMT,'9,999,999,999')) AS V_READY_AMT
	   ,CAST(CASE WHEN SMS_LANG_TYPE_CD='E'  THEN 'E033' ELSE 'T034' END AS VARCHAR(255)) AS MESSAGE_TYPE
	   ,CASE WHEN A.READY_REDM_AMT > 0 AND A.REDM_AMT = 0 AND A.DISC_PERD >= 24 THEN 3
	                WHEN A.READY_REDM_AMT > 0 AND (A.REDM_AMT > 0 OR ( A.REDM_AMT = 0 AND A.DISC_PERD < 24 )) THEN 2
	                WHEN A.READY_REDM_AMT = 0 OR ( A.READY_REDM_AMT > 0 AND MOD(A.DISC_PERD,12) = 0 ) THEN 1
	    END AS MESSAGE_BODY_CD 
	 /* ,CAST(
			CASE WHEN (MESSAGE_TYPE= 'E033' AND MESSAGE_BODY_CD = 1)
  	             	THEN 'You have received '||V_DISC_AMT||' baht device discount bonus from Platinum Blue Member this month, adding up to '||V_BALC_AMT||' baht accumulated bonus in total which is eligible to use after 12 months on '||READY_FOR_USE_DT||'. For more information, please call 1678' 
				 WHEN (MESSAGE_TYPE= 'E033' AND MESSAGE_BODY_CD = 2)
  	             	THEN 'You have received '||V_DISC_AMT||' baht device discount bonus from Platinum Blue Member this month, adding up to '||V_BALC_AMT||' baht accumulated bonus (Total bonus eligible to use after 12 months is '||TRIM(TO_CHAR(A.READY_REDM_AMT,'9,999,999,999'))||' baht) '||V_EXP_AMT||' baht bonus will be expired on '||BONUS_EXP||'. For more info, please call 1678' 
				 WHEN (MESSAGE_TYPE= 'E033' AND MESSAGE_BODY_CD = 3)
  	             	THEN 'You have received '||V_DISC_AMT||' baht device discount bonus from Platinum Blue Member this month, adding up to '||V_BALC_AMT||' baht accumulated bonus (Total bonus eligible to use after 24 months is '||TRIM(TO_CHAR(A.READY_REDM_AMT,'9,999,999,999'))||' baht) '||V_EXP_AMT||' baht bonus will be expired on '||BONUS_EXP||'. For more info, please call 1678' 
				WHEN (MESSAGE_TYPE  = 'T034' AND MESSAGE_BODY_CD = 1)
  	             	THEN 'คุณได้รับโบนัสส่วนลดค่าเครื่องจาก Platinum Blue Member เดือนนี้ '||V_DISC_AMT||' บ. รวมเป็นยอดสะสม '||V_BALC_AMT||'บ. สามารถใช้เป็นส่วนลดค่าเครื่องได้เมื่อสะสมต่อเนื่องครบ 12 เดือน ซึ่งเริ่มใช้สิทธิ์ได้ในวันที่ '||READY_FOR_USE_DT||' สอบถามโทร 1678 ค่ะ' 
				 WHEN (MESSAGE_TYPE = 'T034' AND MESSAGE_BODY_CD = 2)
  	             	THEN 'คุณได้รับโบนัสส่วนลดค่าเครื่องจาก Platinum Blue Member เดือนนี้ '||V_DISC_AMT||' บ. รวมเป็นยอดสะสม '||V_BALC_AMT||'บ. (ยอดที่ใช้สิทธิ์เป็นส่วนลดได้เมื่อสะสมครบ12ด. จำนวน '||V_EXP_AMT||'บ.) โดยมีโบนัสที่จะหมดอายุภายใน '||BONUS_EXP||' จำนวน '||V_EXP_AMT||' บ. สอบถามโทร 1678' 
				 WHEN (MESSAGE_TYPE = 'T034' AND MESSAGE_BODY_CD = 3)
  	             	THEN 'คุณได้รับโบนัสส่วนลดค่าเครื่องจาก Platinum Blue Member เดือนนี้ '||V_DISC_AMT||' บ. รวมเป็นยอดสะสม '||V_BALC_AMT||'บ. (ยอดที่ใช้สิทธิ์เป็นส่วนลดได้เมื่อสะสมครบ24ด. จำนวน '||V_READY_AMT||'บ.) โดยมีโบนัสที่จะหมดอายุภายใน '||BONUS_EXP||' จำนวน '||V_EXP_AMT||' บ. สอบถามโทร 1678' 
	   END AS VARCHAR(1000))  AS MESSAGE_BODY */
	,CAST(
			CASE WHEN (CAST(CASE WHEN SMS_LANG_TYPE_CD='E'  THEN 'E033' ELSE 'T034' END AS VARCHAR(255))= 'E033' AND CASE WHEN A.READY_REDM_AMT > 0 AND A.REDM_AMT = 0 AND A.DISC_PERD >= 24 THEN 3
	                WHEN A.READY_REDM_AMT > 0 AND (A.REDM_AMT > 0 OR ( A.REDM_AMT = 0 AND A.DISC_PERD < 24 )) THEN 2
	                WHEN A.READY_REDM_AMT = 0 OR ( A.READY_REDM_AMT > 0 AND MOD(A.DISC_PERD,12) = 0 ) THEN 1
	    END= 1)
  	             	THEN 'You have received '||TRIM(TO_CHAR(A.DISC_AMT,'9,999,999,999'))||' baht device discount bonus from Platinum Blue Member this month, adding up to '||TRIM(TO_CHAR(A.BALC_AMT,'9,999,999,999'))||' baht accumulated bonus in total which is eligible to use after 12 months on '||READY_FOR_USE_DT||'. For more information, please call 1678' 
				 WHEN (CAST(CASE WHEN SMS_LANG_TYPE_CD='E'  THEN 'E033' ELSE 'T034' END AS VARCHAR(255))= 'E033' AND CASE WHEN A.READY_REDM_AMT > 0 AND A.REDM_AMT = 0 AND A.DISC_PERD >= 24 THEN 3
	                WHEN A.READY_REDM_AMT > 0 AND (A.REDM_AMT > 0 OR ( A.REDM_AMT = 0 AND A.DISC_PERD < 24 )) THEN 2
	                WHEN A.READY_REDM_AMT = 0 OR ( A.READY_REDM_AMT > 0 AND MOD(A.DISC_PERD,12) = 0 ) THEN 1
	    END= 2)
  	             	THEN 'You have received '||TRIM(TO_CHAR(A.DISC_AMT,'9,999,999,999'))||' baht device discount bonus from Platinum Blue Member this month, adding up to '||TRIM(TO_CHAR(A.BALC_AMT,'9,999,999,999'))||' baht accumulated bonus (Total bonus eligible to use after 12 months is '||TRIM(TO_CHAR(A.READY_REDM_AMT,'9,999,999,999'))||' baht) '||TRIM(TO_CHAR(B.EXP_AMT,'9,999,999,999'))||' baht bonus will be expired on '||BONUS_EXP||'. For more info, please call 1678' 
				 WHEN (CAST(CASE WHEN SMS_LANG_TYPE_CD='E'  THEN 'E033' ELSE 'T034' END AS VARCHAR(255))= 'E033' AND CASE WHEN A.READY_REDM_AMT > 0 AND A.REDM_AMT = 0 AND A.DISC_PERD >= 24 THEN 3
	                WHEN A.READY_REDM_AMT > 0 AND (A.REDM_AMT > 0 OR ( A.REDM_AMT = 0 AND A.DISC_PERD < 24 )) THEN 2
	                WHEN A.READY_REDM_AMT = 0 OR ( A.READY_REDM_AMT > 0 AND MOD(A.DISC_PERD,12) = 0 ) THEN 1
	    END= 3)
  	             	THEN 'You have received '||TRIM(TO_CHAR(A.DISC_AMT,'9,999,999,999'))||' baht device discount bonus from Platinum Blue Member this month, adding up to '||TRIM(TO_CHAR(A.BALC_AMT,'9,999,999,999'))||' baht accumulated bonus (Total bonus eligible to use after 24 months is '||TRIM(TO_CHAR(A.READY_REDM_AMT,'9,999,999,999'))||' baht) '||TRIM(TO_CHAR(B.EXP_AMT,'9,999,999,999'))||' baht bonus will be expired on '||BONUS_EXP||'. For more info, please call 1678' 
				WHEN (CAST(CASE WHEN SMS_LANG_TYPE_CD='E'  THEN 'E033' ELSE 'T034' END AS VARCHAR(255))  = 'T034' AND CASE WHEN A.READY_REDM_AMT > 0 AND A.REDM_AMT = 0 AND A.DISC_PERD >= 24 THEN 3
	                WHEN A.READY_REDM_AMT > 0 AND (A.REDM_AMT > 0 OR ( A.REDM_AMT = 0 AND A.DISC_PERD < 24 )) THEN 2
	                WHEN A.READY_REDM_AMT = 0 OR ( A.READY_REDM_AMT > 0 AND MOD(A.DISC_PERD,12) = 0 ) THEN 1
	    END= 1)
  	             	THEN 'คุณได้รับโบนัสส่วนลดค่าเครื่องจาก Platinum Blue Member เดือนนี้ '||TRIM(TO_CHAR(A.DISC_AMT,'9,999,999,999'))||' บ. รวมเป็นยอดสะสม '||TRIM(TO_CHAR(A.BALC_AMT,'9,999,999,999'))||'บ. สามารถใช้เป็นส่วนลดค่าเครื่องได้เมื่อสะสมต่อเนื่องครบ 12 เดือน ซึ่งเริ่มใช้สิทธิ์ได้ในวันที่ '||READY_FOR_USE_DT||' สอบถามโทร 1678 ค่ะ' 
				 WHEN (CAST(CASE WHEN SMS_LANG_TYPE_CD='E'  THEN 'E033' ELSE 'T034' END AS VARCHAR(255)) = 'T034' AND CASE WHEN A.READY_REDM_AMT > 0 AND A.REDM_AMT = 0 AND A.DISC_PERD >= 24 THEN 3
	                WHEN A.READY_REDM_AMT > 0 AND (A.REDM_AMT > 0 OR ( A.REDM_AMT = 0 AND A.DISC_PERD < 24 )) THEN 2
	                WHEN A.READY_REDM_AMT = 0 OR ( A.READY_REDM_AMT > 0 AND MOD(A.DISC_PERD,12) = 0 ) THEN 1
	    END= 2)
  	             	THEN 'คุณได้รับโบนัสส่วนลดค่าเครื่องจาก Platinum Blue Member เดือนนี้ '||TRIM(TO_CHAR(A.DISC_AMT,'9,999,999,999'))||' บ. รวมเป็นยอดสะสม '||TRIM(TO_CHAR(A.BALC_AMT,'9,999,999,999'))||'บ. (ยอดที่ใช้สิทธิ์เป็นส่วนลดได้เมื่อสะสมครบ12ด. จำนวน '||TRIM(TO_CHAR(B.EXP_AMT,'9,999,999,999'))||'บ.) โดยมีโบนัสที่จะหมดอายุภายใน '||BONUS_EXP||' จำนวน '||TRIM(TO_CHAR(B.EXP_AMT,'9,999,999,999'))||' บ. สอบถามโทร 1678' 
				 WHEN (CAST(CASE WHEN SMS_LANG_TYPE_CD='E'  THEN 'E033' ELSE 'T034' END AS VARCHAR(255)) = 'T034' AND CASE WHEN A.READY_REDM_AMT > 0 AND A.REDM_AMT = 0 AND A.DISC_PERD >= 24 THEN 3
	                WHEN A.READY_REDM_AMT > 0 AND (A.REDM_AMT > 0 OR ( A.REDM_AMT = 0 AND A.DISC_PERD < 24 )) THEN 2
	                WHEN A.READY_REDM_AMT = 0 OR ( A.READY_REDM_AMT > 0 AND MOD(A.DISC_PERD,12) = 0 ) THEN 1
	    END= 3)
  	             	THEN 'คุณได้รับโบนัสส่วนลดค่าเครื่องจาก Platinum Blue Member เดือนนี้ '||TRIM(TO_CHAR(A.DISC_AMT,'9,999,999,999'))||' บ. รวมเป็นยอดสะสม '||TRIM(TO_CHAR(A.BALC_AMT,'9,999,999,999'))||'บ. (ยอดที่ใช้สิทธิ์เป็นส่วนลดได้เมื่อสะสมครบ24ด. จำนวน '||TRIM(TO_CHAR(A.READY_REDM_AMT,'9,999,999,999'))||'บ.) โดยมีโบนัสที่จะหมดอายุภายใน '||BONUS_EXP||' จำนวน '||TRIM(TO_CHAR(B.EXP_AMT,'9,999,999,999'))||' บ. สอบถามโทร 1678' 
	   END AS VARCHAR(1000))  AS MESSAGE_BODY
      ,CAST('dtac' AS VARCHAR(4)) AS SENDER
FROM 
(   ---benefit disc count 
   SELECT  DT,SUBR_ID,MSISDN,ACCT_ID,DISC_PERD, DISC_AMT,BALC_AMT,READY_REDM_AMT,REDM_AMT ,
            CASE WHEN READY_REDM_AMT =0  THEN 12-MOD(DISC_PERD,12)
               ELSE 0
              END V_ADD_MONTH,
   -- TO_CHAR((LAST_DAY(ADD_MONTHS(DATE'${BUSINESSDATE}',V_ADD_MONTH)) + INTERVAL '1' DAY),'DD-MM-YY') AS READY_FOR_USE_DT
   TO_CHAR((LAST_DAY(ADD_MONTHS(DATE'${BUSINESSDATE}', (CASE WHEN READY_REDM_AMT =0  THEN 12-MOD(DISC_PERD,12) ELSE 0 END ))) + INTERVAL '1' DAY),'DD-MM-YY') AS READY_FOR_USE_DT
   FROM (
   SELECT DT,SUBR_ID,MSISDN,ACCT_ID,DISC_PERD, DISC_AMT,BALC_AMT,READY_REDM_AMT
   ,SUM(REDM_AMT) OVER( PARTITION BY  SUBR_ID,MSISDN,ACCT_ID ORDER BY BNFT_PERD ROWS 24 PRECEDING)  AS REDM_AMT
   FROM ${TGTVDB}.MNTH_SAVING_BONUS
   )MSB
   WHERE DT = DATE'${BUSINESSDATE}' 
   AND DISC_AMT > 0 
   AND BALC_AMT > 0
  )A
  LEFT JOIN
 (  ---expire 
SELECT *
         FROM (
            SELECT A.SUBR_ID
                  ,A.MSISDN
                  ,A.ACCT_ID 
                  ,A.DISC_PERD 
                  ,TO_CHAR(A.BONUS_EXP, 'DD-MM-YY') AS BONUS_EXP 
                  , A.READY_REDM_AMT- B.READY_REDM_AMT AS EXP_AMT
                  ,ROW_NUMBER() OVER(PARTITION BY A.SUBR_ID,A.MSISDN,A.ACCT_ID ORDER BY A.BNFT_PERD ) AS ROW_NUMB
			   FROM ${TGTVDB}.MNTH_SAVING_BONUS A
			   LEFT JOIN ${TGTVDB}.MNTH_SAVING_BONUS B
			   ON  A.MSISDN  = B.MSISDN
			   AND A.SUBR_ID = B.SUBR_ID
			   AND LAST_DAY(ADD_MONTHS( A.DT,-1)) = B.DT
			   WHERE  MOD(A.DISC_PERD,12)  = 0
			   AND A.BONUS_EXP >= DATE'${BUSINESSDATE}'
			   AND A.TRNS_STTS <> 'B'
			   -- QUALIFY ROW_NUMBER() OVER(PARTITION BY A.SUBR_ID,A.MSISDN,A.ACCT_ID ORDER BY A.BNFT_PERD ) = 1
            ) T
            WHERE T.ROW_NUMB =1
)B
ON A.MSISDN  = B.MSISDN
AND A.SUBR_ID = B.SUBR_ID
LEFT JOIN 
		 (
			SELECT ACCT_ID,	MSISDN,SMS_LANG_TYPE_CD
			FROM ${TODSDB}.SNP_SBSCRPN_POP
			WHERE DAY_ID = DATE'${BUSINESSDATE}'
		  ) AS D
ON A.MSISDN  = D.MSISDN
AND A.ACCT_ID = D.ACCT_ID
)  
; 
-- .IF ERRORCODE <> 0 THEN .QUIT ERRORLEVEL

-- .SET ERRORLEVEL 3807 SEVERITY 0;
DROP TABLE IF EXISTS  ${STGDB}.VOL_SMS;
-- .SET ERRORLEVEL 3807 SEVERITY 8; 

CREATE TABLE ${STGDB}.VOL_SMS AS SELECT *  FROM VOL_SMS;
"`

. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi

# ================================================================================== #
# Export Path Name: /PROD/EDW/OUTPUT/SMSC                                            #
# Export File Name: SMS_DAT_SAVING_YYYYMMDDDD_HHMM_[001-999].dat                     #
# ================================================================================== #

YYYYMMDD=`date +'%Y%m%d'`
EXPORT_FILE_NAME=${PathName}SMS_DAT_SAVING_${YYYYMMDD}_1000.export
OutFileName=SMS_DAT_SAVING_${YYYYMMDD}_1000.log



ExpQry="
SELECT 
CAST(TRIM(MSISDN) AS VARCHAR(50)) AS MSISDN
,CAST(TRIM(MESSAGE_TYPE)AS VARCHAR(50)) AS MESSAGE_TYPE
,CAST(TRIM(MESSAGE_BODY)AS VARCHAR(1000)) AS MESSAGE_BODY
,CAST(TRIM(SENDER)AS VARCHAR(50)) AS SENDER
FROM ${STGDB}.VOL_SMS 
ORDER BY MSISDN;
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


# ======================================================== #
# Convert character set to UTF-8                                                                                                         #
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


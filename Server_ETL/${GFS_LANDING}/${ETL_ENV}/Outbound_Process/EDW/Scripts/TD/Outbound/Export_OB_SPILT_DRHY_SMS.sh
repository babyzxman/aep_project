#!/bin/ksh
#=================================================================================================
# SCRIPT NAME  : Export_OB_SPILT_DRHY_SMS.sh
# DESCRIPTION  : Split to sms file seperate 5000 record per file.
# AUTHOR       : Watcharin Ko.
# CREATED DATE : 2021-06-18
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
# 2022-06-17 Watcharin Ko. Change Func_Get_Process_Env -md "command" to -md "mysql_command" and change database ${DB_CONTROL} to ${CTLMCDB}
#=================================================================================================

#-- Get Varible Parameter --#
. ~${LOGNAME}/EDW.cfg

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Database_Component.inc

Usage()
{
  echo "usage: ${PROGNAME} [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]"
}

Func_Get_Process_Env()
{
   FileTemp=${TempPath}/GetProcEnv${PROCESS_NAME}.`date +%Y%m%d%H%M%S`.$$.$RANDOM
   LogTemp=${TempPath}/Outbound_${PROCESS_NAME}.tmp
   rm -f ${FileTemp}
   rm -f ${LogTemp}
   
   SQL="
   SELECT DATA_FILENAME FROM ${CTLMCDB}.CTLFW_SYSTEM_FILE_EXTRACT SFE
   WHERE BUSINESSDATE = DATE'${BUSINESSDATE}'
   AND ( CTL_ID,FILE_ID ) IN (SELECT CTL_ID,FILE_ID FROM ${CTLMCDB}.CTLFW_FILE_PROCESS WHERE PROCESS_NAME ='P_OB_ALRT_DRHY_SMS_DTN_D')
   ;
   "

#   . ${MasterBteq} -db "${DB}" -md "command" -cm "${SQL}"  -ef "${FileTemp}" -lf "${LogTemp}"
   . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "${SQL}"  -ef "${FileTemp}" -lf "${LogTemp}"

   if [ $? -ne 0 ]
   then
      iecho "ERR: Get environment fail! Please check log (${LogTemp})" | tee -a ${LOGFILE}
      exit 1
   fi
   
   InputFile=`awk '{print $1}'  ${FileTemp}`
   
   rm -f ${FileTemp}
   rm -f ${LogTemp}
}

Func_Get_Business()
{
   FileTempA="${TempPath}/MoveSMSFile_`date +%Y%m%d%H%M%S`.$$.$RANDOM.tmp"
   LogTemp=${TempPath}/MoveSMSbd_`date +%Y%m%d%H%M%S`.$$.$RANDOM.tmp

   rm -f ${LogTemp}
   rm -f ${FileTempA}

   sSQL="
   SELECT 
   CASE WHEN CAST(TO_CHAR(CAST(DATE'${BUSINESSDATE}' + 2 AS DATE),'YYYY-MM-DD')||' 07:00:00' AS TIMESTAMP(0)) >= CAST(CURRENT_TIMESTAMP(0) AS TIMESTAMP(0))
        THEN (CASE WHEN CURRENT_TIME BETWEEN CAST('21:00:00' AS TIME) AND  CAST('23:59:59' AS TIME) OR CURRENT_TIME BETWEEN CAST('00:00:00' AS TIME) AND  CAST('07:00:00' AS TIME)
                   THEN TO_CHAR(CAST(DATE'${BUSINESSDATE}' + 2 AS DATE),'YYYYMMDD')||''
                   ELSE ''

              END)
        ELSE ''
   END
   FROM DUAL;
   "
   
   . ${MasterBteq} -db "${DB}" -md "command" -cm "${sSQL}" -ef "${FileTempA}" -lf "${LogTemp}"

   if [ $? -ne 0 ]
   then
      iecho "ERR: Businessdate are conflict! Please see log (${LogTemp})" | tee -a ${LOGFILE}
      exit 1
   fi

   BUSINESS_DATE_YYYYMMDD=`cat ${FileTempA} | awk '{print $1}'`
   BYEAR=`echo ${BUSINESS_DATE_YYYYMMDD}|cut -c1-4`
   BMONTH=`echo ${BUSINESS_DATE_YYYYMMDD}|cut -c5-6`
   BDATE=`echo ${BUSINESS_DATE_YYYYMMDD}|cut -c7-8`


rm -f ${LogTemp}
rm -f ${FileTempA}

if [ "${BUSINESS_DATE_YYYYMMDD}z" = "z" ]
then
   iecho "ERR: Process can run between 21:00 - 07:00 and [BusinessDate + 2] >= Current_date " | tee -a ${LOGFILE}
   exit 1
fi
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

# =================================================================================== #
# Export Path Name: /PROD/EDW/OUTPUT/DR_HAPPY                                         #
# Export File Name: YYYYMMDD_DRHY_OF-00_N_No_No_3_Pre_Spe_DTN_[Round]_[Seq]{B+2}.dat  #
# Export Sync Name: YYYYMMDD_DRHY_OF-00_N_No_No_3_Pre_Spe_DTN_[Round]_[Seq]{B+2}.sync #
# =================================================================================== #

#OutFileName=BM_FRM_REVN_${YYYYMMDD}.log
#FullFileName=${PathName}BM_FRM_REVN_${YYYYMMDD}.txt
#EXPORT_FILE_NAME=${FullFileName}
FullFileName=""
Func_Get_Business

ListFile=""

DataSumFile="SMS_${BUSINESS_DATE_YYYYMMDD}_0900.dat"
SyncSumFile="SMS_${BUSINESS_DATE_YYYYMMDD}_0900.sync"

>${PathName}${DataSumFile}
>${PathName}${SyncSumFile}

Func_Get_Process_Env

BUSINESSDATE="${BYEAR}-${BMONTH}-${BDATE}"

   if ! [ -f ${InputFile} ]
   then
      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
      iecho "ERR: Export file ${InputFile} does not exists" | tee -a ${LOGFILE}
      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
      iecho "SMS Split file was failed                                                  " | tee -a ${LOGFILE}
      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
      exit 1
   fi
   # Check file Type

   FILE_ENCODE=$(file ${InputFile} | awk '{print $2}')
   if [ "${FILE_ENCODE}" = "ISO-8859" ]
   then
     iconv -f iso-8859-11 -sc -t utf-8 ${InputFile} > ${InputFile}.tmp
     if [ $? -ne 0 ]
     then
        iecho "ERR: Convert file (${InputFile}) failed" | tee -a ${LOGFILE}
        exit 1
     fi
     mv ${InputFile}.tmp ${InputFile}
     if [ $? -ne 0 ]
     then
        iecho "ERR: Move file (${InputFile}) failed" | tee -a ${LOGFILE}
        exit 1
     fi
   elif [ "${FILE_ENCODE}" != "UTF-8" ]
   then
     iecho "ERR: Source file format doesn't support"
     exit 1
   fi

   if [ $? -ne 0 ]
   then
      iecho "ERR: Move file (${InputFile}) failed" | tee -a ${LOGFILE}
      exit 1
   fi
   
   MaxRound=12 #Split to 12 round: 9.00 - 15.00 
   MaxRowPerFile=100000

   lineMax=`wc -l ${InputFile} | awk '{print $1}'`

   AvgRowPerRound=$(echo "(${lineMax}/${MaxRound})+1"|bc)
   idxRound=8
   idxRow=0
   while [ ${idxRound} -le ${MaxRound} ]
   do
      idxSeq=1
   
    while [ ${idxRow} -lt $(echo "${idxRound}*${AvgRowPerRound}"|bc) ] && [ ${idxRow} -lt ${lineMax} ]
    do
         split1=$(echo "${idxRow}+1"|bc)
   
         if [ $(echo "${idxRow}+${MaxRowPerFile}"|bc) -ge $(echo "${idxRound}*${AvgRowPerRound}"|bc) ]
         then
            if [ $(echo "${idxRound}*${AvgRowPerRound}"|bc) -ge ${lineMax} ]
            then
               split2=${lineMax}   
            else
               split2=$(echo "${idxRound}*${AvgRowPerRound}"|bc)
            fi
         else
            split2=$(echo "${idxRow}+${MaxRowPerFile}"|bc)
         fi
      
         DataFile="${BUSINESS_DATE_YYYYMMDD}_DRHY_OF-00_N_No_No_3_Pre_Spe_DTN_${idxRound}_${idxSeq}.dat"
         SyncFile="${BUSINESS_DATE_YYYYMMDD}_DRHY_OF-00_N_No_No_3_Pre_Spe_DTN_${idxRound}_${idxSeq}.sync"

         iecho "INF: Spliting ${DataFile}" | tee -a ${LOGFILE}
         sed -n "$split1","$split2"p ${InputFile} > ${PathName}${DataFile}
         echo "${DataFile}" > ${PathName}${SyncFile}
         echo "${DataFile}|$(echo "${split2}-${split1}+1"|bc)" >> ${PathName}${DataSumFile}
         echo "${SyncFile}|1" >> ${PathName}${DataSumFile}
         FullFileName="${FullFileName} ${PathName}${DataFile} ${PathName}${SyncFile}"
         idxRow=$(echo "${split2}"|bc)
         idxSeq=$(echo "${idxSeq}+1"|bc)

      done
      idxRound=$(expr ${idxRound} + 1)

   done


if [ $(wc -l ${PathName}${DataSumFile}|awk '{print $1}') -eq 0 ]
then
   echo "No File" > ${PathName}${DataSumFile}
   echo "0" > ${PathName}${SyncSumFile}
else
   echo "$(wc -l ${PathName}${DataSumFile} | awk '{print $1}')" > ${PathName}${SyncSumFile}
fi

FullFileName="${FullFileName} ${PathName}${DataSumFile} ${PathName}${SyncSumFile}"


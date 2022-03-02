#!/bin/ksh
##################################################################################################
#
# DESCRIPTION   : EXPORT_OB_DEALER.sh
# AUTHOR        : Naruebej H.
# CREATED DATE  : 2018-08-28
# USAGE         : EXPORT_OB_DEALER.sh
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
# Version   Changed By              Date                    Descriptions
# 1.0       Watcharin Ko.           2021-09-15              Remove function DTPVTB.SECUREACCESS
##################################################################################################

###################################### Get Varible Parameter #####################################
. ~${LOGNAME}/EDW.cfg

TOTAL_ROWS=0

Usage()
{
        echo "usage: ${PROGNAME} [Process Name] [Database Name] [Table Name] [Export File] [Log File] [Business Date]"
}

if [ $# -eq 6 ];
then
        PROCESS_NAME=$1
        DB=$2
        TABLE_NAME=$3
        EXPORT_FILE=$4
        LOG_FILE_EXPORT=$5
        BUSINESSDATE=$6
else
        Usage
        return 9
fi

DB=`echo ${DB} | tr '[:upper:]' '[:lower:]'`

###################################### Get Configuration file ####################################
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc
. ${TDENV}/EDW/CONF/TD/Database_Component.inc

FUSR=`grep ^${HostName} ${TDENV}/EDW/CONF/TD/File_Transfer_Configuration.cfg | awk -F"|" '{print $3}`
FPSS=`grep ^${HostName} ${TDENV}/EDW/CONF/TD/File_Transfer_Configuration.cfg | awk -F"|" '{print $4}`


LogTemp="${OutboundLogPath}/Outbound_${PROCESS_NAME}.temp"
FileTempA="${OutboundLogPath}/_${PROCESS_NAME}.temp"

LOGFILE="${ProcessLogPath}/${PROCESS_NAME}.log"
LOGFILEOutbound="${OutboundLogPath}/${PROCESS_NAME}.log"
LOGFILEOutbound="${OutboundLogPath}/${PROCESS_NAME}.log"



NFBUSINESSDATE=`echo "${BUSINESSDATE}" | tr -d '-'`
OUTBOUND_DATE=`Func_ShiftDate ${NFBUSINESSDATE} 1 YYYYMMDD`

iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOG_FILE_EXPORT}
iecho "Change Date of Outbound file from ${NFBUSINESSDATE} To ${OUTBOUND_DATE}" | tee -a ${LOG_FILE_EXPORT}

FullFileName=`echo "${EXPORT_FILE}" | sed s/${NFBUSINESSDATE}/${OUTBOUND_DATE}/g`
EXPORT_FILE=${FullFileName}

Output_Dir=$(dirname "${FullFileName}")
Output_File=$(basename "${FullFileName}")

SCRIPT="SELECT
              COALESCE(CAST(D_DETL.DEAL_MAST AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(D_DETL.DEAL_NUMB AS VARCHAR(255)),'') || '|' ||
              -- COALESCE(DTPVTB.SECUREACCESS('Unicode',D_D.DEAL_NAME),'') || '|' ||
              COALESCE(D_D.DEAL_NAME,'') || '|' ||
              COALESCE(CAST(TRIM(D_D.POST_CODE) AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(TRIM(D_D.CNTY_CODE) AS VARCHAR(255)),'') || '|' ||
              -- COALESCE(DTPVTB.SECUREACCESS('Unicode',D_D.CNTC_NAME),'') || '|' ||
              -- COALESCE(DTPVTB.SECUREACCESS('AlphaNumeric',D_D.CNTC_TELP_NUMB),'') || '|' ||
              COALESCE(D_D.CNTC_NAME,'') || '|' ||
              COALESCE(D_D.CNTC_TELP_NUMB,'') || '|' ||
              COALESCE(CAST(D_D.CNTC_FAX_NUMB AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(D_D.CNTC_EMAL AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(D_TYPE.DEAL_TYPE AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(D_TYPE.LONG_DESC AS VARCHAR(255)),'') || '|' ||
              COALESCE(TO_CHAR(D_D.LAST_CHNG_DTTM,'YYYY-MM-DD'),'')
        FROM ${DB_ODS}.DIM_CCB_RD_DEAL_DETL AS D_DETL
        LEFT JOIN ${DB_ODS}.DIM_CCB_RD_DEAL AS D_D
        ON D_DETL.DEAL_MAST = D_D.DEAL_MAST
        AND D_DETL.FILE_DATE = D_D.FILE_DATE

        LEFT JOIN  ${DB_ODS}.DIM_CCB_RD_DEAL_TYPE AS D_TYPE
        ON D_DETL.DEAL_TYPE = D_TYPE.DEAL_TYPE
        AND D_DETL.FILE_DATE = D_TYPE.FILE_DATE

        WHERE CAST(D_D.LAST_CHNG_DTTM AS DATE) = DATE'${BUSINESSDATE}'
          AND D_DETL.FILE_DATE = DATE'${BUSINESSDATE}';
"

. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${FullFileName}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
   if [ ${RETURN_CODE} -ne 0 ]
   then
            iecho "ERR: Export file Fail" | tee -a ${LOG_FILE_EXPORT}
            iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOG_FILE_EXPORT}
            return 9
   fi

TOTAL_ROWS=$( expr ${TOTAL_ROWS} + ${ACTIVITY_COUNT} )
ACTIVITY_COUNT=${TOTAL_ROWS}

# Generate LOG file of Iport format
# LOG_
# [2018-08-23][15:29:47]

IPORT_LOGFILE=`echo "LOG_${Output_File}" | tr '[:lower:]' '[:upper:]'`
IPORT_LOGFILE="${Output_Dir}/${IPORT_LOGFILE}"

CUR_DTTM=`date +[%Y-%m-%d][%H:%M:%S]`

iecho "Generate Iport Log file format " | tee -a ${LOG_FILE_EXPORT}
#iecho "       1 : $(basename ${IPORT_LOGFILE}) " | tee -a ${LOG_FILE_EXPORT}
iecho "       1 : ${IPORT_LOGFILE} " | tee -a ${LOG_FILE_EXPORT}

echo "START${CUR_DTTM}" | tee -a ${LOG_FILE_EXPORT} > ${IPORT_LOGFILE}
echo "===================================================" | tee -a ${LOG_FILE_EXPORT} >> ${IPORT_LOGFILE}
echo "TEXT_NAME                              TOTAL_RECORD" | tee -a ${LOG_FILE_EXPORT} >> ${IPORT_LOGFILE}
echo "===================================================" | tee -a ${LOG_FILE_EXPORT} >> ${IPORT_LOGFILE}
printf "%-30s %+20s\n" ${Output_File} ${TOTAL_ROWS}        | tee -a ${LOG_FILE_EXPORT} >> ${IPORT_LOGFILE}
echo "===================================================" | tee -a ${LOG_FILE_EXPORT} >> ${IPORT_LOGFILE}
echo "FINISH">> ${IPORT_LOGFILE}

iecho "Generate Iport Log file successful " | tee -a ${LOG_FILE_EXPORT}
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOG_FILE_EXPORT}

#CMDSQL=`echo "EXEC ${CTLMCDB}.CTLFW_REGISTER_EXTRACT('${CTL_ID}',${FILE_ID},'$(basename ${IPORT_LOGFILE})','',DATE'${BUSINESS_DATE}',DATE'$(date +%Y-%m-%d)',$(date +%M%H%S),$(date +%H%M%S),1,7);" `
#
#. ${MasterBteq} -db "${DB}" -md "command" -cm "${CMDSQL}" -lf "${LOG_FILE_EXPORT}"
#
#RETURN_CODE=$?
#
#if [ ${RETURN_CODE} -eq 0 ]
#then
#	iecho "INF: Register Extract Iport log File (${IPORT_LOGFILE}) Successful." | tee -a ${LOG_FILE_EXPORT}
#else
#	iecho "ERR: Register Extract Iport log File (${TABLE_NAME}) Failed." | tee -a ${LOG_FILE_EXPORT}
#	iecho "INF: See Log File (${OutboundLogPath}/Export_${TABLE_NAME}.log)" | tee -a ${LOG_FILE_EXPORT}
#	Func_ErrorExit 3007
#fi

ACTIVITY_COUNT=${TOTAL_ROWS}

FullFileName="${FullFileName} ${IPORT_LOGFILE}"

return $?

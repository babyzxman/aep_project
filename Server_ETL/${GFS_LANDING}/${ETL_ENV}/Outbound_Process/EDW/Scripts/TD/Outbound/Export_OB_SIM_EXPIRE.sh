#!/bin/ksh
##################################################################################################
#
# DESCRIPTION   : Export_SIM_EXPIRE.sh
# AUTHOR        : Naruebej H.
# CREATED DATE  : 2018-08-29
# USAGE         : Export_SIM_EXPIRE.sh
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
#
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
              COALESCE(CAST(TELP_NUMB AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(CARD_NUMB AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(SEQN AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(TRNS_STTS AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(EXPR_DATE AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(CRTD_DATE AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(LAST_CHNG_DATE AS VARCHAR(255)),'') AS ''
FROM (
    SELECT
          DTPVTB.SECUREACCESS('AlphaNumeric',RD_SIM_VALD.TELP_NUMB) TELP_NUMB,
          RD_SIM_VALD.CARD_NUMB CARD_NUMB,
          RD_SIM_VALD.SEQN SEQN,
          RD_SIM_VALD.TRNS_STTS TRNS_STTS,
          TRIM(TO_CHAR(RD_SIM_VALD.EXPR_DATE,'YYYY/MM/DD')) EXPR_DATE,
          TRIM(SUBSTR(CAST(RD_SIM_VALD.CRTD_DTTM AS CHAR(19)),1,4)||'/'||SUBSTR(CAST(RD_SIM_VALD.CRTD_DTTM AS CHAR(19)),6,2)||'/'||SUBSTR(CAST(RD_SIM_VALD.CRTD_DTTM AS CHAR(19)),9,2)) CRTD_DATE,
          TRIM(SUBSTR(CAST(RD_SIM_VALD.LAST_CHNG_DTTM AS CHAR(19)),1,4)||'/'||SUBSTR(CAST(RD_SIM_VALD.LAST_CHNG_DTTM AS CHAR(19)),6,2)||'/'||SUBSTR(CAST(RD_SIM_VALD.LAST_CHNG_DTTM AS CHAR(19)),9,2)) LAST_CHNG_DATE
    FROM ${DB_BASE}.DWR_CCB_RD_SIM_VALD RD_SIM_VALD
    WHERE RD_SIM_VALD.LAST_CHNG_DTTM >= '${BUSINESSDATE} 00:00:00'
      AND RD_SIM_VALD.LAST_CHNG_DTTM < '${BUSINESSDATE} 23:59:59'
      AND RD_SIM_VALD.SPCL_TYPE = 'O5'
    UNION
    SELECT
          DTPVTB.SECUREACCESS('AlphaNumeric',RD_SIM_VALD.TELP_NUMB) TELP_NUMB,
          RD_SIM_VALD.CARD_NUMB CARD_NUMB,
          RD_SIM_VALD.SEQN SEQN,
          RD_SIM_VALD.TRNS_STTS TRNS_STTS,
          TRIM(TO_CHAR(RD_SIM_VALD.EXPR_DATE,'YYYY/MM/DD')) EXPR_DATE,
          TRIM(SUBSTR(CAST(RD_SIM_VALD.CRTD_DTTM AS CHAR(19)),1,4)||'/'||SUBSTR(CAST(RD_SIM_VALD.CRTD_DTTM AS CHAR(19)),6,2)||'/'||SUBSTR(CAST(RD_SIM_VALD.CRTD_DTTM AS CHAR(19)),9,2)) CRTD_DATE,
          TRIM(SUBSTR(CAST(RD_SIM_VALD.LAST_CHNG_DTTM AS CHAR(19)),1,4)||'/'||SUBSTR(CAST(RD_SIM_VALD.LAST_CHNG_DTTM AS CHAR(19)),6,2)||'/'||SUBSTR(CAST(RD_SIM_VALD.LAST_CHNG_DTTM AS CHAR(19)),9,2)) LAST_CHNG_DATE
    FROM ${DB_BASE}.DWR_CCB_RD_SIM_VALD RD_SIM_VALD
      WHERE RD_SIM_VALD.LAST_CHNG_DTTM >= '${BUSINESSDATE} 00:00:00'
      AND RD_SIM_VALD.LAST_CHNG_DTTM < '${BUSINESSDATE} 23:59:59'
    UNION
    SELECT
          RD_SIMD_VALD.DMMY_NUMB TELP_NUMB,
          RD_SIMD_VALD.CARD_NUMB CARD_NUMB,
          RD_SIMD_VALD.SEQN SEQN,
          RD_SIMD_VALD.TRNS_STTS TRNS_STTS,
          TRIM(TO_CHAR(RD_SIMD_VALD.EXPR_DATE,'YYYY/MM/DD')) EXPR_DATE,
          TRIM(SUBSTR(CAST(RD_SIMD_VALD.CRTD_DTTM AS CHAR(19)),1,4)||'/'||SUBSTR(CAST(RD_SIMD_VALD.CRTD_DTTM AS CHAR(19)),6,2)||'/'||SUBSTR(CAST(RD_SIMD_VALD.CRTD_DTTM AS CHAR(19)),9,2)) CRTD_DATE,
          TRIM(SUBSTR(CAST(RD_SIMD_VALD.LAST_CHNG_DTTM AS CHAR(19)),1,4)||'/'||SUBSTR(CAST(RD_SIMD_VALD.LAST_CHNG_DTTM AS CHAR(19)),6,2)||'/'||SUBSTR(CAST(RD_SIMD_VALD.LAST_CHNG_DTTM AS CHAR(19)),9,2)) LAST_CHNG_DATE
    FROM ${DB_BASE}.DWR_CCB_RD_SIMD_VALD RD_SIMD_VALD
      WHERE RD_SIMD_VALD.LAST_CHNG_DTTM >= '${BUSINESSDATE} 00:00:00'
      AND RD_SIMD_VALD.LAST_CHNG_DTTM < '${BUSINESSDATE} 23:59:59'
      ) A
ORDER BY A.CARD_NUMB,A.EXPR_DATE
;"

. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${FullFileName}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
   if [ ${RETURN_CODE} -ne 0 ]
   then
		iecho "ERR: Export file Fail" | tee -a ${LOG_FILE_EXPORT}
		iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOG_FILE_EXPORT}
		return 9
   else

		TOTAL_ROWS=$( expr ${TOTAL_ROWS} + ${ACTIVITY_COUNT} )
		ACTIVITY_COUNT=${TOTAL_ROWS}

		# Generate LOG file of Iport format
		# LOG_
		# [2018-08-23][15:29:47]

		IPORT_LOGFILE=`echo "LOG_${Output_File}" | tr '[:lower:]' '[:upper:]'`
		IPORT_LOGFILE="${Output_Dir}/${IPORT_LOGFILE}"

		CUR_DTTM=`date +[%Y-%m-%d][%H:%M:%S]`

		iecho "Generate Iport Log file format " | tee -a ${LOG_FILE_EXPORT}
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
		#	iecho "INF: Register Extract Iport log File (${IPORT_LOGFILE}) Successful.                            " | tee -a ${LOG_FILE_EXPORT}
		#else
		#	iecho "ERR: Register Extract Iport log File (${TABLE_NAME}) Failed.                                " | tee -a ${LOG_FILE_EXPORT}
		#	iecho "INF: See Log File (${OutboundLogPath}/Export_${TABLE_NAME}.log)" | tee -a ${LOG_FILE_EXPORT}
		#	Func_ErrorExit 3007
		#fi
		FullFileName="${FullFileName} ${IPORT_LOGFILE}"
		return $?

fi

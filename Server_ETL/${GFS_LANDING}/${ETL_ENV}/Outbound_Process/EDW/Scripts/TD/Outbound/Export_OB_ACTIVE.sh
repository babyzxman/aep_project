#!/bin/ksh
##################################################################################################
#
# DESCRIPTION   : EXPORT_OB_ACTIVATE.sh
# AUTHOR        : Naruebej H.
# CREATED DATE  : 2018-08-29
# USAGE         : EXPORT_OB_ACTIVATE.sh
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

FUSR=`grep ^${HostName} ${TDENV}/EDW/CONF/TD/File_Transfer_Configuration.cfg | awk -F"|" '{print $3}'`
FPSS=`grep ^${HostName} ${TDENV}/EDW/CONF/TD/File_Transfer_Configuration.cfg | awk -F"|" '{print $4}'`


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
              COALESCE(CAST(TRIM(RDTP.CARD_NUMB) AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(TRIM(SUBSTR(CAST(CSSB.SWON_DTTM AS CHAR(19)),1,4)||'/'||SUBSTR(CAST(CSSB.SWON_DTTM AS CHAR(19)),6,2)||'/'||SUBSTR(CAST(CSSB.SWON_DTTM AS CHAR(19)),9,2)) AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(SUBSTR(TRIM(CSSB.DEAL_NUMB),1,5) AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',CSSB.SUBR_NUMB) AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(TRIM(SDVD.DMMY_NUMB) AS VARCHAR(255)),'') AS ''
        FROM ${TGTVDB}.ODS_CCB_CS_SUBR_AMPS AS CSSB
        -- LEFT JOIN ${ODSVRDB}.CCB_RD_TELP AS RDTP
        LEFT JOIN ${ODSVRDB}.DWR_CCB_RD_TELP AS RDTP
        ON CSSB.SUBR_NUMB = RDTP.TELP_NUMB
        -- LEFT JOIN ${IMGVRDB}.IM_RD_SIMD_VALD AS SDVD
        LEFT JOIN ${DB_OPR}.RD_SIMD_VALD AS SDVD
        ON SDVD.CARD_NUMB = RDTP.CARD_NUMB
        WHERE CSSB.SWON_DTTM >= '${BUSINESSDATE} 00:00:00'
        AND CSSB.SWON_DTTM < '${BUSINESSDATE} 23:59:59'
        AND RDTP.BLPD_CODE='01'

        UNION

        SELECT
              COALESCE(CAST(TRIM(CSSB.CARD_NUMB) AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(TRIM(SUBSTR(CAST(CSSB.SWON_DTTM AS CHAR(19)),1,4)||'/'||SUBSTR(CAST(CSSB.SWON_DTTM AS CHAR(19)),6,2)||'/'||SUBSTR(CAST(CSSB.SWON_DTTM AS CHAR(19)),9,2)) AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(SUBSTR(TRIM(CSSB.DEAL_NUMB),1,5) AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',CSSB.SUBR_NUMB) AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(TRIM(SDVD.DMMY_NUMB) AS VARCHAR(255)),'') AS ''
        FROM ${TGTVDB}.ODS_CCB_CS_SUBR_PCN AS CSSB
        -- LEFT JOIN ${ODSVRDB}.CCB_RD_TELP AS RDTP
        LEFT JOIN ${ODSVRDB}.DWR_CCB_RD_TELP AS RDTP
        ON CSSB.SUBR_NUMB = RDTP.TELP_NUMB
        -- LEFT JOIN ${IMGVRDB}.IM_RD_SIMD_VALD AS SDVD
        LEFT JOIN ${DB_OPR}.RD_SIMD_VALD AS SDVD
        ON SDVD.CARD_NUMB = RDTP.CARD_NUMB
        WHERE CSSB.SWON_DTTM >= '${BUSINESSDATE} 00:00:00'
        AND CSSB.SWON_DTTM < '${BUSINESSDATE} 23:59:59'
        AND RDTP.BLPD_CODE='02'

        UNION

        SELECT
              COALESCE(CAST(TRIM(RDTP.CARD_NUMB) AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(TRIM(SUBSTR(CAST(AHST.CRTD_DTTM AS CHAR(19)),1,4)||'/'||SUBSTR(CAST(AHST.CRTD_DTTM AS CHAR(19)),6,2)||'/'||SUBSTR(CAST(AHST.CRTD_DTTM AS CHAR(19)),9,2)) AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(SUBSTR(TRIM(CSSB.DEAL_NUMB),1,5) AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',CSSB.SUBR_NUMB) AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(TRIM(SDVD.DMMY_NUMB) AS VARCHAR(255)),'') AS ''
              --change IM_CCB_AH_HIST to DWO_CCB_AH_HIST
        FROM ${DB_ODS}.DWO_CCB_AH_HIST AS AHST
        LEFT JOIN ${TGTVDB}.ODS_CCB_CS_SUBR_AMPS AS CSSB
        ON (CSSB.CUST_NUMB = AHST.CUST_NUMB
        AND CSSB.SUBR_NUMB = AHST.SUBR_NUMB)
        -- LEFT JOIN ${ODSVRDB}.CCB_RD_TELP AS RDTP
        LEFT JOIN ${ODSVRDB}.DWR_CCB_RD_TELP AS RDTP
        ON CSSB.SUBR_NUMB = RDTP.TELP_NUMB
        -- LEFT JOIN ${IMGVRDB}.IM_RD_SIMD_VALD AS SDVD
        LEFT JOIN ${DB_OPR}.RD_SIMD_VALD AS SDVD
        ON SDVD.CARD_NUMB = RDTP.CARD_NUMB
        WHERE AHST.CRTD_DTTM >= '${BUSINESSDATE} 00:00:00'
        AND AHST.CRTD_DTTM < '${BUSINESSDATE} 23:59:59'
        AND RDTP.BLPD_CODE='01'
        AND AHST.ACTY_CODE = 'SBSIM'

        UNION

        SELECT
              COALESCE(CAST(TRIM(CSSB.CARD_NUMB) AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(TRIM(SUBSTR(CAST(AHST.CRTD_DTTM AS CHAR(19)),1,4)||'/'||SUBSTR(CAST(AHST.CRTD_DTTM AS CHAR(19)),6,2)||'/'||SUBSTR(CAST(AHST.CRTD_DTTM AS CHAR(19)),9,2)) AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(SUBSTR(TRIM(CSSB.DEAL_NUMB),1,5) AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',CSSB.SUBR_NUMB) AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(TRIM(SDVD.DMMY_NUMB) AS VARCHAR(255)),'') AS ''
              --change IM_CCB_AH_HIST to DWO_CCB_AH_HIST
        FROM ${DB_ODS}.DWO_CCB_AH_HIST AS AHST
        LEFT JOIN ${TGTVDB}.ODS_CCB_CS_SUBR_PCN AS CSSB
        ON (CSSB.CUST_NUMB = AHST.CUST_NUMB
        AND CSSB.SUBR_NUMB = AHST.SUBR_NUMB)
        -- LEFT JOIN ${ODSVRDB}.CCB_RD_TELP AS RDTP
        LEFT JOIN ${ODSVRDB}.DWR_CCB_RD_TELP AS RDTP
        ON CSSB.SUBR_NUMB = RDTP.TELP_NUMB
        -- LEFT JOIN ${IMGVRDB}.IM_RD_SIMD_VALD AS SDVD
        LEFT JOIN ${DB_OPR}.RD_SIMD_VALD AS SDVD
        ON SDVD.CARD_NUMB = RDTP.CARD_NUMB
        WHERE AHST.CRTD_DTTM >= '${BUSINESSDATE} 00:00:00'
        AND AHST.CRTD_DTTM < '${BUSINESSDATE} 23:59:59'
        AND RDTP.BLPD_CODE='02'
        AND AHST.ACTY_CODE = 'SBSIM';
"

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

        #IPORT_LOGFILE="${Output_Dir}/LOG_${Output_File}"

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


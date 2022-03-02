#!/bin/ksh
##################################################################################################
#
# DESCRIPTION   : Export_SUM_NUMBER.sh
# AUTHOR        : Naruebej H.
# CREATED DATE  : 2018-08-29
# USAGE         : Export_SUM_NUMBER.sh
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
              COALESCE(CAST(A.BLPD_CODE AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.AREA_CODE AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.IMSI_GRUP AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.SPCL_TYPE AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.SPCL_DESC AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.LIVE_FLAG AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.TELP_TYPE AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.ALLC_TYPE AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.GOLD_FLAG AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.SWOF_FLAG AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.MAP_CARD_FLAG AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.PRE_ACTV_FLAG AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.AMNT AS VARCHAR(255)),'') AS ''
         FROM ( SELECT
                      RD_TELP.BLPD_CODE,
                      RD_TELP.AREA_CODE,
                      RD_TELP.IMSI_GRUP,
                      MAST_SPCL_TYPE.SPCL_TYPE AS SPCL_TYPE,
                      MAST_SPCL_TYPE.SPCL_DESC AS SPCL_DESC,
                      RD_TELP.LIVE_FLAG,
                      RD_TELP.TELP_TYPE,
                      RD_TELP.ALLC_TYPE,
                      CASE WHEN RD_TELP.GOLD_TYPE IS NULL THEN 0 ELSE 1 END AS GOLD_FLAG,
                      CASE WHEN RD_TELP.SWOF_DATE IS NULL THEN 0 ELSE 1 END AS SWOF_FLAG,
                      CASE WHEN RD_TELP.CARD_NUMB IS NULL THEN 0 ELSE 1 END AS MAP_CARD_FLAG,
                      CASE WHEN RD_TELP.RESV_FLAG = '2' THEN 1 ELSE 0 END AS PRE_ACTV_FLAG,
                      COUNT(BLPD_CODE) AMNT
                FROM ${ODSVRDB}.DWR_CCB_RD_TELP AS RD_TELP
                LEFT JOIN ${DB_OPR}.MAST_SPCL_TYPE AS MAST_SPCL_TYPE
                ON TRIM(RD_TELP.SPCL_TYPE) = MAST_SPCL_TYPE.SPCL_TYPE
                GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12 ) AS A

                UNION

                SELECT
                      COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST(TRIM(MAST_SPCL_TYPE.SPCL_TYPE) AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST(TRIM(MAST_SPCL_TYPE.SPCL_DESC) AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST(0 AS VARCHAR(255)),'') AS ''
                FROM ${DB_OPR}.MAST_SPCL_TYPE AS MAST_SPCL_TYPE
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

#	CMDSQL=`echo "EXEC ${CTLMCDB}.CTLFW_REGISTER_EXTRACT('${CTL_ID}',${FILE_ID},'$(basename ${IPORT_LOGFILE})','',DATE'${BUSINESS_DATE}',DATE'$(date +%Y-%m-%d)',$(date +%M%H%S),$(date +%H%M%S),1,7);" `
#
#	. ${MasterBteq} -db "${DB}" -md "command" -cm "${CMDSQL}" -lf "${LOG_FILE_EXPORT}"
#
#	RETURN_CODE=$?
#
#	if [ ${RETURN_CODE} -eq 0 ]
#	then
#		iecho "INF: Register Extract Iport log File (${IPORT_LOGFILE}) Successful.                            " | tee -a ${LOG_FILE_EXPORT}
#	else
#		iecho "ERR: Register Extract Iport log File (${TABLE_NAME}) Failed.                                " | tee -a ${LOG_FILE_EXPORT}
#		iecho "INF: See Log File (${OutboundLogPath}/Export_${TABLE_NAME}.log)" | tee -a ${LOG_FILE_EXPORT}
#		Func_ErrorExit 3007
#	fi
FullFileName="${FullFileName} ${IPORT_LOGFILE}"
	return $?
fi
#!/bin/ksh
##################################################################################################
#
# DESCRIPTION   : Export_SUM_NUMBER.sh
# AUTHOR        : Naruebej H.
# CREATED DATE  : 2018-08-29
# USAGE         : Export_SUM_NUMBER.sh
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
              COALESCE(CAST(A.BLPD_CODE AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.AREA_CODE AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.IMSI_GRUP AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.SPCL_TYPE AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.SPCL_DESC AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.LIVE_FLAG AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.TELP_TYPE AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.ALLC_TYPE AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.GOLD_FLAG AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.SWOF_FLAG AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.MAP_CARD_FLAG AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.PRE_ACTV_FLAG AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.AMNT AS VARCHAR(255)),'') AS ''
         FROM ( SELECT
                      RD_TELP.BLPD_CODE,
                      RD_TELP.AREA_CODE,
                      RD_TELP.IMSI_GRUP,
                      MAST_SPCL_TYPE.SPCL_TYPE AS SPCL_TYPE,
                      MAST_SPCL_TYPE.SPCL_DESC AS SPCL_DESC,
                      RD_TELP.LIVE_FLAG,
                      RD_TELP.TELP_TYPE,
                      RD_TELP.ALLC_TYPE,
                      CASE WHEN RD_TELP.GOLD_TYPE IS NULL THEN 0 ELSE 1 END AS GOLD_FLAG,
                      CASE WHEN RD_TELP.SWOF_DATE IS NULL THEN 0 ELSE 1 END AS SWOF_FLAG,
                      CASE WHEN RD_TELP.CARD_NUMB IS NULL THEN 0 ELSE 1 END AS MAP_CARD_FLAG,
                      CASE WHEN RD_TELP.RESV_FLAG = '2' THEN 1 ELSE 0 END AS PRE_ACTV_FLAG,
                      COUNT(BLPD_CODE) AMNT
                FROM ${ODSVRDB}.DWR_CCB_RD_TELP AS RD_TELP
                LEFT JOIN ${DB_OPR}.MAST_SPCL_TYPE AS MAST_SPCL_TYPE
                ON TRIM(RD_TELP.SPCL_TYPE) = MAST_SPCL_TYPE.SPCL_TYPE
                GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12 ) AS A

                UNION

                SELECT
                      COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST(TRIM(MAST_SPCL_TYPE.SPCL_TYPE) AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST(TRIM(MAST_SPCL_TYPE.SPCL_DESC) AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST(0 AS VARCHAR(255)),'') AS ''
                FROM ${DB_OPR}.MAST_SPCL_TYPE AS MAST_SPCL_TYPE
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

#	CMDSQL=`echo "EXEC ${CTLMCDB}.CTLFW_REGISTER_EXTRACT('${CTL_ID}',${FILE_ID},'$(basename ${IPORT_LOGFILE})','',DATE'${BUSINESS_DATE}',DATE'$(date +%Y-%m-%d)',$(date +%M%H%S),$(date +%H%M%S),1,7);" `
#
#	. ${MasterBteq} -db "${DB}" -md "command" -cm "${CMDSQL}" -lf "${LOG_FILE_EXPORT}"
#
#	RETURN_CODE=$?
#
#	if [ ${RETURN_CODE} -eq 0 ]
#	then
#		iecho "INF: Register Extract Iport log File (${IPORT_LOGFILE}) Successful.                            " | tee -a ${LOG_FILE_EXPORT}
#	else
#		iecho "ERR: Register Extract Iport log File (${TABLE_NAME}) Failed.                                " | tee -a ${LOG_FILE_EXPORT}
#		iecho "INF: See Log File (${OutboundLogPath}/Export_${TABLE_NAME}.log)" | tee -a ${LOG_FILE_EXPORT}
#		Func_ErrorExit 3007
#	fi
FullFileName="${FullFileName} ${IPORT_LOGFILE}"
	return $?
fi
#!/bin/ksh
##################################################################################################
#
# DESCRIPTION   : Export_SUM_NUMBER.sh
# AUTHOR        : Naruebej H.
# CREATED DATE  : 2018-08-29
# USAGE         : Export_SUM_NUMBER.sh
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
              COALESCE(CAST(A.BLPD_CODE AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.AREA_CODE AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.IMSI_GRUP AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.SPCL_TYPE AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.SPCL_DESC AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.LIVE_FLAG AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.TELP_TYPE AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.ALLC_TYPE AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.GOLD_FLAG AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.SWOF_FLAG AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.MAP_CARD_FLAG AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.PRE_ACTV_FLAG AS VARCHAR(255)),'') || '|' ||
              COALESCE(CAST(A.AMNT AS VARCHAR(255)),'') AS ''
         FROM ( SELECT
                      RD_TELP.BLPD_CODE,
                      RD_TELP.AREA_CODE,
                      RD_TELP.IMSI_GRUP,
                      MAST_SPCL_TYPE.SPCL_TYPE AS SPCL_TYPE,
                      MAST_SPCL_TYPE.SPCL_DESC AS SPCL_DESC,
                      RD_TELP.LIVE_FLAG,
                      RD_TELP.TELP_TYPE,
                      RD_TELP.ALLC_TYPE,
                      CASE WHEN RD_TELP.GOLD_TYPE IS NULL THEN 0 ELSE 1 END AS GOLD_FLAG,
                      CASE WHEN RD_TELP.SWOF_DATE IS NULL THEN 0 ELSE 1 END AS SWOF_FLAG,
                      CASE WHEN RD_TELP.CARD_NUMB IS NULL THEN 0 ELSE 1 END AS MAP_CARD_FLAG,
                      CASE WHEN RD_TELP.RESV_FLAG = '2' THEN 1 ELSE 0 END AS PRE_ACTV_FLAG,
                      COUNT(BLPD_CODE) AMNT
                FROM ${ODSVRDB}.DWR_CCB_RD_TELP AS RD_TELP
                LEFT JOIN ${DB_OPR}.MAST_SPCL_TYPE AS MAST_SPCL_TYPE
                ON TRIM(RD_TELP.SPCL_TYPE) = MAST_SPCL_TYPE.SPCL_TYPE
                GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12 ) AS A

                UNION

                SELECT
                      COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST(TRIM(MAST_SPCL_TYPE.SPCL_TYPE) AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST(TRIM(MAST_SPCL_TYPE.SPCL_DESC) AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST('' AS VARCHAR(255)),'') || '|' ||
                      COALESCE(CAST(0 AS VARCHAR(255)),'') AS ''
                FROM ${DB_OPR}.MAST_SPCL_TYPE AS MAST_SPCL_TYPE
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

#	CMDSQL=`echo "EXEC ${CTLMCDB}.CTLFW_REGISTER_EXTRACT('${CTL_ID}',${FILE_ID},'$(basename ${IPORT_LOGFILE})','',DATE'${BUSINESS_DATE}',DATE'$(date +%Y-%m-%d)',$(date +%M%H%S),$(date +%H%M%S),1,7);" `
#
#	. ${MasterBteq} -db "${DB}" -md "command" -cm "${CMDSQL}" -lf "${LOG_FILE_EXPORT}"
#
#	RETURN_CODE=$?
#
#	if [ ${RETURN_CODE} -eq 0 ]
#	then
#		iecho "INF: Register Extract Iport log File (${IPORT_LOGFILE}) Successful.                            " | tee -a ${LOG_FILE_EXPORT}
#	else
#		iecho "ERR: Register Extract Iport log File (${TABLE_NAME}) Failed.                                " | tee -a ${LOG_FILE_EXPORT}
#		iecho "INF: See Log File (${OutboundLogPath}/Export_${TABLE_NAME}.log)" | tee -a ${LOG_FILE_EXPORT}
#		Func_ErrorExit 3007
#	fi
FullFileName="${FullFileName} ${IPORT_LOGFILE}"
	return $?
fi


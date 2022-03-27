###########################################################################################################
#---------------------------------------------ADHOC REPORT------------------------------------------------#
###########################################################################################################
#DESCRIPTION: Data for C/N
#PATH: /ISSUE/Scripts/ADHOC/CNProject
#OUTPUT: /ISSUE/Scripts/ADHOC/CNProject/Output
#REFER: 
#INTERACTION: 
#AUTHOR: Karith Rungwattana
#CREATED DATE: 2014-02-23
#MODIFY 2014-03-19: Change QUALIFY FROM ORDER BY COALESCE(SUBR.SWOF_DT,DATE '9999-12-31') >> ORDER BY COALESCE(SUBR.SWOF_DT,TIMESTAMP '9999-12-31 23:59:59')
#MODIFY 2014-03-19: Change - day from 6 to 10 in TMPPRVPACK
#MODIFY 2014-07-09: Songkiat N.: Add Daily Process
#MODIFY 2016-05-23: Piyanat K.:  Added CHECK PATH EXISTS ${NASS_PATH}/Source
#MODIFY 2017-03-22: Thanapol P.: change path of user outbound.
#MODIFY 2020-09-08: Nattapon B.: On Header remove system table migration to Vertica
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++#
#------------------------------------------PARAMETER ADHOC REPORT-----------------------------------------#
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++#

## ADD CLASS
#. /ISSUE/Common/td_config.inc
. ~${LOGNAME}/EDW.cfg

##### Get Configuration file #####
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc
. ${TDENV}/EDW/CONF/TD/Database_Component.inc

## LOG FILE
#PROCESSNAME=CNProject
CURR_DTTM_LOG=`date +\%Y-\%m-\%d_\%H:\%M:\%S`


## DECLARE
PROCESS_NAME=$1
DB=$2
TABLE_NAME=$3
OUT_FILE_TEMP=$4	#"${FullFileName}" 
LOGFILE=$5	#"${OutboundLogPath}/Export_${TABLE_NAME}.log" 
BUSINESSDATE=$6	#"${BUSINESSDATE}"

# remove "-" character from date format
BUSINESSDATE=`echo ${BUSINESSDATE} | sed 's/-//g'`

JOB_NUMB=CNProject
JOB_TABLE=T_${JOB_NUMB}

## NASSAF PATH
# if [ "${TDENV}" = "/DEV" ]
# then
# 	#EDIT BY G-ABLE TEAM CHANGE PATH
# 	# NASS_PATH=${TDENV}/MP/APP/dw_share2/Output/${JOB_NUMB}
# 	NASS_PATH=/gfs_landing1/OUTPUT/MP/APP/dw_share2/Output/${JOB_NUMB}
# else
# 	#EDIT BY G-ABLE TEAM CHANGE PATH
# 	# NASS_PATH=${TDENV}/MP/APP/dw_share/Output/${JOB_NUMB}
# 	NASS_PATH=/gfs_landing1/OUTPUT/MP/APP/dw_share/Output/${JOB_NUMB}
# fi
#EDIT BY G-ABLE TEAM CHANGE PATH
# NASS_PATH=${TDENV}/MP/APP/dw_share/Output/${JOB_NUMB}
NASS_PATH=/gfs_landing1/OUTPUT/MP/APP/dw_share/Output/${JOB_NUMB}

## DATABASE & TABLE
#DBNAME=PDWRKEDW
DBNAME=${STGDB}

## VARIABLE
ERR_MSG=""
SENDSMS=""
EXIT_CODE=0
CURR_DTTM=`date '+%Y-%m-%d_%H:%M:%S'`

## E-MAIL
EMAIL_TITLE="CNProject: Data for C/N"
#EMAIL_LIST="SuphitchaR@dtac.co.th Saksuriya@dtac.co.th PitchanunP@dtac.co.th PrapatL@dtac.co.th INFORMATIONDELIVERY@dtac.co.th DM-OperationBDSDept@dtac.co.th DM-AdministratorBDSDept@dtac.co.th"

# wait Test
# EMAIL_LIST="peeraya.sawangsri@dtac.co.th Saksuriya@dtac.co.th PitchanunP@dtac.co.th PrapatL@dtac.co.th DM-OperationBDSDept@dtac.co.th DM-AdministratorBDSDept@dtac.co.th"
EMAIL_LIST="manthana.thongkam@dtac.co.th"

###EMAIL_LIST="thanapolp@dtac.co.th" ### for unit test
# Removed email
# SuphitchaR@dtac.co.th 
# INFORMATIONDELIVERY@dtac.co.th 
# Add email
# peeraya.sawangsri@dtac.co.th

## PASS PARAMETER
# Fix PERIOD variable to d for execute only Daily when convert to EDW OUTBOUND
PERIOD=d
#CURR_DATE=$2
CURR_DATE=${BUSINESSDATE}

## QueryBand
JOBID=CNProject

#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++#


###########################################################################################################
#----------------------------------------------MAIL ABORT-----------------------------------------------#
###########################################################################################################
MAIL_ABORT(){

MAIL_FILE=${OutboundLogPath}/mail.txt
iecho "${ERR_MSG}" >> ${MAIL_FILE}
#SendMail1 "!! ABORT ${EMAIL_TITLE} ${AS_OF_DATE}" "INFORMATIONDELIVERY@dtac.co.th DM-OperationBDSDept@dtac.co.th DM-AdministratorBDSDept@dtac.co.th DE230048@Teradata.com" "${MAIL_FILE}"
#SendMail1 "!! ABORT ${EMAIL_TITLE} ${AS_OF_DATE}" "DM-OperationBDSDept@dtac.co.th DM-AdministratorBDSDept@dtac.co.th DE230048@Teradata.com" "${MAIL_FILE}"
#SendSMS2 "/ISSUE/Common/SMSList.txt" "[Fail][${PROCESSNAME}][${OF_DATE}]:${SENDSMS}"
mutt -s "${EMAIL_TITLE}" "${EMAIL_LIST}" < ${MAIL_FILE}
rm ${MAIL_FILE}

Func_Display_Error "${ERR_MSG}"
Func_Display_Fail

EXIT_CODE=1
}
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++#

###########################################################################################################
#---------------------------------------MAIL NOT HAVE SOURCE FILE----------------------------------------#
###########################################################################################################
MAIL_NO_SRC_FILE(){

EMAIL_TITLE="${EMAIL_TITLE} (${PERIOD}) as of"
MAIL_FILE=${OutboundLogPath}/${JOB_NUMB}_${PERIOD}_Sendmail.txt
iecho "--Auto Send Mail--" >> ${MAIL_FILE}
iecho "Run Date: `date '+20%y%m%d'`" >> ${MAIL_FILE}
iecho "-----------------------\n" >> ${MAIL_FILE}
iecho "${ERR_MSG}" >> ${MAIL_FILE}

iecho "\n----------------------------" >> ${MAIL_FILE}
iecho "INFORMATION DELIVERY UNIT" >> ${MAIL_FILE}
#iecho "$(PrintTimeStamp)" >> ${MAIL_FILE}
iecho $(date +"%Y-%m-%d %T") >> ${MAIL_FILE}
iecho "Note: This email has been generated automatically from Unix System. Please do not reply to this email. " >> ${MAIL_FILE}
iecho ${MAIL_FILE}
#SendMail1 "${EMAIL_TITLE} ${AS_OF_DATE}" "${EMAIL_LIST}" "${MAIL_FILE}"
mutt -s "${EMAIL_TITLE}" "peeraya.sawangsri@dtac.co.th, Saksuriya@dtac.co.th, PitchanunP@dtac.co.th, PrapatL@dtac.co.th" < ${MAIL_FILE}
rm ${MAIL_FILE}
#SendSMS2 "/ISSUE/Common/SMSList.txt" "[Success][${PROCESSNAME}][${OF_DATE}]:Run successfully, ${SENDSMS}"

# EXIT_CODE=1
}
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++#


###########################################################################################################
#----------------------------------------------GET PARAMETER----------------------------------------------#
###########################################################################################################
GET_PARAMETER(){

#+++++ CHECK PARAMETER +++++#
if [ "${PERIOD}" == "d" -o "${PERIOD}" == "D" ]; then
	PERIOD=Daily
	 DAYS=2
	 ADDI_PERIOD=22
	# DAYS=1
	# ADDI_PERIOD=21
	
elif [ "${PERIOD}" == "w" -o "${PERIOD}" == "W" ]; then
	PERIOD=Weekly
	# DAYS=2
	# ADDI_PERIOD=22
	DAYS=1
	ADDI_PERIOD=21
elif [ "${PERIOD}" == "m" -o "${PERIOD}" == "M" ]; then
	PERIOD=Monthly
	DAYS=3
	ADDI_PERIOD=15
else
	ERR_MSG="Pass parameter incorrect ([d or D for Daily] or [w or W for Weekly] or [m or M for Monthly])."
	iecho ${ERR_MSG}
	SENDSMS="Pass parameter incorrect."
	##MAIL_ABORT
	return 8
fi

JOBID=${JOBID}_${PERIOD}

if [ "${CURR_DATE}" == "" ]; then
	ERR_MSG="Not have date parameter."
	iecho ${ERR_MSG}
	SENDSMS="Not have date parameter."
	##MAIL_ABORT
	return 8
fi

# #+++++ Parameter +++++#
# TBL_NAME=${JOB_TABLE}_Period_${PERIOD}
# SRC_FILE=${JOB_NUMB}_Period_${PERIOD}

# PARAM=`echo "
	# --SELECT DATABASENAME, TABLENAME FROM DBC.TABLES WHERE DATABASENAME = '${DBNAME}' AND TABLENAME = '${TBL_NAME}';
	# -- .IF ACTIVITYCOUNT != 0 THEN DROP TABLE IF EXISTS  ${DBNAME}.${TBL_NAME};

	# CREATE TABLE ${DBNAME}.${TBL_NAME} AS (
		# SELECT (TO_CHAR(CAST('${CURR_DATE} AS DATE ), 'YYYYMMDD') - ${DAYS}) AS_OF_DATE,
			# (TO_CHAR(CAST('${CURR_DATE} AS DATE ), 'YYYYMMDD') - ${ADDI_PERIOD} - ${DAYS}) ADDI_STRT_DT
	# )   ;
# "`

# . ${risql} "${DB}" "${PARAM}" "None" "${JOBID}" "1" "${CURR_DATE}"

# if [ $? -ne 0 ]
# then
	# ERR_MSG="Preparing date parameter was failed on function GET_PARAMETER()."
	# echo ${ERR_MSG}
	# SENDSMS="Preparing date failed."
	# #MAIL_ABORT
	# return
# fi

# UNLD_PRM=`echo "SELECT "
		# Cast_func "CAST((AS_OF_DATE (FORMAT 'YYYY-MM-DD')) AS CHAR(10))" "NORMAL"
		# Cast_func "CAST((AS_OF_DATE (FORMAT 'YYYYMMDD')) AS CHAR(8))" "NORMAL"
		# Cast_func "CAST((AS_OF_DATE (FORMAT 'YYYYMM')) AS CHAR(6))" "NORMAL"
		# Cast_func "CAST((ADDI_STRT_DT (FORMAT 'YYYY-MM-DD')) AS CHAR(10))" "lastflag"
	# echo "FROM ${DBNAME}.${TBL_NAME};
	# "`
	
# . ${unload} "${DB}" "${UNLD_PRM}" "${ADHOC_SCRIPT}/${SRC_FILE}.txt" "" "${JOB_TABLE}_${PERIOD}"

GetDateLog="${OutboundLogPath}/Outbound_${PROCESS_NAME}_STEP_Prepare_Mload.log"

SCRIPTS=`echo "
		SELECT 	TO_CHAR(CAST(TO_CHAR(CAST('${CURR_DATE}' as DATE) , 'YYYYMMDD')as DATE) - ${DAYS} ,'YYYY-MM-DD') || '|' ||
		TO_CHAR(CAST(TO_CHAR(CAST('${CURR_DATE}' as DATE) , 'YYYYMMDD')as DATE) - ${DAYS} ,'YYYYMMDD') || '|' ||
		TO_CHAR((CAST(TO_CHAR(CAST('${CURR_DATE}' AS DATE) , 'YYYYMMDD')as date)- ${DAYS}) ,'YYYYMM') || '|' ||
		TO_CHAR((CAST(TO_CHAR(CAST('${CURR_DATE}' AS DATE) , 'YYYYMMDD') as DATE) - ${ADDI_PERIOD} - ${DAYS}) ,'YYYY-MM-DD') || '|' ||
		NVL(TO_CHAR((CAST(TO_CHAR(CAST('${CURR_DATE}' AS DATE) , 'YYYYMMDD')as DATE) - ${DAYS} + 1),'YYYY-MM-DD'),'')
			;
		"`
	FileTempA="${OutboundLogPath}/Outbound_get_Date_${PROCESS_NAME}.log"
	. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPTS}" -ef "${FileTempA}" -lf "${GetDateLog}" ${BTEQUSRPASSPARAM}

	
if [ $? -ne 0 ]
then
	ERR_MSG="Unload date parameter was failed on function GET_PARAMETER()."
	iecho ${ERR_MSG}
	iecho "See Log: ${GetDateLog}"
	#SENDSMS="Unload date failed."
	##MAIL_ABORT
	Func_ErrorExit 2433
	return 8
fi

AS_OF_DATE=`cat ${FileTempA} | awk 'BEGIN {FS="|"}{print $1}'`
OF_DATE_DT=`cat ${FileTempA} | awk 'BEGIN {FS="|"}{print $2}'`
OF_DATE_MT=`cat ${FileTempA} | awk 'BEGIN {FS="|"}{print $3}'`
ADDI_STRT_DT=`cat ${FileTempA} | awk 'BEGIN {FS="|"}{print $4}'`
SNP_DATE=`cat ${FileTempA} | awk 'BEGIN {FS="|"}{print $5}'`
ADDI_END_DT=${AS_OF_DATE}

if [ ${PERIOD} == "Daily" or ${PERIOD} == "Weekly" ]; then
	OF_DATE=${OF_DATE_DT}
else
	OF_DATE=${OF_DATE_MT}
fi

iecho "##################################"
iecho "#         PARAMETERS             #"
iecho "##################################"
iecho " Period Type : ${PERIOD} "
iecho " As of Date : ${AS_OF_DATE} "
iecho "    of Date : ${OF_DATE} "
iecho " Additional Start Date : ${ADDI_STRT_DT} "
iecho " Additional End Date : ${ADDI_END_DT} "
iecho " COMMON Date : ${SNP_DATE} "
iecho "##################################"

rm -f ${FileTempA}

}

#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++#
TOUCHOUTPUTFILE()
{
	iecho "INF: Touch 0 Byte output file."
	iecho "INF: ${OUT_FILE}"
	touch ${OUT_FILE}
}

###########################################################################################################
#------------------------------------------------RUN STEP-------------------------------------------------#
###########################################################################################################
MLOAD_SRC(){
 

PreMloadLog="${OutboundLogPath}/Outbound_${PROCESS_NAME}_STEP_Prepare_Mload.log"

TBL_NAME=${JOB_TABLE}_SRC_${PERIOD}
SRC_FILE=${NASS_PATH}/Source/${JOB_NUMB}_SRC_${PERIOD}_${OF_DATE}.txt

#+++++ CHECK PATH EXISTS +++++#
if [ ! -d ${NASS_PATH}/Source ]; then
	ERR_MSG="Cannot access ${NASS_PATH}/Source directory."
	iecho "${ERR_MSG}"
	MAIL_ABORT
	return 8
fi


#+++++ CHECK FILE EXISTS +++++#
if [ ! -e ${SRC_FILE} ]; then
	ERR_MSG="Source file  ${SRC_FILE}  does not exists."
	ERR_MSG="${ERR_MSG}\n Touch 0 Byte output file.\n ${OUT_FILE}"
	iecho ${ERR_MSG}
	SENDSMS="Source file not exists."

	if [ ${PERIOD} = "Daily" ]; then
		MAIL_NO_SRC_FILE
		TOUCHOUTPUTFILE
		#Func_Display_Success
		return 0
	# else
		##MAIL_ABORT
		# exit 8
	fi
else
	iecho "INF: Source file ${SRC_FILE} ready."
fi

#+++++ CHECK DATA IN FILE +++++#
RECORDS_NUMB=`wc -l  ${SRC_FILE} | awk -F' ' '{print $1}'`
if [ ${RECORDS_NUMB} == 0 ]; then
	ERR_MSG="Source file  ${JOB_NUMB}_SRC_${PERIOD}_${OF_DATE}.txt  not have data."
	iecho ${ERR_MSG}
	SENDSMS="Source file no data."
	##MAIL_ABORT
	return 8
else
	iecho "INF: Number of source rows: ${RECORDS_NUMB}"
fi

#+++++ RELEASE TEMP LOG +++++#
SCRIPT=`echo "
	-- .SET errorlevel (2580,3807) severity 0;
	
	DROP TABLE IF EXISTS  ${DBNAME}.${TBL_NAME};
	CREATE TABLE ${DBNAME}.${TBL_NAME}  ( IMEI VARCHAR(20) ) ;
	DROP TABLE IF EXISTS  ${UTLDB}.ET1_${TBL_NAME};
	DROP TABLE IF EXISTS  ${UTLDB}.ET2_${TBL_NAME};
	DROP TABLE IF EXISTS  ${DBNAME}.WT_${TBL_NAME};
	DROP TABLE IF EXISTS  ${UTLDB}.LG_${TBL_NAME};
	-- RELEASE MLOAD ${DBNAME}.${TBL_NAME};
	-- RELEASE MLOAD ${DBNAME}.${TBL_NAME} IN APPLY;
	
"`

#. ${risql} "${DB}" "${SCRIPT}" "None" "${JOBID}" "1" "${AS_OF_DATE}"

	FileTempA="${OutboundLogPath}/Outbound_get_Date_${PROCESS_NAME}.log"
	. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -lf "${PreMloadLog}" ${BTEQUSRPASSPARAM}

iecho "Clear utlity ${PreMloadLog} completed."

LogMload="${OutboundLogPath}/Outbound_${PROCESS_NAME}_STEP_Mload.log"

# INSERT DATA FROM FILE BY G-ABLE TEAM
Path_Tamp_file="${TmpPath}/${JOB_NUMB}_SRC_${PERIOD}_${OF_DATE}.txt.tmp"
# grep -iv "IMEI" ${SRC_FILE}|awk -F'|' '{print $5}'  > $Path_Tamp_file
cp ${SRC_FILE} $Path_Tamp_file
TABLE_DESC="${DBNAME}.${TBL_NAME}"
DATA_FILE="$Path_Tamp_file"
iecho "TABLE_DESC : $TABLE_DESC"
iecho "DATA_FILE  : $DATA_FILE"
SQL_COPY="COPY $TABLE_DESC FROM LOCAL '$DATA_FILE' DELIMITER ' ' NULL '' DIRECT;"
vsql -c "$SQL_COPY"
# vsql -h host.docker.internal -U dbadmin -c "$SQL_COPY"
rm -rf ${Path_Tamp_file}

# #+++++ EXECUTE MLOAD +++++#
# mload << EOFL >>${LogMload} 2>${LogMload}
# .LOGTABLE ${UTLDB}.LG_${TBL_NAME};
# .LOGON ${TPID}/${EDWT1USER},${EDWT1PWD};
# DATABASE ${TGDB};

# DROP TABLE IF EXISTS  "${UTLDB}".ET1_${TBL_NAME};
# DROP TABLE IF EXISTS  "${UTLDB}".ET2_${TBL_NAME};

# DELETE FROM "${DBNAME}"."${TBL_NAME}" ALL;

# .BEGIN IMPORT MLOAD
# 	SESSIONS 8 4
# 	TABLES
# 		 "${DBNAME}"."${TBL_NAME}"
# 	 WORKTABLES
# 		 "${DBNAME}"."WT_${TBL_NAME}"
# 	 ERRORTABLES
# 		 "${UTLDB}"."ET1_${TBL_NAME}"
# 		 "${UTLDB}"."ET2_${TBL_NAME}";

# .LAYOUT LAYOUT_LABEL INDICATORS;

# .FIELD "IMEI"			* VARCHAR(255);

# .DML LABEL DML_INSERT_ALL;
# 	INSERT INTO "${STGDB}"."${TBL_NAME}" (
# 		"IMEI" )
# 	VALUES (
# 		:"IMEI" );

# .IMPORT
# 	INFILE ${SRC_FILE}
# 	FORMAT VARTEXT
# 	LAYOUT LAYOUT_LABEL
# 	APPLY DML_INSERT_ALL;
# .END MLOAD;

# .LOGOFF;
# EOFL
script_update="update ${DBNAME}.${TBL_NAME} set IMEI = DTPVTB.SECUREPROTECT('AlphaNumeric',IMEI); COMMIT;"
. ${MasterBteq} -db "${DB}" -md "command" -cm "${script_update}" -ef "${FileTempA}" -lf "${GetDateLog}" ${BTEQUSRPASSPARAM}

if [ $? -ne 0 ]
then
	ERR_MSG="Preparing source file data was failed on function MLOAD_SRC()."
	iecho ${ERR_MSG}
	SENDSMS="Preparing source file failed."
	##MAIL_ABORT
	iecho "INF: See log: ${LogMload}"
	return 8
else
	iecho "MLOAD data to ${DBNAME}.${TBL_NAME} table completed."
	iecho "See Detail: ${LogMload}"
fi

iecho "Cellect statistic on ${DBNAME}.${TBL_NAME}"

# SCRIPT=`echo "
# 	COLLECT STATISTICS ON ${DBNAME}.${TBL_NAME} COLUMN(IMEI);
# "`

CllctStatStgLog="${OutboundLogPath}/Outbound_${PROCESS_NAME}_STEP_CllctStat_Staging.log"

    # . ${MasterBteq} -md command -cm "${SCRIPT}" -lf "${CllctStatStgLog}" ${BTEQUSRPASSPARAM}

    RETURN_CODE=$?

    if [ ${RETURN_CODE} -ne 0 ]; then
      iecho "INF: Collect statistic table ${DBNAME}.${TBL_NAME} failed." 
      #Func_ErrorExit 2007
    fi

}
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++#

CHK_SBSCRPN(){

## SBSCRPN POSTPAID
SCRIPT=`echo "
	SELECT DAY_ID
	FROM ${TODSDB}.SNP_SBSCRPN_POP
	WHERE DAY_ID = '${SNP_DATE}' LIMIT 1;

	-- .IF ACTIVITYCOUNT = 0 THEN .QUIT 8
"`
#. ${risql} "${DB}" "${SCRIPT}" "None" "${JOBID}" "1" "${SNP_DATE}"

LogTemp_SBSCRPN="${OutboundLogPath}/Outbound_${PROCESS_NAME}_CHK_SBSCRPN.log"

. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -lf "${LogTemp_SBSCRPN}" ${BTEQUSRPASSPARAM}
	
if [ $? -ne 0 ]
then
	ERR_MSG="No data from table ${TODSDB}.SNP_SBSCRPN_POP as of '${SNP_DATE}'."
	iecho ${ERR_MSG}
	SENDSMS="No data on SNP_SBSCRPN_POP."
	##MAIL_ABORT
	return 8
fi

## SBSCRPN PREPAID
SCRIPT=`echo "
	SELECT DAY_ID
	FROM ${TODSDB}.SNP_SBSCRPN_PRP
	WHERE DAY_ID = '${SNP_DATE}' LIMIT 1;

	-- .IF ACTIVITYCOUNT = 0 THEN .QUIT 8
"`
#. ${risql} "${DB}" "${SCRIPT}" "None" "${JOBID}" "1" "${SNP_DATE}"

. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -lf "${LogTemp_SBSCRPN}" ${BTEQUSRPASSPARAM}

if [ $? -ne 0 ]
then
	ERR_MSG="No data from table ${TODSDB}.SNP_SBSCRPN_PRP as of '${SNP_DATE}'."
	iecho ${ERR_MSG}
	SENDSMS="No data on SNP_SBSCRPN_PRP."
	#MAIL_ABORT
	return 8
fi

## ACCOUNT POSTPAID
SCRIPT=`echo "
	SELECT DAY_ID
	FROM ${TODSDB}.SNP_ACCOUNT_POP
	WHERE DAY_ID = '${SNP_DATE}' LIMIT 1;

	-- .IF ACTIVITYCOUNT = 0 THEN .QUIT 8
"`
#. ${risql} "${DB}" "${SCRIPT}" "None" "${JOBID}" "1" "${SNP_DATE}"

. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -lf "${LogTemp_SBSCRPN}" ${BTEQUSRPASSPARAM}

if [ $? -ne 0 ]
then
	ERR_MSG="No data from table ${TODSDB}.SNP_ACCOUNT_POP as of '${SNP_DATE}'."
	iecho ${ERR_MSG}
	SENDSMS="No data on SNP_ACCOUNT_POP."
	#MAIL_ABORT
	return 8
fi

## ACCOUNT PREPAID
SCRIPT=`echo "
	SELECT DAY_ID
	FROM ${TODSDB}.SNP_ACCOUNT_PRP
	WHERE DAY_ID = '${SNP_DATE}' LIMIT 1;

	-- .IF ACTIVITYCOUNT = 0 THEN .QUIT 8
"`
#. ${risql} "${DB}" "${SCRIPT}" "None" "${JOBID}" "1" "${SNP_DATE}"

. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -lf "${LogTemp_SBSCRPN}" ${BTEQUSRPASSPARAM}

if [ $? -ne 0 ]
then
	ERR_MSG="No data from table ${TODSDB}.SNP_ACCOUNT_PRP as of '${SNP_DATE}'."
	iecho ${ERR_MSG}
	SENDSMS="No data on SNP_ACCOUNT_PRP."
	#MAIL_ABORT
	return 8
fi

## CUSTOMER
SCRIPT=`echo "
	SELECT DAY_ID
	FROM ${TODSDB}.SNP_CUSTOMER
	WHERE DAY_ID = '${SNP_DATE}' LIMIT 1;

	-- .IF ACTIVITYCOUNT = 0 THEN .QUIT 8
"`
#. ${risql} "${DB}" "${SCRIPT}" "None" "${JOBID}" "1" "${SNP_DATE}"

. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -lf "${LogTemp_SBSCRPN}" ${BTEQUSRPASSPARAM}

if [ $? -ne 0 ]
then
	ERR_MSG="No data from table ${TODSDB}.SNP_CUSTOMER as of '${SNP_DATE}'."
	iecho ${ERR_MSG}
	SENDSMS="No data on SNP_CUSTOMER."
	#MAIL_ABORT
fi

	iecho "See Log: ${LogTemp_SBSCRPN}"



}
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++#

RUN_STEP1(){

# Command by G-Able 2021-05-09
# TBL_NAME=${JOB_TABLE}_IMEI_${PERIOD}
# TBL_NAME_REF=${JOB_TABLE}_SRC_${PERIOD}
TBL_DIM_PKG_MAIN="CN_DIM_PKG_MAIN"
TBL_DIM_PKG_SPLMNTRY="CN_DIM_PKG_SPLMNTRY"

TBL_NAME=${JOB_TABLE}_IMEI_${PERIOD}
#TBL_NAME_REF=${JOB_TABLE}_SRC_${PERIOD}
TBL_NAME_REF=DIM_DEF_CNPROJECT_SRC_DAILY


SCRIPT=`echo "

	--SELECT DATABASENAME, TABLENAME FROM DBC.TABLES WHERE DATABASENAME = '${DBNAME}' AND TABLENAME = '${TBL_NAME}';
	-- .IF ACTIVITYCOUNT != 0 THEN DROP TABLE IF EXISTS  ${DBNAME}.${TBL_NAME};
	DROP TABLE IF EXISTS  ${DBNAME}.${TBL_NAME};
	CREATE TABLE ${DBNAME}.${TBL_NAME} 	      
        (IMEI VARCHAR(20)  ,
         IMEI_RNG VARCHAR(8)  ,
         CUST_NUMB INTEGER,
         SUBR_NUMB CHAR(20)  
		 )
       ;

	--SELECT DATABASENAME, TABLENAME FROM DBC.TABLES WHERE DATABASENAME = '${DBNAME}' AND TABLENAME = '${TBL_DIM_PKG_MAIN}';
	-- .IF ACTIVITYCOUNT != 0 THEN DROP TABLE IF EXISTS  ${DBNAME}.${TBL_DIM_PKG_MAIN};
	DROP TABLE IF EXISTS  ${DBNAME}.${TBL_DIM_PKG_MAIN};
	CREATE TABLE ${DBNAME}.${TBL_DIM_PKG_MAIN} 	      
    (SBSCRPN_ID INTEGER,
	 PKG_ID VARCHAR(10)  ,
	 PKG_NM Varchar(80)  ,
	 PKG_START_DT TIMESTAMP(6),
	 PKG_END_DT TIMESTAMP(6),
	 CREATE_DT TIMESTAMP(6) )
	;

	INSERT INTO ${DBNAME}.${TBL_DIM_PKG_MAIN}
	SELECT  
	    SBSCRPN_ID
	   ,PKG_ID
	   ,PKG_NM
	   ,PKG_START_DT
	   ,PKG_END_DT
	   ,CREATE_DT
	FROM ${TODSDB}.DIM_PKG_MAIN ;

	--SELECT DATABASENAME, TABLENAME FROM DBC.TABLES WHERE DATABASENAME = '${DBNAME}' AND TABLENAME = '${TBL_DIM_PKG_SPLMNTRY}';
	-- .IF ACTIVITYCOUNT != 0 THEN DROP TABLE IF EXISTS  ${DBNAME}.${TBL_DIM_PKG_SPLMNTRY};
	DROP TABLE IF EXISTS  ${DBNAME}.${TBL_DIM_PKG_SPLMNTRY};
	CREATE TABLE ${DBNAME}.${TBL_DIM_PKG_SPLMNTRY} 	      
        (SBSCRPN_ID INTEGER,
	 PKG_CD VARCHAR(8)   ,
	 PKG_NM Varchar(80)  ,
	 PKG_START_DT TIMESTAMP(6),
	 PKG_END_DT  TIMESTAMP(6),
	 PKG_CLASS_CD VARCHAR(2)   ,
	 CREATE_DT TIMESTAMP(6)  )
       ;

	INSERT INTO ${DBNAME}.${TBL_DIM_PKG_SPLMNTRY}
	SELECT  SBSCRPN_ID
		,PKG_CD
		,PKG_NM
		,PKG_START_DT
		,PKG_END_DT
		,PKG_CLASS_CD
		,CREATE_DT
	FROM  ${TODSDB}.DIM_PKG_SPLMNTRY 
	WHERE   PKG_CLASS_CD IN ('20','30')
	AND CAST(PKG_START_DT AS DATE) BETWEEN  DATE  '${ADDI_STRT_DT}' AND  DATE '${ADDI_END_DT}' + 1;

	COMMIT;
 
"`
#. ${risql} "${DB}" "${SCRIPT}" "None" "${JOBID}" "1" "${AS_OF_DATE}"

LogTempStep1="${OutboundLogPath}/Outbound_${PROCESS_NAME}_RUN_STEP1.log"
	
	. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -lf "${LogTempStep1}" ${BTEQUSRPASSPARAM}
	
if [ $? -ne 0 ]
then
	ERR_MSG="Create subscription table was failed on function RUN_STEP1()."
	iecho ${ERR_MSG}
	iecho "See Log: ${LogTempStep1}"
	SENDSMS="Preparing subscription table failed."
	#MAIL_ABORT
	return 8
else
	ERR_MSG="Create subscription table has been completed."
	iecho ${ERR_MSG}
	iecho "See Log: ${LogTempStep1}"
fi

for PRODUCT in AMPS PCN; do
	SCRIPT=`echo "
		INSERT INTO ${DBNAME}.${TBL_NAME}
		SELECT SRC.IMEI AS IMEI,
			-- SUBSTR(SRC.IMEI,1,8) AS IMEI_RNG,
                        SUBSTR(DTPVTB.SECUREACCESS('AlphaNumeric',SRC.IMEI),1,8) AS IMEI_RNG,
			SUBR.CUST_NUMB AS CUST_NUMB,
			SUBR.SUBR_NUMB AS SUBR_NUMB
		FROM (SELECT DISTINCT IMEI 
		      FROM ${DB_ODS}.${TBL_NAME_REF}
			  WHERE FILE_DATE = '${BUSINESSDATE}') SRC
		INNER JOIN ${DB_AGG}.ODS_CCB_CS_SUBR_${PRODUCT} SUBR ON SUBR.HRDW_NUMB = SRC.IMEI;
		COMMIT;
	"`
#	. ${risql} "${DB}" "${SCRIPT}" "None" "${JOBID}" "1" "${AS_OF_DATE}"
	
	. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -lf "${LogTempStep1}" ${BTEQUSRPASSPARAM}

if [ $? -ne 0 ]
then
	ERR_MSG="Preparing subscription data(Product: ${PRODUCT}) was failed on function RUN_STEP1()."
	iecho ${ERR_MSG}
	iecho "See Log: ${LogTempStep1}"
	SENDSMS="Preparing subscription data failed."
	#MAIL_ABORT
	return 8
else
	MSG="Preparing subscription data(Product: ${PRODUCT}) has been completed on function RUN_STEP1()."
	iecho ${MSG}
fi

done


SCRIPT=`echo "
	SELECT * FROM ${DBNAME}.${TBL_NAME} LIMIT 1;
	-- .IF ACTIVITYCOUNT = 0 THEN .QUIT 8
"`
#. ${risql} "${DB}" "${SCRIPT}" "None" "${JOBID}" "1" "${AS_OF_DATE}"

	. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -lf "${LogTempStep1}" ${BTEQUSRPASSPARAM}
	
if [ $? -ne 0 ]
then
	ERR_MSG="No have subscription data on function RUN_STEP1()."
	iecho ${ERR_MSG}
	SENDSMS="No have subscription data."
	#MAIL_ABORT
	return 8
fi

# SCRIPT=`echo "
# 	COLLECT STATISTICS ON ${DBNAME}.${TBL_NAME} COLUMN(CUST_NUMB,SUBR_NUMB);
# "`
# #. ${risql} "${DB}" "${SCRIPT}" "None" "${JOBID}" "1" "${AS_OF_DATE}"

# 	. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -lf "${LogTempStep1}" ${BTEQUSRPASSPARAM}

if [ $? -eq 0 ]
then
	iecho "Load Data Step 1 has been completed."
	#rm -f ${LogTempStep5}
else
	iecho "Load Data Step 1 has been failed."
fi 

iecho "See Log: ${LogTempStep1}"
}
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++#

RUN_STEP2(){

TBL_NAME=${JOB_TABLE}_MAIN_${PERIOD}
TBL_NAME_REF=${JOB_TABLE}_IMEI_${PERIOD}

SCRIPT=`echo "

	--SELECT DATABASENAME, TABLENAME FROM DBC.TABLES WHERE DATABASENAME = '${DBNAME}' AND TABLENAME = '${TBL_NAME}';
	-- .IF ACTIVITYCOUNT != 0 THEN DROP TABLE IF EXISTS  ${DBNAME}.${TBL_NAME};
	DROP TABLE IF EXISTS  ${DBNAME}.${TBL_NAME};
	CREATE TABLE ${DBNAME}.${TBL_NAME} AS (
		SELECT SBSCRPN_IMEI.IMEI AS IMEI,
			SBSCRPN_IMEI.CUST_NUMB AS CUST_NUMB,
			SBSCRPN_IMEI.SUBR_NUMB AS SUBR_NUMB,
			SUBR.SBSCRPN_ID AS SBSCRPN_ID,
			SUBR.PREV_DTAC_SBSCRPN_ID AS PREV_DTAC_SBSCRPN_ID,
			CASE WHEN SUBR.COMP_CD = 10 THEN 'DTAC' ELSE 'DTN' END AS COMP_NAME,
			TRIM(CUSTOMER.CUST_TITLE_NM) AS CUST_TITL_NM,
			TRIM(CUSTOMER.CUST_FIRST_NM) AS CUST_FRST_NM,
			TRIM(CUSTOMER.CUST_LAST_NM) AS CUST_LAST_NM,
			TRIM(CUSTOMER.CUST_IDFCN_NUM) AS ID_CARD,
			--change table to DTPVTA.DIM_DVC 2020-11-19
			--IMEI_RANGE.EQUIP_BRAND_NM AS BRAND,
			--IMEI_RANGE.HNDST_MODEL_NM AS MODEL,
			IMEI_RANGE.DVC_BRAND AS BRAND,
			IMEI_RANGE.DVC_MODEL AS MODEL,
			SUBR.SWON_DT AS SWON_DT,
			SUBR.PREV_DTAC_SWON_DT AS FIRST_SWON_DT,
			SUBR.SWON_RSN_NM AS SWON_RSN_NM,
			SUBR.SWOF_DT AS SWOF_DT,
			SUBR.SWOF_RSN_NM AS SWOF_RSN_NM,
			PKG_FRST.CREATE_DT AS FRST_CREATE_DT,
			SUBR.FRST_PKG_CD AS FRST_PKG_CD,
			SUBR.FRST_PKG_NM AS FRST_PKG_NM,
			SUBR.FRST_PKG_START_DT AS FRST_PKG_START_DT,
			SUBR.FRST_PKG_END_DT AS FRST_PKG_END_DT,
			PKG_CURR.CREATE_DT AS CURR_CREATE_DT,
			SUBR.CURR_PKG_CD AS CURR_PKG_CD,
			SUBR.CURR_PKG_NM AS CURR_PKG_NM,
			SUBR.CURR_PKG_START_DT AS CURR_PKG_START_DT,
			SUBR.CURR_PKG_END_DT AS CURR_PKG_END_DT,
			
			PKG_NEXT.CREATE_DT AS NEXT_CREATE_DT,
			SUBR.NEXT_PKG_CD AS NEXT_PKG_CD,
			SUBR.NEXT_PKG_NM AS NEXT_PKG_NM,
			SUBR.NEXT_PKG_START_DT AS NEXT_PKG_START_DT,
			SUBR.NEXT_PKG_END_DT AS NEXT_PKG_END_DT,	
					
			SUBR.MNP_PORT_IN_FLAG AS PORT_IN_FLAG,
			(CASE WHEN TRIM(SUBR.SWOF_RSN_ANLS_NM) = 'Pre to Postpaid' THEN 'Y' ELSE 'N' END) AS PRE_TO_POST_FLAG,
			'POP' AS ACC_TYPE,
			'N' AS EXIST_FLAG
		FROM ${DBNAME}.${TBL_NAME_REF} SBSCRPN_IMEI
		INNER JOIN ${TODSDB}.SNP_SBSCRPN_POP SUBR ON SUBR.ACCT_ID = SBSCRPN_IMEI.CUST_NUMB
			AND SUBR.MSISDN = SBSCRPN_IMEI.SUBR_NUMB
			AND SUBR.DAY_ID = '${SNP_DATE}'
		INNER JOIN ${TODSDB}.SNP_ACCOUNT_POP CUST ON CUST.DAY_ID = SUBR.DAY_ID
			AND CUST.ACCT_ID = SUBR.ACCT_ID
			AND CUST.DAY_ID = '${SNP_DATE}'
		INNER JOIN ${TODSDB}.SNP_CUSTOMER CUSTOMER ON CUSTOMER.DAY_ID = CUST.DAY_ID
			AND CUSTOMER.PARTY_ID = CUST.PARTY_ID
			AND CUSTOMER.DAY_ID = '${SNP_DATE}'			
		--change table to DTPVTA.DIM_DVC 2020-11-19
		--LEFT JOIN PDUVREDW.IMEI_RNG IMEI_RANGE ON IMEI_RANGE.IMEI_RNG = SBSCRPN_IMEI.IMEI_RNG
		LEFT JOIN ${DB_AGG}.DIM_DVC IMEI_RANGE ON IMEI_RANGE.IMEI_RNG = SBSCRPN_IMEI.IMEI_RNG
		LEFT JOIN ${DBNAME}.${TBL_DIM_PKG_MAIN} AS PKG_FRST ON PKG_FRST.SBSCRPN_ID = SUBR.SBSCRPN_ID
			AND PKG_FRST.PKG_ID = SUBR.FRST_PKG_ID
			AND PKG_FRST.PKG_START_DT = SUBR.FRST_PKG_START_DT
		LEFT JOIN ${DBNAME}.${TBL_DIM_PKG_MAIN} AS PKG_CURR ON PKG_CURR.SBSCRPN_ID = SUBR.SBSCRPN_ID
			AND PKG_CURR.PKG_ID = SUBR.CURR_PKG_ID
			AND PKG_CURR.PKG_START_DT = SUBR.CURR_PKG_START_DT
		LEFT JOIN ${DBNAME}.${TBL_DIM_PKG_MAIN} AS PKG_NEXT ON PKG_NEXT.SBSCRPN_ID = SUBR.SBSCRPN_ID
			AND PKG_NEXT.PKG_ID = SUBR.NEXT_PKG_ID
			AND PKG_NEXT.PKG_START_DT = SUBR.NEXT_PKG_START_DT			
		WHERE 1=0
	)   ;
	
"`
#. ${risql} "${DB}" "${SCRIPT}" "None" "${JOBID}" "1" "${AS_OF_DATE}"

	LogTempStep2="${OutboundLogPath}/Outbound_${PROCESS_NAME}_RUN_STEP2.log"
	
	. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -lf "${LogTempStep2}" ${BTEQUSRPASSPARAM}
	
if [ $? -ne 0 ]
then
	ERR_MSG="Preparing main package table was failed on function RUN_STEP2()."
	iecho ${ERR_MSG}
	SENDSMS="Preparing main package table failed."
	#MAIL_ABORT
	return 8
fi

for ACC in PRP POP; do
	#for LASTNUMB in 0 1 2 3 4 5 6 7 8 9; do
		SCRIPT=`echo "
			INSERT INTO ${DBNAME}.${TBL_NAME}
			SELECT SBSCRPN_IMEI.IMEI AS IMEI,
				SBSCRPN_IMEI.CUST_NUMB AS CUST_NUMB,
				SBSCRPN_IMEI.SUBR_NUMB AS SUBR_NUMB,
				SUBR.SBSCRPN_ID AS SBSCRPN_ID,
				SUBR.PREV_DTAC_SBSCRPN_ID AS PREV_DTAC_SBSCRPN_ID,
				CASE WHEN SUBR.COMP_CD = 10 THEN 'DTAC' ELSE 'DTN' END AS COMP_NAME,
				TRIM(CUSTOMER.CUST_TITLE_NM) AS CUST_TITL_NM,
				TRIM(CUSTOMER.CUST_FIRST_NM) AS CUST_FRST_NM,
				TRIM(CUSTOMER.CUST_LAST_NM) AS CUST_LAST_NM,
				CUSTOMER.CUST_IDFCN_NUM AS ID_CARD,				
				--change table to DTPVTA.DIM_DVC 2020-11-19
				--IMEI_RANGE.EQUIP_BRAND_NM AS BRAND,
				--IMEI_RANGE.HNDST_MODEL_NM AS MODEL,
				IMEI_RANGE.DVC_BRAND AS BRAND,
				IMEI_RANGE.DVC_MODEL AS MODEL,				
				SUBR.SWON_DT AS SWON_DT,
				SUBR.PREV_DTAC_SWON_DT AS FIRST_SWON_DT,
				SUBR.SWON_RSN_NM AS SWON_RSN_NM,
				SUBR.SWOF_DT AS SWOF_DT,
				SUBR.SWOF_RSN_NM AS SWOF_RSN_NM,
				PKG_FRST.CREATE_DT AS FRST_CREATE_DT,
				SUBR.FRST_PKG_CD AS FRST_PKG_CD,
				SUBR.FRST_PKG_NM AS FRST_PKG_NM,
				SUBR.FRST_PKG_START_DT AS FRST_PKG_START_DT,
				SUBR.FRST_PKG_END_DT AS FRST_PKG_END_DT,
				PKG_CURR.CREATE_DT AS CURR_CREATE_DT,
				SUBR.CURR_PKG_CD AS CURR_PKG_CD,
				SUBR.CURR_PKG_NM AS CURR_PKG_NM,
				SUBR.CURR_PKG_START_DT AS CURR_PKG_START_DT,
				SUBR.CURR_PKG_END_DT AS CURR_PKG_END_DT,

				PKG_NEXT.CREATE_DT AS NEXT_CREATE_DT,
				SUBR.NEXT_PKG_CD AS NEXT_PKG_CD,
				SUBR.NEXT_PKG_NM AS NEXT_PKG_NM,
				SUBR.NEXT_PKG_START_DT AS NEXT_PKG_START_DT,
				SUBR.NEXT_PKG_END_DT AS NEXT_PKG_END_DT,					

				SUBR.MNP_PORT_IN_FLAG AS PORT_IN_FLAG,
				(CASE WHEN TRIM(SUBR.SWOF_RSN_ANLS_NM) = 'Pre to Postpaid' THEN 'Y' ELSE 'N' END) AS PRE_TO_POST_FLAG,
				'${ACC}' AS ACC_TYPE,
				'N' AS EXIST_FLAG
			FROM ${DBNAME}.${TBL_NAME_REF} SBSCRPN_IMEI
			INNER JOIN ${TODSDB}.SNP_SBSCRPN_${ACC} SUBR ON SUBR.ACCT_ID = SBSCRPN_IMEI.CUST_NUMB
				AND SUBR.MSISDN = SBSCRPN_IMEI.SUBR_NUMB
				AND SUBR.DAY_ID = '${SNP_DATE}'
			INNER JOIN ${TODSDB}.SNP_ACCOUNT_POP CUST ON CUST.DAY_ID = SUBR.DAY_ID
				AND CUST.ACCT_ID = SUBR.ACCT_ID
				AND CUST.DAY_ID = '${SNP_DATE}'
			INNER JOIN ${TODSDB}.SNP_CUSTOMER CUSTOMER ON CUSTOMER.DAY_ID = CUST.DAY_ID
				AND CUSTOMER.PARTY_ID = CUST.PARTY_ID
				AND CUSTOMER.DAY_ID = '${SNP_DATE}'			
			LEFT JOIN ${DB_AGG}.DIM_DVC IMEI_RANGE ON IMEI_RANGE.IMEI_RNG = SBSCRPN_IMEI.IMEI_RNG
			LEFT JOIN ${DBNAME}.${TBL_DIM_PKG_MAIN} AS PKG_FRST ON PKG_FRST.SBSCRPN_ID = SUBR.SBSCRPN_ID
				AND PKG_FRST.PKG_ID = SUBR.FRST_PKG_ID
				AND PKG_FRST.PKG_START_DT = SUBR.FRST_PKG_START_DT
			LEFT JOIN ${DBNAME}.${TBL_DIM_PKG_MAIN} AS PKG_CURR ON PKG_CURR.SBSCRPN_ID = SUBR.SBSCRPN_ID
				AND PKG_CURR.PKG_ID = SUBR.CURR_PKG_ID
				AND PKG_CURR.PKG_START_DT = SUBR.CURR_PKG_START_DT
			LEFT JOIN ${DBNAME}.${TBL_DIM_PKG_MAIN} AS PKG_NEXT ON PKG_NEXT.SBSCRPN_ID = SUBR.SBSCRPN_ID
				AND PKG_NEXT.PKG_ID = SUBR.NEXT_PKG_ID
				AND PKG_NEXT.PKG_START_DT = SUBR.NEXT_PKG_START_DT;
			COMMIT;
		"`
		#. ${risql} "${DB}" "${SCRIPT}" "None" "${JOBID}" "1" "${AS_OF_DATE}"
			
	. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -lf "${LogTempStep2}" ${BTEQUSRPASSPARAM}

	#done
done

## DELETE DTAC SBS WHICH HAS DTN SBS
#EDIT BY G-ABLE TEAM ADD JOIN
# SCRIPT=`echo "
# 	DELETE FROM ${DBNAME}.${TBL_NAME} AS A
#   WHERE EXISTS (SELECT * FROM ${DBNAME}.${TBL_NAME} AS B WHERE B.PREV_DTAC_SBSCRPN_ID = A.SBSCRPN_ID);

SCRIPT=`echo "
	DELETE FROM ${DBNAME}.${TBL_NAME}
	WHERE EXISTS (SELECT * FROM ${DBNAME}.${TBL_NAME} AS B 
				  JOIN ${DBNAME}.${TBL_NAME} AS A 
				  ON B.SBSCRPN_ID = A.SBSCRPN_ID 
				  WHERE B.PREV_DTAC_SBSCRPN_ID = A.SBSCRPN_ID);
"`

#. ${risql} "${DB}" "${SCRIPT}" "None" "${JOBID}" "1" "${AS_OF_DATE}"
	
	. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -lf "${LogTempStep2}" ${BTEQUSRPASSPARAM}

## UPDATE EXIST_FLAG
#EDIT BY G-ABLE TEAM ADD JOIN
# SCRIPT=`echo "
# 	UPDATE ${DBNAME}.${TBL_NAME} AS A
# 	SET EXIST_FLAG = 'Y'
# 	WHERE EXISTS (SELECT * FROM ${DBNAME}.${TBL_NAME} AS B WHERE B.SBSCRPN_ID = A.PREV_DTAC_SBSCRPN_ID);

SCRIPT=`echo "
	UPDATE ${DBNAME}.${TBL_NAME} AS A
	SET EXIST_FLAG = 'Y'
	WHERE EXISTS (SELECT * FROM ${DBNAME}.${TBL_NAME} AS B 
				  JOIN ${DBNAME}.${TBL_NAME} AS A 
				  ON B.SBSCRPN_ID = A.SBSCRPN_ID
				  WHERE B.SBSCRPN_ID = A.PREV_DTAC_SBSCRPN_ID);
	COMMIT;
"`
#. ${risql} "${DB}" "${SCRIPT}" "None" "${JOBID}" "1" "${AS_OF_DATE}"

	. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -lf "${LogTempStep2}" ${BTEQUSRPASSPARAM}

if [ $? -ne 0 ]
then
	ERR_MSG="Preparing main package data was failed on function RUN_STEP2()."
	iecho ${ERR_MSG}
	SENDSMS="Preparing main package data failed."
	#MAIL_ABORT
	return 8
fi

SCRIPT=`echo "
	SELECT * FROM ${DBNAME}.${TBL_NAME} LIMIT 1;
	-- .IF ACTIVITYCOUNT = 0 THEN .QUIT 8
"`
#. ${risql} "${DB}" "${SCRIPT}" "None" "${JOBID}" "1" "${AS_OF_DATE}"
	
	. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -lf "${LogTempStep2}" ${BTEQUSRPASSPARAM}

if [ $? -ne 0 ]
then
	ERR_MSG="No have main package data on function RUN_STEP2()."
	iecho ${ERR_MSG}
	SENDSMS="No have main package data."
	#MAIL_ABORT
	return 8
fi

# SCRIPT=`echo "
# 	COLLECT STATISTICS ON ${DBNAME}.${TBL_NAME} COLUMN(CUST_NUMB,SUBR_NUMB);
# "`
# #. ${risql} "${DB}" "${SCRIPT}" "None" "${JOBID}" "1" "${AS_OF_DATE}"
	
# 	. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -lf "${LogTempStep2}" ${BTEQUSRPASSPARAM}


if [ $? -eq 0 ]
then
	iecho "Load Data Step 2 has been completed."
	#rm -f ${LogTempStep5}
else
	iecho "Load Data Step 2 has been failed."
fi 

iecho "See Log: ${LogTempStep2}"


}
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++#

RUN_STEP3(){

TBL_NAME=${JOB_TABLE}_TMPPRVPACK_${PERIOD}
TBL_NAME_REF=${JOB_TABLE}_MAIN_${PERIOD}

SCRIPT=`echo "
	--SELECT DATABASENAME, TABLENAME FROM DBC.TABLES WHERE DATABASENAME = '${DBNAME}' AND TABLENAME = '${TBL_NAME}';
	-- .IF ACTIVITYCOUNT != 0 THEN DROP TABLE IF EXISTS  ${DBNAME}.${TBL_NAME};
	DROP TABLE IF EXISTS  ${DBNAME}.${TBL_NAME};
	CREATE TABLE ${DBNAME}.${TBL_NAME} AS (
		SELECT * 
		FROM 
		(
		SELECT SUBR.DAY_ID AS DAY_ID,
			SBSCRPN_MAIN.SBSCRPN_ID AS SBSCRPN_ID,
			PKG_CURR.CREATE_DT AS CREATE_DT,
			SUBR.CURR_PKG_CD AS CURR_PKG_CD,
			SUBR.CURR_PKG_NM AS CURR_PKG_NM,
			SUBR.CURR_PKG_START_DT AS CURR_PKG_START_DT,
			SUBR.CURR_PKG_END_DT AS CURR_PKG_END_DT,
			ROW_NUMBER() OVER (PARTITION BY SBSCRPN_MAIN.SBSCRPN_ID,SUBR.DAY_ID ORDER BY COALESCE(SUBR.SWOF_DT,TIMESTAMP '9999-12-31 23:59:59') DESC) AS ROW_NUMB
		FROM ${DBNAME}.${TBL_NAME_REF} AS SBSCRPN_MAIN
			LEFT JOIN ${TODSDB}.SNP_SBSCRPN_POP AS SUBR 
			--ON (SUBR.SBSCRPN_ID = SBSCRPN_MAIN.SBSCRPN_ID OR SUBR.SBSCRPN_ID = SBSCRPN_MAIN.PREV_DTAC_SBSCRPN_ID)
				ON SUBR.SBSCRPN_ID = coalesce(SBSCRPN_MAIN.SBSCRPN_ID, SBSCRPN_MAIN.PREV_DTAC_SBSCRPN_ID)
				AND SUBR.DAY_ID BETWEEN (DATE '${SNP_DATE}') - 10 AND (DATE '${SNP_DATE}') - 1
			--LEFT JOIN ${TODSDB}.DIM_PKG_MAIN AS PKG_CURR ON PKG_CURR.SBSCRPN_ID = SUBR.SBSCRPN_ID
			  LEFT JOIN ${DBNAME}.${TBL_DIM_PKG_MAIN} AS PKG_CURR ON PKG_CURR.SBSCRPN_ID = SUBR.SBSCRPN_ID
				AND PKG_CURR.PKG_ID = SUBR.CURR_PKG_ID
				AND PKG_CURR.PKG_START_DT = SUBR.CURR_PKG_START_DT
		WHERE MOD(SBSCRPN_MAIN.CUST_NUMB,10) = 0
		AND SBSCRPN_MAIN.ACC_TYPE = '${ACC}'
		-- QUALIFY ROW_NUMBER() OVER (PARTITION BY SBSCRPN_MAIN.SBSCRPN_ID,SUBR.DAY_ID ORDER BY COALESCE(SUBR.SWOF_DT,TIMESTAMP '9999-12-31 23:59:59') DESC) = 1
	) T
			where T.ROW_NUMB=1 AND 1=0
	)   ;
"`
#. ${risql} "${DB}" "${SCRIPT}" "None" "${JOBID}" "1" "${SNP_DATE}"

	LogTempStep3="${OutboundLogPath}/Outbound_${PROCESS_NAME}_RUN_STEP3.log"

	. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -lf "${LogTempStep3}" ${BTEQUSRPASSPARAM}
	
for ACC in PRP POP; do
	# for LASTNUMB in 0 1 2 3 4 5 6 7 8 9; do
		SCRIPT=`echo "
			INSERT INTO ${DBNAME}.${TBL_NAME}
			SELECT * 
			FROM(
			SELECT SUBR.DAY_ID AS DAY_ID,
				SBSCRPN_MAIN.SBSCRPN_ID AS SBSCRPN_ID,
				PKG_CURR.CREATE_DT AS CREATE_DT,
				SUBR.CURR_PKG_CD AS CURR_PKG_CD,
				SUBR.CURR_PKG_NM AS CURR_PKG_NM,
				SUBR.CURR_PKG_START_DT AS CURR_PKG_START_DT,
				SUBR.CURR_PKG_END_DT AS CURR_PKG_END_DT,
				ROW_NUMBER() OVER (PARTITION BY SBSCRPN_MAIN.SBSCRPN_ID,SUBR.DAY_ID ORDER BY COALESCE(SUBR.SWOF_DT,TIMESTAMP '9999-12-31 23:59:59') DESC) AS ROW_NUMB
			FROM ${DBNAME}.${TBL_NAME_REF} AS SBSCRPN_MAIN
				LEFT JOIN ${TODSDB}.SNP_SBSCRPN_${ACC} AS SUBR 
				--  ON (SUBR.SBSCRPN_ID = SBSCRPN_MAIN.SBSCRPN_ID OR SUBR.SBSCRPN_ID = SBSCRPN_MAIN.PREV_DTAC_SBSCRPN_ID)
					ON SUBR.SBSCRPN_ID = COALESCE(SBSCRPN_MAIN.SBSCRPN_ID, SBSCRPN_MAIN.PREV_DTAC_SBSCRPN_ID)
				   AND SUBR.DAY_ID BETWEEN (DATE '${SNP_DATE}') - 10 AND (DATE '${SNP_DATE}') - 1					
				--LEFT JOIN ${TODSDB}.DIM_PKG_MAIN AS PKG_CURR ON PKG_CURR.SBSCRPN_ID = SUBR.SBSCRPN_ID
				LEFT JOIN  ${DBNAME}.${TBL_DIM_PKG_MAIN} AS PKG_CURR ON PKG_CURR.SBSCRPN_ID = SUBR.SBSCRPN_ID
					AND PKG_CURR.PKG_ID = SUBR.CURR_PKG_ID
					AND PKG_CURR.PKG_START_DT = SUBR.CURR_PKG_START_DT		
			WHERE -- MOD(SBSCRPN_MAIN.CUST_NUMB,10) = ${LASTNUMB}
			   SBSCRPN_MAIN.ACC_TYPE = '${ACC}'
			-- QUALIFY ROW_NUMBER() OVER (PARTITION BY SBSCRPN_MAIN.SBSCRPN_ID,SUBR.DAY_ID ORDER BY COALESCE(SUBR.SWOF_DT,TIMESTAMP '9999-12-31 23:59:59') DESC) = 1;
			) T
			where T.ROW_NUMB=1;
			COMMIT;
		"`
		#. ${risql} "${DB}" "${SCRIPT}" "None" "${JOBID}" "1" "${SNP_DATE}"
	  
	   . ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -lf "${LogTempStep3}" ${BTEQUSRPASSPARAM}
	
	# done
done

TBL_NAME=${JOB_TABLE}_PRVPACK_${PERIOD}
TBL_NAME_REF1=${JOB_TABLE}_TMPPRVPACK_${PERIOD}

SCRIPT=`echo "
	--SELECT DATABASENAME, TABLENAME FROM DBC.TABLES WHERE DATABASENAME = '${DBNAME}' AND TABLENAME = '${TBL_NAME}';
	-- .IF ACTIVITYCOUNT != 0 THEN DROP TABLE IF EXISTS  ${DBNAME}.${TBL_NAME};
	DROP TABLE IF EXISTS  ${DBNAME}.${TBL_NAME};
	CREATE TABLE ${DBNAME}.${TBL_NAME} AS (
		SELECT SUBR1.SBSCRPN_ID AS SBSCRPN_ID,
      --Prev1
			SUBR1.CREATE_DT AS PREV1_CREATE_DT,
			SUBR1.CURR_PKG_CD AS PREV1_PKG_CD,
			SUBR1.CURR_PKG_NM AS PREV1_PKG_NM,
			SUBR1.CURR_PKG_START_DT AS PREV1_PKG_START_DT,
			SUBR1.CURR_PKG_END_DT AS PREV1_PKG_END_DT,

      --Prev2
			SUBR2.CREATE_DT AS PREV2_CREATE_DT,
			SUBR2.CURR_PKG_CD AS PREV2_PKG_CD,
			SUBR2.CURR_PKG_NM AS PREV2_PKG_NM,
			SUBR2.CURR_PKG_START_DT AS PREV2_PKG_START_DT,
			SUBR2.CURR_PKG_END_DT AS PREV2_PKG_END_DT,	

      --Prev3
			SUBR3.CREATE_DT AS PREV3_CREATE_DT,
			SUBR3.CURR_PKG_CD AS PREV3_PKG_CD,
			SUBR3.CURR_PKG_NM AS PREV3_PKG_NM,
			SUBR3.CURR_PKG_START_DT AS PREV3_PKG_START_DT,
			SUBR3.CURR_PKG_END_DT AS PREV3_PKG_END_DT,	
			
      --Prev4
			SUBR4.CREATE_DT AS PREV4_CREATE_DT,
			SUBR4.CURR_PKG_CD AS PREV4_PKG_CD,
			SUBR4.CURR_PKG_NM AS PREV4_PKG_NM,
			SUBR4.CURR_PKG_START_DT AS PREV4_PKG_START_DT,
			SUBR4.CURR_PKG_END_DT AS PREV4_PKG_END_DT,	

      --Prev5
			SUBR5.CREATE_DT AS PREV5_CREATE_DT,
			SUBR5.CURR_PKG_CD AS PREV5_PKG_CD,
			SUBR5.CURR_PKG_NM AS PREV5_PKG_NM,
			SUBR5.CURR_PKG_START_DT AS PREV5_PKG_START_DT,
			SUBR5.CURR_PKG_END_DT AS PREV5_PKG_END_DT,		

      --Prev6
			SUBR6.CREATE_DT AS PREV6_CREATE_DT,
			SUBR6.CURR_PKG_CD AS PREV6_PKG_CD,
			SUBR6.CURR_PKG_NM AS PREV6_PKG_NM,
			SUBR6.CURR_PKG_START_DT AS PREV6_PKG_START_DT,
			SUBR6.CURR_PKG_END_DT AS PREV6_PKG_END_DT,
			
			--Prev7
			SUBR7.CREATE_DT AS PREV7_CREATE_DT,
			SUBR7.CURR_PKG_CD AS PREV7_PKG_CD,
			SUBR7.CURR_PKG_NM AS PREV7_PKG_NM,
			SUBR7.CURR_PKG_START_DT AS PREV7_PKG_START_DT,
			SUBR7.CURR_PKG_END_DT AS PREV7_PKG_END_DT,

			--Prev8
			SUBR8.CREATE_DT AS PREV8_CREATE_DT,
			SUBR8.CURR_PKG_CD AS PREV8_PKG_CD,
			SUBR8.CURR_PKG_NM AS PREV8_PKG_NM,
			SUBR8.CURR_PKG_START_DT AS PREV8_PKG_START_DT,
			SUBR8.CURR_PKG_END_DT AS PREV8_PKG_END_DT,			

			--Prev9
			SUBR9.CREATE_DT AS PREV9_CREATE_DT,
			SUBR9.CURR_PKG_CD AS PREV9_PKG_CD,
			SUBR9.CURR_PKG_NM AS PREV9_PKG_NM,
			SUBR9.CURR_PKG_START_DT AS PREV9_PKG_START_DT,
			SUBR9.CURR_PKG_END_DT AS PREV9_PKG_END_DT,	

			--Prev10
			SUBR10.CREATE_DT AS PREV10_CREATE_DT,
			SUBR10.CURR_PKG_CD AS PREV10_PKG_CD,
			SUBR10.CURR_PKG_NM AS PREV10_PKG_NM,
			SUBR10.CURR_PKG_START_DT AS PREV10_PKG_START_DT,
			SUBR10.CURR_PKG_END_DT AS PREV10_PKG_END_DT
						
		FROM
		-- PREV1
		(SELECT * FROM ${DBNAME}.${TBL_NAME_REF1} WHERE DAY_ID = (DATE '${AS_OF_DATE}') - 1) AS SUBR1

		--PREV2
		LEFT JOIN ${DBNAME}.${TBL_NAME_REF1} AS SUBR2 ON SUBR2.SBSCRPN_ID = SUBR1.SBSCRPN_ID
			AND SUBR2.DAY_ID = (DATE '${AS_OF_DATE}') - 2

		--PREV3
		LEFT JOIN ${DBNAME}.${TBL_NAME_REF1} AS SUBR3 ON SUBR3.SBSCRPN_ID = SUBR1.SBSCRPN_ID
			AND SUBR3.DAY_ID = (DATE '${AS_OF_DATE}') - 3

		--PREV4
		LEFT JOIN ${DBNAME}.${TBL_NAME_REF1} AS SUBR4 ON SUBR4.SBSCRPN_ID = SUBR1.SBSCRPN_ID
			AND SUBR4.DAY_ID = (DATE '${AS_OF_DATE}') - 4
						
		--PREV5
		LEFT JOIN ${DBNAME}.${TBL_NAME_REF1} AS SUBR5 ON SUBR5.SBSCRPN_ID = SUBR1.SBSCRPN_ID
			AND SUBR5.DAY_ID = (DATE '${AS_OF_DATE}') - 5

		--PREV6
		LEFT JOIN ${DBNAME}.${TBL_NAME_REF1} AS SUBR6 ON SUBR6.SBSCRPN_ID = SUBR1.SBSCRPN_ID
			AND SUBR6.DAY_ID = (DATE '${AS_OF_DATE}') - 6
		
		--PREV7
		LEFT JOIN ${DBNAME}.${TBL_NAME_REF1} AS SUBR7 ON SUBR7.SBSCRPN_ID = SUBR1.SBSCRPN_ID
			AND SUBR7.DAY_ID = (DATE '${AS_OF_DATE}') - 7

		--PREV8
		LEFT JOIN ${DBNAME}.${TBL_NAME_REF1} AS SUBR8 ON SUBR8.SBSCRPN_ID = SUBR1.SBSCRPN_ID
			AND SUBR8.DAY_ID = (DATE '${AS_OF_DATE}') - 8

		--PREV9
		LEFT JOIN ${DBNAME}.${TBL_NAME_REF1} AS SUBR9 ON SUBR9.SBSCRPN_ID = SUBR1.SBSCRPN_ID
			AND SUBR9.DAY_ID = (DATE '${AS_OF_DATE}') - 9

		--PREV10
		LEFT JOIN ${DBNAME}.${TBL_NAME_REF1} AS SUBR10 ON SUBR10.SBSCRPN_ID = SUBR1.SBSCRPN_ID
			AND SUBR10.DAY_ID = (DATE '${AS_OF_DATE}') - 10			
			
		WHERE MOD(SUBR1.SBSCRPN_ID,10) = 0 AND 1=0
	)   ;
"`
#. ${risql} "${DB}" "${SCRIPT}" "None" "${JOBID}" "1" "${AS_OF_DATE}"

	. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -lf "${LogTempStep3}" ${BTEQUSRPASSPARAM}
	
	
if [ $? -ne 0 ]
then
	ERR_MSG="Preparing prevoius main package table was failed on function RUN_STEP3()."
	iecho ${ERR_MSG}
	SENDSMS="Preparing prevoius main package table failed."
	#MAIL_ABORT
	return 8
fi

# for LASTNUMB in 0 1 2 3 4 5 6 7 8 9; do
	SCRIPT=`echo "
		INSERT INTO ${DBNAME}.${TBL_NAME}
		SELECT SUBR1.SBSCRPN_ID AS SBSCRPN_ID,
      --Prev1
			SUBR1.CREATE_DT AS PREV1_CREATE_DT,
			SUBR1.CURR_PKG_CD AS PREV1_PKG_CD,
			SUBR1.CURR_PKG_NM AS PREV1_PKG_NM,
			SUBR1.CURR_PKG_START_DT AS PREV1_PKG_START_DT,
			SUBR1.CURR_PKG_END_DT AS PREV1_PKG_END_DT,

      --Prev2
			SUBR2.CREATE_DT AS PREV2_CREATE_DT,
			SUBR2.CURR_PKG_CD AS PREV2_PKG_CD,
			SUBR2.CURR_PKG_NM AS PREV2_PKG_NM,
			SUBR2.CURR_PKG_START_DT AS PREV2_PKG_START_DT,
			SUBR2.CURR_PKG_END_DT AS PREV2_PKG_END_DT,	

      --Prev3
			SUBR3.CREATE_DT AS PREV3_CREATE_DT,
			SUBR3.CURR_PKG_CD AS PREV3_PKG_CD,
			SUBR3.CURR_PKG_NM AS PREV3_PKG_NM,
			SUBR3.CURR_PKG_START_DT AS PREV3_PKG_START_DT,
			SUBR3.CURR_PKG_END_DT AS PREV3_PKG_END_DT,	
			
      --Prev4
			SUBR4.CREATE_DT AS PREV4_CREATE_DT,
			SUBR4.CURR_PKG_CD AS PREV4_PKG_CD,
			SUBR4.CURR_PKG_NM AS PREV4_PKG_NM,
			SUBR4.CURR_PKG_START_DT AS PREV4_PKG_START_DT,
			SUBR4.CURR_PKG_END_DT AS PREV4_PKG_END_DT,	

      --Prev5
			SUBR5.CREATE_DT AS PREV5_CREATE_DT,
			SUBR5.CURR_PKG_CD AS PREV5_PKG_CD,
			SUBR5.CURR_PKG_NM AS PREV5_PKG_NM,
			SUBR5.CURR_PKG_START_DT AS PREV5_PKG_START_DT,
			SUBR5.CURR_PKG_END_DT AS PREV5_PKG_END_DT,		

      --Prev6
			SUBR6.CREATE_DT AS PREV6_CREATE_DT,
			SUBR6.CURR_PKG_CD AS PREV6_PKG_CD,
			SUBR6.CURR_PKG_NM AS PREV6_PKG_NM,
			SUBR6.CURR_PKG_START_DT AS PREV6_PKG_START_DT,
			SUBR6.CURR_PKG_END_DT AS PREV6_PKG_END_DT,
			
			--Prev7
			SUBR7.CREATE_DT AS PREV7_CREATE_DT,
			SUBR7.CURR_PKG_CD AS PREV7_PKG_CD,
			SUBR7.CURR_PKG_NM AS PREV7_PKG_NM,
			SUBR7.CURR_PKG_START_DT AS PREV7_PKG_START_DT,
			SUBR7.CURR_PKG_END_DT AS PREV7_PKG_END_DT,

			--Prev8
			SUBR8.CREATE_DT AS PREV8_CREATE_DT,
			SUBR8.CURR_PKG_CD AS PREV8_PKG_CD,
			SUBR8.CURR_PKG_NM AS PREV8_PKG_NM,
			SUBR8.CURR_PKG_START_DT AS PREV8_PKG_START_DT,
			SUBR8.CURR_PKG_END_DT AS PREV8_PKG_END_DT,			

			--Prev9
			SUBR9.CREATE_DT AS PREV9_CREATE_DT,
			SUBR9.CURR_PKG_CD AS PREV9_PKG_CD,
			SUBR9.CURR_PKG_NM AS PREV9_PKG_NM,
			SUBR9.CURR_PKG_START_DT AS PREV9_PKG_START_DT,
			SUBR9.CURR_PKG_END_DT AS PREV9_PKG_END_DT,	

			--Prev10
			SUBR10.CREATE_DT AS PREV10_CREATE_DT,
			SUBR10.CURR_PKG_CD AS PREV10_PKG_CD,
			SUBR10.CURR_PKG_NM AS PREV10_PKG_NM,
			SUBR10.CURR_PKG_START_DT AS PREV10_PKG_START_DT,
			SUBR10.CURR_PKG_END_DT AS PREV10_PKG_END_DT
			
		FROM
		-- PREV1
		(SELECT * FROM ${DBNAME}.${TBL_NAME_REF1} WHERE DAY_ID = (DATE '${AS_OF_DATE}') - 1) AS SUBR1

		--PREV2
		LEFT JOIN ${DBNAME}.${TBL_NAME_REF1} AS SUBR2 ON SUBR2.SBSCRPN_ID = SUBR1.SBSCRPN_ID
			AND SUBR2.DAY_ID = (DATE '${AS_OF_DATE}') - 2

		--PREV3
		LEFT JOIN ${DBNAME}.${TBL_NAME_REF1} AS SUBR3 ON SUBR3.SBSCRPN_ID = SUBR1.SBSCRPN_ID
			AND SUBR3.DAY_ID = (DATE '${AS_OF_DATE}') - 3

		--PREV4
		LEFT JOIN ${DBNAME}.${TBL_NAME_REF1} AS SUBR4 ON SUBR4.SBSCRPN_ID = SUBR1.SBSCRPN_ID
			AND SUBR4.DAY_ID = (DATE '${AS_OF_DATE}') - 4
						
		--PREV5
		LEFT JOIN ${DBNAME}.${TBL_NAME_REF1} AS SUBR5 ON SUBR5.SBSCRPN_ID = SUBR1.SBSCRPN_ID
			AND SUBR5.DAY_ID = (DATE '${AS_OF_DATE}') - 5 

		--PREV6
		LEFT JOIN ${DBNAME}.${TBL_NAME_REF1} AS SUBR6 ON SUBR6.SBSCRPN_ID = SUBR1.SBSCRPN_ID
			AND SUBR6.DAY_ID = (DATE '${AS_OF_DATE}') - 6

		--PREV7
		LEFT JOIN ${DBNAME}.${TBL_NAME_REF1} AS SUBR7 ON SUBR7.SBSCRPN_ID = SUBR1.SBSCRPN_ID
			AND SUBR7.DAY_ID = (DATE '${AS_OF_DATE}') - 7

		--PREV8
		LEFT JOIN ${DBNAME}.${TBL_NAME_REF1} AS SUBR8 ON SUBR8.SBSCRPN_ID = SUBR1.SBSCRPN_ID
			AND SUBR8.DAY_ID = (DATE '${AS_OF_DATE}') - 8

		--PREV9
		LEFT JOIN ${DBNAME}.${TBL_NAME_REF1} AS SUBR9 ON SUBR9.SBSCRPN_ID = SUBR1.SBSCRPN_ID
			AND SUBR9.DAY_ID = (DATE '${AS_OF_DATE}') - 9

		--PREV10
		LEFT JOIN ${DBNAME}.${TBL_NAME_REF1} AS SUBR10 ON SUBR10.SBSCRPN_ID = SUBR1.SBSCRPN_ID
			AND SUBR10.DAY_ID = (DATE '${AS_OF_DATE}') - 10	;

		-- WHERE MOD(SUBR1.SBSCRPN_ID,10) = ${LASTNUMB};
		COMMIT;
		"`
		#. ${risql} "${DB}" "${SCRIPT}" "None" "${JOBID}" "1" "${AS_OF_DATE}"
	. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -lf "${LogTempStep3}" ${BTEQUSRPASSPARAM}
	
# done

if [ $? -ne 0 ]
then
	ERR_MSG="Preparing previous main package data was failed on function RUN_STEP3()."
	iecho ${ERR_MSG}
	SENDSMS="Preparing previous main package data failed."
	#MAIL_ABORT
	return 8
fi

SCRIPT=`echo "
	SELECT * FROM ${DBNAME}.${TBL_NAME} LIMIT 1;
	-- .IF ACTIVITYCOUNT = 0 THEN .QUIT 8
"`
#. ${risql} "${DB}" "${SCRIPT}" "None" "${JOBID}" "1" "${AS_OF_DATE}"

	. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -lf "${LogTempStep3}" ${BTEQUSRPASSPARAM}
	
if [ $? -ne 0 ]
then
	ERR_MSG="No have main package data on function RUN_STEP3()."
	iecho ${ERR_MSG}
	SENDSMS="No have main package data."
	#MAIL_ABORT
	return 8
fi

# SCRIPT=`echo "
# 	COLLECT STATISTICS ON ${DBNAME}.${TBL_NAME} COLUMN(SBSCRPN_ID);
# "`
# #. ${risql} "${DB}" "${SCRIPT}" "None" "${JOBID}" "1" "${AS_OF_DATE}"

# 	. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -lf "${LogTempStep3}" ${BTEQUSRPASSPARAM}
	
	
if [ $? -eq 0 ]
then
	iecho "Load Data Step 3 has been completed."
	#rm -f ${LogTempStep5}
else
	iecho "Load Data Step 3 has been failed."
fi 

iecho "See Log: ${LogTempStep3}"

}
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++#

RUN_STEP4(){

TBL_NAME=${JOB_TABLE}_ADDI_${PERIOD}
TBL_NAME_REF=${JOB_TABLE}_MAIN_${PERIOD}

SCRIPT=`echo "

	--SELECT DATABASENAME, TABLENAME FROM DBC.TABLES WHERE DATABASENAME = '${DBNAME}' AND TABLENAME = '${TBL_NAME}';
	-- .IF ACTIVITYCOUNT != 0 THEN DROP TABLE IF EXISTS  ${DBNAME}.${TBL_NAME};
	DROP TABLE IF EXISTS  ${DBNAME}.${TBL_NAME};
	CREATE TABLE ${DBNAME}.${TBL_NAME}       
      
      
      
     (
      IMEI VARCHAR(20)  ,
      CUST_NUMB INTEGER,
      SUBR_NUMB CHAR(20)  ,
      SBSCRPN_ID INTEGER,
      CREATE_DT TIMESTAMP(6),
      PKG_CLASS_CD CHAR(2)   ,
      PKG_CD CHAR(8)   ,
      PKG_NM Varchar(80)  ,
      PKG_START_DT TIMESTAMP(6),
      PKG_END_DT TIMESTAMP(6)
      )
	;

	INSERT INTO ${DBNAME}.${TBL_NAME}
		SELECT MAIN.IMEI AS IMEI,
			MAIN.CUST_NUMB,
			MAIN.SUBR_NUMB,
			MAIN.SBSCRPN_ID AS SBSCRPN_ID,
			SPLMNTRY.CREATE_DT AS CREATE_DT,
			SPLMNTRY.PKG_CLASS_CD AS PKG_CLASS_CD,
			SPLMNTRY.PKG_CD AS PKG_CD,
			SPLMNTRY.PKG_NM AS PKG_NM,
			SPLMNTRY.PKG_START_DT AS PKG_START_DT,
			SPLMNTRY.PKG_END_DT AS PKG_END_DT
		FROM ${DBNAME}.${TBL_NAME_REF} MAIN
		--INNER JOIN ${TODSDB}.DIM_PKG_SPLMNTRY SPLMNTRY 
		INNER JOIN ${DBNAME}.${TBL_DIM_PKG_SPLMNTRY} AS SPLMNTRY
		ON (SPLMNTRY.SBSCRPN_ID = MAIN.SBSCRPN_ID)
		
		WHERE SPLMNTRY.PKG_CLASS_CD IN ('20','30')
		AND CAST(SPLMNTRY.PKG_START_DT AS DATE) BETWEEN DATE '${ADDI_STRT_DT}' AND DATE  '${ADDI_END_DT}' + 1
		;

	INSERT INTO ${DBNAME}.${TBL_NAME}
		SELECT MAIN.IMEI AS IMEI,
			MAIN.CUST_NUMB,
			MAIN.SUBR_NUMB,
			MAIN.SBSCRPN_ID AS SBSCRPN_ID,
			SPLMNTRY.CREATE_DT AS CREATE_DT,
			SPLMNTRY.PKG_CLASS_CD AS PKG_CLASS_CD,
			SPLMNTRY.PKG_CD AS PKG_CD,
			SPLMNTRY.PKG_NM AS PKG_NM,
			SPLMNTRY.PKG_START_DT AS PKG_START_DT,
			SPLMNTRY.PKG_END_DT AS PKG_END_DT
		FROM ${DBNAME}.${TBL_NAME_REF} MAIN
		--INNER JOIN ${TODSDB}.DIM_PKG_SPLMNTRY SPLMNTRY 
		INNER JOIN ${DBNAME}.${TBL_DIM_PKG_SPLMNTRY} AS SPLMNTRY
		ON (SPLMNTRY.SBSCRPN_ID = MAIN.PREV_DTAC_SBSCRPN_ID AND MAIN.EXIST_FLAG = 'N')
		
		WHERE SPLMNTRY.PKG_CLASS_CD IN ('20','30')
		AND CAST(SPLMNTRY.PKG_START_DT AS DATE) BETWEEN DATE '${ADDI_STRT_DT}' AND DATE '${ADDI_END_DT}' + 1
		;
	COMMIT;
"`
#. ${risql} "${DB}" "${SCRIPT}" "None" "${JOBID}" "1" "${AS_OF_DATE}"

	LogTempStep4="${OutboundLogPath}/Outbound_${PROCESS_NAME}_RUN_STEP4.log"
	
	. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -lf "${LogTempStep4}" ${BTEQUSRPASSPARAM}
	
if [ $? -ne 0 ]
then
	ERR_MSG="Preparing supplementary package data was failed on function RUN_STEP4()."
	iecho ${ERR_MSG}
	SENDSMS="Preparing supplementary package data."
	#MAIL_ABORT
	return 8
fi
iecho "After check return code create table."

SCRIPT=`echo "
	SELECT * FROM ${DBNAME}.${TBL_NAME} LIMIT 1;
	-- .IF ACTIVITYCOUNT = 0 THEN .QUIT 8
"`
#. ${risql} "${DB}" "${SCRIPT}" "None" "${JOBID}" "1" "${AS_OF_DATE}"

	. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -lf "${LogTempStep4}" ${BTEQUSRPASSPARAM}
	
if [ $? -ne 0 ]
then
	ERR_MSG="No have supplementary package data on function RUN_STEP4()."
	iecho ${ERR_MSG}
	SENDSMS="No have supplementary package data."
	#MAIL_ABORT
	return 8
fi

iecho "After check return code check data on table."

# SCRIPT=`echo "
# 	COLLECT STATISTICS ON ${DBNAME}.${TBL_NAME} COLUMN(SBSCRPN_ID);
# "`
# #. ${risql} "${DB}" "${SCRIPT}" "None" "${JOBID}" "1" "${AS_OF_DATE}"

# 	. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -lf "${LogTempStep4}" ${BTEQUSRPASSPARAM}
	
if [ $? -eq 0 ]
then
	iecho "Load Data Step 4 has been completed."
	#rm -f ${LogTempStep5}
else
	iecho "Load Data Step 4 has been failed."
fi 

iecho "See Log: ${LogTempStep4}"

}
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++#

RUN_STEP5(){

TBL_NAME=${JOB_TABLE}_OUTPUT_${PERIOD}

#Don't use on AEP
#TBL_NAME_REF1=${JOB_TABLE}_SRC_${PERIOD}
TBL_NAME_REF1=DIM_DEF_CNPROJECT_SRC_DAILY

TBL_NAME_REF2=${JOB_TABLE}_IMEI_${PERIOD}
TBL_NAME_REF3=${JOB_TABLE}_MAIN_${PERIOD}
TBL_NAME_REF4=${JOB_TABLE}_ADDI_${PERIOD}
TBL_NAME_REF5=${JOB_TABLE}_PRVPACK_${PERIOD}
SCRIPT=`echo "

	--SELECT DATABASENAME, TABLENAME FROM DBC.TABLES WHERE DATABASENAME = '${DBNAME}' AND TABLENAME = '${TBL_NAME}';
	-- .IF ACTIVITYCOUNT != 0 THEN DROP TABLE IF EXISTS  ${DBNAME}.${TBL_NAME};
	DROP TABLE IF EXISTS  ${DBNAME}.${TBL_NAME};
	CREATE TABLE ${DBNAME}.${TBL_NAME} AS (
		SELECT SRC.IMEI AS IMEI,
		--	SBSCRPN_IMEI.CUST_NUMB AS CUST_NUMB,
			SBSCRPN_IMEI.SUBR_NUMB AS SUBR_NUMB,
		--	SBSCRPN_MAIN.SBSCRPN_ID AS SBSCRPN_ID,
		--	TRIM(SBSCRPN_MAIN.CUST_TITL_NM) AS CUST_TITL_NM,
			TRIM(SBSCRPN_MAIN.CUST_FRST_NM) AS CUST_FRST_NM,
			TRIM(SBSCRPN_MAIN.CUST_LAST_NM) AS CUST_LAST_NM,
			SBSCRPN_MAIN.ID_CARD AS ID_CARD,
			SBSCRPN_MAIN.BRAND AS BRAND,
		--	SBSCRPN_MAIN.MODEL, AS MODEL,
			REPLACE(SBSCRPN_MAIN.MODEL,'|',';') AS MODEL,
			SBSCRPN_MAIN.COMP_NAME AS COMP_NAME,
			SBSCRPN_MAIN.FIRST_SWON_DT AS FIRST_SWON_DT,
			SBSCRPN_MAIN.SWON_DT AS SWON_DT,
			SBSCRPN_MAIN.SWON_RSN_NM AS SWON_RSN_NM,
			SBSCRPN_MAIN.SWOF_DT AS SWOF_DT,
			SBSCRPN_MAIN.SWOF_RSN_NM AS SWOF_RSN_NM,
			SBSCRPN_MAIN.FRST_CREATE_DT AS FRST_CREATE_DT,
			SBSCRPN_MAIN.FRST_PKG_CD AS FRST_PKG_CD,
			SBSCRPN_MAIN.FRST_PKG_NM AS FRST_PKG_NM,
			SBSCRPN_MAIN.FRST_PKG_START_DT AS FRST_PKG_START_DT,
			SBSCRPN_MAIN.FRST_PKG_END_DT AS FRST_PKG_END_DT,
			SBSCRPN_MAIN.CURR_CREATE_DT AS CURR_CREATE_DT,
			SBSCRPN_MAIN.CURR_PKG_CD AS CURR_PKG_CD,
			SBSCRPN_MAIN.CURR_PKG_NM AS CURR_PKG_NM,
			SBSCRPN_MAIN.CURR_PKG_START_DT AS CURR_PKG_START_DT,
			SBSCRPN_MAIN.CURR_PKG_END_DT AS CURR_PKG_END_DT,
			
			SBSCRPN_MAIN.NEXT_CREATE_DT AS NEXT_CREATE_DT,
			SBSCRPN_MAIN.NEXT_PKG_CD AS NEXT_PKG_CD,
			SBSCRPN_MAIN.NEXT_PKG_NM AS NEXT_PKG_NM,
			SBSCRPN_MAIN.NEXT_PKG_START_DT AS NEXT_PKG_START_DT,
			SBSCRPN_MAIN.NEXT_PKG_END_DT AS NEXT_PKG_END_DT,			
			
			SBSCRPN_PRVPACK.PREV1_CREATE_DT,
			SBSCRPN_PRVPACK.PREV1_PKG_CD,
			SBSCRPN_PRVPACK.PREV1_PKG_NM,
			SBSCRPN_PRVPACK.PREV1_PKG_START_DT,
			SBSCRPN_PRVPACK.PREV1_PKG_END_DT,
			SBSCRPN_PRVPACK.PREV2_CREATE_DT,
			SBSCRPN_PRVPACK.PREV2_PKG_CD,
			SBSCRPN_PRVPACK.PREV2_PKG_NM,
			SBSCRPN_PRVPACK.PREV2_PKG_START_DT,
			SBSCRPN_PRVPACK.PREV2_PKG_END_DT,
			SBSCRPN_PRVPACK.PREV3_CREATE_DT,
			SBSCRPN_PRVPACK.PREV3_PKG_CD,
			SBSCRPN_PRVPACK.PREV3_PKG_NM,
			SBSCRPN_PRVPACK.PREV3_PKG_START_DT,
			SBSCRPN_PRVPACK.PREV3_PKG_END_DT,
			SBSCRPN_PRVPACK.PREV4_CREATE_DT,
			SBSCRPN_PRVPACK.PREV4_PKG_CD,
			SBSCRPN_PRVPACK.PREV4_PKG_NM,
			SBSCRPN_PRVPACK.PREV4_PKG_START_DT,
			SBSCRPN_PRVPACK.PREV4_PKG_END_DT,
			SBSCRPN_PRVPACK.PREV5_CREATE_DT,
			SBSCRPN_PRVPACK.PREV5_PKG_CD,
			SBSCRPN_PRVPACK.PREV5_PKG_NM,
			SBSCRPN_PRVPACK.PREV5_PKG_START_DT,
			SBSCRPN_PRVPACK.PREV5_PKG_END_DT,
			SBSCRPN_PRVPACK.PREV6_CREATE_DT,
			SBSCRPN_PRVPACK.PREV6_PKG_CD,
			SBSCRPN_PRVPACK.PREV6_PKG_NM,
			SBSCRPN_PRVPACK.PREV6_PKG_START_DT,
			SBSCRPN_PRVPACK.PREV6_PKG_END_DT,

			SBSCRPN_PRVPACK.PREV7_CREATE_DT,
			SBSCRPN_PRVPACK.PREV7_PKG_CD,
			SBSCRPN_PRVPACK.PREV7_PKG_NM,
			SBSCRPN_PRVPACK.PREV7_PKG_START_DT,
			SBSCRPN_PRVPACK.PREV7_PKG_END_DT,
			SBSCRPN_PRVPACK.PREV8_CREATE_DT,
			SBSCRPN_PRVPACK.PREV8_PKG_CD,
			SBSCRPN_PRVPACK.PREV8_PKG_NM,
			SBSCRPN_PRVPACK.PREV8_PKG_START_DT,
			SBSCRPN_PRVPACK.PREV8_PKG_END_DT,
			SBSCRPN_PRVPACK.PREV9_CREATE_DT,
			SBSCRPN_PRVPACK.PREV9_PKG_CD,
			SBSCRPN_PRVPACK.PREV9_PKG_NM,
			SBSCRPN_PRVPACK.PREV9_PKG_START_DT,
			SBSCRPN_PRVPACK.PREV9_PKG_END_DT,
			SBSCRPN_PRVPACK.PREV10_CREATE_DT,
			SBSCRPN_PRVPACK.PREV10_PKG_CD,
			SBSCRPN_PRVPACK.PREV10_PKG_NM,
			SBSCRPN_PRVPACK.PREV10_PKG_START_DT,
			SBSCRPN_PRVPACK.PREV10_PKG_END_DT,
			
			SBSCRPN_ADDI.CREATE_DT AS ADDI_CREATE_DT,
		--	SBSCRPN_ADDI.PKG_CLASS_CD AS ADDI_PKG_CLASS_CD,
			SBSCRPN_ADDI.PKG_CD AS ADDI_PKG_CD,
			SBSCRPN_ADDI.PKG_NM AS ADDI_PKG_NM,
			SBSCRPN_ADDI.PKG_START_DT AS ADDI_PKG_START_DT,
			SBSCRPN_ADDI.PKG_END_DT AS ADDI_PKG_END_DT,
			SBSCRPN_MAIN.PORT_IN_FLAG AS PORT_IN_FLAG,
		--	SBSCRPN_MAIN.ACC_TYPE AS ACC_TYPE,
		  SBSCRPN_MAIN.PRE_TO_POST_FLAG AS PRE_TO_POST_FLAG
		-- FROM ${DBNAME}.${TBL_NAME_REF1} AS SRC
		FROM (SELECT DISTINCT IMEI 
		      FROM ${DB_ODS}.${TBL_NAME_REF1} 
		      WHERE FILE_DATE = '${BUSINESSDATE}') AS SRC
			LEFT JOIN ${DBNAME}.${TBL_NAME_REF2} AS SBSCRPN_IMEI ON SBSCRPN_IMEI.IMEI = SRC.IMEI
			LEFT JOIN ${DBNAME}.${TBL_NAME_REF3} AS SBSCRPN_MAIN ON SBSCRPN_MAIN.IMEI = SBSCRPN_IMEI.IMEI
				AND SBSCRPN_MAIN.CUST_NUMB = SBSCRPN_IMEI.CUST_NUMB
				AND SBSCRPN_MAIN.SUBR_NUMB = SBSCRPN_IMEI.SUBR_NUMB
			LEFT JOIN ${DBNAME}.${TBL_NAME_REF4} AS SBSCRPN_ADDI ON SBSCRPN_ADDI.SBSCRPN_ID = SBSCRPN_MAIN.SBSCRPN_ID
			LEFT JOIN ${DBNAME}.${TBL_NAME_REF5} AS SBSCRPN_PRVPACK	ON SBSCRPN_PRVPACK.SBSCRPN_ID = SBSCRPN_MAIN.SBSCRPN_ID
		--WHERE SBSCRPN_MAIN.SBSCRPN_ID IS NOT NULL
		GROUP BY 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30,
			31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50, 51, 52, 53, 54, 55, 56, 57, 58, 59, 60,
			61, 62, 63, 64, 65, 66, 67, 68, 69, 70, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85 
	)   ;
"`
#. ${risql} "${DB}" "${SCRIPT}" "None" "${JOBID}" "1" "${AS_OF_DATE}"

	LogTempStep5="${OutboundLogPath}/Outbound_${PROCESS_NAME}_RUN_STEP5.log"
	
	. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -lf "${LogTempStep5}" ${BTEQUSRPASSPARAM}
	
if [ $? -ne 0 ]
then
	ERR_MSG="Preparing output data was failed on function RUN_STEP5()."
	iecho ${ERR_MSG}
	SENDSMS="Preparing output data failed."
	#MAIL_ABORT
	return 8
fi

SCRIPT=`echo "
	SELECT * FROM ${DBNAME}.${TBL_NAME} LIMIT 1;
	-- .IF ACTIVITYCOUNT = 0 THEN .QUIT 8
"`
#. ${risql} "${DB}" "${SCRIPT}" "None" "${JOBID}" "1" "${AS_OF_DATE}"

	. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -lf "${LogTempStep5}" ${BTEQUSRPASSPARAM}
	
if [ $? -ne 0 ]
then
	ERR_MSG="No have output data on function RUN_STEP5()."
	iecho ${ERR_MSG}
	SENDSMS="No have output data."
	#MAIL_ABORT
	return 8
else
	ERR_MSG="Data on function RUN_STEP5() ready."
	iecho ${ERR_MSG}
fi

# SCRIPT=`echo "
# 	COLLECT STATISTICS ON ${DBNAME}.${TBL_NAME} COLUMN(IMEI,SUBR_NUMB);
# "`
# #. ${risql} "${DB}" "${SCRIPT}" "None" "${JOBID}" "1" "${AS_OF_DATE}"
# 	. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -lf "${LogTempStep5}" ${BTEQUSRPASSPARAM}
	
if [ $? -eq 0 ]
then
	iecho "Load Data Step 5 has been completed."
	#rm -f ${LogTempStep5}
else
	iecho "Load Data Step 5 has been failed."
fi 

iecho "See Log: ${LogTempStep5}"

}
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++#

UNLOAD_STEP(){

#OUT_FILE_TEMP=${ADHOC_OUT}/${JOB_NUMB}_${PERIOD}_Unload.txt
#OUT_FILE=${ADHOC_OUT}/${JOB_NUMB}_${PERIOD}_${OF_DATE}.txt

TBL_NAME=${JOB_TABLE}_OUTPUT_${PERIOD}

if [ ! ${PERIOD} = "Daily" or ${PERIOD} = "Weekly" ]; then

SCRIPT=`echo "--Header
SELECT
    'SUBR_NUMB'          ,
    'ID_CARD'            ,
    'CUST_FRST_NM'       ,
    'CUST_LAST_NM'       ,
    'IMEI'               ,
    'BRAND'              ,
    'MODEL'              ,
    'COMP_NAME'          ,
    'FIRST_SWON_DT'      ,
    'SWON_DT'            ,
    'SWON_RSN_NM'        ,
    'SWOF_DT'            ,
    'SWOF_RSN_NM'        ,
    'FRST_CREATE_DT'     ,
    'FRST_PKG_CD'        ,
    'FRST_PKG_NM'        ,
    'FRST_PKG_START_DT'  ,
    'FRST_PKG_END_DT'    ,
    'CURR_CREATE_DT'     ,
    'CURR_PKG_CD'        ,
    'CURR_PKG_NM'        ,
    'CURR_PKG_START_DT'  ,
    'CURR_PKG_END_DT'    ,
    'NEXT_CREATE_DT'     ,
    'NEXT_PKG_CD'        ,
    'NEXT_PKG_NM'        ,
    'NEXT_PKG_START_DT'  ,
    'NEXT_PKG_END_DT'    ,
    'PREV10_CREATE_DT'   ,
    'PREV10_PKG_CD'      ,
    'PREV10_PKG_NM'      ,
    'PREV10_PKG_START_DT',
    'PREV10_PKG_END_DT'  ,
    'PREV9_CREATE_DT'    ,
    'PREV9_PKG_CD'       ,
    'PREV9_PKG_NM'       ,
    'PREV9_PKG_START_DT' ,
    'PREV9_PKG_END_DT'   ,
    'PREV8_CREATE_DT'    ,
    'PREV8_PKG_CD'       ,
    'PREV8_PKG_NM'       ,
    'PREV8_PKG_START_DT' ,
    'PREV8_PKG_END_DT'   ,
    'PREV7_CREATE_DT'    ,
    'PREV7_PKG_CD'       ,
    'PREV7_PKG_NM'       ,
    'PREV7_PKG_START_DT' ,
    'PREV7_PKG_END_DT'   ,
    'PREV6_CREATE_DT'    ,
    'PREV6_PKG_CD'       ,
    'PREV6_PKG_NM'       ,
    'PREV6_PKG_START_DT' ,
    'PREV6_PKG_END_DT'   ,
    'PREV5_CREATE_DT'    ,
    'PREV5_PKG_CD'       ,
    'PREV5_PKG_NM'       ,
    'PREV5_PKG_START_DT' ,
    'PREV5_PKG_END_DT'   ,
    'PREV4_CREATE_DT'    ,
    'PREV4_PKG_CD'       ,
    'PREV4_PKG_NM'       ,
    'PREV4_PKG_START_DT' ,
    'PREV4_PKG_END_DT'   ,
    'PREV3_CREATE_DT'    ,
    'PREV3_PKG_CD'       ,
    'PREV3_PKG_NM'       ,
    'PREV3_PKG_START_DT' ,
    'PREV3_PKG_END_DT'   ,
    'PREV2_CREATE_DT'    ,
    'PREV2_PKG_CD'       ,
    'PREV2_PKG_NM'       ,
    'PREV2_PKG_START_DT' ,
    'PREV2_PKG_END_DT'   ,
    'PREV1_CREATE_DT'    ,
    'PREV1_PKG_CD'       ,
    'PREV1_PKG_NM'       ,
    'PREV1_PKG_START_DT' ,
    'PREV1_PKG_END_DT'   ,
    'ADDI_CREATE_DT'     ,
    'ADDI_PKG_CD'        ,
    'ADDI_PKG_NM'        ,
    'ADDI_PKG_START_DT'  ,
    'ADDI_PKG_END_DT'    ,
    'PORT_IN_FLAG'       ,
    'PRE_TO_POST_FLA'
;"

		echo "--Data
		SELECT 
		 COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',SUBR_NUMB) AS VARCHAR(255)),'')
		,COALESCE(CAST(TRIM(DTPVTB.SECUREACCESS('AlphaNumeric',ID_CARD)) AS VARCHAR(255)),'')
		,COALESCE(CAST(TRIM(DTPVTB.SECUREACCESS('Unicode',CUST_FRST_NM)) AS VARCHAR(255)),'')
		,COALESCE(CAST(TRIM(DTPVTB.SECUREACCESS('Unicode',CUST_LAST_NM)) AS VARCHAR(255)),'')
		,COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',IMEI) AS VARCHAR(255)),'')
		,COALESCE(CAST(BRAND AS VARCHAR(255)),'')
		,COALESCE(CAST(MODEL AS VARCHAR(255)),'')
		
		,COALESCE(CAST(TRIM(COMP_NAME) AS VARCHAR(255)),'')
		,COALESCE(TO_CHAR(FIRST_SWON_DT,'DD/MM/YYYY'),'')
		
		,COALESCE(TO_CHAR(SWON_DT,'DD/MM/YYYY'),'')
		,COALESCE(CAST(SWON_RSN_NM AS VARCHAR(255)),'')
		,COALESCE(TO_CHAR(SWOF_DT,'DD/MM/YYYY'),'')
		,COALESCE(CAST(SWOF_RSN_NM AS VARCHAR(255)),'')
		
		,COALESCE(TO_CHAR(FRST_CREATE_DT,'DD/MM/YYYY'),'')
		,COALESCE(CAST(FRST_PKG_CD AS VARCHAR(255)),'')
		,COALESCE(CAST(FRST_PKG_NM AS VARCHAR(255)),'')
		,COALESCE(TO_CHAR(FRST_PKG_START_DT,'DD/MM/YYYY'),'')
		,COALESCE(TO_CHAR(FRST_PKG_END_DT,'DD/MM/YYYY'),'')

		,COALESCE(TO_CHAR(CURR_CREATE_DT,'DD/MM/YYYY'),'')
		,COALESCE(CAST(CURR_PKG_CD AS VARCHAR(255)),'')
		,COALESCE(CAST(CURR_PKG_NM AS VARCHAR(255)),'')
		,COALESCE(TO_CHAR(CURR_PKG_START_DT,'DD/MM/YYYY'),'')
		,COALESCE(TO_CHAR(CURR_PKG_END_DT,'DD/MM/YYYY'),'')

		,COALESCE(TO_CHAR(NEXT_CREATE_DT,'DD/MM/YYYY'),'')
		,COALESCE(CAST(NEXT_PKG_CD AS VARCHAR(255)),'')
		,COALESCE(CAST(NEXT_PKG_NM AS VARCHAR(255)),'')
		,COALESCE(TO_CHAR(NEXT_PKG_START_DT,'DD/MM/YYYY'),'')
		,COALESCE(TO_CHAR(NEXT_PKG_END_DT,'DD/MM/YYYY'),'')

		,COALESCE(TO_CHAR(PREV10_CREATE_DT,'DD/MM/YYYY'),'')
		,COALESCE(CAST(PREV10_PKG_CD AS VARCHAR(255)),'')
		,COALESCE(CAST(PREV10_PKG_NM AS VARCHAR(255)),'')
		,COALESCE(TO_CHAR(PREV10_PKG_START_DT,'DD/MM/YYYY'),'')
		,COALESCE(TO_CHAR(PREV10_PKG_END_DT,'DD/MM/YYYY'),'')

		,COALESCE(TO_CHAR(PREV9_CREATE_DT,'DD/MM/YYYY'),'')
		,COALESCE(CAST(PREV9_PKG_CD AS VARCHAR(255)),'')
		,COALESCE(CAST(PREV9_PKG_NM AS VARCHAR(255)),'')
		,COALESCE(TO_CHAR(PREV9_PKG_START_DT,'DD/MM/YYYY'),'')
		,COALESCE(TO_CHAR(PREV9_PKG_END_DT,'DD/MM/YYYY'),'')

		,COALESCE(TO_CHAR(PREV8_CREATE_DT,'DD/MM/YYYY'),'')
		,COALESCE(CAST(PREV8_PKG_CD AS VARCHAR(255)),'')
		,COALESCE(CAST(PREV8_PKG_NM AS VARCHAR(255)),'')
		,COALESCE(TO_CHAR(PREV8_PKG_START_DT,'DD/MM/YYYY'),'')
		,COALESCE(TO_CHAR(PREV8_PKG_END_DT,'DD/MM/YYYY'),'')

		,COALESCE(TO_CHAR(PREV7_CREATE_DT,'DD/MM/YYYY'),'')
		,COALESCE(CAST(PREV7_PKG_CD AS VARCHAR(255)),'')
		,COALESCE(CAST(PREV7_PKG_NM AS VARCHAR(255)),'')
		,COALESCE(TO_CHAR(PREV7_PKG_START_DT,'DD/MM/YYYY'),'')
		,COALESCE(TO_CHAR(PREV7_PKG_END_DT,'DD/MM/YYYY'),'')

		,COALESCE(TO_CHAR(PREV6_CREATE_DT,'DD/MM/YYYY'),'')
		,COALESCE(CAST(PREV6_PKG_CD AS VARCHAR(255)),'')
		,COALESCE(CAST(PREV6_PKG_NM AS VARCHAR(255)),'')
		,COALESCE(TO_CHAR(PREV6_PKG_START_DT,'DD/MM/YYYY'),'')
		,COALESCE(TO_CHAR(PREV6_PKG_END_DT,'DD/MM/YYYY'),'')

		,COALESCE(TO_CHAR(PREV5_CREATE_DT,'DD/MM/YYYY'),'')
		,COALESCE(CAST(PREV5_PKG_CD AS VARCHAR(255)),'')
		,COALESCE(CAST(PREV5_PKG_NM AS VARCHAR(255)),'')
		,COALESCE(TO_CHAR(PREV5_PKG_START_DT,'DD/MM/YYYY'),'')
		,COALESCE(TO_CHAR(PREV5_PKG_END_DT,'DD/MM/YYYY'),'')

		,COALESCE(TO_CHAR(PREV4_CREATE_DT,'DD/MM/YYYY'),'')
		,COALESCE(CAST(PREV4_PKG_CD AS VARCHAR(255)),'')
		,COALESCE(CAST(PREV4_PKG_NM AS VARCHAR(255)),'')
		,COALESCE(TO_CHAR(PREV4_PKG_START_DT,'DD/MM/YYYY'),'')
		,COALESCE(TO_CHAR(PREV4_PKG_END_DT,'DD/MM/YYYY'),'')

		,COALESCE(TO_CHAR(PREV3_CREATE_DT,'DD/MM/YYYY'),'')
		,COALESCE(CAST(PREV3_PKG_CD AS VARCHAR(255)),'')
		,COALESCE(CAST(PREV3_PKG_NM AS VARCHAR(255)),'')
		,COALESCE(TO_CHAR(PREV3_PKG_START_DT,'DD/MM/YYYY'),'')
		,COALESCE(TO_CHAR(PREV3_PKG_END_DT,'DD/MM/YYYY'),'')

		,COALESCE(TO_CHAR(PREV2_CREATE_DT,'DD/MM/YYYY'),'')
		,COALESCE(CAST(PREV2_PKG_CD AS VARCHAR(255)),'')
		,COALESCE(CAST(PREV2_PKG_NM AS VARCHAR(255)),'')
		,COALESCE(TO_CHAR(PREV2_PKG_START_DT,'DD/MM/YYYY'),'')
		,COALESCE(TO_CHAR(PREV2_PKG_END_DT,'DD/MM/YYYY'),'')

		,COALESCE(TO_CHAR(PREV1_CREATE_DT,'DD/MM/YYYY'),'')
		,COALESCE(CAST(PREV1_PKG_CD AS VARCHAR(255)),'')
		,COALESCE(CAST(PREV1_PKG_NM AS VARCHAR(255)),'')
		,COALESCE(TO_CHAR(PREV1_PKG_START_DT,'DD/MM/YYYY'),'')
		,COALESCE(TO_CHAR(PREV1_PKG_END_DT,'DD/MM/YYYY'),'')
		
		,COALESCE(TO_CHAR(ADDI_CREATE_DT,'DD/MM/YYYY'),'')
		,COALESCE(CAST(ADDI_PKG_CD AS VARCHAR(255)),'')
		,COALESCE(CAST(ADDI_PKG_NM AS VARCHAR(255)),'')
		,COALESCE(TO_CHAR(ADDI_PKG_START_DT,'DD/MM/YYYY'),'')
		,COALESCE(TO_CHAR(ADDI_PKG_END_DT,'DD/MM/YYYY'),'')
		
		,COALESCE(CAST(PORT_IN_FLAG AS VARCHAR(255)),'')
		,COALESCE(CAST(PRE_TO_POST_FLAG AS VARCHAR(255)),'')"

	echo "FROM ${DBNAME}.${TBL_NAME} ORDER BY SUBR_NUMB, ADDI_PKG_START_DT, ADDI_PKG_END_DT;
	"`
else

	SCRIPT=`echo "--Header
SELECT
    'SUBR_NUMB'        ,
    'ID_CARD'          ,
    'CUST_FRST_NM'     ,
    'CUST_LAST_NM'     ,
    'IMEI'             ,
    'BRAND'            ,
    'MODEL'            ,
    'COMP_NAME'        ,
    'FIRST_SWON_DT'    ,
    'SWON_DT'          ,
    'SWON_RSN_NM'      ,
    'SWOF_DT'          ,
    'SWOF_RSN_NM'      ,
    'FRST_CREATE_DT'   ,
    'FRST_PKG_CD'      ,
    'FRST_PKG_NM'      ,
    'FRST_PKG_START_DT',
    'FRST_PKG_END_DT'  ,
    'CURR_CREATE_DT'   ,
    'CURR_PKG_CD'      ,
    'CURR_PKG_NM'      ,
    'CURR_PKG_START_DT',
    'CURR_PKG_END_DT'  ,
    'NEXT_CREATE_DT'   ,
    'NEXT_PKG_CD'      ,
    'NEXT_PKG_NM'      ,
    'NEXT_PKG_START_DT',
    'NEXT_PKG_END_DT'  ,
    'ADDI_CREATE_DT'   ,
    'ADDI_PKG_CD'      ,
    'ADDI_PKG_NM'      ,
    'ADDI_PKG_START_DT',
    'ADDI_PKG_END_DT'  ,
    'PORT_IN_FLAG'     ,
    'PRE_TO_POST_FLAG'
;"


		echo "--Data
		SELECT 
		 COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',SUBR_NUMB) AS VARCHAR(255)),'')
		,COALESCE(CAST(TRIM(DTPVTB.SECUREACCESS('AlphaNumeric',ID_CARD)) AS VARCHAR(255)),'')
		,COALESCE(CAST(TRIM(DTPVTB.SECUREACCESS('Unicode',CUST_FRST_NM)) AS VARCHAR(255)),'')
		,COALESCE(CAST(TRIM(DTPVTB.SECUREACCESS('Unicode',CUST_LAST_NM)) AS VARCHAR(255)),'')
		,COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',IMEI) AS VARCHAR(255)),'')
		,COALESCE(CAST(BRAND AS VARCHAR(255)),'')
		,COALESCE(CAST(MODEL AS VARCHAR(255)),'')
		
		,COALESCE(CAST(TRIM(COMP_NAME) AS VARCHAR(255)),'')
		,COALESCE(TO_CHAR(FIRST_SWON_DT,'DD/MM/YYYY'),'')
		
		,COALESCE(TO_CHAR(SWON_DT,'DD/MM/YYYY'),'')
		,COALESCE(CAST(SWON_RSN_NM AS VARCHAR(255)),'')
		,COALESCE(TO_CHAR(SWOF_DT,'DD/MM/YYYY'),'')
		
		,COALESCE(CAST(SWOF_RSN_NM AS VARCHAR(255)),'')

		,COALESCE(TO_CHAR(FRST_CREATE_DT,'DD/MM/YYYY'),'')
		,COALESCE(CAST(FRST_PKG_CD AS VARCHAR(255)),'')
		,COALESCE(CAST(FRST_PKG_NM AS VARCHAR(255)),'')
		,COALESCE(TO_CHAR(FRST_PKG_START_DT,'DD/MM/YYYY'),'')
		,COALESCE(TO_CHAR(FRST_PKG_END_DT,'DD/MM/YYYY'),'')

		,COALESCE(TO_CHAR(CURR_CREATE_DT,'DD/MM/YYYY'),'')
		,COALESCE(CAST(CURR_PKG_CD AS VARCHAR(255)),'')
		,COALESCE(CAST(CURR_PKG_NM AS VARCHAR(255)),'')
		,COALESCE(TO_CHAR(CURR_PKG_START_DT,'DD/MM/YYYY'),'')
		,COALESCE(TO_CHAR(CURR_PKG_END_DT,'DD/MM/YYYY'),'')

		,COALESCE(TO_CHAR(NEXT_CREATE_DT,'DD/MM/YYYY'),'')
		,COALESCE(CAST(NEXT_PKG_CD AS VARCHAR(255)),'')
		,COALESCE(CAST(NEXT_PKG_NM AS VARCHAR(255)),'')
		,COALESCE(TO_CHAR(NEXT_PKG_START_DT,'DD/MM/YYYY'),'')
		,COALESCE(TO_CHAR(NEXT_PKG_END_DT,'DD/MM/YYYY'),'')
		
		,COALESCE(TO_CHAR(ADDI_CREATE_DT,'DD/MM/YYYY'),'')
		,COALESCE(CAST(ADDI_PKG_CD AS VARCHAR(255)),'')
		,COALESCE(CAST(ADDI_PKG_NM AS VARCHAR(255)),'')
		,COALESCE(TO_CHAR(ADDI_PKG_START_DT,'DD/MM/YYYY'),'')
		,COALESCE(TO_CHAR(ADDI_PKG_END_DT,'DD/MM/YYYY'),'')
		
		,COALESCE(CAST(PORT_IN_FLAG AS VARCHAR(255)),'')
		,COALESCE(CAST(PRE_TO_POST_FLAG AS VARCHAR(255)),'')"

	echo "FROM ${DBNAME}.${TBL_NAME} ORDER BY SUBR_NUMB, ADDI_PKG_START_DT, ADDI_PKG_END_DT;
	"`
fi


#+++++ EXPORT +++++#
#. ${unloadhp} "${DB}" "${SCRIPT}" "${OUT_FILE_TEMP}" "" "${JOB_TABLE}_${PERIOD}"

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #

LOG_FILE_EXPORT="${OutboundLogPath}/Outbound_${PROCESS_NAME}_UNLOAD_STEP.log"

. ${MasterFxp} -tb "${TBL_NAME}" -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${OUT_FILE}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}

if [ ${RETURN_CODE} -ne 0 ]
then
	ERR_MSG="Unload output data was failed on function UNLOAD_STEP()."
	iecho ${ERR_MSG}
	iecho "See Log: ${LOG_FILE_EXPORT}"
	SENDSMS="Unload output data failed."
	#MAIL_ABORT
	return 8
else
	iecho "Unload data has been completed"
fi

iecho "See Log: ${LOG_FILE_EXPORT}"

#+++++ MOVE FILE +++++#
#cat ${OUT_FILE_TEMP} >> ${OUT_FILE}
#rm ${OUT_FILE_TEMP}
#cp ${OUT_FILE} ${NASS_PATH}/${PERIOD}

if [ $? -ne 0 ]
then
	ERR_MSG="Copy output file to NASSAF was failed on function UNLOAD_STEP()."
	iecho ${ERR_MSG}
	SENDSMS="Copy file to NASSAF failed."
	#MAIL_ABORT
	return 8
fi

#chmod 744 ${NASS_PATH}/${PERIOD}/${JOB_NUMB}_${PERIOD}_${OF_DATE}.txt
chmod 744 ${OUT_FILE}

}
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++#

SEND_MAIL() {

EMAIL_TITLE="${EMAIL_TITLE} (${PERIOD}) as of"
MAIL_FILE=${OutboundLogPath}/${JOB_NUMB}_${PERIOD}_Sendmail.txt

iecho "--Auto Send Mail--" >> ${MAIL_FILE}
iecho "Run Date: `date '+20%y%m%d'`" >> ${MAIL_FILE}
iecho "Data as of Date: ${AS_OF_DATE}" >> ${MAIL_FILE}
iecho "-----------------------\n" >> ${MAIL_FILE}

iecho "User Path: \\\\\\\\nassnk03.isipublic.tac.co.th\\\\Nassaf03_EDWProd\\\\Output\\\\User\\\\CNProject_Daily" >> ${MAIL_FILE}
iecho "Unix Path: ${DirFileName}/" >> ${MAIL_FILE}
iecho "\nFile Name: ${JOB_NUMB}_${PERIOD}_${OF_DATE}.txt" >> ${MAIL_FILE}
	RECORDS_NUMB=`wc -l  ${OUT_FILE} | awk -F' ' '{print $1}'`
iecho "Records: ${RECORDS_NUMB} records (Include Header)" >> ${MAIL_FILE}

iecho "\n----------------------------" >> ${MAIL_FILE}
iecho "INFORMATION DELIVERY UNIT" >> ${MAIL_FILE}
#iecho "$(PrintTimeStamp)" >> ${MAIL_FILE}
iecho $(date +"%Y-%m-%d %T") >> ${MAIL_FILE}
iecho "Note: This email has been generated automatically from Unix System. Please do not reply to this email. " >> ${MAIL_FILE}
iecho ${MAIL_FILE}

#SendMail1 "${EMAIL_TITLE} ${AS_OF_DATE}" "${EMAIL_LIST}" "${MAIL_FILE}"

#SendSMS2 "/ISSUE/Common/SMSList.txt" "[Success][${PROCESSNAME}][${OF_DATE}]:Run successfully."
mutt -s "${EMAIL_TITLE}" "${EMAIL_LIST}" < ${MAIL_FILE}
rm ${MAIL_FILE}
}
#+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++#


###########################################################################################################
#--------------------------------------------- MAIN PROGRAM-----------------------------------------------#
###########################################################################################################
iecho "###################################################################"
iecho "START CNProject ON `date +[%Y-%m-%d][%H:%M:%S]`"

if [ "${PERIOD}" == "d" -o "${PERIOD}" == "D" ]; then
	PERIODLOG="Daily"
elif [ "${PERIOD}" == "w" -o "${PERIOD}" == "W" ]; then
	PERIODLOG="Weekly"
elif [ "${PERIOD}" == "m" -o "${PERIOD}" == "M" ]; then
	PERIODLOG="Monthly"
else
	PERIODLOG=""
fi

if [ "${PROCESS_NAME}" = "" ]
then
	PROCESS_NAME="P_OB_CNProject"
fi


#Func_Display_Log ${LOGFILE}
#Func_Display_Header ${PROCESSNAME} ${LOGFILE}

GET_PARAMETER

BTEQUSRPASSPARAM=""
 
## ADHOC PATH
ADHOC_SCRIPT=/ISSUE/Scripts/ADHOC/${JOB_NUMB}
ADHOC_OUT=${NASS_PATH}/${PERIODLOG}
ADHOC_LOG=/ISSUE/Scripts/ADHOC/${JOB_NUMB}/Log

#OUT_FILE=${ADHOC_OUT}/`basename ${OUT_FILE_TEMP}`
OUT_FILE=${OUT_FILE_TEMP}
OUT_FILE=`echo ${OUT_FILE} | sed s/${CURR_DATE}/${OF_DATE}/g` 

FullFileName=${OUT_FILE}
OutFileName=`basename ${FullFileName}`
DirFileName=`dirname ${FullFileName}`

#SET QUERY_BAND='JobID=''${PROCESS_NAME:-N/A}'';JobSeq=${PROCESS_ID:-0};Businessdate=''${BUSINESSDATE:-N/A}'';' FOR SESSION;
#BUSINESSDATE=${OF_DATE_DT}

if [ ${EXIT_CODE} -eq 0 ]; then
	CHK_SBSCRPN
fi

# Change solution to get data from table ODS
# 20210509
# if [ ${EXIT_CODE} -eq 0 ]; then
# 	MLOAD_SRC
# fi

if [ ${EXIT_CODE} -eq 0 ]; then
	RUN_STEP1
fi

if [ ${EXIT_CODE} -eq 0 ]; then
	RUN_STEP2
fi

if [ ${EXIT_CODE} -eq 0 ]; then
	RUN_STEP3
fi

if [ ${EXIT_CODE} -eq 0 ]; then
	RUN_STEP4
fi

if [ ${EXIT_CODE} -eq 0 ]; then
	RUN_STEP5
fi

if [ ${EXIT_CODE} -eq 0 ]; then
	UNLOAD_STEP
fi

if [ ${EXIT_CODE} -eq 0 ]; then
	SEND_MAIL
fi

# if [ ${EXIT_CODE} -eq 0 ]; then
# 	Func_Display_Success
# fi

###########################################################################################################
#----------------------------------------------END PROGRAM------------------------------------------------#
###########################################################################################################

#Func_Display_End
iecho "FINISH `date +[%Y-%m-%d][%H:%M:%S]`"
return ${EXIT_CODE}


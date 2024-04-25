#!/bin/ksh
##################################################################################################
# SCRIPT NAME      : Export_TUC_DTAC_CUSTOMER_FULL.sh
# DESCRIPTION      : export file to landing zone for commission
# AUTHOR           : Nattawut K.
# CREATED DATE     : 2023-11-09
##################################################################################################
# CHANGED REVISION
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
# Export Path Name: /PROD/EDW/OUTPUT/TUC/dtac_customer                               #
# Export File Name: tuc_dtac_customer_full_YYYYMMDD_[001-010].csv                    #
# ================================================================================== #
YYYY=`echo ${BUSINESSDATE} | awk -F'-' '{print $1}'`
MM=`echo ${BUSINESSDATE} | awk -F'-' '{print $2}'`
DD=`echo ${BUSINESSDATE} | awk -F'-' '{print $3}'`
YYYYMM="${YYYY}${MM}"
YYYYMMDD="${YYYY}${MM}${DD}"

FullFileName=""
outtmpcheck=${LOG_FILE_EXPORT}_tmp_check.$RANDOM.tmp

for SEQ in 1 2 3 4 5 6 7 8 9 10
do
    HHMMSS=$(date +'%H%M%S')
    FILE_NO="$(printf "%03d" ${SEQ})"
    EXPORT_FILE_NAME=$(dirname "${EXPORT_FILE_NAME}")/tuc_dtac_customer_full_${YYYYMMDD}_${FILE_NO}.csv
    FullFileName="${FullFileName} ${EXPORT_FILE_NAME}"
    EXPORT_CTRL_FILE_NAME=$(dirname "${EXPORT_FILE_NAME}")/tuc_dtac_customer_full_${YYYYMMDD}_${FILE_NO}.log

echo ${EXPORT_FILE_NAME}

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Prepare data FAIL" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
fi

# ================================================================================== #
# Export Path Name: /gfs_landing1/OUTPUT/DGT/                                        #
# Export File Name: GA_YYYYMMDD.csv                                                  #
# ================================================================================== #

    ExpQry="
            --# Header #--
            --SELECT '"mobile_no_true","service_type","age,gender"';
	    SELECT '\"'||mobile_no_true||'\"'|| ',' ||
		   '\"'||service_type||'\"'|| ',' ||
		   '\"'||age||'\"'|| ',' ||
	    	   '\"'||gender||'\"' AS TXT
		FROM (SELECT 'mobile_no_true' AS mobile_no_true
				,'service_type' AS service_type
				, 'age' AS age
				,'gender' AS gender )A;


            --# GA Postpaid #--
	SELECT	'\"'||COALESCE(CAST(mobile_no AS VARCHAR (555)),'')||'\"'|| ',' ||
		'\"'||COALESCE(CAST(service_type  AS VARCHAR (255)), '')||'\"'|| ',' ||
		'\"'||COALESCE(CAST(AGE AS VARCHAR (255)), '')||'\"'|| ',' ||
		'\"'||COALESCE(CAST(gender AS VARCHAR (255)), '')||'\"' AS TXT
	FROM (
		select sha256(concat(concat(VoltageSecureAccess(b.TRUE_SALT_KEY USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf' ),VoltageSecureAccess(msisdn USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf' )),bash64encode(VoltageSecureAccess(msisdn USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf' ))))as mobile_no
		,case when ACCT_TYPE_CD = '0' then 'prepaid'
		when ACCT_TYPE_CD = '1' then 'postpaid' end as service_type
		,AGE_IN_YEARS(DOB::DATE) as AGE
		,case when GNDR = 'M' then 'male'
		when GNDR = 'F' then 'female'
		when GNDR = 'U' then 'unspecified'
		else 'other' end as gender 
		from DTPVTC.SUB_D_PROFILE_SUBSCRIPTION_DAILY a
		left join DTPVTL.T_KEY_GPG_TRUE_SALT_KEY b
		on b.PROCESS_NAME = 'P_OB_TUC_DTAC_CUSTOMER_FULL_D'
		and b.PROJECT_NAME = 'TUC'
		where day_id = date'${BUSINESSDATE}'
		and SBSCRPN_STAT_CD in ('A','S')
		and MOD(SUBR_ID::INT,10) = (${SEQ} - 1)
		limit 100
		) A ;    "


    # ======================================================== #
    # Call FastExport Mode for Export data from Teradata table #
    # ======================================================== #
    . ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}.tmp" -lf "${LOG_FILE_EXPORT}"
 
    RETURN_CODE=$?
    TOTAL_ROWS=$(expr ${TOTAL_ROWS:-0} + ${ACTIVITY_COUNT:-0} )

    if [ ${RETURN_CODE} -ne 0 ]
    then
      iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
      iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
      return 9
    fi
	
	#===========================================================#
    #                   Copy File                               #
    #   Export Path Name: /${TDENV}/EDW/OUTPUT/CMP/             #
    #===========================================================#
    #  CP_PATH_NAME=${TDENV}/EDW/OUTPUT/CMP
     CP_PATH_NAME=${PathName}
     CP_FILE_NAME=tuc_dtac_customer_full_${YYYYMMDD}_${FILE_NO}.csv
     cp  ${EXPORT_FILE_NAME}.tmp ${CP_PATH_NAME}${CP_FILE_NAME}
     rm -f ${EXPORT_FILE_NAME}*.tmp
    if [ $? -ne 0 ]
    then
       iecho "ERR: Copy file ${EXPORT_FILE_NAME}.tmp to ${CP_PATH_NAME}${CP_FILE_NAME} failed" | tee -a ${LOGFILE}
       iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
     return 9
    fi

    FileTempA=${CP_PATH_NAME}List_File_Name.temp
    echo ${CP_PATH_NAME}${CP_FILE_NAME} >> $FileTempA
    chmod 775 ${CP_PATH_NAME}${CP_FILE_NAME}
	
done

    #===========================================================#
    #              Generate Log File                            #
    #   Export Path Name: /${TDENV}/EDW/OUTPUT/CMP/LOG/         #
    #===========================================================#
    #  CP_LOG_PATH=${TDENV}/EDW/OUTPUT/CMP/LOG
     CP_LOG_PATH=${PathName}
    #echo "CP_LOG_PATH := ${CP_LOG_PATH}"
    # CP_LOG_PATH=${PathName%/}
     
     #CP_LOG_NAME=tuc_dtac_customer_full_${YYYYMMDD}_${FILE_NO}.log
      CP_LOG_NAME=_SUCCESS
     #FILE_SIZE=`ls -l ${CP_PATH_NAME}/${CP_FILE_NAME}|awk '{print $5}'`

     #echo "$(date +'%Y%m%d%H%M%S') tuc_dtac_customer_full_${YYYYMMDD}_${FILE_NO} ==> ${FILE_SIZE:-0} bytes Unloaded ${ACTIVITY_COUNT:-0} Records" > ${CP_LOG_PATH}/${CP_LOG_NAME}
      echo "" > ${CP_LOG_PATH}/${CP_LOG_NAME}

     if [ $? -ne 0 ]
     then
       iecho "ERR: Generate log file ${CP_LOG_PATH}/${CP_LOG_NAME} failed" | tee -a ${LOGFILE}
       iecho "ERR: Export log file Fail" | tee -a ${LOGFILE}
       iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
       return 9
     fi

    chmod 775  ${CP_LOG_PATH}${CP_LOG_NAME}
    FileTempB=$CP_LOG_PATH/List_Log_File_Name.temp
    echo ${CP_LOG_PATH}${CP_LOG_NAME} >> $FileTempB


    # ======================================================== #
    # Convert character set to unicode #                       #
    # ======================================================== #

   # iconv -f iso-8859-11 -sc -t utf-8 -sc ${EXPORT_FILE_NAME}.tmp > ${EXPORT_FILE_NAME}

   # if [ $? -ne 0 ]
   # then
   #   iecho "ERR: Convert file ${EXPORT_FILE_NAME}.tmp to ${EXPORT_FILE_NAME} failed" | tee -a ${LOGFILE}
   #    rm -f ${EXPORT_FILE_NAME}.tmp
   # else
   #    rm -f ${EXPORT_FILE_NAME}.tmp
   # fi



ACTIVITY_COUNT=${TOTAL_ROWS}
FullFileName=`cat ${FileTempA} ${FileTempB} | awk '{print $1}'|sort -u`
#iFullLogName=`cat ${FileTempB} | awk '{print $1}'|sort -u`
echo "file OB for Register"
#echo "${FullFileName}"

rm -f ${FileTempA} ${FileTempB}


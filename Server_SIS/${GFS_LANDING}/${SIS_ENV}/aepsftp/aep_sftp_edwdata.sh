#!/bin/bash
# aep_sftp_edwdata.sh (post_script only)

echo "TEST"

umask 000
HOME_SCRIPT=$(dirname "$0")
cd "${HOME_SCRIPT}" || exit 8
scripname=$(basename "$0")

# --- Load program config ---
if [ -f "${HOME_SCRIPT}/${scripname%.*}.cfg" ]; then
  . "${HOME_SCRIPT}/${scripname%.*}.cfg"
else
  echo "ERROR : ${HOME_SCRIPT}/${scripname%.*}.cfg not found."
  exit 8
fi

iecho() { echo "$(date +[%Y-%m-%d][%H:%M:%S]): $*"; }

Usage() {
  iecho "Usage: ksh $0 -feed [FEEDNAME] -feedlist [FEEDLIST FILE]"
}

# --- Parse args (only what we need for post_script) ---
index=1
while [ ${index} -le $# ]; do
  eval "CMD=\${$index}"
  index=$((index+1))
  case "${CMD}" in
    "-feed"    ) eval "FEEDNAME_INPUT=\${$index}";    index=$((index+1)) ;;
    "-feedlist") eval "FEEDLIST_INPUT=\${$index}";    index=$((index+1)) ;;
    "-bd")       eval "BU_DATE_INPUT=\${$index}";     index=$((index+1)) ;;
    "-config"  ) eval "CONFIG_INPUT=\${$index}";      index=$((index+1)) ;;
    "-s3_input") eval "S3_INPUT=\${$index}";          index=$((index+1)) ;;
    "-s3_output")eval "S3_OUTPUT=\${$index}";         index=$((index+1)) ;;
    "-pattern")eval "PATTERN=\${$index}";         index=$((index+1)) ;;
  esac
done

if [ -z "${FEEDNAME_INPUT}" ]; then
  iecho "ERROR : Require parameter -feed"
  Usage
  exit 8
fi

##################################################################################################
# SETUP PROGRAM VARIABLE
##################################################################################################
#set -x
FEEDNAME=${FEEDNAME_INPUT}
FEEDLIST="xxx"
if [ -z "${FEEDLIST_INPUT}" ] ;then
    FEEDLIST=./feedlist/${scripname%.*}.feedlist
else
    FEEDLIST=./feedlist/${FEEDLIST_INPUT}
fi
BUDATE=${BUDATE_INPUT}
OPTION_KEY=${OPTION_KEY_INPUT}

if [ -z "${BUDATE}" ] ;then
   DEFAULT_BD=$(grep ^${FEEDNAME}"|" ${HOME_SCRIPT}/${FEEDLIST} | awk -F'|' '{print $16}')
   DEFAULT_BD=${DEFAULT_BD:=-1 day}
   EVAL_DATE=$(eval $DEFAULT_BD 2>/dev/null) 2> /dev/null
   if [ ! -z ${EVAL_DATE} ]; then
       BUDATE=$(date -d "${EVAL_DATE}" +"%Y%m%d")
   else
       BUDATE=$(date -d "${DEFAULT_BD}" +"%Y%m%d")
   fi
fi
BUDATE_ADD_1DAY=$(date "-d ${BUDATE} +1 day" +"%Y%m%d")
BUDATE_MINUS_1DAY=$(date "-d ${BUDATE} -1 day" +"%Y%m%d")
BUDATE_YYYYMM=$(date "-d ${BUDATE}" +"%Y%m")
BUDATE_YYYYMM_MINUS_1MONTH=$(date "-d ${BUDATE} -1 month" +"%Y%m")
BUDATE_YYYYMM_ADD_1MONTH=$(date "-d ${BUDATE_YYYYMM}15 +1 month" +"%Y%m")

BUDATE_ADD_2DAY=$(date "-d ${BUDATE} +2 day" +"%Y%m%d")
BUDATE_MINUS_2DAY=$(date "-d ${BUDATE} -2 day" +"%Y%m%d")
BUDATE_YYYYMM_MINUS_2MONTH=$(date "-d ${BUDATE} -2 month" +"%Y%m")
BUDATE_YYYYMM_ADD_2MONTH=$(date "-d ${BUDATE_YYYYMM}15 +2 month" +"%Y%m")

echo "TEST_2"

#set +x
PROGRAM_NAME=$(basename $0)
STARTDATETIME=$(date +'%Y-%m-%d %H:%M:%S')
CURRDATE=$(date +'%Y%m%d')
CURRTIMESTAMP=$(date +'%Y%m%d%H%M%S')

mkdir -p ${LOG_PROCESS}/${CURRDATE}
mkdir -p ${LOG_DETAIL}/${CURRDATE}
if [ $? -ne 0 ];then
    iecho "ERROR: Cannot create directory, please check permission user or verify path is accessable"
    exit 8
fi

LOGPROCESSPATH=${LOG_PROCESS}/${CURRDATE}
LOGDETAILPATH=${LOG_DETAIL}/${CURRDATE}

log_feed_sftp_success=${FEED_COMPLETE}/${FEEDNAME}.listfile
log_allprocess=${LOG_ALL_PROCESS}/${PROGRAM_NAME}.log
log_process=${LOGPROCESSPATH}/${FEEDNAME}_${BUDATE}.log
log_detail=${LOGDETAILPATH}/${FEEDNAME}_${BUDATE}_${CURRTIMESTAMP}.log
feedlist_file=${HOME_SCRIPT}/${FEEDLIST}

process_log_start

##################################################################################################
# MAIN PROGRAM
##################################################################################################
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"   | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "             START SFTP PROCESS (${PROGRAM_NAME})"                               | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"   | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "INPUT PARAMETER"                                 | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    FEED NANE        : ${FEEDNAME_INPUT}"        | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    FEED LIST        : ${FEEDLIST_INPUT:-NO}"    | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    BUSINESS DATE    : ${BUDATE_INPUT:-NO}"      | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    OPTION           : ${OPTION_KEY:-NO}"        | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"   | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "LOG ALL PROCESS  : ${log_allprocess}"            | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "LOG PROCESS      : ${log_process}"               | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "LOG DETAIL       : ${log_detail}"                | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "FEED CONFIG      : ${HOME_SCRIPT}/${FEEDLIST}"   | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"   | tee -a ${log_process} | tee -a ${log_detail} 2>&1

if [ $(grep ^${FEEDNAME}"|" ${HOME_SCRIPT}/${FEEDLIST} | wc -l ) -ne 1 ];then
    iecho "ERROR: job ${FEEDNAME} have multiple line or missing in feedlist ${HOME_SCRIPT}/${FEEDLIST}" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
    process_log_update "ERROR: job ${FEEDNAME} have multiple line or missing in feedlist ${FEEDLIST}"
    exit 8
fi

grep ^${FEEDNAME}"|" ${HOME_SCRIPT}/${FEEDLIST} > ${log_detail}.feedlist
sed -i "s/<YYYYMMDD>/${BUDATE}/g" ${log_detail}.feedlist
sed -i "s/<YYYYMM>/${BUDATE_YYYYMM}/g" ${log_detail}.feedlist
sed -i "s/<YYYYMMDD+1>/${BUDATE_ADD_1DAY}/g" ${log_detail}.feedlist
sed -i "s/<YYYYMMDD-1>/${BUDATE_MINUS_1DAY}/g" ${log_detail}.feedlist
sed -i "s/<YYYYMM-1>/${BUDATE_YYYYMM_MINUS_1MONTH}/g" ${log_detail}.feedlist
sed -i "s/<YYYYMM+1>/${BUDATE_YYYYMM_ADD_1MONTH}/g" ${log_detail}.feedlist

sed -i "s/<YYYYMMDD+2>/${BUDATE_ADD_2DAY}/g" ${log_detail}.feedlist
sed -i "s/<YYYYMMDD-2>/${BUDATE_MINUS_2DAY}/g" ${log_detail}.feedlist
sed -i "s/<YYYYMM-2>/${BUDATE_YYYYMM_MINUS_2MONTH}/g" ${log_detail}.feedlist
sed -i "s/<YYYYMM+2>/${BUDATE_YYYYMM_ADD_2MONTH}/g" ${log_detail}.feedlist

SRC_DATA_FILENAME=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $2}')
SRC_DATA_EXTNAME=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $3}')
SRC_CONTROL_EXTNAME=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $4}')
SRC_DATA_PATHNAME=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $5}')
SRC_CONTROL_PATHNAME=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $6}')
TGT_DATA_PATHNAME=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $7}')
TGT_CONTROL_PATHNAME=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $8}')
SRC_HOST_CONFIG=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $9}')
GROUPNAME=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $10}')
CMD_ICONV=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $11}')
PREV_DAY_SFTP=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $12}')
PRE_SCRIPT=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $13}')
POST_SCRIPT=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $14}')
VALIDATE_SIZEFILE=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $15}')
DEFAULT_BD=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $16}')
SFTP_OPTION=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $17}')
SFTP_SUPPRESS_ERROR_FLAG=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $18}')
USING_COMM_ON_TGT_ONLY=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $19}')
USING_FILECREATEDATE=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $20}')
USING_TEMP_FOLDER_SFTP=$(grep ^${FEEDNAME}"|" ${log_detail}.feedlist | awk -F'|' '{print $21}')

iecho "FEED CONFIGURATION "                                            | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    FEED NANE            : ${FEEDNAME_INPUT}"                   | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    GROUPNAME            : ${GROUPNAME:-NOT_SET}"               | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    SRC_DATA_FILENAME    : ${SRC_DATA_FILENAME:-NOT_SET}"       | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    SRC_DATA_EXTNAME     : ${SRC_DATA_EXTNAME:-NOT_SET}"        | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    SRC_CONTROL_EXTNAME  : ${SRC_CONTROL_EXTNAME:-NOT_SET}"     | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    SRC_DATA_PATHNAME    : ${SRC_DATA_PATHNAME:-NOT_SET}"       | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    SRC_CONTROL_PATHNAME : ${SRC_CONTROL_PATHNAME:-NOT_SET}"    | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    SRC_HOST_CONFIG      : ${SRC_HOST_CONFIG:-NOT_SET}"         | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    TGT_DATA_PATHNAME    : ${TGT_DATA_PATHNAME:-NOT_SET}"       | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    TGT_CONTROL_PATHNAME : ${TGT_CONTROL_PATHNAME:-NOT_SET}"    | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "    --------------------"    | tee -a ${log_process} | tee -a ${log_detail} 2>&1

if [ ${CMD_ICONV:-NOT_SET} != "NOT_SET" ];then
iecho "    CMD_ICONV            : ${CMD_ICONV:-NOT_SET}"               | tee -a ${log_process} | tee -a ${log_detail} 2>&1
fi

if [ ${PREV_DAY_SFTP:-NOT_SET} != "NOT_SET" ];then
iecho "    PREV_DAY_SFTP        : ${PREV_DAY_SFTP:-NOT_SET}"            | tee -a ${log_process} | tee -a ${log_detail} 2>&1
fi

if [ ${PRE_SCRIPT:-NOT_SET} != "NOT_SET" ];then
iecho "    PRE_SCRIPT           : ${PRE_SCRIPT:-NOT_SET}"               | tee -a ${log_process} | tee -a ${log_detail} 2>&1
fi

if [ ${POST_SCRIPT:-NOT_SET} != "NOT_SET" ];then
iecho "    POST_SCRIPT          : ${POST_SCRIPT:-NOT_SET}"              | tee -a ${log_process} | tee -a ${log_detail} 2>&1
fi

if [ ${SFTP_OPTION:-NOT_SET} != "NOT_SET" ];then
iecho "    SFTP_OPTION          : ${SFTP_OPTION:-NOT_SET}"              | tee -a ${log_process} | tee -a ${log_detail} 2>&1
fi

if [ ${VALIDATE_SIZEFILE:-NOT_SET} != "NOT_SET" ];then
iecho "    VALIDATE_SIZEFILE    : ${VALIDATE_SIZEFILE:-NOT_SET}"        | tee -a ${log_process} | tee -a ${log_detail} 2>&1
fi

if [ ${SFTP_SUPPRESS_ERROR_FLAG:-NOT_SET} != "NOT_SET" ];then
iecho "    IGNORE_ERROR_SFTP    : ${SFTP_SUPPRESS_ERROR_FLAG:-NOT_SET}" | tee -a ${log_process} | tee -a ${log_detail} 2>&1
fi

if [ ${USING_COMM_ON_TGT_ONLY:-NOT_SET} != "NOT_SET" ];then
iecho "    COMPARE_TARGET_ONLY  : ${USING_COMM_ON_TGT_ONLY:-NOT_SET}"   | tee -a ${log_process} | tee -a ${log_detail} 2>&1
fi

if [ ${USING_FILECREATEDATE:-NOT_SET} != "NOT_SET" ];then
iecho "    USING_FILECREATEDATE : ${USING_FILECREATEDATE:-NOT_SET}"     | tee -a ${log_process} | tee -a ${log_detail} 2>&1
fi

if [ ${USING_TEMP_FOLDER_SFTP:-NOT_SET} != "NOT_SET" ];then
iecho "    USING_TEMP_FOLDER_SFTP : ${USING_TEMP_FOLDER_SFTP:-NOT_SET}"     | tee -a ${log_process} | tee -a ${log_detail} 2>&1
fi


iecho "    DEFAULT_BD           : ${DEFAULT_BD:-NOT_SET}"               | tee -a ${log_process} | tee -a ${log_detail} 2>&1
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"   | tee -a ${log_process} | tee -a ${log_detail} 2>&1


FEEDLIST=${FEEDLIST_INPUT:-"./feedlist/${scripname%.*}.feedlist"}
if [ ! -f "${FEEDLIST}" ]; then
  iecho "ERROR : Feedlist not found -> ${FEEDLIST}"
  exit 8
fi

# --- Prepare logs (reuse paths from cfg) ---
CURRDATE=$(date +'%Y%m%d')
CURRTIMESTAMP=$(date +'%Y%m%d%H%M%S')
mkdir -p "${LOG_PROCESS}/${CURRDATE}" "${LOG_DETAIL}/${CURRDATE}" || {
  iecho "ERROR: Cannot create log directories. Check permissions."
  exit 8
}
LOGPROCESSPATH="${LOG_PROCESS}/${CURRDATE}"
LOGDETAILPATH="${LOG_DETAIL}/${CURRDATE}"
log_process="${LOGPROCESSPATH}/${FEEDNAME_INPUT}_${CURRTIMESTAMP}.log"
log_detail="${LOGDETAILPATH}/${FEEDNAME_INPUT}_${CURRTIMESTAMP}.log"

iecho "POST_SCRIPT-ONLY MODE"                         | tee -a "${log_process}" | tee -a "${log_detail}" 2>&1
iecho "  FEED NAME          : ${FEEDNAME_INPUT}"      | tee -a "${log_process}" | tee -a "${log_detail}" 2>&1
iecho "  FEEDLIST           : ${FEEDLIST}"            | tee -a "${log_process}" | tee -a "${log_detail}" 2>&1
iecho "  LOG PROCESS        : ${log_process}"         | tee -a "${log_process}" | tee -a "${log_detail}" 2>&1
iecho "  LOG DETAIL         : ${log_detail}"          | tee -a "${log_process}" | tee -a "${log_detail}" 2>&1

# --- Validate the feed exists exactly once, then fetch POST_SCRIPT (col 14) ---
if [ "$(grep -c "^${FEEDNAME_INPUT}|" "${FEEDLIST}")" -ne 1 ]; then
  iecho "ERROR: job ${FEEDNAME_INPUT} has multiple/missing entries in ${FEEDLIST}" \
    | tee -a "${log_process}" | tee -a "${log_detail}" 2>&1
  exit 8
fi

POST_SCRIPT=$(grep "^${FEEDNAME_INPUT}|" "${FEEDLIST}" | awk -F'|' '{print $14}')
POST_SCRIPT=${POST_SCRIPT:-NOT_SET}

if [ "${POST_SCRIPT}" = "NOT_SET" ]; then
  iecho "ERROR: POST_SCRIPT is NOT_SET in feedlist for ${FEEDNAME_INPUT}" \
    | tee -a "${log_process}" | tee -a "${log_detail}" 2>&1
  exit 8
fi

if [ -z "${EXTERNAL_SCRIPT}" ]; then
  iecho "ERROR: EXTERNAL_SCRIPT not defined in cfg." \
    | tee -a "${log_process}" | tee -a "${log_detail}" 2>&1
  exit 8
fi

if [ ! -f "${EXTERNAL_SCRIPT}/${POST_SCRIPT}" ]; then
  iecho "ERROR: ${EXTERNAL_SCRIPT}/${POST_SCRIPT} not found or not executable." \
    | tee -a "${log_process}" | tee -a "${log_detail}" 2>&1
  exit 8
fi

mc alias set s3-bde-ne https://itdp-s3-ne.dtacnetwork.co.th:9000/ 60S247SDR4JYA9CTJ2WPGL2MLV36TI4LZBS WH3TJ16Y4Q95J5QWICKM25ZIG61SOL1QH8VRG3 --insecure

BUCKET=$(echo "$S3_INPUT" | awk -F/ '{print $3}')
# Extract the path after bucket
RELATIVE_PATH=$(echo "$S3_INPUT" | cut -d'/' -f4-)
MC_PATH="s3-bde-ne/${BUCKET}/${RELATIVE_PATH}"
NEW_PATH="${S3_INPUT/s3a:\/\/prd-lh-stream2//workspace}"

# Copy only matches
mc find --insecure "$MC_PATH" --name "$PATTERN" \
  --exec "mc cp -q --insecure {} \"$NEW_PATH/\""

# --- Run POST_SCRIPT only ---
iecho "Execute post script ${POST_SCRIPT}"            | tee -a "${log_process}" | tee -a "${log_detail}" 2>&1
iecho "  Command: . ${EXTERNAL_SCRIPT}/${POST_SCRIPT}"| tee -a "${log_process}" | tee -a "${log_detail}" 2>&1
iecho "  Log    : ${log_detail}.${POST_SCRIPT}"       | tee -a "${log_process}" | tee -a "${log_detail}" 2>&1

POST_SCRIPT_MESSAGE=""
. "${EXTERNAL_SCRIPT}/${POST_SCRIPT}" > "${log_detail}.${POST_SCRIPT}" 2>&1

if [ "${POST_SCRIPT_MESSAGE}" != "SUCCESS" ]; then
  iecho "ERROR: ${POST_SCRIPT}: ${POST_SCRIPT_MESSAGE:-UNKNOWN_ERROR}" \
    | tee -a "${log_process}" | tee -a "${log_detail}" 2>&1
  exit 8
fi

DEST_BUCKET=$(echo "$S3_OUTPUT" | awk -F/ '{print $3}')
# Extract the path after bucket
RELATIVE_PATH=$(echo "$S3_OUTPUT" | cut -d'/' -f4-)
MC_PATH="s3-bde-ne/${DEST_BUCKET}/${RELATIVE_PATH}"

mc mv -r --insecure $NEW_PATH/* $MC_PATH

iecho "POST_SCRIPT completed successfully." | tee -a "${log_process}" | tee -a "${log_detail}" 2>&1
exit 0
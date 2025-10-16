#!/usr/bin/env ksh
# aep_sftp_edwdata.sh (post_script only)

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
    "-bd")       eval "BU_DATE=\${index}";            index=$((index+1)) ;;
    "-config"  ) eval "CONFIG_INPUT=\${$index}";      index=$((index+1)) ;;
    "-s3_input") eval "S3_INPUT=\${$index}";          index=$((index+1)) ;;
    "-s3_output")eval "S3_OUTPUT=\${$index}";         index=$((index+1)) ;;
  esac
done

if [ -z "${FEEDNAME_INPUT}" ]; then
  iecho "ERROR : Require parameter -feed"
  Usage
  exit 8
fi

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
MC_PATH="${S3_INPUT}/${BUCKET}/${RELATIVE_PATH}"
NEW_PATH="${S3_INPUT/s3a:\/\/prd-lh-stream2/workspace}"

mc cp -r --insecure $MC_PATH $NEW_PATH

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
MC_PATH="${S3_OUTPUT}/${BUCKET}/${RELATIVE_PATH}"

mc mv -r --insecure $NEW_PATH MC_PATH

iecho "POST_SCRIPT completed successfully." | tee -a "${log_process}" | tee -a "${log_detail}" 2>&1
exit 0
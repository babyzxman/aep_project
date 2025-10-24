############################################################################################################################
#   ALL VARIABLE CAN DERIVED FROM MAIN SCRIPTS
#   SCRIPTS MUST RETURN POST_SCRIPT_MESSAGE
#       1. If success will return "SUCCESS"
#       2. Otherwise can return other string
#   All log file should extend from ${log_detail}.${POST_SCRIPT}
############################################################################################################################
#   OBJECTIVE
#   touch file 0 byte for each day
############################################################################################################################
    UNZIP_STATUS=""
    cd ${TGT_DATA_PATHNAME}
    hash_value=$(echo -n "${SRC_DATA_FILENAME}${SRC_DATA_EXTNAME}" |sha256sum)
    password=$(echo $hash_value | awk '{print $1}' )
    echo "unzip -oP ${password} ${SRC_DATA_FILENAME}${SRC_DATA_EXTNAME}"
    unzip -oP ${password} ${SRC_DATA_FILENAME}${SRC_DATA_EXTNAME}
    if [ $? -eq 0 ];then       
        UNZIP_STATUS=SUCCESS
    else
        UNZIP_STATUS=FAILED
        echo "ERROR: Password incorrect, cannot unzip"
    fi
    cd -
############################################################################################################################
# POST_SCRIPT_MESSAGE Require to check external execute success or not,
#                     If success, please set POST_SCRIPT_MESSAGE="SUCCESS"
#                     If have error, can be set any text
############################################################################################################################
if [ "${UNZIP_STATUS}" != "SUCCESS" ];then
    POST_SCRIPT_MESSAGE="ERROR: Cannot touch file 0 byte"
else
    POST_SCRIPT_MESSAGE="SUCCESS"
fi


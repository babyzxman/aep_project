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

#OFreeUAcc<YYYYMMDD>_*_*
#OFreeUAcc20201105_538_002653.unl|22079|25ff5442b354906bb6df5309445dd541
> ${TGT_DATA_PATHNAME}/OFreeUAcc${BUDATE}_touch_0byte${SRC_DATA_EXTNAME}
if [ $? -eq 0 ];then
    echo "OFreeUAcc${BUDATE}_touch_0byte${SRC_DATA_EXTNAME}|0|d41d8cd98f00b204e9800998ecf8427e" > ${TGT_DATA_PATHNAME}/OFreeUAcc${BUDATE}_touch_0byte${SRC_CONTROL_EXTNAME}
    TOUCH_STTS="SUCCESS"
else
    TOUCH_STTS="FALSE"
fi

############################################################################################################################
# POST_SCRIPT_MESSAGE Require to check external execute success or not,
#                     If success, please set POST_SCRIPT_MESSAGE="SUCCESS"
#                     If have error, can be set any text
############################################################################################################################
if [ "${TOUCH_STTS}" != "SUCCESS" ];then
    POST_SCRIPT_MESSAGE="ERROR: Cannot touch file 0 byte"
else
    POST_SCRIPT_MESSAGE="SUCCESS"
fi


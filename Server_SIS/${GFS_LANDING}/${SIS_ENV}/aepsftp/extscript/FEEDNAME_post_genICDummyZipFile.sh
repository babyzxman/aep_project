############################################################################################################################
#   ALL VARIABLE CAN DERIVED FROM MAIN SCRIPTS
#   SCRIPTS MUST RETURN POST_SCRIPT_MESSAGE
#       1. If success will return "SUCCESS"
#       2. Otherwise can return other string
############################################################################################################################

if [ "${FEEDNAME_INPUT}" == "INTC_MMS" ];then
    PARAM='mms'
elif [ "${FEEDNAME_INPUT}" == "INTC_SMS" ];then
    PARAM='sms'
elif [ "${FEEDNAME_INPUT}" == "INTC_VOICE" ];then
    PARAM='voice'
elif [ "${FEEDNAME_INPUT}" == "INTC_VDO" ];then
    PARAM='vdo'
fi
bash ${EXTERNAL_SCRIPT}/genICDummyZipFile.sh  ${PARAM} ${BUDATE}
RC_CODE=${?}

if [ ${RC_CODE} -ne 0 ];then
    POST_SCRIPT_MESSAGE="Can not gen dummy zip file"
else
    POST_SCRIPT_MESSAGE="SUCCESS"
fi


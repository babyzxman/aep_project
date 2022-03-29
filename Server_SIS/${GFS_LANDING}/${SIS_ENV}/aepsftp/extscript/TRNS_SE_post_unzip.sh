############################################################################################################################
#   ALL VARIABLE CAN DERIVED FROM MAIN SCRIPTS
#   SCRIPTS MUST RETURN POST_SCRIPT_MESSAGE
#       1. If success will return "SUCCESS"
#       2. Otherwise can return other string
############################################################################################################################
cd ${TGT_DATA_PATHNAME}
ls -1 ${SRC_DATA_FILENAME}${SRC_DATA_EXTNAME} | awk -F'.' '{print $1}' | sort -u  > ${log_detail}.${POST_SCRIPT}.zipfile
ls -1 ${BUDATE}_${SRC_DATA_FILENAME}.txt                | awk -F'.' '{print $1}' |sed "s/${BUDATE}_TRN_/TRN_/g/" | sort -u  > ${log_detail}.${POST_SCRIPT}.txtfile

comm -23 ${log_detail}.${POST_SCRIPT}.zipfile ${log_detail}.${POST_SCRIPT}.txtfile > ${log_detail}.${POST_SCRIPT}.newfile

UNZIP_STTS="PASS"
while read rline
do
    unzip -o ${rline}${SRC_DATA_EXTNAME}
    if [ $? -ne 0 ];then
        UNZIP_STTS="ERROR"
        iecho "ERROR: Cannot unzip ${rline}${SRC_DATA_EXTNAME}"
    else
        mv ${rline}.txt ${BUDATE}_${rline}.txt
    fi
done < ${log_detail}.${POST_SCRIPT}.newfile

if [ "${UNZIP_STTS}" == "ERROR" ];then
    POST_SCRIPT_MESSAGE="Some file cannot unzip"
else
    POST_SCRIPT_MESSAGE="SUCCESS"
fi



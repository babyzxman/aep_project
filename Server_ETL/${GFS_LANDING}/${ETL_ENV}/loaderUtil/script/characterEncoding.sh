
TMP_WORKING=""

TMP_NAME="${3}.tmp"
iconv -f ${1} -t ${2} -c ${3} -o ${TMP_NAME}
mv ${TMP_NAME} ${3}


echo "OK|ICONV Process"

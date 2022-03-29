#!/bin/bash

TO_MAIL=$1
CC_MAIL=$2
BCC_MAIL=$3
UR_NAME=$4
UR_TYPE=$5
ST_DATE=$6
TARGET_DATA=$7
FILE_OUT=$8

FILE_DATE=$(date +'%Y%m%d')
FILE_NAME=${FILE_OUT}
echo "FILE_OUT :"
echo "${FILE_OUT}"

Func_Mail_Header() {
    echo 'From: alert@ais.co.th'
    echo 'To: '${TO_MAIL}
    echo 'CC: '${CC_MAIL}
    echo 'BCC: '${BCC_MAIL}
    echo 'Subject: [Auto Alert]: '${UR_NAME} ${UR_TYPE}
    echo 'Mime-Version: 1.0'
    echo 'Content-Type: multipart/mixed; boundary="boundary-line"'
    echo ''
    echo 'This is a MIME multipart mail message.'
}


Func_Mail_Content() {
  echo '--boundary-line'
  echo 'Content-Type: text/html; charset="windows-874"'
  echo ''
  echo '<!DOCTYPE HTML PUBLIC "-//W3C//DTD HTML 4.01//EN" "http://www.w3.org/TR/html4/strict.dtd">'
  echo '<html>'
  echo '<body>'
  echo '<FONT size=3 face="Tahoma" color=black>'

  echo '<b>Dear All,</b>'
  echo '<br><br>'

  cat ${FILE_NAME}

  echo '<br><br><b>'
  echo 'Best Regards,'
  echo '<br><br>'
  echo 'Alert Robot.'
  echo '<br></b></font>'

  echo '</body>'
  echo '</html>'
  echo ''
}


Func_TextFile_Content() {
  echo '--boundary-line'
  echo "Content-Type: text/plain; name=${FILE_01}"
  echo "Content-Disposition: attachment; filename=${FILE_01}"
  echo ''
  cat ${FILE_NAME}
  echo ''
}


Func_End_Message() {
  echo '--boundary-line--'
  echo ''
}

MAIL_FILE='mymail.tmp'
> ${MAIL_FILE}

Func_Mail_Header >> ${MAIL_FILE}
Func_Mail_Content >> ${MAIL_FILE}
Func_End_Message >> ${MAIL_FILE}

cat ${MAIL_FILE} | /usr/lib/sendmail -t
rm ${MAIL_FILE}


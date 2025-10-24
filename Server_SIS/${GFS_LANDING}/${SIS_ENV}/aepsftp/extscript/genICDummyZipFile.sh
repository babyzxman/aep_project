#!/bin/bash
####################################################################################################
## SCRIPT NAME  : genICDummyZipFile.sh
## DESCRIPTION  : To generate dummy file 0 byte when no txt file from source
###################################################################################################

if [ $# -ne 1 ] && [ $# -ne 2 ]
then
  echo "ksh genICDummyZipFile.sh <Type: voice, vdo, sms, mms> [<file date: YYYYMMDD>]"
  exit 1
fi

Type=$1
if [ "$2" == "" ]
then
  FileDate=`date -d "-1 day" +%Y%m%d`
else
  FileDate=$2
fi

TypeLower=`echo ${Type} | tr [A-Z] [a-z]`
TypeUpper=`echo ${Type} | tr [a-z] [A-Z]`

SourcePath="/workspace/landing/SRC_DATA/CDR/MD/ROCPS/${FileDate}"
DummyFileName=${FileDate}_${FileDate}_${TypeLower}_dummy0byte.txt
CtlFileName=PBSS_${TypeUpper}_${FileDate}.txt

echo "check file in ${SourcePath}"
cd ${SourcePath}

if [ -f ${CtlFileName} ] && [ ! -s ${CtlFileName} ]  # found control file and control is 0 byte
then
  touch ${DummyFileName}; zip -u ${DummyFileName}.zip ${DummyFileName} > /dev/null 2>&1
  if [ $? -ne 0 ]
  then
    echo "ERROR: create dummy zip file ${DummyFileName}.zip ... failed"
    exit 1
  else
    echo "INFO: create dummy file ${DummyFileName}.zip ... done"
    rm -f ${DummyFileName}
  fi

  mv ${CtlFileName} ${CtlFileName}.bak
  echo "${DummyFileName}.zip|0" > ${CtlFileName}
  if [ $? -ne 0 ]
  then
    echo "ERROR: create control file ${CtlFileName} for dummy file ... failed"
    exit 1
  else
    echo "INFO: create control file ${CtlFileName} ... done"
  fi
fi

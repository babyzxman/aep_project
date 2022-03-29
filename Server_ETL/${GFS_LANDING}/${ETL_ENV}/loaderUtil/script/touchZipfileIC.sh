#!/bin/ksh
####################################################################################################
## SCRIPT NAME  : touchZipfileIC.sh
## DESCRIPTION  : To generate dummy file 0 byte when no txt file from source
###################################################################################################

if [ $# -ne 2 ]
then
  echo "ksh touchZipfileIC.sh <Type: voice, vdo, sms, mms> <file date: YYYYMMDD>"
  exit 1
fi

Type=$1
FileDate=$2

TypeLower=`echo ${Type} | tr [A-Z] [a-z]`
TypeUpper=`echo ${Type} | tr [a-z] [A-Z]`

SourcePath="/gfs_landing1/SRC_DATA/CDR/MD/ROCPS/${FileDate}"
FileName=${FileDate}_${FileDate}_${TypeLower}_dummy0byte.txt

cd ${SourcePath}
touch ${FileName}; zip -u ${FileName}.zip ${FileName}
if [ $? -ne 0 ]
then
  echo "ERROR: create dummy zip file ${FileName}.zip ... failed"
  exit 1
else
  rm -f ${FileName}
fi

mv PBSS_${TypeUpper}_${FileDate}.txt PBSS_${TypeUpper}_${FileDate}.txt.bak
echo "${FileName}.zip|0" > PBSS_${TypeUpper}_${FileDate}.txt
if [ $? -ne 0 ]
then
  echo "ERROR: create control file (PBSS_${TypeUpper}_${FileDate}.txt) for dummy file ... failed"
  exit 1
fi

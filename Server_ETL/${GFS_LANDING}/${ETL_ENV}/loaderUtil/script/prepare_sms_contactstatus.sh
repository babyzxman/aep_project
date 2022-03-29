#!/bin/bash
## feed: sms_contactstatus
if [ $# -ne 1 ]
then
  echo "Usage: prepare_sms_contactstatus.sh [InputPath]"
  echo "Error 1"
  exit 1
fi

INPUTPATH=$1
TempPath="/edge1/dtac/loaderUtil/working/tmp_$$"
mkdir -p ${TempPath}

for ifile in `ls ${INPUTPATH}/20[0-9][0-9][0-9][0-9][0-9][0-9]_*_*_ContactStatus*.dat `;
do
  filename=`echo ${ifile} | awk -F'/' '{print $NF}'`
  awk -v filename="$filename"  '{split(filename,FNM,"_")} {print $0"|"FNM[2]"|"FNM[3]"|" substr(FNM[1],1,4) "-" substr(FNM[1],5,2) "-" substr(FNM[1],7,2)} '  ${ifile} | sort -u  > ${TempPath}/${filename}
   if [ $? -ne 0 ]
  then
    echo  "ERROR: file [${file}] fail"
    exit 1
  fi
  mv ${TempPath}/${filename} ${INPUTPATH}
done;

rm -r ${TempPath}
echo  "OK|0 - Prepare file success."
exit 0

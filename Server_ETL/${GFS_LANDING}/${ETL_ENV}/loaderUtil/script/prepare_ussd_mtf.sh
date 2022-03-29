#!/bin/bash
## data path: /landing1/SRC_DATA/CDR/MD/MTCDR/VC
##
if [ $# -ne 1 ]
then
  echo "Usage: prepare_ussd_mtf.sh [InputPath]"
  echo "Error|1"
  exit 1
fi

INPUTPATH=$1
TempPath="/edge1/dtac/loaderUtil/working/tmp_ussd_mtf"
mkdir -p ${TempPath}

for ifile in `ls ${INPUTPATH}/USSD_MTF_20[0-9][0-9][0-9][0-9][0-9][0-9].dat`;
do
 filename=`echo ${ifile} | awk -F'/' '{print $NF}'`
 cat ${ifile} |sed 's/,/./1' > ${TempPath}/${filename}
 mv ${TempPath}/${filename} ${INPUTPATH}
 if [ $? -ne 0 ]
 then
    echo "ERROR|1 convert file $ifile failure."
    exit 1
 fi 
done;
 rm -r ${TempPath}
 echo  "OK|0 - File modified success."

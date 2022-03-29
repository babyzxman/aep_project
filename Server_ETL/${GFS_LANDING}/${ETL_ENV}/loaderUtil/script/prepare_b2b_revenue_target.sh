#!/bin/bash

if [ $# -ne 2 ]
then
  echo "Usage: prepare_b2b_new_revenue_target.sh [InputPath] [OutputPath]"
  echo "Error 1"
  exit 1
fi

INPUTPATH=$1
OUTPUTPATH=$2


ScriptPath="/gfs_landing1/dtac/loaderUtil/script"
TempPath="/edge1/dtac/loaderUtil/working/tmp_master"
mkdir -p ${TempPath}

FileName=B2B_Revenue_Target.csv

iconv -f ISO-8859-11 -t UTF-8 ${INPUTPATH}/${FileName} > ${TempPath}/${FileName}
if [ $? -ne 0 ]
then
  echo  "FAIL - Convert file fail."
  exit 1
fi

python ${ScriptPath}/replaceCSV.py ${TempPath}/${FileName} ${OUTPUTPATH}/${FileName} 14,15,16
if [ $? -ne 0 ]
then
  echo "FAIL - Set Pattern file fail"
  exit 1
fi

echo  "OK|0 - Set Pattern file success."

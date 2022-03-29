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

FileName=B2B_New_Revenue_Target.csv

python ${ScriptPath}/replaceCSV.py ${INPUTPATH}/${FileName} ${TempPath}/${FileName} 6,7
if [ $? -ne 0 ]
then
  echo  "FAIL - Set Pattern file."
  exit 1
else
  mv ${TempPath}/${FileName} ${OUTPUTPATH}/${FileName}
  if [ $? -ne 0 ]
  then
    echo  "FAIL - Move file to target."
    exit 1
  fi
fi

echo  "OK|0 - Set Pattern file success."

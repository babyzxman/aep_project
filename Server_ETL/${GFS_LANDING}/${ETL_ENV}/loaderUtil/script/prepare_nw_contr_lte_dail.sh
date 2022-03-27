#!/bin/bash
## feed: NW_CONTR_LTE_DAIL

if [ $# -ne 2 ]
then
  echo "Usage: prepare_nw_contr_lte_dail.sh [InputPath] [OutputPath]"
  echo "Error 1"
  exit 1
fi

INPUTPATH=$1
OUTPUTPATH=$2
TempPath="/edge1/dtac/loaderUtil/working/tmp_network"
mkdir -p ${TempPath}
for ifile in ${INPUTPATH}/NW_CONTR_LTE_DAIL_*.txt
do
  filename=$(basename ${ifile})

  awk -F'|' '{printf("%s|%s|%s|%s|%s|%s|%.4f|%.4f|%.4f|%.4f\n",$1,$2,$3,$4,$5,$6,$7,$8,$9,$10)}' ${ifile} > ${TempPath}/${filename}.tmp
  mv ${TempPath}/${filename}.tmp ${OUTPUTPATH}/${filename}
 
if [ $? -ne 0 ]
  then
    echo  "FAIL - Prepare file"
    exit 1
  fi
done

echo  "OK|0 - Prepare file success."


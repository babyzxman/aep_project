#!/bin/bash
## feed: NW_UTIL_2G_DAIL, NW_UTIL_3G2100_DAIL, NW_UTIL_3G850_DAIL, NW_UTIL_LTE2100_DAIL

if [ $# -ne 3 ]
then
  echo "Usage: prepare_nw_util_x_dail.sh [InputPath] [OutputPath] [FeedName]"
  echo "Error 1"
  exit 1
fi

INPUTPATH=$1
OUTPUTPATH=$2
FEEDNAME=$3
TempPath="/edge1/dtac/loaderUtil/working/tmp_network"
mkdir -p ${TempPath}



PrefixFile=`echo ${FEEDNAME} | tr [a-z] [A-Z]`

for ifile in ${INPUTPATH}/${PrefixFile}_*.txt
do
  filename=$(basename ${ifile})

  awk -F'|' '{printf("%s|%s|%s|%s|%s|%s|%s|%s|%.4f|%.4f|%s|%.4f|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%s|%.4f\n",$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16,$17,$18,$19,$20,$21,$22,$23,$24,$25,$26,$27,$28,$29,$30,$31,$32,$33,$34)}' ${ifile} > ${TempPath}/${filename}.tmp
  mv ${TempPath}/${filename}.tmp ${OUTPUTPATH}/${filename}
if [ $? -ne 0 ]
  then
    echo  "FAIL - Prepare file"
    exit 1
  fi
done

echo  "OK|0 - Prepare file success."


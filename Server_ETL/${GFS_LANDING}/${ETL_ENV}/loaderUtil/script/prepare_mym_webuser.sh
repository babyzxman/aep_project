#!/bin/bash
## feed: offerhistattrib
if [ $# -ne 2 ]
then
  echo "Usage: prepare_mym_webuser.sh [InputPath] [OutputPath]"
  echo "Error 1"
  exit 1
fi

INPUTPATH=$1
OUTPUTPATH=$2

for ifile in `ls ${INPUTPATH}/MYM_Webuser_20[0-9][0-9][0-9][0-9].csv `;
do
  filename=`echo ${ifile} | awk -F'/' '{print $NF}'`
 
  awk -v filename="$filename"  ' {print filename"|"$0} '  ${ifile} | sort -u  > ${ifile}.tmp
  #{print $0"|"FNM[2]"|"FNM[3]"|" substr(FNM[1],1,4) "-" substr(FNM[1],5,2) "-" substr(FNM[1],7,2)}' ${ifile} 
  #| sort -u  > ${ifile}.tmp 
  # "{split($filename,FNM,"_")} | sort -u"

  mv ${ifile}.tmp ${OUTPUTPATH}/${filename}
 echo  "OK|0 - Prepare file success."
done;

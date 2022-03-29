#!/bin/bash
## data path: /landing1/SRC_DATA/CDR/MD/MTCDR/VC
##
if [ $# -ne 2 ]
then
  echo "Usage: prepare_mtcdr_voice.sh [InputPath] [OutputPath]"
  echo "Error|1"
  exit 1
fi

INPUTPATH=$1
OUTPUTPATH=$2
TempPath="/edge1/dtac/loaderUtil/working/tmp_mtcdr"
mkdir -p ${TempPath}

for ifile in `ls ${INPUTPATH}/voice_*_20[0-9][0-9][0-9][0-9][0-9][0-9]*.DAT`;
do
 filename=`echo ${ifile} | awk -F'/' '{print $NF}'`
 cat ${ifile} |awk -F',' '{gsub("+",".",$3); printf("%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s\n",$1,$2,$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,$13,$14,$15,$16,$17,$18,$19,$20,$21,$22,$23)}' > ${TempPath}/${filename}.tmp
 if [[ $? -ne 0 ]]
 then
   echo  "Error|1 - Transform file ${ifile} failure."
   exit 1
 else
   mv ${TempPath}/${filename}.tmp ${OUTPUTPATH}/${filename}
 fi
done;
 rm -r ${TempPath} 
 echo  "OK|0 - File modified success."

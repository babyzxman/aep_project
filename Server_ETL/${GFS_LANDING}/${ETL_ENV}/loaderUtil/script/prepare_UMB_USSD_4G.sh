#!/bin/bash
## UMB_USSD_4G
## path: /landing1/SRC_DATA/USSD/UMB/USSD4G/20221219
if [ $# -ne 1 ]
then
  echo "Usage: prepare_UMB_USSD_4G.sh [InputPath]"
  echo "Error 1"
  exit 1
fi

INPUTPATH=$1
#OUTPUTPATH=$2

for ifile in `ls ${INPUTPATH}/20[0-9][0-9][0-9][0-9][0-9][0-9]_USSD4G*.txt`;
do
  filename=`echo ${ifile} | awk -F'/' '{print $NF}'`

cat ${ifile} |awk -F"," '($1==862 && $4!="" && $4 !~ /ipsmgw/) {split($12,mcc,"="); split($12,mnc,"="); split($5,x,"#;"); print $0","substr($4,7,11)","substr(mcc[2],1,3)","substr(mnc[2],4,2)","substr(x[1],7)}' > ${ifile}.tmp

cat ${ifile} |awk -F"," '($1==863 && $4 !~ /ipsmgw/) {split($12,mcc,"mcc"); split($12,mnc,"mnc"); split($4,x,"#;"); print $0","substr($5,7,11)","substr(mcc[2],1,3)","substr(mnc[2],4,2)","substr(x[1],7)}' >> ${ifile}.tmp

cat ${ifile} |awk -F"," '(($1==862 && ($4=="" || $4 ~ /ipsmgw/)) || ($1==863 && $4 ~ /ipsmgw/)) {print $0",,,,"}' >> ${ifile}.tmp

mv ${ifile}.tmp ${INPUTPATH}/${filename}
  
echo ${INPUTPATH}
 echo  "OK|0 - Set Pattern file success."
done;



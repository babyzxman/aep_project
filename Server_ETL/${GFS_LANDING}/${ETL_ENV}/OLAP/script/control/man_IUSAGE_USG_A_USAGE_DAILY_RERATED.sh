#!/bin/bash
. /usr/home/aepuser/setpath.sh

i=15
while [[ ${i} -le 16 ]];
do
 [[ $i -lt 10 ]] && i="0${i}"

 dd="202102${i}"

 ksh IUSAGE_USG_A_USAGE_DAILY_RERATED.sh ${dd}
 [[ $? -ne 0 ]] && exit 1

  i=`expr $i + 1` 

done;


#!/bin/bash
. /usr/home/aepuser/setpath.sh

i=2
while [[ ${i} -le 17 ]];
do
 [[ $i -lt 10 ]] && i="0${i}"

 dd="202102${i}"

 ksh IUSAGE_USG_A_POCKET_USAGE_DAILY.sh ${dd}
 [[ $? -ne 0 ]] && exit 1

  i=`expr $i + 1` 

done;


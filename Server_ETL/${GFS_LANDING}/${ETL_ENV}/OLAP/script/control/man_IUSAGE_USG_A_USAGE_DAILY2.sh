#!/bin/bash
. /usr/home/aepuser/setpath.sh

i=14
while [[ ${i} -le 14 ]];
do
 [[ $i -le 4  ]] && exit 0
 [[ $i -lt 10 ]] && i="0${i}"

 dd="202102${i}"

 ksh IUSAGE_USG_A_USAGE_DAILY2.sh ${dd}

  i=`expr $i - 1` 

done;


#!/bin/bash
. /usr/home/aepuser/setpath.sh

for i in 20210501 20210502 20210503 20210504 20210505 20210506 20210507
do
   echo "Run USAGE_DAIL_USSD_AUTO_BRRW.sh $i ..."
   ksh USAGE_DAIL_USSD_AUTO_BRRW.sh $i 
done

#!/bin/bash
. /usr/home/aepuser/setpath.sh

for i in 11; 
do
dd="2021-02-$i"
   ksh /gfs_landing1/dtac/OLAP/script/control/POSTPAID_DTA_USG_SB_ACCT.sh ${dd}
   wait
   ksh /gfs_landing1/dtac/OLAP/script/control/PREPAID_DTA_USG_SB_ACCT.sh ${dd}
   wait
done

#!/bin/bash
. /usr/home/aepuser/setpath.sh

for i in 02 03 05 06 17 18 19 20 21 22 23 24 26 27 28 29 30; 
do
dd="202104${i}"
   #ksh /gfs_landing1/dtac/talendApiService/runtask.sh USAGE_DAIL_MDD_OFFER_LOG ${dd}
   ksh /gfs_landing1/dtac/OLAP/script/control/USAGE_DAIL_MDD_OFFER_LOG.sh ${dd}
done

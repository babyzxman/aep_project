#!/bin/bash
. /usr/home/aepuser/setpath.sh

for i in 16; 
do
dd="202102${i}"
   ksh /gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_USG_A_VAS_USAGE_DAILY_PRE ${dd}
done

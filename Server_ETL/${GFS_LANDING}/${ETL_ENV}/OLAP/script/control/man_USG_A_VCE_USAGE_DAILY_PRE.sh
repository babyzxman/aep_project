#!/bin/bash
. /usr/home/aepuser/setpath.sh

for i in 19; 
do
dd="202104${i}"
   ksh /gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_USG_A_VCE_USAGE_DAILY_PRE ${dd}
done

#!/bin/bash
. /usr/home/aepuser/setpath.sh

for i in 27 29; 
do
dd="202101${i}"
   ksh /gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_USG_A_MMS_USAGE_DAILY_PRE ${dd}
done

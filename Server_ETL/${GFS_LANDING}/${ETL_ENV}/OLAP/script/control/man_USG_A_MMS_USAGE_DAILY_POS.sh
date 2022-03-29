#!/bin/bash
. /usr/home/aepuser/setpath.sh

for i in 02 03 04 05 06 07 08 09; 
do
dd="202101${i}"
   ksh /gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_USG_A_MMS_USAGE_DAILY_POS ${dd}
done

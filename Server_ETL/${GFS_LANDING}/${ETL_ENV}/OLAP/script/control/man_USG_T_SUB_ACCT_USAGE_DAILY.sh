#!/bin/bash
. /usr/home/aepuser/setpath.sh

for i in 10; 
do
dd="202102${i}"
   ksh /gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_USG_T_SUB_ACCT_USAGE_DAILY ${dd}
done

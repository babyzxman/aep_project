#!/bin/bash
. /usr/home/aepuser/setpath.sh

for i in 02; do
 dd="2021-01-$i"
 ksh /gfs_landing1/dtac/OLAP/script/control/POSTPAID_VCE_USG_SB_ACCT.sh $dd
 wait
 ksh /gfs_landing1/dtac/OLAP/script/control/PREPAID_VCE_USG_SB_ACCT.sh $dd
 wait
done

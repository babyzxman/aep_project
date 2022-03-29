#!/bin/bash


while IFS= read -r line 
do
 ksh /gfs_landing1/dtac/OLAP/script/control/SCD2_DWR_SBSCRPN_DEVICE_HIST.sh $line &
done < /gfs_landing1/dtac/OLAP/script/control/runnohup.txt



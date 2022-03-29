#!/bin/bash
. /usr/home/aepuser/setpath.sh

for i in 06 07 19 26 29 30  ;
do
dd="202108$i"
ksh /gfs_landing1/dtac/SPARK/control/RUN_USG_A_USAGE_DAILY_MINING.sh ${dd}

done

for i in 01 02 03 04 05 06 07 08 09 10 11 12 13 14 15 16 17 18 19 20;
do
dd="202101$i"
#       ksh /gfs_landing1/dtac/talendApiService/runtask.sh IIC_IC_RERATED_CDR ${dd}
#       ksh /gfs_landing1/dtac/talendApiService/runtask.sh IIC_IC_USAGE_DAILY ${dd}
#        ksh /gfs_landing1/dtac/OLAP/script/control/IIC_IC_USAGE_DAILY.sh ${dd}
done

for i in 01;
do
dd="202012$i"
#       ksh /gfs_landing1/dtac/talendApiService/runtask.sh IIC_IC_RERATED_CDR ${dd}
#       ksh /gfs_landing1/dtac/talendApiService/runtask.sh IIC_IC_USAGE_DAILY ${dd}
done

for i in 04 18 20 22;
do
dd="202101$i"
   #ksh IIC_IC_USAGE_DAILY_CDR.sh ${dd}
   #ksh IC_FCT_IC_USG.sh ${dd}
done


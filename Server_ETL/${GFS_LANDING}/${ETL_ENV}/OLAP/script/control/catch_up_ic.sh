#!/bin/bash
. /usr/home/aepuser/setpath.sh

for i in 03 04 05 06 07 08 09 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24 25 26 27 28 29 30 31 ;
#for i in 13 14 15; 
do
dd="202103$i"
#	ksh /gfs_landing1/dtac/talendApiService/runtask.sh IIC_IC_RERATED_CDR ${dd}
#	ksh /gfs_landing1/dtac/talendApiService/runtask.sh IIC_IC_USAGE_DAILY ${dd}
#	ksh /gfs_landing1/dtac/talendApiService/runtask.sh IIC_IC_RERATED_CDR ${dd}
#	ksh /gfs_landing1/dtac/OLAP/script/control/IIC_IC_RERATED_CDR.sh ${dd}
#        ksh /gfs_landing1/dtac/OLAP/script/control/IIC_IC_USAGE_DAILY.sh ${dd}
#ksh /gfs_landing1/dtac/talendApiService/runtask.sh IIC_DAIL_IC_CALLER_TMBN ${dd}
#ksh /gfs_landing1/dtac/talendApiService/runtask.sh iic_dail_latest_ic_caller ${dd} 
#ksh /gfs_landing1/dtac/talendApiService/runtask.sh IC_DAIL_IC_CALLER_GA_TMBN ${dd}
#ksh /gfs_landing1/dtac/talendApiService/runtask.sh IC_DAIL_IC_CALLER_RATIO ${dd}
#ksh /gfs_landing1/dtac/talendApiService/runtask.sh IC_FCT_IC_USG ${dd}
#ksh /gfs_landing1/dtac/OLAP/script/control/IC_FCT_IC_USG.sh  ${dd}
ksh /gfs_landing1/dtac/OLAP/script/control/IC_DAIL_INTRCONN_USG.sh  ${dd}
done

for i in 01 ; 
do
dd="202104$i"
#	ksh /gfs_landing1/dtac/talendApiService/runtask.sh IIC_IC_RERATED_CDR ${dd}
#	ksh /gfs_landing1/dtac/talendApiService/runtask.sh IIC_IC_USAGE_DAILY ${dd}
#        ksh /gfs_landing1/dtac/OLAP/script/control/IIC_IC_USAGE_DAILY.sh ${dd}
ksh /gfs_landing1/dtac/OLAP/script/control/IC_DAIL_INTRCONN_USG.sh  ${dd}
done

for i in 01; 
do
dd="202012$i"
#	ksh /gfs_landing1/dtac/talendApiService/runtask.sh IIC_IC_RERATED_CDR ${dd}
#	ksh /gfs_landing1/dtac/talendApiService/runtask.sh IIC_IC_USAGE_DAILY ${dd}
done

for i in 04 18 20 22; 
do
dd="202101$i"
   #ksh IIC_IC_USAGE_DAILY_CDR.sh ${dd}
   #ksh IC_FCT_IC_USG.sh ${dd}
done

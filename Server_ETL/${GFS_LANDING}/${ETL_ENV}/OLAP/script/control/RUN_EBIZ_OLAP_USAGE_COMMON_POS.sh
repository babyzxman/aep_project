#!/bin/bash
################################################################################
# Script Name : RUN_EBIZ_OLAP_USAGE_COMMON_POS.sh 
# Description : Support Summary USAGE
################################################################################
. ${HOME}/setpath.sh
cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepvuser'

echo "
	------------------ Run Common Usage Prepaid.  ---------------------
"
for dd in 20210204
do
	export DATA_DATE="${dd}"

#	ksh /gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_USG_T_SUB_ACCT_USAGE_DAILY "${DATA_DATE}" &
#	wait
#	ksh /gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_USG_A_MMS_USAGE_DAILY_POS "${DATA_DATE}" &
#	ksh /gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_USG_A_NON_CHRG_USAGE_DAILY_POS "${DATA_DATE}" &
#      wait
#      ksh /gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_USG_A_SMS_USAGE_DAILY_POS "${DATA_DATE}" &
#      ksh /gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_USG_A_VAS_USAGE_DAILY_POS "${DATA_DATE}" &
#      wait
      ksh /gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_USG_A_MMS_USAGE_DAILY_PRE "${DATA_DATE}" &
      ksh /gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_USG_A_NON_CHRG_USAGE_DAILY_PRE "${DATA_DATE}" &
      wait
      ksh /gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_USG_A_SMS_USAGE_DAILY_PRE "${DATA_DATE}" &
      ksh /gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_USG_A_VAS_USAGE_DAILY_PRE "${DATA_DATE}" &
      wait

#	ksh /gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_USG_A_MMS_USAGE_DAILY_POS "${DATA_DATE}" &
#	wait
#	ksh /gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_USG_A_SMS_USAGE_DAILY_POS "${DATA_DATE}" &
#	ksh /gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_USG_A_NON_CHRG_USAGE_DAILY_POS "${DATA_DATE}" &
#	wait
#	ksh /gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_USG_A_VAS_USAGE_DAILY_POS "${DATA_DATE}" &
#	ksh /gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_USG_A_VCE_USAGE_DAILY_POS "${DATA_DATE}" &
#	wait
#	ksh /gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_USG_A_DATA_USAGE_DAILY_POS "${DATA_DATE}" &
#	wait
#	ksh /gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_USG_A_USAGE_DAILY_POS "${DATA_DATE}" &
#	wait
#	nohup RUN_EBIZ_OLAP_USAGE_COMMON_PRE.sh "${DATA_DATE}" &
	echo "			
		
				Run Date" ${DATA_DATE} "done			
	"
#	sleep 25m
done

echo "
	------------------ Run Common Usage Prepaid Done ---------------------
"

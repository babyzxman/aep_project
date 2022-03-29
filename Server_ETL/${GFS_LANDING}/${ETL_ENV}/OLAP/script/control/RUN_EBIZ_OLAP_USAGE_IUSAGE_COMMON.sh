#!/bin/bash
################################################################################
# Script Name : RUN_EBIZ_OLAP_USAGE_IUSAGE_COMMON.sh
# Description : Support Summary USAGE
################################################################################
. ${HOME}/setpath.sh
cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepvuser'
#export DATA_DATE="$1"

#if [[ "${DATA_DATE}" == "" ]]; then
#    DATA_DATE=$(date --date "- 1days" +'%Y%m%d')
#fi

for i in 20210102
do
	export DATA_DATE="$i"
	
#	ksh /gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_DAIL_USG_OUT_PRP "${DATA_DATE}" &
#	wait
	ksh /gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_FCT_IR_USG "${DATA_DATE}" &
	wait
	ksh /gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_DAIL_USG_OUT_POP "${DATA_DATE}" &
	wait
	ksh /gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_FCT_USG_DAIL "${DATA_DATE}" &
	wait
#	ksh /gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_DAIL_VAS_USG_PRP "${DATA_DATE}" &
#	wait
	ksh /gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_BS_USG_CSITE_WEEK "${DATA_DATE}" &
	
	
	echo "			
		
				Run Date" ${DATA_DATE} "done			


	"
done

echo "
	------------------ Run Done ---------------------

	"

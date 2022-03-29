#!/bin/bash
################################################################################
# Script Name : RUN_EBIZ_OLAP_PRM_MASTER.sh
# Description : Support Summary PRM
################################################################################
. ${HOME}/setpath.sh
cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepvuser'
#export DATA_DATE="$1"


#if [[ "${DATA_DATE}" == "" ]]; then
#    DATA_DATE=$(date --date "- 1days" +'%Y%m%d')
#fi

#ksh PRM_D_PARTNER_SERVICE.sh "${DATA_DATE}" &
#wait

#PRM_A_REV_SUM_DAILY.sh "${DATA_DATE}" &
#wait

#PRM_POS_A_REV_SHARE_DAILY.sh "${DATA_DATE}" &
#wait

#PRM_PRE_A_REV_SHARE_DAILY.sh "${DATA_DATE}" &
#wait
for i in 20210301 20210302 20210303 20210304 20210305 20210306
do
	export DATA_DATE="$i"

#	ksh /gfs_landing1/dtac/talendApiService/runtask.sh PRM_PRM_D_PARTNER_SERVICE "${DATA_DATE}" &
#	wait
	
#	ksh /gfs_landing1/dtac/talendApiService/runtask.sh PRM_PRM_A_REV_SUM_DAILY "${DATA_DATE}" &

#	ksh /gfs_landing1/dtac/talendApiService/runtask.sh PRM_POS_A_REV_SHARE_DAILY "${DATA_DATE}" &

#	ksh /gfs_landing1/dtac/talendApiService/runtask.sh PRM_PRE_A_REV_SHARE_DAILY "${DATA_DATE}" &
#	wait


##	DAILY
#	ksh /gfs_landing1/dtac/talendApiService/runtask.sh PRM_MAPP_SRVC_PROFL "${DATA_DATE}" &

#	ksh /gfs_landing1/dtac/talendApiService/runtask.sh PRM_MAPP_SRVC_PROFL_DTL "${DATA_DATE}" &

#	sleep 1h 30m

	ksh /gfs_landing1/dtac/talendApiService/runtask.sh PRM_OB_REVN_SHRE_LOG_BILL_DTL "${DATA_DATE}" &

#        ksh /gfs_landing1/dtac/talendApiService/runtask.sh PRM_OB_TMP_LOG_BILL_DTL "${DATA_DATE}" &

#        ksh /gfs_landing1/dtac/talendApiService/runtask.sh PRM_DAIL_MFEE_POP_SHRE "${DATA_DATE}" &

#        ksh /gfs_landing1/dtac/talendApiService/runtask.sh PRM_DAIL_POP_SHRE "${DATA_DATE}" &

#        ksh /gfs_landing1/dtac/talendApiService/runtask.sh PRM_DAIL_PRP_SHRE "${DATA_DATE}" &

#        ksh /gfs_landing1/dtac/talendApiService/runtask.sh PRM_DAIL_PRP_SUM "${DATA_DATE}" &

#        ksh /gfs_landing1/dtac/talendApiService/runtask.sh PRM_DAIL_VAS_PRP_SHRE_DTL "${DATA_DATE}" &
        wait

##### 2####

#        ksh /gfs_landing1/dtac/talendApiService/runtask.sh PRM_OB_FILE_LOG_SHRE "${DATA_DATE}" &

#        ksh /gfs_landing1/dtac/talendApiService/runtask.sh PRM_OB_TMP_FILE "${DATA_DATE}" &

#        ksh /gfs_landing1/dtac/talendApiService/runtask.sh PRM_OB_BILL_FOOTER "${DATA_DATE}" &

#        ksh /gfs_landing1/dtac/talendApiService/runtask.sh PRM_OB_TMP_LOG_BILL_DTL_FACT "${DATA_DATE}" &

#        ksh /gfs_landing1/dtac/talendApiService/runtask.sh PRM_OB_TMP_LOG_SHRE_DTL_FACT "${DATA_DATE}" &
#        wait

##### 3 #####

#        ksh /gfs_landing1/dtac/talendApiService/runtask.sh PRM_OB_SHRE_FOOTER "${DATA_DATE}" &
#        wait

	
#	nohup RUN_EBIZ_OLAP_PRM_DAILY.sh "${DATA_DATE}"  > PRM_DAILY.txt &
	
	echo "


				"${DATA_DATE}"
		------------------ Run Done ---------------------


	"
	
done

echo "------------------ Run Done ---------------------"

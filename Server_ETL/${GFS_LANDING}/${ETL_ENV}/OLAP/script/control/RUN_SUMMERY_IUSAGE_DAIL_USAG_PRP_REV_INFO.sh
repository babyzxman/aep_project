#!/bin/bash
################################################################################
# Script Name : IUSAGE_DAIL_USAG_PRP_REV_INFO
# Description : Support Summary USAGE
################################################################################
. ${HOME}/setpath.sh
cd ${PATH_OLAP_CONTROL}

for i in 20210327 20210328 20210329
do
    export DATA_DATE="$i"

    ksh /gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_DAIL_USAG_PRP_REV_INFO "${DATA_DATE}" &
    wait
    ksh /gfs_landing1/dtac/talendApiService/runtask.sh USAGE_DAIL_USAG_PRP_REV_INFO "${DATA_DATE}" &
    wait
    ksh /gfs_landing1/dtac/talendApiService/runtask.sh USAGE_DAIL_USAG_PRP_REV_INFO_SUBR "${DATA_DATE}" &
    wait
        echo "


                                "${DATA_DATE}"
                ------------------ Run Done ---------------------


        "

done

echo "------------------ Run Done ---------------------"

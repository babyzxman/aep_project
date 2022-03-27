#!/bin/bash
################################################################################
# Script Name : RUN_EBIZ_OLAP_IUSAGE_MASTER.sh
# Description : Support Summary USAGE
################################################################################
. ${HOME}/setpath.sh
cd ${PATH_OLAP_CONTROL}

export VSQL_USER='aepvuser'
export DATA_DATE="$i"

#if [[ "20201101" == "" ]]; then
#    DATA_DATE=$(date --date "- 1days" +'%Y%m%d')
#fi

ksh IUSAGE_USG_A_SMS_USAGE_DAILY.sh "20201101" &

ksh IUSAGE_USG_A_MMS_USAGE_DAILY.sh "20201101" &

ksh IUSAGE_USG_A_VAS_USAGE_DAILY.sh "20201101" &

ksh IUSAGE_USG_A_NON_CHRG_USAGE_DAILY.sh "20201101" &

wait

ksh IUSAGE_USG_A_VCE_USAGE_DAILY.sh "20201101" &	

wait

ksh IUSAGE_USG_A_DATA_USAGE_DAILY.sh "20201101" &

wait
	
ksh IUSAGE_USG_A_USAGE_DAILY.sh  "20201101" &

echo "----- Run Done -----"

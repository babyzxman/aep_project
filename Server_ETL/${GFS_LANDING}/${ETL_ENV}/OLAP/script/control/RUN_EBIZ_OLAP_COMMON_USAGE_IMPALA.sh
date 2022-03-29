#!/bin/bash
################################################################################
# Script Name : RUN_EBIZ_OLAP_IUSAGE_MASTER.sh
# Description : Support Summary USAGE
################################################################################
. ${HOME}/setpath.sh
cd ${PATH_OLAP_CONTROL}

ksh IUSAGE_USG_T_SUB_ACCT_USAGE_DAILY.sh 20210115

ksh IUSAGE_USG_A_VAS_USAGE_DAILY_POS.sh 20210115
ksh IUSAGE_USG_A_VCE_USAGE_DAILY_POS.sh 20210115
ksh IUSAGE_USG_A_DATA_USAGE_DAILY_POS.sh 20210115

ksh IUSAGE_USG_A_VAS_USAGE_DAILY_PRE.sh 20210115
ksh IUSAGE_USG_A_VCE_USAGE_DAILY_PRE.sh 20210115
ksh IUSAGE_USG_A_DATA_USAGE_DAILY_PRE.sh 20210115

ksh IUSAGE_USG_A_USAGE_DAILY_PRE.sh 20210115
ksh IUSAGE_USG_A_USAGE_DAILY_POS.sh 20210115

ksh IUSAGE_USG_A_USAGE_DAILY.sh 20210115


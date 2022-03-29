#!/bin/bash
. /usr/home/aepuser/setpath.sh

/gfs_landing1/dtac/OLAP/script/control/IUSAGE_USG_A_DATA_USAGE_DAILY_PRE.sh 20210122
/gfs_landing1/dtac/OLAP/script/control/IUSAGE_USG_A_DATA_USAGE_DAILY_PRE.sh 20210123
/gfs_landing1/dtac/OLAP/script/control/IUSAGE_USG_A_DATA_USAGE_DAILY_POS.sh 20210122
/gfs_landing1/dtac/OLAP/script/control/IUSAGE_USG_A_DATA_USAGE_DAILY_POS.sh 20210123
/gfs_landing1/dtac/OLAP/script/control/IUSAGE_USG_A_VCE_USAGE_DAILY_PRE.sh 20210121
/gfs_landing1/dtac/OLAP/script/control/IUSAGE_USG_A_VCE_USAGE_DAILY_PRE.sh 20210122
/gfs_landing1/dtac/OLAP/script/control/IUSAGE_USG_A_VCE_USAGE_DAILY_PRE.sh 20210123
/gfs_landing1/dtac/OLAP/script/control/IUSAGE_USG_A_VCE_USAGE_DAILY_POS.sh 20210122
/gfs_landing1/dtac/OLAP/script/control/IUSAGE_USG_A_VCE_USAGE_DAILY_POS.sh 20210123
/gfs_landing1/dtac/OLAP/script/control/IUSAGE_USG_A_USAGE_DAILY_PRE.sh 20210121
/gfs_landing1/dtac/OLAP/script/control/IUSAGE_USG_A_USAGE_DAILY_PRE.sh 20210122
/gfs_landing1/dtac/OLAP/script/control/IUSAGE_USG_A_USAGE_DAILY_PRE.sh 20210123
/gfs_landing1/dtac/OLAP/script/control/IUSAGE_USG_A_USAGE_DAILY_POS.sh 20210121
/gfs_landing1/dtac/OLAP/script/control/IUSAGE_USG_A_USAGE_DAILY_POS.sh 20210122
/gfs_landing1/dtac/OLAP/script/control/IUSAGE_USG_A_USAGE_DAILY_POS.sh 20210123

/gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_USG_A_USAGE_DAILY 20210120
/gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_USG_A_USAGE_DAILY 20210121
/gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_USG_A_USAGE_DAILY 20210122
/gfs_landing1/dtac/talendApiService/runtask.sh IUSAGE_USG_A_USAGE_DAILY 20210123

#!/bin/ksh
##################################################################################################
#
#-------------------------------------------------------------------------------------------------
#              Copyright C - 2012 All rights reserved
#                        G-Able Thailand.
#
#       No part of this program may be reproduced or adapted in any
#             form or by any means, electronic or mechanical,
#       without permission from G-Able Thailand Thailand.
#          This program is confidential and may not be disclosed,
#          decompiled or reverse engineered without permission in
#             writing from G-Able Thailand Thailand.
#
#-------------------------------------------------------------------------------------------------
# DESCRIPTION  : get process name on AEP Framework 3.0
# AUTHOR       : Suebsakul A.
# CREATED DATE : 2020-09-30
# USAGE        : check_data.sh
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
# 2020-09-30 : Suebsaul A. - Intiail
#
#
##################################################################################################

############ Get Varible Parameter ##########
. ~${LOGNAME}/EDW.cfg

############ Get Configuration file ##########

##### Get Configuration file #####
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

##### Get Configuration for vertica
#. ${ConfigPathVC}/VC_DB_CONFIG.conf

##### Get Configuration for MySQL
. ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf

LOG_RESULT="RESULT_FILE.log"

SqlCmd="select 'TOTAL_RECORD=' || count(*) from DTDVTL.CTLFW_BUSINESSDATE;"
SqlCmd="select 'TOTAL_RECORD=' || count(*) from DTDVTL.CTLFW_BUSINESSDATE where 1=0;"

# vsql -h 172.17.0.2 -U dbadmin  -Atq << EOF >RESULT_FILE.log 2>ERROR_FILE.log
$VSQL_PATH -Atq << EOF >${LOG_RESULT} 2>ERROR_FILE.log

\set ON_ERROR_STOP ON

--\!echo "TOTAL_RECORD=" | tr -d '\n'

\! rm /DEV/UTIL/dev_opr_report/util/QUERY_RESULT.txt
\o /DEV/UTIL/dev_opr_report/util/QUERY_RESULT.txt
${SqlCmd}
\o

\set ACTIVITYCOUNT A

\set ACTIVITYCOUNT `/DEV/UTIL/dev_opr_report/util/process.sh ./QUERY_RESULT.txt`
:ACTIVITYCOUNT

\q
EOF

RETURN_CODE=$?

if [ ${RETURN_CODE} -eq 0 ];
then
  echo "Success [${RETURN_CODE}]"
else
  echo "Error   [${RETURN_CODE}]"
fi

echo "---------------------------------------------------------------------------"
cat /DEV/UTIL/dev_opr_report/util/QUERY_RESULT.txt
cat ${LOG_RESULT}
cat ERROR_FILE.log
echo "---------------------------------------------------------------------------"

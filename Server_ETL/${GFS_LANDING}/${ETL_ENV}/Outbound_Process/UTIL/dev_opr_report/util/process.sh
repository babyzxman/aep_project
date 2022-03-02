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

FILE_QUERY_OUTPUT=$1

. ${FILE_QUERY_OUTPUT}

if [ ${TOTAL_RECORD} -gt 0 ];
then
  # echo "\!echo 'Record > 0'"
  # echo "Success RECORD_COUNT=[${RECORD_COUNT}]'"
  echo " "
else
  # echo "RECORD_COUNT=[${RECORD_COUNT}]"
  echo "echo 'Record <= 0'"  
fi

exit 0

#!/usr/bin/bash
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

# define HOME AEP
AEP_FWK_HOME=$HOME/OLAP

# use alias to home of AEP Framework 3.0
cd $HOME/OLAP/

# go to path util
cd ../dev_opr_report/util/

GLOBAL_LIB_CONFIG=$HOME/OLAP/../dev_opr_report/lib/global.inc
. $GLOBAL_LIB_CONFIG

EXEC_NAME="$(basename "$(test -L "$0" && readlink "$0" || echo "$0")")"
EXEC_PARA='-pn <Process Name> [-d <FILE DATE> -T <TEST MODE>]'

#Check number of argment
if [ $# -ne 2 -a $# -ne 3 -a $# -ne 4 -a $# -ne 5 ]
then
  _usage
else
  let i=1
  for p in $*;
  do
    case "$p" in
      "-pn")
        PROCESS_NAME=${@:$((i+1)):1}
        # TNAME=$STG_TABLE_NAME
      ;;
    #   "-d")
    #     FILE_DATE=${@:$((i+1)):1}
    #   ;;      
    #   "-T")
    #     TEST_MODE='Yes'
    #   ;;      
      *)
        if [ $((i%2)) -eq 1 ]
        then
          _usage
        fi
      ;;
    esac
    let i=i+1
  done;

  if [ -z $PROCESS_NAME ]
  then
    _usage
  fi
  
fi

# Get config transform
cat ${AEP_FWK_HOME}/config/Ebiz_OLAP_OPR_Transform.cfg | grep OPR_D_CARD_RESV_SUMM\| 

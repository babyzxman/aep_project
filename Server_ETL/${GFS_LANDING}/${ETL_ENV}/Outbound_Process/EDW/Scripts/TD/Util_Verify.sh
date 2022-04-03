#!/bin/ksh
##################################################################################################
#
# DESCRIPTION  : Script for validate all component on each environment
# AUTHOR       : Suebsakul A.
# CREATED DATE : 2020-08-22
# USAGE        : Util_Verify.sh
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
# 2020-08-22 : Suebsaul A. - Intiail for verify script outbound
#                          
# 
##################################################################################################

set -e
echo "--------------------------------------------------------------------------------------------"
echo "+                                   Verify all component                                   +"
echo "--------------------------------------------------------------------------------------------"

#Func_Debug_Step "RETURN_CODE" "${RETURN_CODE}"
echo "Please debug by use function : Func_Debug_Step \"RETURN_CODE\" \"\${RETURN_CODE}\""

echo "Goto Path : /DEV/EDW/Scripts/TD"
cd /DEV/EDW/Scripts/TD

echo "LOGNAME = ${LOGNAME}"

echo "Verify EDW.cfg"
ls -l ${HOME}/EDW.cfg

. ~${LOGNAME}/EDW.cfg


echo "List file on path : ${TDENV}"
ls -l ${TDENV}

. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc
echo "ConfigPathVC : ${ConfigPathVC}"

#. ${ConfigPathVC}/VC_DB_CONFIG.conf

##### Get Configuration for MySQL
. ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf


echo "VSQL_PATH : ${VSQL_PATH}"

exit 1

echo "Check temp path : ${TDENV}/EDW/TEMP/TD/Tmp"
ls -l ${TDENV}/EDW/TEMP/TD/Tmp

echo "Check temp path : ${TDENV}/EDW/TEMP/TD"
ls -l ${TDENV}/EDW/TEMP/TD

echo "Check temp path : ${OutboundLogPath}"
ls -l ${OutboundLogPath}

echo "Check command OS : bc"
which bc

# How install by apt-get install bsdmainutils
echo "Check command OS : cal"
which cal

echo "Check command OS : unix2dos"
which unix2dos


echo "Check command OS : mutt"
which mutt

echo "--------------------------------------------------------------------------------------------"
echo "+                                    Verify Success                                        +"
echo "--------------------------------------------------------------------------------------------"


echo "--------------------------------------------------------------------------------------------"
echo "+                                   Start Execute Framework                                +"
echo "--------------------------------------------------------------------------------------------"
# ./Master_Export_Outbound.sh

# echo "./Master_Export_Outbound.sh -pn P_OB_ACTIVE_D"
# ./Master_Export_Outbound.sh -pn P_OB_ACTIVE_D -debug
# #./Master_Export_Outbound.sh -pn P_OB_ACTIVE_D | grep 'ERR: ' | head -1

# echo "./Master_Export_Outbound.sh -pn P_OB_DAIL_CSHCARD_PNDG_GRN_D"
# ./Master_Export_Outbound.sh -pn P_OB_DAIL_CSHCARD_PNDG_GRN_D

# Demo
echo "./Master_Export_Outbound.sh -pn P_OB_DAIL_DSHOP_RFLL_D"
./Master_Export_Outbound.sh -pn P_OB_DAIL_DSHOP_RFLL_D

echo "./Master_Export_Outbound.sh -pn P_OB_MNTH_POST_ACTV_M"
./Master_Export_Outbound.sh -pn P_OB_MNTH_POST_ACTV_M
echo "--------------------------------------------------------------------------------------------"
echo "+                                    Done Execute Framework                                +"
echo "--------------------------------------------------------------------------------------------"

echo "--------------------------------------------------------------------------------------------"
echo "+                                    Return Code : ${?}                                    +"
echo "--------------------------------------------------------------------------------------------"

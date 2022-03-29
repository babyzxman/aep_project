#!/bin/bash
##########################################################################################
# Script Name    : Ebiz_OLAP_ValidateSQL.ksh                                             #
# Description    : To run validate SQL stament                                           #
# Parameter      : 1. MAIN_PROCESS_NAME                                                  #
#                  2. BUSINESS_DATE                                                      #
#                  3. SQL FOR VALIDATION                                                 #
#                  4. MESSAGE                                                            #
# Create Date    : 28-AUG-2020                                                           #
# Author         : Puvadee I.                                                            #
##########################################################################################
. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_ENGINE}/Ebiz_OLAP_Helper_Function.ksh

if [ $# -ne 4 ]
then
  echo "Usage: Ebiz_OLAP_ValidateSQL.ksh <MAIN_PROCESS_NAME> <BUSINESS_DATE> <VALIDATE_SQL> <MESSAGE>"
  exit 1
fi

MAIN_PROCESS_NAME="${1}"
BUSINESS_DATE="${2}"
VALID_QUERY="${3}"
MSG="${4}"

echo "CHECKING STATEMENT ==> ${VALID_QUERY}"

RESULT=$(vsql -qtc "${VALID_QUERY}" | awk '{print $1}')

if [ "${RESULT}" == "Y" ]
then
  echo "INFO: ${MSG} ... complete"
  Func_Insert_Validate_Log "SUCCESS" "${MSG}"
  exit 0
else
  echo "ERROR: ${MSG} ... failed"
  Func_Insert_Validate_Log "FAIL" "${MSG}"
  exit 1
fi

#!/bin/ksh
##################################################################################################
#
# DESCRIPTION  :
# AUTHOR       : Kannika P.
# CREATED DATE :
# USAGE        : check_data.sh
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
# 2020-08-27 : Suebsaul A. - Intiail for deploy table control framework
#
#
##################################################################################################

. ~${LOGNAME}/EDW.cfg
##### Get Configuration file #####

. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

# G-Able by Suebsakul.A 2020-08-30
# Load variable for dynamic sql
#. ${ConfigPathVC}/VC_DB_CONFIG.conf

##### Get Configuration for MySQL
. ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf


set -e
# echo "--------------------------------------------------------------------------------------------"
# echo "+                            Check data on table CTLFW_TRANSFORM                            +"
# echo "--------------------------------------------------------------------------------------------"

#$VSQL_PATH -h $DB_HOST -U $DB_USER -w $DB_PASS -c "$SQL_DELETE" >$RESULT_FILE 2>$ERROR_FILE

# $VSQL_PATH << EOF >${LogFileName} 2>&1
# drop table ;
# EOF

#SQL_COPY="COPY $STG_SCHEMA.$STG_TABLE_NAME ($STG_FIELDS,source_dt as to_date('$FILE_DATE','YYYYMMDD'),source_file as '$DATA_FILENAME_BASE') FROM LOCAL '$DATA_FILE' DELIMITER '$INPUT_FIELD_SEPARATOR' NULL '' REJECTED DATA '$REJECTED_FILE' EXCEPTIONS '$EXCEPTION_FILE' DIRECT;"
PROCESS_NAME=$2
for p in $*; do
    case "$p" in
    "delete")
        # echo "DELETE"
        SQL_SCRIPT="DELETE from DTDVTL.CTLFW_TRANSFORM where PROCESS_NAME = '${PROCESS_NAME}';commit;"
        $VSQL_PATH -c "${SQL_SCRIPT}"
        ;;
    "select")
        # echo "SELECT"
        SQL_SCRIPT="SELECT * from DTDVTL.CTLFW_TRANSFORM where PROCESS_NAME = '${PROCESS_NAME}';"
        $VSQL_PATH -c "${SQL_SCRIPT}" >test.txt
        result=$(wc -l test.txt | awk '{print $1}')
        # echo "result ----> ${result}"
        if [[ "${result}" = "4" ]]; then
            echo "false"
            # return false
        else
            echo "pass"
            # return true
        fi
        rm test.txt
        ;;
    esac
done

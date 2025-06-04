#!/bin/ksh
##################################################################################################
#
# DESCRIPTION   : Export_GPG_OB_DEMO_VC.sh
# AUTHOR        : Suebsakul A.
# CREATED DATE  : 2025-04-27
# USAGE         : Encrypt GPG File
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
#
##################################################################################################

###################################### Get Varible Parameter #####################################
. ~${LOGNAME}/EDW.cfg

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

TOTAL_ROWS=0

Usage()
{
    echo "usage: ${PROGNAME} [List output files] [Log File] [Business Date]"
}

# ARG_NUM=$#

# echo "ARG_NUM : ${ARG_NUM}"

if [ $# -eq 3 ];
then
    OUTPUT_FILES=$1
    LOGFILE=$2
    BUSINESSDATE=$3

    echo "OUTPUT_FILES : ${OUTPUT_FILES}"
    echo "LOGFILE : ${LOGFILE}"
    echo "BUSINESSDATE : ${BUSINESSDATE}"
else
    Usage
    return 9
fi

# list files and encrypte
OLD_IFS="$IFS"
IFS="|"
for FullFileName in $OUTPUT_FILES;
do
    iecho "INF: Encrypt Data File ${FullFileName} to GPG File  ${FullFileName}.gpg        " | tee -a ${LOGFILE}

    # ======================================================== #
    # GNU Privacy Guard
    # ======================================================== #
    GPG_FILE_NAME="${FullFileName}.gpg"
    gpg --always-trust --batch --yes --output ${GPG_FILE_NAME} -r itdp-di@truecorp.co.th --encrypt ${FullFileName}

    if [ $? -ne 0 ]
    then
        iecho "ERR: Encrypte gpg file Fail" | tee -a ${LOGFILE}
        return 9
    fi
done
IFS="$OLD_IFS"

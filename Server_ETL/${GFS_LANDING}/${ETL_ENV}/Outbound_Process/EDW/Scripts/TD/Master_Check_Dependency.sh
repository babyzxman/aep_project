#!/bin/ksh
##################################################################################################
# SCRIPT NAME      : Master_Check_Dependency.sh
# DESCRIPTION      :
# AUTHOR           : Kannika Pongkalee
# CREATED DATE     : 16/12/2020
# USAGE            :
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
#
# UPDATED BY : Kannika Pongkalee
# 2020-12-10 : Kannika P.    - Initial script follow as requirement of Customer
#                            - Loading all new data from Excel file into table : dependency
#                            - Check dependency process and business date
#                            - missing
#                            - status's fail
# 2021-04-21 : Watcharin Ko. - Support check Log wipro and export log process 
# 2021-07-22 : Watcharin Ko. - Support function fuc_chk_status case fail process run not loop  
##################################################################################################

#. ~/EDW/EDW.cfg
. ~${LOGNAME}/EDW.cfg
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

## ======= Define Variables ======= ##
PROGNAME=`basename $0`

ERROR_CD_NOT_PARAMETER=9000
ERROR_DESC_NOT_PARAMETER="Not found Parameter's"

ERROR_CD_MISSING=9001
ERROR_DESC_MISSING="Found Job Dependency not found on table audit_tbl_process"

ERROR_CD_FAIL=9002
ERROR_DESC_FAIL="Found Job Dependency's Failed"

ERROR_CD_UPLOAD_DATA=9003
ERROR_DESC_UPLOAD_DATA="Failed to upload data"

ERROR_CD_NOT_FOUND_CSV=9004
ERROR_DESC_NOT_FOUND_CSV="No csv file found in folder"

ERROR_CD_NOT_CONT_SQL=9005
ERROR_DESC_NOT_CONT_SQL="Unable to connect to the database."

ERROR_CD_BUSINESS_D_NOT_FORMAT=9006
ERROR_DESC_BUSINESS_D_NOT_FORMAT="Incorrect formatting BUSINESS DATE (YYYYMMDD,YYYYMM) !!"

iDEPENDENCY_STAUS=0
iDEPENDENCY_DESC="Success"

umask 002

Func_Run_Config() {
    . ${ConfigPathMySQL}/MSQL_DB_CONFIG.conf
}

Usage() {
    echo "usage: ${PROGNAME} -pn <process_name> -bd <business_date> [-w 0 -m -ld -load <file_excel>]"
    echo "option:"
    echo "   -pn : Process Name      REQUIRED"
    echo "   -bd : Business Date     FORMAT  : YYYY-MM-DD"
    echo "                           Default : Get from control framework"
    echo "   -ld : List Dependency in Process name "
    echo "   -w  : With (Minute) process name fail  "
    echo "   -m  : Mockup Data "
    echo "   -load  : Download data from excel file into database. "
    echo ""
}

Func_Display_Header() {
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
    iecho "+                              M A I N                                    +" | tee -a ${LOGFILE}
    iecho "+                      ${PROGNAME}                         +" | tee -a ${LOGFILE}
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
    iecho "Parameter                                                                  " | tee -a ${LOGFILE}
    iecho "Process Name      : ${PROCESS_NAME}                                        " | tee -a ${LOGFILE}
    iecho "Business Date     : ${BUSINESS_DATE}                                       " | tee -a ${LOGFILE}
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
    iecho "INF: Process Log File is (${LOGFILE})." | tee -a ${LOGFILE}
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
}

Func_Loading_Display_Summary() {
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
    iecho "SUMMARY    " | tee -a ${LOGFILE}
    iecho "Total Rows Dependency     : ${length}" | tee -a ${LOGFILE}
    iecho "Return Status             : ${iDEPENDENCY_STAUS} : ${iDEPENDENCY_DESC}" | tee -a ${LOGFILE}
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
}

fuc_chk_status() {

    fuc_chk_dependency

    if [ $res -eq 1 ]; then
        iecho "DEPENDENCY is ${DEPENDENCY} Success" | tee -a ${LOGFILE}
    elif [ $res -eq 2 ]; then
        iecho "- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -" | tee -a ${LOGFILE}
        if ! [ ${TIME_W} ]; then

            for ((a = 0; a <= 3; a++)); do
                fuc_chk_dependency
                if [ $res -eq 1 ]; then
                    iecho "DEPENDENCY is ${DEPENDENCY} Success" | tee -a ${LOGFILE}
                    continue
                else
                    iecho "DEPENDENCY is ${DEPENDENCY} fail" | tee -a ${LOGFILE}

                    if [ $a -ne 3 ]; then
                        let aa=a+1
                        iecho "[$aa/3] Wait 20 Second ...." | tee -a ${LOGFILE}
                        sleep 20
                    else
                        iDEPENDENCY_STAUS=${ERROR_CD_FAIL}
                        iDEPENDENCY_DESC=${ERROR_DESC_FAIL}
                        #exit ${iDEPENDENCY_STAUS}
                    fi
                fi
            done
        else
            for ((a = 0; a <= $TIME_W; a++)); do
                fuc_chk_dependency
                if [ $res -eq 1 ]; then
                    iecho "DEPENDENCY is ${DEPENDENCY} Success" | tee -a ${LOGFILE}
                    continue
                else
                    iecho "DEPENDENCY is ${DEPENDENCY} fail" | tee -a ${LOGFILE}
                    if [ $a -ne $TIME_W ]; then
                        let ia=a+1
                        iecho "[$ia/$TIME_W] Wait 1 Minute ...." | tee -a ${LOGFILE}
                        sleep 60
                    else
                        iDEPENDENCY_STAUS=${ERROR_CD_FAIL}
                        iDEPENDENCY_DESC=${ERROR_DESC_FAIL}
                        #exit ${iDEPENDENCY_STAUS}
                    fi
                fi
            done
        fi
        iecho "- - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -" | tee -a ${LOGFILE}
    else
        iecho "DEPENDENCY is ${DEPENDENCY} Missing" | tee -a ${LOGFILE}
        iDEPENDENCY_STAUS=${ERROR_CD_MISSING}
        iDEPENDENCY_DESC=${ERROR_DESC_MISSING}
    fi

}

fuc_chk_dependency() {

    # Build dynamic
    Func_Run_Config

    # echo "SQL_CHK_DEPENDENCY_PROCESS = ${SQL_CHK_DEPENDENCY_PROCESS}"
    #result=($(MYSQL_PWD=$password mysql -h $host -u $username <<<${SQL_CHK_DEPENDENCY_PROCESS}))
    result=($(MYSQL_PWD=${MYSQL_PASSWORD} mysql -D ${MYSQL_DATABASE} -u ${MYSQL_USER} <<<${SQL_CHK_DEPENDENCY_PROCESS}))
#echo "result status:"${result[1]}:"${result[@]}:"
    if [ "${result[1]}" = "1" ]; then
        res=1
    elif [ "${result[1]}" = "2" ]; then
        res=2
    else
       fuc_chk_dependency_wipro
    fi

}

fuc_chk_dependency_wipro() {

    # Build dynamic
    Func_Run_Config

    # Check process in framework Wipro. 
    result=($(MYSQL_PWD=${MYSQL_PASSWORD} mysql -D ${MYSQL_DATABASE} -u ${MYSQL_USER} <<<${SQL_CHK_PROCESS_WIPRO}))
    if [ "${result[1]}" = "1" ]; then
    # Check status in framework Wipro. 
    # result=($(MYSQL_PWD=$password mysql -h $host -u $username <<<${SQL_CHK_DEPENDENCY_PROCESS_WIPRO}))    
    result=($(MYSQL_PWD=${MYSQL_PASSWORD} mysql -D ${MYSQL_DATABASE} -u ${MYSQL_USER} <<<${SQL_CHK_DEPENDENCY_PROCESS_WIPRO})) 
        if [ "${result[1]}" = "1" ]; then
            res=1
        elif [ "${result[1]}" = "2" ]; then
            res=2
        else
            res=0
        fi
    else
        res=0
    fi
}

fuc_mock_data() {
    # Build dynamic
    Func_Run_Config

    result_data=($(MYSQL_PWD=${MYSQL_PASSWORD} mysql -D ${MYSQL_DATABASE} -u ${MYSQL_USER} <<<${SQL_CHECK_DATA_AUDIT}))
    result_data=($(MYSQL_PWD=${MYSQL_PASSWORD} mysql -D ${MYSQL_DATABASE} -u ${MYSQL_USER} <<<${SQL_CHECK_DATA_AUDIT}))    

    if [ ${result_data[1]} -eq 0 ]; then
        iecho "${DEPENDENCY} is not data in audit !!" 
        read -p "Do you want to add fake information? (Y or n) :" input
        if [ "$input" = "Y" -o "$input" = "y" ]; then
            # mysql -h 172.17.0.1 -u aepprod -ppassword <<<${SQL_MOCK_DATA}
            MYSQL_PWD=${MYSQL_PASSWORD} mysql -D ${MYSQL_DATABASE} -u ${MYSQL_USER} <<<${SQL_MOCK_DATA}

            #support mock date more than 1 process on same time
            sleep 1

            if [ $? -eq 0 ]; then
                iecho "This ${DEPENDENCY} information has been added." | tee -a ${LOGFILE}
            else
                echo $?
            fi
        fi
    else
        iecho "This ${DEPENDENCY} is already there." | tee -a ${LOGFILE}
    fi
}

func_load_excel_into_datadase() {
    iecho "Uploading data ...." | tee -a ${LOGFILE}
    java -jar ConvertFile.jar ${FILE_EXCEL} ${PAST_CSV} >/dev/null
    EXCEL=$(echo ${FILE_EXCEL} | cut -d. -f1)
    list_csv=$(ls ${PAST_CSV}/${EXCEL}*.csv)

    if [ -n ${list_csv} ]; then
        Func_Run_Config
        MYSQL_PWD=${MYSQL_PASSWORD} mysql -D ${MYSQL_DATABASE} -u ${MYSQL_USER} <<<${SQL_DROP_TABLE}
        MYSQL_PWD=${MYSQL_PASSWORD} mysql -D ${MYSQL_DATABASE} -u ${MYSQL_USER} <<<${SQL_CREATE_TABLE_DIFFERENT}
        MYSQL_PWD=${MYSQL_PASSWORD} mysql -D ${MYSQL_DATABASE} -u ${MYSQL_USER} <<<${SQL_SET_GLOBAL}
        line_source=0

        for C in $(ls ${PAST_CSV}/${EXCEL}*.csv); do
            FILE_CSV=${C}
            let line_source=line_source+$(wc -l ${FILE_CSV} | awk '{print $1}')-1
            Func_Run_Config
            MYSQL_PWD=${MYSQL_PASSWORD} mysql --local_infile=1 -D ${MYSQL_DATABASE} -u ${MYSQL_USER} <<<${SQL_IMPORT_DATA_CSV}

        done

        totel=$(MYSQL_PWD=${MYSQL_PASSWORD} mysql -D ${MYSQL_DATABASE} -u ${MYSQL_USER} <<<${SQL_SELECT_DEPENDENCY})
        if [ "${totel}" -eq "${line_source}" ]; then
            iecho "Data uploaded successfully." | tee -a ${LOGFILE}
        else
            iecho "Failed to upload data !!" | tee -a ${LOGFILE}
            iDEPENDENCY_STAUS=${ERROR_CD_UPLOAD_DATA}
            iDEPENDENCY_DESC=${ERROR_DESC_UPLOAD_DATA}
            exit ${iDEPENDENCY_STAUS}
        fi
    else
        iecho "No csv file found in folder." | tee -a ${LOGFILE}
        iDEPENDENCY_STAUS=${ERROR_CD_NOT_FOUND_CSV}
        iDEPENDENCY_DESC=${ERROR_DESC_NOT_FOUND_CSV}
        exit ${iDEPENDENCY_STAUS}
    fi
}

func_list_dependency() {
    Func_Run_Config
    #iecho "---------------------------------------" | tee -a ${LOGFILE}
    if [ ${LIST} ]; then
        iecho "          List Dependency            " | tee -a ${LOGFILE}
    else
        iecho "            Dependency All           " | tee -a ${LOGFILE}
    fi
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
    for LD in ${output[@]}; do
        iecho " $(echo ${LD} | cut -d: -f1)" | tee -a ${LOGFILE}

    done
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
}

Func_many_business_date() {
    list_date=($(echo ${BUSINESS_DATE} | tr "," " "))
    for LD in ${list_date[@]}; do
        BUSINESS_DATE=${LD}
        # iecho "********************************"
        #iecho ""
        #iecho "BUSINESS_DATE : ${BUSINESS_DATE}" 
        #iecho "********************************" 
        Func_run_check_daily_or_month
    done
}

Func_run_check_daily_or_month() {
    # elif [[ "$BUSINESS_DATE" =~ \A\d{4}-\d{2}\z ]]; then
    # Check If Outbound process is Monthly
    if [[ $PROCESS_NAME =~ ^.*M$ ]]; then
        Func_Run_Config
        # month_list=($(MYSQL_PWD=$password mysql -h $host -u $username <<<${SQL_LIST_BUSINESS_DATE_IN_MONTH}))
        mm=$(echo ${BUSINESS_DATE} | cut -c5-6)
        yy=$(echo ${BUSINESS_DATE} | cut -c1-4)
        month_totel=$(cal $(date +"${mm} ${yy}") | awk 'NF {DAYS = $NF}; END {print DAYS}')
        iecho "" | tee -a ${LOGFILE}
        iecho "MONTH : ${BUSINESS_DATE}" | tee -a ${LOGFILE}

        for op in ${output[@]}; do
            JOB_TYPE=$(echo ${op} | cut -d: -f2)
	#		echo $JOB_TYPE
            if [ ${JOB_TYPE} = "Monthly" ]; then
                DPDM+=($(echo ${op} | cut -d: -f1))
	#			echo $DPDM+
            else
                DPD+=($(echo ${op} | cut -d: -f1))
	#			echo $DPD+
            fi
        done
#echo "DPD:${DPD[@]}";
#echo "DPDM:${DPDM[@]}";
        if [ ${#DPD[@]} -gt 0 ]; then
            for n in $(seq 1 ${month_totel}); do

                if [ ${#n} = "1" ]; then
                    n="0${n}"
                fi
                BUSINESS_DATE=${yy}-${mm}-${n}
                #iecho "================================" | tee -a ${LOGFILE}
                #iecho "BUSINESS_DATE : ${BUSINESS_DATE}" | tee -a ${LOGFILE}
                #iecho "================================" | tee -a ${LOGFILE}
                for dp in ${DPD[@]}; do

                    # DEPENDENCY=${dp}

                    DEPENDENCY=${dp}

                    DATE_ID=$(date +"%Y%m%d%H%M%S")
                    if ! [ ${MOCKUP} ]; then
                        fuc_chk_status
                    else
                        fuc_mock_data
                    fi
                done
                let sum_list=sum_list+1
            done
        fi
        if [ ${#DPDM[@]} -gt 0 ]; then
            iecho "" | tee -a ${LOGFILE}
            iecho "Dependency Monthly" | tee -a ${LOGFILE}
            iecho ":::::::::::::::::::::" | tee -a ${LOGFILE}
            for dp in ${DPDM[@]}; do
                DEPENDENCY=${dp}
           #     BUSINESS_DATE="${yy}-${mm}-01"
                BUSINESS_DATE=${P_BUSINESS_DATE}
                DATE_ID=$(date +"%Y%m%d%H%M%S")

#echo "DEPENDENCY:${DEPENDENCY},BUSINESS_DATE:${BUSINESS_DATE}";

                if ! [ ${MOCKUP} ]; then
                    fuc_chk_status
                else
                    fuc_mock_data
                fi
            done
        fi
    # elif [[ "$BUSINESS_DATE" =~ \d{8} ]]; then
    elif echo $BUSINESS_DATE | egrep -q '^[0-9]{8}$';then
        Y=$(echo "${BUSINESS_DATE}" | cut -c1-4)
        M=$(echo "${BUSINESS_DATE}" | cut -c5-6)
        D=$(echo "${BUSINESS_DATE}" | cut -c7-8)
        BUSINESS_DATE="${Y}-${M}-${D}"
        for DPD in ${output[@]}; do
            DEPENDENCY=$(echo ${DPD} | cut -d: -f1)
            DATE_ID=$(date +"%Y%m%d%H%M%S")

            if ! [ ${MOCKUP} ]; then
                fuc_chk_status
            else
                fuc_mock_data
            fi

        done
    else
        iDEPENDENCY_STAUS=${ERROR_CD_BUSINESS_D_NOT_FORMAT}
        iDEPENDENCY_DESC=${ERROR_DESC_BUSINESS_D_NOT_FORMAT}
    fi
}

ChkParam()
{
if [ $# -gt 0 ]; then
    index=1
    while [ ${index} -le $# ]; do
        eval "CMD=\${$index}"
        let index=index+1
        case ${CMD} in
        "-pn")   eval "PROCESS_NAME=\${$index}"     ; let index=index+1 ;;
        "-bd")   eval "BUSINESS_DATE=\${$index}"    ; let index=index+1 ;;
        "-w")    eval "TIME_W=\${$index}"           ; let index=index+1 ;;
        "-m")    MOCKUP=1                           ; let index=index+1 ;;
        "-ld")   LIST=1                             ; let index=index+1 ;;
        "-load") eval "FILE_EXCEL=\${$index}"       ; let index=index+1 ;;
        *) Usage                                    ; Func_ErrorExit 3001 ;;
        esac
    done
    if ! [ ${PROCESS_NAME} ]; then
        echo "ERR: Process name is missing." | tee -a ${LOGFILE}
        iDEPENDENCY_STAUS=${ERROR_CD_NOT_PARAMETER}
        iDEPENDENCY_DESC=${ERROR_DESC_NOT_PARAMETER}
        exit ${iDEPENDENCY_STAUS}
    fi
    if ! [ ${BUSINESS_DATE} ]; then
        if ! [ ${LIST} ]; then
            echo "ERR: Business date is missing." | tee -a ${LOGFILE}
            iDEPENDENCY_STAUS=${ERROR_CD_NOT_PARAMETER}
            iDEPENDENCY_DESC=${ERROR_DESC_NOT_PARAMETER}
            exit ${iDEPENDENCY_STAUS}
        fi
    fi
else
    Usage
    iDEPENDENCY_STAUS=${ERROR_CD_NOT_PARAMETER}
    iDEPENDENCY_DESC=${ERROR_DESC_NOT_PARAMETER}
    exit ${iDEPENDENCY_STAUS}
fi
}

#########################################################################################################
###                                                                                                   ###
#                                       <<()  Main Program  ()>>                                        #
###                                                                                                   ###
#########################################################################################################

ChkParam $@ # -- Check input parameter

P_BUSINESS_DATE=${BUSINESS_DATE}

LOGFILE="${ProcessLogPath}/${PROCESS_NAME}_validate.log"

Func_Display_Header

Func_Run_Config

MYSQL_PWD=${MYSQL_PASSWORD} mysql -D ${MYSQL_DATABASE} -u ${MYSQL_USER} <<<exit
if [ $? -ne 0 ]; then
    echo "ERR : ${ERROR_DESC_NOT_CONT_SQL}" | tee -a ${LOGFILE}
    exit ${ERROR_CD_NOT_CONT_SQL}
fi

if [ ${FILE_EXCEL} ]; then
    func_load_excel_into_datadase
fi
output=($(MYSQL_PWD=${MYSQL_PASSWORD} mysql -D ${MYSQL_DATABASE} -u ${MYSQL_USER} <<<${SQL_CHK_DEPENDENCY_PROCESS_DMC}))

length=${#output[@]}
CURRENT_DATE=$(date +"%Y-%m-%d %T")

if [[ ${output[@]} =~ \A:Daily ]]; then
    let length=0
    iecho "Dependency is missing!!!"
else
    if [ ${LIST} ]; then
        func_list_dependency
    # elif [[ "$BUSINESS_DATE" =~ \d{6},\d* || "$BUSINESS_DATE" =~ \d{8},\d* ]]; then
    elif echo $BUSINESS_DATE | egrep -q '^[0-9]{6}$' || echo $BUSINESS_DATE | egrep -q '^[0-9]{8}$'; then
        func_list_dependency
        Func_many_business_date
    else
        func_list_dependency
        Func_run_check_daily_or_month
    fi
fi
Func_Loading_Display_Summary

exit $iDEPENDENCY_STAUS

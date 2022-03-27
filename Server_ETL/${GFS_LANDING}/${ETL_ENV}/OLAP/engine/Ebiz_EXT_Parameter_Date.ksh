#***************************************************************************************
# Copy From :: Func_Set_Transform_Property [Ebiz_OLAP_Transform_Jc.ksh]
#***************************************************************************************

#***************************************************************************************
#  Initialize variable
#***************************************************************************************
unset EXT_MONTH_ID
unset EXT_MONTH_YEAR
unset EXT_MONTH_MONTH
unset EXT_MONTH_LDAY
unset EXT_MONTH_LDATE
unset EXT_MONTH_FDATE

unset EXT_PREV_MONTH_ID
unset EXT_PREV_MONTH_YEAR
unset EXT_PREV_MONTH_MONTH
unset EXT_PREV_MONTH_LDAY
unset EXT_PREV_MONTH_LDATE
unset EXT_PREV_MONTH_FDATE

unset EXT_NEXT_MONTH_ID
unset EXT_NEXT_MONTH_YEAR
unset EXT_NEXT_MONTH_MONTH
unset EXT_NEXT_MONTH_LDAY
unset EXT_NEXT_MONTH_LDATE
unset EXT_NEXT_MONTH_FDATE

unset EXT_DATE_ID
unset EXT_DATE_YEAR
unset EXT_DATE_MONTH
unset EXT_DATE_DAY
unset EXT_DATE_DATE

unset EXT_PREV_DATE_ID
unset EXT_PREV_DATE_YEAR
unset EXT_PREV_DATE_MONTH
unset EXT_PREV_DATE_DAY
unset EXT_PREV_DATE_DATE

unset EXT_NEXT_DATE_ID
unset EXT_NEXT_DATE_YEAR
unset EXT_NEXT_DATE_MONTH
unset EXT_NEXT_DATE_DAY
unset EXT_NEXT_DATE_DATE

#********************************************************************************
# Function Name : Func_Last_Day
# Description   : Print out the last day number
# Parameter     : 1. Month_ID (format 'YYYYMM')
#********************************************************************************
Func_Last_Day()
{
    v_month_id="${1}"
    v_year=`echo "${v_month_id}" | cut -c1-4`
    v_month=`echo "${v_month_id}" | cut -c5-6`
    
    v_last_day='00'
    case "${v_month}" in
        01|03|05|07|08|10|12) v_last_day='31' ;;
                 04|06|09|11) v_last_day='30' ;;
                          02) v_last_day='28' ;;
    esac
    
    if [[ "${v_month}" == '02' ]]
    then
        if [[ `expr ${v_year} % 4` -eq 0 ]]
        then
            v_last_day='29'
        fi
    fi

    echo "${v_last_day}"
}

#********************************************************************************
# Function Name : Func_Prev_Month
# Description   : Print out the previous month_id
# Parameter     : 1. Month_ID (format 'YYYYMM')
#********************************************************************************
Func_Prev_Month()
{
    v_month_id="${1}"
    v_year=`echo "${v_month_id}" | cut -c1-4`
    v_month=`echo "${v_month_id}" | cut -c5-6`

    v_pyear=''
    v_pmonth=''

    if [[ ${v_month} == '01' ]]
    then
        v_pyear=`expr ${v_year} - 1`
        v_pmonth=12
    else
        v_pyear=${v_year}
        v_pmonth=`expr ${v_month} - 1`

        if [[ ${v_pmonth} -lt 10 ]]
        then
            v_pmonth="0${v_pmonth}"
        fi
    fi

    echo "${v_pyear}${v_pmonth}"
}

#********************************************************************************
# Function Name : Func_Next_Month
# Description   : Print out the next month_id
# Parameter     : 1. Month_ID (format 'YYYYMM')
#********************************************************************************
Func_Next_Month()
{
    v_month_id="${1}"
    v_year=`echo "${v_month_id}" | cut -c1-4`
    v_month=`echo "${v_month_id}" | cut -c5-6`

    v_nyear=''
    v_nmonth=''

    if [[ ${v_month} == '12' ]]
    then
        v_nyear=`expr ${v_year} + 1`
        v_nmonth='01'
    else
        v_nyear=${v_year}
        v_nmonth=`expr ${v_month} + 1`

        if [[ ${v_nmonth} -lt 10 ]]
        then
            v_nmonth="0${v_nmonth}"
        fi
    fi

    echo "${v_nyear}${v_nmonth}"
}


#********************************************************************************
# Function Name : Func_Prev_Day
# Description   : Print out the previous day_id
# Parameter     : 1. Date_ID (format 'YYYYMMDD')
#********************************************************************************
Func_Prev_Day()
{
    v_date_id="${1}"
    v_year=`echo "${v_date_id}" | cut -c1-4`
    v_month=`echo "${v_date_id}" | cut -c5-6`
    v_day=`echo "${v_date_id}" | cut -c7-8`

    v_pyear=''
    v_pmonth=''
    v_pday=''

    if [[ "${v_day}" == '01' ]]
    then
        v_pmonth_id=`Func_Prev_Month "${v_year}${v_month}"`

        v_pyear=`echo "${v_pmonth_id}" | cut -c1-4`
        v_pmonth=`echo "${v_pmonth_id}" | cut -c5-6`
        v_pday=`Func_Last_Day "${v_pmonth_id}"`
    else
        v_pyear="${v_year}"
        v_pmonth="${v_month}"
        v_pday=`expr ${v_day} - 1`

        if [[ ${v_pday} -lt 10 ]]
        then
            v_pday="0${v_pday}"
        fi
    fi

    echo "${v_pyear}${v_pmonth}${v_pday}"
}


#********************************************************************************
# Function Name : Func_Next_Day
# Description   : Print out the next day_id
# Parameter     : 1. Date_ID (format 'YYYYMMDD')
#********************************************************************************
Func_Next_Day()
{
    v_date_id="${1}"
    v_year=`echo "${v_date_id}" | cut -c1-4`
    v_month=`echo "${v_date_id}" | cut -c5-6`
    v_day=`echo "${v_date_id}" | cut -c7-8`

    v_lday=`Func_Last_Day "${v_year}${v_month}"`

    v_nyear=''
    v_nmonth=''
    v_nday=''

    if [[ "${v_day}" == "${v_lday}" ]]
    then
        v_nmonth_id=`Func_Next_Month "${v_year}${v_month}"`
    
        v_nyear=`echo "${v_nmonth_id}" | cut -c1-4`
        v_nmonth=`echo "${v_nmonth_id}" | cut -c5-6`
        v_nday='01'
    else
        v_nyear="${v_year}"
        v_nmonth="${v_month}"
        v_nday=`expr ${v_day} + 1`
    
        if [[ ${v_nday} -lt 10 ]]
        then
            v_nday="0${v_nday}"
        fi
    fi

    echo "${v_nyear}${v_nmonth}${v_nday}"
}


#********************************************************************************
# Function Name : Func_Validate_MonthID
# Description   : Validate MonthID
# Parameter     : 1. Date 'YYYYMM'
#********************************************************************************
Func_Validate_MonthID()
{
    v_monthid="${1}"
    v_return_code=0
    v_error_message=''

    #OAT#if [[ "${#v_monthid}" -ne 6 ]]
    #OAT#then
    #OAT#    #input month_id value is invalid
    #OAT#    v_return_code=1
    #OAT#else
    #OAT#    v_year=`echo "${v_monthid}" | cut -c1-4`
    #OAT#    v_year1=`echo "${v_year}" | cut -c1-2`
    #OAT#    v_year2=`echo "${v_year}" | cut -c3-4`
    #OAT#
    #OAT#    v_month=`echo "${v_monthid}" | cut -c5-6`
    #OAT#
    #OAT#    if [[ "${v_year1}" != "20" ]]
    #OAT#    then
    #OAT#        #input year value is invalid
    #OAT#        v_return_code=2
    #OAT#    else
    #OAT#        v_check=`echo "${v_year2}" | grep [0,1][0-9]`
    #OAT#        if [[ "${v_check}" != "${v_year2}" ]]
    #OAT#        then
    #OAT#            #input year value is invalid
    #OAT#            v_return_code=3
    #OAT#        else
    #OAT#            v_check='-'
    #OAT#            case "${v_month}" in
    #OAT#                01|02|03|04|05|06|07|08|09|10|11|12) v_check="${v_month}" ;;
    #OAT#                                                  *) v_check='-' ;;
    #OAT#            esac
    #OAT#
    #OAT#            if [[ "${v_check}" != "${v_month}" ]]
    #OAT#            then
    #OAT#                #input month value is invalid
    #OAT#                v_return_code=3
    #OAT#            fi
    #OAT#        fi
    #OAT#    fi
    #OAT#fi
    test_date=$(date -d "${v_monthid}01")
    v_return_code=$?
    if [[ ${v_return_code} -gt 0 ]]
    then
        v_error_message="error(${v_return_code}) - Invalid Month ID, Input value:${v_monthid}"
        v_return_code=9
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}

#********************************************************************************
# Function Name : Func_Validate_DateID
# Description   : Validate DateID
# Parameter     : 1. Date 'YYYYMMDD'
#********************************************************************************
Func_Validate_DateID()
{
    v_date="${1}"
    v_return_code=0
    v_error_message=''

    #OAT#if [[ "${#v_date}" -ne 8 ]]
    #OAT#then
    #OAT#    #input date value is invalid
    #OAT#    v_return_code=1
    #OAT#else
    #OAT#    v_year=`echo "${v_date}" | cut -c1-4`
    #OAT#    v_year1=`echo "${v_year}" | cut -c1-2`
    #OAT#    v_year2=`echo "${v_year}" | cut -c3-4`
    #OAT#
    #OAT#    v_month=`echo "${v_date}" | cut -c5-6`
    #OAT#    v_day=`echo "${v_date}" | cut -c7-8`
    #OAT#
    #OAT#    if [[ "${v_year1}" != "20" ]]
    #OAT#    then
    #OAT#        #input year value is invalid
    #OAT#        v_return_code=2
    #OAT#    else
    #OAT#        v_check=`echo "${v_year2}" | grep [0-2][0-9]`
    #OAT#        if [[ "${v_check}" != "${v_year2}" ]]
    #OAT#        then
    #OAT#            #input year value is invalid
    #OAT#            v_return_code=3
    #OAT#        else
    #OAT#            v_lday=`Func_Last_Day "${v_year}${v_month}"`
    #OAT#            if [[ "${v_lday}" == "00" ]]
    #OAT#            then
    #OAT#                #input month value is invalid
    #OAT#                v_return_code=3
    #OAT#            else
    #OAT#                v_check=`echo "${v_day}" | grep [0-3][0-9]`
    #OAT#                if [[ "${v_check}" != "${v_day}" ]]
    #OAT#                then
    #OAT#                    #input day value is invalid
    #OAT#                    v_return_code=4
    #OAT#                else
    #OAT#                    if [[ ( ${v_day} -lt 1 ) || ( ${v_day} -gt ${v_lday} ) ]]
    #OAT#                    then
    #OAT#                        #input day value is invalid
    #OAT#                        v_return_code=5
    #OAT#                    fi
    #OAT#                fi
    #OAT#            fi
    #OAT#        fi
    #OAT#    fi
    #OAT#fi
    echo "test_date=$(date -d ${v_date})"
    test_date=$(date -d "${v_date}")
    v_return_code=$?

    if [[ ${v_return_code} -gt 0 ]]
    then
        v_error_message="error(${v_return_code}) - Invalid Date ID, Input value:${v_date}"
        v_return_code=9
    fi

    ERROR_MESSAGE="${v_error_message}"
    RETURN_CODE="${v_return_code}"
    return ${v_return_code}
}


#********************************************************************************
# Function Name : Func_Update_PDate_List
# Description   : Update date variable list
# Parameter     : DATE_ID (format 'YYYYMMDD')
#********************************************************************************
Func_Update_PDate_List()
{
    v_date_id="${1}"
    v_error_message=''
    v_return_code=0

    unset EXT_PREV_DATE_ID
    unset EXT_PREV_DATE_DAY
    unset EXT_PREV_DATE_MONTH
    unset EXT_PREV_DATE_YEAR
    unset EXT_PREV_DATE_DATE

    v_pdate_id="${v_date_id}"
    v_max_pdate=90
    v_cur_pdate=0

    while [[ ${v_cur_pdate} -le ${v_max_pdate} ]]
    do
        EXT_PREV_DATE_ID[${v_cur_pdate}]="${v_pdate_id}"
        EXT_PREV_DATE_YEAR[${v_cur_pdate}]=`echo "${EXT_PREV_DATE_ID[${v_cur_pdate}]}" | cut -c1-4`
        EXT_PREV_DATE_MONTH[${v_cur_pdate}]=`echo "${EXT_PREV_DATE_ID[${v_cur_pdate}]}" | cut -c5-6`
        EXT_PREV_DATE_DAY[${v_cur_pdate}]=`echo "${EXT_PREV_DATE_ID[${v_cur_pdate}]}" | cut -c7-8`
        EXT_PREV_DATE_DATE[${v_cur_pdate}]="${EXT_PREV_DATE_YEAR[${v_cur_pdate}]}-${EXT_PREV_DATE_MONTH[${v_cur_pdate}]}-${EXT_PREV_DATE_DAY[${v_cur_pdate}]}"

        v_pdate_id=`Func_Prev_Day ${v_pdate_id}`
        v_cur_pdate=`expr ${v_cur_pdate} + 1`
    done
}


#********************************************************************************
# Function Name : Func_Update_NDate_List
# Description   : Update date variable list
# Parameter     : DATE_ID (format 'YYYYMMDD')
#********************************************************************************
Func_Update_NDate_List()
{
    v_date_id="${1}"
    v_error_message=''
    v_return_code=0

    unset EXT_NEXT_DATE_ID
    unset EXT_NEXT_DATE_DAY
    unset EXT_NEXT_DATE_MONTH
    unset EXT_NEXT_DATE_YEAR
    unset EXT_NEXT_DATE_DATE

    v_ndate_id="${v_date_id}"
    v_max_ndate=90
    v_cur_ndate=0

    while [[ ${v_cur_ndate} -le ${v_max_ndate} ]]
    do
        EXT_NEXT_DATE_ID[${v_cur_ndate}]="${v_ndate_id}"
        EXT_NEXT_DATE_YEAR[${v_cur_ndate}]=`echo "${EXT_NEXT_DATE_ID[${v_cur_ndate}]}" | cut -c1-4`
        EXT_NEXT_DATE_MONTH[${v_cur_ndate}]=`echo "${EXT_NEXT_DATE_ID[${v_cur_ndate}]}" | cut -c5-6`
        EXT_NEXT_DATE_DAY[${v_cur_ndate}]=`echo "${EXT_NEXT_DATE_ID[${v_cur_ndate}]}" | cut -c7-8`
        EXT_NEXT_DATE_DATE[${v_cur_ndate}]="${EXT_NEXT_DATE_YEAR[${v_cur_ndate}]}-${EXT_NEXT_DATE_MONTH[${v_cur_ndate}]}-${EXT_NEXT_DATE_DAY[${v_cur_ndate}]}"
        
        v_ndate_id=`Func_Next_Day ${v_ndate_id}`
        v_cur_ndate=`expr ${v_cur_ndate} + 1`
    done
}


#********************************************************************************
# Function Name : Func_Update_PMonth_List
# Description   : Update date variable list
# Parameter     : MONTH_ID (format 'YYYYMM')
#********************************************************************************
Func_Update_PMonth_List()
{
    v_month_id=`echo ${1} | cut -c1-6`
    v_error_message=''
    v_return_code=0

    unset EXT_PREV_MONTH_ID
    unset EXT_PREV_MONTH_YEAR
    unset EXT_PREV_MONTH_MONTH
    unset EXT_PREV_MONTH_LDAY
    unset EXT_PREV_MONTH_LDATE
    
    v_pmonth_id="${v_month_id}"
    v_max_pmonth=12
    v_cur_pmonth=0

    while [[ ${v_cur_pmonth} -le ${v_max_pmonth} ]]
    do
        EXT_PREV_MONTH_ID[${v_cur_pmonth}]="${v_pmonth_id}"
        EXT_PREV_MONTH_YEAR[${v_cur_pmonth}]=`echo "${EXT_PREV_MONTH_ID[${v_cur_pmonth}]}" | cut -c1-4`
        EXT_PREV_MONTH_MONTH[${v_cur_pmonth}]=`echo "${EXT_PREV_MONTH_ID[${v_cur_pmonth}]}" | cut -c5-6`
        EXT_PREV_MONTH_LDAY[${v_cur_pmonth}]=`Func_Last_Day "${EXT_PREV_MONTH_YEAR[${v_cur_pmonth}]}${EXT_PREV_MONTH_MONTH[${v_cur_pmonth}]}"`
        EXT_PREV_MONTH_LDATE[${v_cur_pmonth}]="${EXT_PREV_MONTH_YEAR[${v_cur_pmonth}]}-${EXT_PREV_MONTH_MONTH[${v_cur_pmonth}]}-${EXT_PREV_MONTH_LDAY[${v_cur_pmonth}]}"
        EXT_PREV_MONTH_FDATE[${v_cur_pmonth}]="${EXT_PREV_MONTH_YEAR[${v_cur_pmonth}]}-${EXT_PREV_MONTH_MONTH[${v_cur_pmonth}]}-01"

        v_pmonth_id=`Func_Prev_Month ${v_pmonth_id}`
        v_cur_pmonth=`expr ${v_cur_pmonth} + 1`
    done
}


#********************************************************************************
# Function Name : Func_Update_NMonth_List
# Description   : Update date variable list
# Parameter     : MONTH_ID (format 'YYYYMM')
#********************************************************************************
Func_Update_NMonth_List()
{
    v_month_id=`echo ${1} | cut -c1-6`
    v_error_message=''
    v_return_code=0

    unset EXT_NEXT_MONTH_ID
    unset EXT_NEXT_MONTH_YEAR
    unset EXT_NEXT_MONTH_MONTH
    unset EXT_NEXT_MONTH_LDAY
    unset EXT_NEXT_MONTH_LDATE

    v_nmonth_id="${v_month_id}"
    v_max_nmonth=12
    v_cur_nmonth=0

    while [[ ${v_cur_nmonth} -le ${v_max_nmonth} ]]
    do
        EXT_NEXT_MONTH_ID[${v_cur_nmonth}]="${v_nmonth_id}"
        EXT_NEXT_MONTH_YEAR[${v_cur_nmonth}]=`echo "${EXT_NEXT_MONTH_ID[${v_cur_nmonth}]}" | cut -c1-4`
        EXT_NEXT_MONTH_MONTH[${v_cur_nmonth}]=`echo "${EXT_NEXT_MONTH_ID[${v_cur_nmonth}]}" | cut -c5-6`
        EXT_NEXT_MONTH_LDAY[${v_cur_nmonth}]=`Func_Last_Day "${EXT_NEXT_MONTH_YEAR[${v_cur_nmonth}]}${EXT_NEXT_MONTH_MONTH[${v_cur_nmonth}]}"`
        EXT_NEXT_MONTH_LDATE[${v_cur_nmonth}]="${EXT_NEXT_MONTH_YEAR[${v_cur_nmonth}]}-${EXT_NEXT_MONTH_MONTH[${v_cur_nmonth}]}-${EXT_NEXT_MONTH_LDAY[${v_cur_nmonth}]}"
        EXT_NEXT_MONTH_FDATE[${v_cur_nmonth}]="${EXT_NEXT_MONTH_YEAR[${v_cur_nmonth}]}-${EXT_NEXT_MONTH_MONTH[${v_cur_nmonth}]}-01"

        v_nmonth_id=`Func_Next_Month ${v_nmonth_id}`
        v_cur_nmonth=`expr ${v_cur_nmonth} + 1`
    done
}

######################################################################################
# MAIN CONTROL
######################################################################################
#
#    if [[ ${SUMMARY_TYPE} == 'DAILY_SUMMARY' ]]
#                then
#                    DATE_ID="${PERIOD_ID}"
#                    MONTH_ID=`echo "${PERIOD_ID}" | cut -c1-6`
#                elif [[ ${SUMMARY_TYPE} == 'MONTHLY_SUMMARY' ]]
#                then
#                    DATE_ID="${PERIOD_ID}01"
#                    MONTH_ID="${PERIOD_ID}"
#                else
#                    DATE_ID=$(date +'%Y%m%d')
#                    MONTH_ID=$(date +'%Y%m')
#                fi
#    

#$1=YYYYMMDD

if [ "$1" != "" ]; then
 EXT_DATE_ID=$1
 EXT_MONTH_ID=`echo ${EXT_DATE_ID}|cut -c1-6`
	
else
 EXT_DATE_ID=$(date +'%Y%m%d')
 EXT_MONTH_ID=$(date +'%Y%m')
fi

Func_Update_PMonth_List ${EXT_MONTH_ID}
Func_Update_NMonth_List ${EXT_MONTH_ID}
Func_Update_PDate_List ${EXT_DATE_ID}
Func_Update_NDate_List ${EXT_DATE_ID}

EXT_MONTH_YEAR="${EXT_PREV_MONTH_YEAR[0]}"
EXT_MONTH_MONTH="${EXT_PREV_MONTH_MONTH[0]}"
EXT_MONTH_LDAY="${EXT_PREV_MONTH_LDAY[0]}"
EXT_MONTH_LDATE="${EXT_PREV_MONTH_LDATE[0]}"
EXT_MONTH_FDATE="${EXT_PREV_MONTH_FDATE[0]}"

EXT_DATE_YEAR="${EXT_PREV_DATE_YEAR[0]}"
EXT_DATE_MONTH="${EXT_PREV_DATE_MONTH[0]}"
EXT_DATE_DAY="${EXT_PREV_DATE_DAY[0]}"
EXT_DATE_DATE="${EXT_PREV_DATE_DATE[0]}"

####  FOR TEST PARAMETER Start Current Date 
##------------------------------------------------
##echo "--- CURRENT ---" 
##echo ${EXT_DATE_YEAR}
##echo ${EXT_DATE_MONTH}
##echo ${EXT_DATE_DAY}
##echo ${EXT_DATE_DATE}         
##echo ""
##echo "--- PREV 5 Day ---"                   
##echo ${EXT_PREV_DATE_YEAR[5]} 
##echo ${EXT_PREV_DATE_MONTH[5]}
##echo ${EXT_PREV_DATE_DAY[5]}   
##echo ${EXT_PREV_DATE_DATE[5]}
##echo "--- NEXT 5 Day ---"
##echo ${EXT_NEXT_DATE_YEAR[5]} 
##echo ${EXT_NEXT_DATE_MONTH[5]}
##echo ${EXT_NEXT_DATE_DAY[5]}   
##echo ${EXT_NEXT_DATE_DATE[5]}
##echo ""
##echo "--- PREV 5 Month ---"
##echo ${EXT_PREV_MONTH_YEAR[5]}
##echo ${EXT_PREV_MONTH_MONTH[5]}
##echo ${EXT_PREV_MONTH_LDAY[5]}
##echo ${EXT_PREV_MONTH_LDATE[5]}
##echo ${EXT_PREV_MONTH_FDATE[5]}  
##echo "--- NEXT 5 Month ---"
##echo ${EXT_NEXT_MONTH_YEAR[5]}
##echo ${EXT_NEXT_MONTH_MONTH[5]}
##echo ${EXT_NEXT_MONTH_LDAY[5]}
##echo ${EXT_NEXT_MONTH_LDATE[5]}
##echo ${EXT_NEXT_MONTH_FDATE[5]}
##echo ""


#!/bin/ksh
##################################################################################################
# SCRIPT NAME      : Master_Export_Outbound.sh
# DESCRIPTION      :
# AUTHOR           : Panitan Patrayunyong
# CREATED DATE     : 19/06/2007
# USAGE            :
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
#
# UPDATED BY       : Nuttapol Triratanakulcharas
# UPDATED DATE     : 20/08/2007
# Add functions    : Get business from control framework.
# Add functions    : Check if processes from tier2 are done.
# Add functions    : Add -pn and -bd option for input arguments
# Change date format from 'YYYYMMDD' to 'YYYY-MM-DD'
#
# UPDATED BY       : Nuttapol Triratanakulcharas
# UPDATED DATE     : 15/10/2007
# Add functions    : Add -ck option for input arguments
#
# UPDATED BY       : Nuttapol Triratanakulcharas
# UPDATED DATE     : 18/12/2007
# Modify           : Modify for support new concept of SQL scripts
#
# UPDATED BY       : Soonthorn V.
# UPDATED DATE     : 16/05/2008
# Modify           : Add parameter -ur -pw.
#
# UPDATED BY       : Soonthorn V.
# UPDATED DATE     : 09/04/2009
# Modify           : Add variable -CYCLE_MNTH -CYCLE_YEAR
#
# UPDATED BY       : Naruebet H.
# UPDATED DATE     : 22/06/2009
# Modify           : Modify for support case have date(YYYYMMDD) on output file name
#                  : Add Function Split and Replicate File
# Example          : OutputFile: log_accsCDR_YYYYMMDD.txt => log_accsCDR_20090531.txt)
#
# UPDATED BY       : Wanchai K.
# UPDATED DATE     : 11/06/2010
# Modify           : Add register system file extract
#                  : Add execute an export file shell script
#
# UPDATED BY       : Naruebet H.
# UPDATED DATE     : 01/09/2010
# Modify           : fix bug function Func_Replicate_Exp_File
#
# UPDATED BY       : Suriyan H.
# UPDATED DATE     : 21/12/2010
# Modify           : fix bug function Func_wLogExport_Outbound
#
# UPDATED BY       : Soonthorn V.
# UPDATED DATE     : 15/02/2010
# Modify           : add function validate process.

# UPDATED BY       : Thanapol P.
# UPDATED DATE     : 24/07/2012
# Modify           : add control date filename selected by current_date or business_date for daily.
#
# 2013-06-13 : SoonthronV    - Add variable database for export scripts.
# 2015-02-11 : SumetS.       - Change "rm -rf" to "rm -f" and check input parameter isn't '/'
# 2015-03-11 : Paradee L.    - Change command tr '[:upper:]' to tr '[:lower:]' '[:upper:]' to support Linux
# 2016-08-02 : Sunisa N.     - Add step to check outbound registration and outbound expire before execute
# 2017-02-06 : Thanapol P.   - Modify script for complatible 2 platforms both solaris (Sunos) and linux readhat.
#                            - Disable TFCA_BUSSINESSDATE.
# 2017-03-21 : SumetS.       - Add transform type 15, generate outbound file and sending SMS (only DTAC user)
# 2017-10-02 : Watcharin Ko. - Add date, time and random number into temporary file name
# 2018-08-29 : Naruebej H.   - Add OPSVRDB variable.
# 2019-11-18 : Maytavee J.   - Add Transform_Type = 16 Export File gzip
#                            - Add Transform_Type = 17 Export File Split File and gzip
# 2020-06-24 : Watcharin Ko. - Add CMPVRDB variable
#                            - Add Functions Func_Split_WishHeader support Export outbound wish header all file
#                            - Add Transform_Type = 18 Export File Split File Wish Header All
# 2020-08-31 : Suebsakul A.  - Migration Script to new Big Data Plateform
#                            - Add step for debug script flow
# 2021-04-18 : Watcharin Ko. - Modify Function Get_Requir_Data
# 2021-10-13 : Watcharin Ko. - Add export VSQL_USER=${LOGNAME}
# 2022-01-05 : Watcharin Ko. - Modify Function get BUSINESS_DATE_W1 and BUSINESS_DATE_W2
# 2022-03-20 : Suebsakul Amp - Modify Change control tabel from Vertica to MySQL
# 2025-02-10 : Suebsakul Amp - Add new Function Func_Split_ByColumns for feature split data on columns
#                            - Add transform type's 20 fo type support split file outbound by columns
##################################################################################################

############ Get Varible Parameter ##########
. ~${LOGNAME}/EDW.cfg

echo "LOGNAME : [${LOGNAME}]"
echo "TDENV : [${TDENV}]"

##### Get Configuration file #####

. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

# Change control tabel to MySQL
# by Suebsakul.A
##### Get Configuration for vertica
#. ${ConfigPathVC}/VC_DB_CONFIG.conf

##### Get Configuration for MySQL
. ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf

## ======= Define Variables ======= ##
PROCESS_NAME=$1

PROGNAME=`basename $0`

export TOTAL_ROWS_INPUT=0
export TOTAL_ROWS_INSERT=0
export TOTAL_ROWS_UPDATE=0
export TOTAL_ROWS_DELETE=0
export TOTAL_ROWS_MERGE=0
export DEBUG_STEP=0
export VSQL_USER=${LOGNAME}
umask 002

echo "VSQL_USER : [${LOGNAME}]"
## ======= Define Functions ======= ##

Usage()
{
  echo "usage: Master_Export_Outbound.sh -pn <process_name> [-bd <business_date> -ck 0]"
  echo "option:"
  echo "   -pn : Process Name      REQUIRED"
  echo "   -bd : Business Date     FORMAT  : YYYYMMDD"
  echo "                           Default : Get from control framework"
  echo "   -ck : Check Load Status of Source PDM?     0             : No"
  echo "                                              Another value : Yes"
  echo "                                              Default       : Yes"
  echo "   -ur : Database User name (Optional)"
  echo "   -pw : Database Password  (Optional)"
  echo "   -bp : Bypass Validate Process (Y/N) (Optional)"
  echo "   -debug : Debug all step"
  echo "   -debug_t2 : Debug only step t2 verify query"
}

Replace_Param()
{
    xcat_file_name=${1:-/dev/null}
    if ! [ -f ${xcat_file_name} ]
    then
        echo "Not found file!!"
    else
        while read XLine
        do
            eval "echo \"${XLine}\""
        done<${xcat_file_name}
    fi
}

ChkParam()
{
  if [ $# -gt 0 ] ; then
    index=1
    while [ ${index} -le $# ]
    do
      eval "CMD=\${$index}"
      let index=index+1
      case ${CMD} in
        "-pn" ) eval "PROCESS_NAME=\${$index}"                   ; let index=index+1 ;;
        "-bd" ) eval "BUSINESS_DATE=\${$index}"                  ; let index=index+1 ;;
        "-ur" ) eval "SEUSER=\${$index}"                         ; let index=index+1 ;;
        "-pw" ) eval "SEPWD=\${$index}"                          ; let index=index+1 ;;
        "-ck" ) eval "C_FLAG=\${$index}"                         ; let index=index+1 ;;
        "-bp" ) eval "BYPASS_VAL=\${$index}"                     ; let index=index+1 ;;
        "-debug" ) export DEBUG_STEP=1                           ; let index=index+1 ;;
        "-debug_t2" ) export DEBUG_STEP=2                        ; let index=index+1 ;;

            * ) Usage                                            ; Func_ErrorExit 3001 ;;
      esac
    done

    if ! [ ${PROCESS_NAME} ]; then
      echo "ERR: Process name is missing."
      Func_ErrorExit 3002
    fi

    if ! [ ${C_FLAG} ]; then
      C_FLAG=1
    fi

  else
    Usage
    Func_ErrorExit 3001
  fi

}

#********************************************************************************
# Function Name        : Func_Display_Header
# Function Description : Display header of process and show input parameter.
# Parameter            : No
#********************************************************************************
Func_Display_Header()
{
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
    iecho "+                              M A I N                                    +" | tee -a ${LOGFILE}
    iecho "+                       Master_Export_Outbound.sh                         +" | tee -a ${LOGFILE}
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
    iecho "Parameter                                                                  " | tee -a ${LOGFILE}
    iecho "Process Name      : ${PROCESS_NAME}                                        " | tee -a ${LOGFILE}
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
    iecho "INF: Process Log File is (${LOGFILE})." | tee -a ${LOGFILE}
}

#********************************************************************************
# Function Name        : Func_Loading_Display_Summary
# Function Description : Loading display summary.
# Parameter            : No
#********************************************************************************
Func_Loading_Display_Summary()
{
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
    iecho "SUMMARY    "                                                                 | tee -a ${LOGFILE}
    iecho "Total Rows Export OutBound     : ${TOTAL_ROWS_INSERT}"                                 | tee -a ${LOGFILE}
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
}

#********************************************************************************
# Function Name        : Func_Check_PDM
# Function Description : Check if PDM is loaded or not.
# Parameter            : No
#********************************************************************************
Func_Check_PDM()
{
    FileTemp="${OutboundLogPath}/Outbound_PDM_${TABLE_NAME}_`date +%Y%m%d%H%M%S`.$$.$RANDOM.tmp"

    . ${MasterBteq} -tb ${TABLE_NAME} -db "${DB}" -md "mysql_command" -cm "EXEC ${CTLMCDB}.CTLFW_AllLoadedFor_Semantic('${Tmp_Var}',date'${BUSINESS_DATE}');" -ef "${FileTemp}" -lf "${TempDBLog}"
    sleep 1

    if [ $? -eq 0 ]
    then
      Result=`fgrep ${Tmp_Var} ${FileTemp} | awk '{print $1}'`

      if [ ${Result} ]
      then
        rm -f ${FileTemp}
      else
        iecho "ERR: Source file status is not loaded. (${Tmp_Var})                          " | tee -a ${LOGFILE}
        rm -f ${FileTemp}
        NoLoad=`expr ${NoLoad} + 1`
      fi
    else
      iecho "ERR: Checking load status of PDM failed.                                     " | tee -a ${LOGFILE}
      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
      rm -f ${FileTemp}
      Func_ErrorExit 3005
    fi
}

#********************************************************************************
# Function Name        : Func_Check_Outbound
# Function Description : Read dependency and execute check script.
# Parameter            : No
#********************************************************************************
Func_Check_Outbound()
{
    NoLoad=0
    FileTempA="${OutboundLogPath}/Outbound_Check_${TABLE_NAME}_`date +%Y%m%d%H%M%S`.$$.$RANDOM.tmp"

    cat ${ConfigPath}/Semantic_Configuration.cfg | grep "${TABLE_NAME}" |
    while read var1
    do
      ChkAll=`echo ${var1} |cut -f2 -d'|'`
      ChkSpec=`echo ${var1} |cut -f3 -d'|'`

      if [ ${ChkSpec} ]
      then
        Tmp_Var=${ChkSpec}
        Func_Check_PDM

      else

        # G-Able by Suebsakul.A 2020-08-31
        # Load variable for dynamic sql
        #  . ${ConfigPathVC}/VC_DB_CONFIG.conf

        ##### Get Configuration for MySQL
        . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf



        SQLcmd=${SQL_Func_Check_Outbound}

        . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "${SQLcmd}" -ef "${FileTempA}" -lf "${TempDBLog}"
        sleep 1

        cat ${FileTempA}|
        while read var1
        do
          Tmp_Var=${var1}
          Func_Check_PDM
        done
        rm -f ${FileTempA}
      fi
    done

    if [ ${NoLoad} -ne 0 ]
    then
      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
      Func_ErrorExit 3004
    fi
}

#********************************************************************************
# Function Name        : Func_ExportOutbound_Complete
# Function Description : Update semantic status is complete.
# Parameter            : No
#********************************************************************************
Func_ExportOutbound_Complete()
{
    iecho "INF: Register update process status done." | tee -a ${LOGFILE}

    # . ${MasterBteq} -md command -cm "exec ${CTLMCDB}.CTLFW_Transform_Complete('${PROCESS_NAME}',${PROCESS_ID},Session,'${TABLE_NAME}','${TXVDB}',${TOTAL_ROWS_INPUT},${TOTAL_ROWS_INSERT},${TOTAL_ROWS_UPDATE},${TOTAL_ROWS_DELETE},${TOTAL_ROWS_MERGE},date,time,1);" -lf "${LogTemp}"

    # G-Able by Suebsakul.A 2020-08-31
    # Load variable for dynamic sql
    #  . ${ConfigPathVC}/VC_DB_CONFIG.conf

    ##### Get Configuration for MySQL
    . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf

    # Comment and Skip Because don't use
    # 2022-04-04
    # SQLcmd=${SQL_EXEC_CTLFW_Transform_Complete}

    # Debug by G-Able
    Func_Debug_Step "SQLcmd" "${SQLcmd}"
    Func_Debug_Step "TOTAL_ROWS_INPUT" "${TOTAL_ROWS_INPUT}"
    Func_Debug_Step "TOTAL_ROWS_INSERT" "${TOTAL_ROWS_INSERT}"
    Func_Debug_Step "TOTAL_ROWS_UPDATE" "${TOTAL_ROWS_UPDATE}"
    Func_Debug_Step "TOTAL_ROWS_DELETE" "${TOTAL_ROWS_DELETE}"
    Func_Debug_Step "TOTAL_ROWS_MERGE" "${TOTAL_ROWS_DELETE}"
    # End

    # . ${MasterBteq} -md command -cm "${SQLcmd}" -lf "${LogTemp}"

    RETURN_CODE=$?

    Func_Debug_Step "RETURN_CODE" "${RETURN_CODE}"

    if [ ${RETURN_CODE} -ne 0 ]; then
      iecho "INF: Update process status done fail." | tee -a ${LOGFILE}
      Func_ErrorExit 2007
    fi

    return ${RETURN_CODE}
}

#********************************************************************************
# Function Name        : Func_ApproximateRecordSplit
# Function Description : Approximate number of record for split file by number split file.
# Parameter            : Toltal_record
#                      : number of split file
# Usage                : Func_ApproximateRecordSplit ${Toltal Record} ${number of split file}
# Return               : number of record per file(for split)
# Example 1            : Func_ApproximateRecordSplit 377563 4 -> 100000
# Example 1            : Func_ApproximateRecordSplit 477563 4 -> 120000
# Example 1            : Func_ApproximateRecordSplit 487563 4 -> 122000
#********************************************************************************
Func_ApproximateRecordSplit()
{
    NumbRecord=$1
    numbFile=$2
    totNumb=$(echo "${NumbRecord}" | od -c | awk "NR==1" | awk '{$1="";$NF="";print}' | awk '{print NF}')
    incFlg=0
    for numBbase in $(echo "${NumbRecord}" | od -c | awk "NR==1" | awk '{$1="";$NF="";print}' | awk '{for(i=length($0); i>0; i--) a=a""substr($0,i,1)} {print a}')
    do
        incNumB=$(expr ${numBbase} + ${incFlg})
        if [ ${incNumB} -gt 5 ]
        then
            numbRecord=$(echo "0${numbRecord}")
            incFlg=1
        else
            numbRecord=$(echo "${incNumB}${numbRecord}")
            incFlg=0
        fi
    done
    echo $(expr ${numbRecord} / ${numbFile})
}

#********************************************************************************
# Function Name        : CheckFormatRegex
# Function Description : Check format regular expression for create list file name follow its.
# Parameter            : format_file_name temp_file
# Usage                : CheckFormatRegex ${format_file_name} ${temp_file}
# Return               : -
# Example1             : countSpecifyChar "file_name_[1-2][0-9].txt" "/DEV/EDW/TMP/tmpfile.tmp"
#********************************************************************************
CheckFormatRegex()
{
    FmtFilename=$1
    TmpFileChckFmt=$2
    ARegex=$(echo "${FmtFilename}" | awk '{print substr($0,index($0,"[")+1,index($0,"]")-index($0,"[")-1)}')
    lngthregex=$(echo ${ARegex} | awk '{print length($0)}')
    Chr1Regex=$(echo ${ARegex} | awk '{print substr($0,1,1)}')
    Chr2Regex=$(echo ${ARegex} | awk '{print substr($0,2,1)}')
    Chr3Regex=$(echo ${ARegex} | awk '{print substr($0,3,1)}')
    ASCiiChr1Regex=$(Char2ASCii "${Chr1Regex}")
    ASCiiChr3Regex=$(Char2ASCii "${Chr3Regex}")
    frstPartName=$(echo "${FmtFilename}" | awk '{print substr($0,1,index($0,"[")-1)}')
    secondPartName=$(echo "${FmtFilename}" | awk '{print substr($0,index($0,"]")+1,length($0))}')
    ### check is format [0-9], [a-z] and [A-Z]
    if [ ${lngthregex} -eq 3 ] && [ ${Chr2Regex} == "-" ]
    then
        ### check first and third charater is 0 1 2 3 ... 9 and a - z or A - Z
        if [ $(chckIsCharRange ${ASCiiChr1Regex}) == "true" ] &&
           [ $(chckIsCharRange ${ASCiiChr3Regex}) == "true" ] &&
           [ ${ASCiiChr1Regex} -lt ${ASCiiChr3Regex} ]
        then
        createListName ${frstPartName} ${secondPartName} ${Chr1Regex} ${Chr3Regex} ${TmpFileChckFmt}
        else
        echo "Regular Expression in This File Name: ${FullFileName} Wrong!."
        echo "Please Check Regular Expression Format is [number-Number] or [char-char] only."
        echo "*Number is 0 1 2 ... 9 and char is a to z or A to Z"
        exit 1
        fi
    else
        echo ${ARegex} | od -c | awk '{$1=""; print;}' | sed 's/\\n//g' | awk "NR==1" | fmt -1 |
        while read line
        do
        if [ $(chckIsCharRange $(Char2ASCii ${line})) == "true" ]
        then
             # "File_name_YYYYMMDD_[0-9]_[abc].txt" | sed s/YYYY/2009/g | sed s/MM/07/g | sed s/DD/21/g => File_name_20090721_[0-9]_[abc].txt
            echo "${frstPartName}${line}${secondPartName}" | sed s/YYYY/${sed_year4}/g | sed s/MM/${sed_mnth}/g | sed s/YY/${sed_year2}/g | sed s/DD/${sed_day}/g >> ${TmpFileChckFmt}
        else
            echo "Please Check Regular Expression Format is [CharNumCharChar...] by range not over 16"
            echo "*Number is 0 1 2 ... 9 and char is a to z or A to Z"
            exit 2
        fi
        done
    fi
}

#********************************************************************************
# Function Name        : countSpecifyChar
# Function Description : count specify character.
# Parameter            : character list
#                      : countSpecifyChar ${ASCiiCode}
# Return               : true or false
# Example1             : countSpecifyChar 48 -> true
# Example2             : countSpecifyChar 50 -> true
# Example3             : countSpecifyChar 67 -> false
#********************************************************************************
countSpecifyChar()
{
    cntChar=0
    echo "$1" | od -c | fmt -1 |
    while read line
    do
        if [ $(Char2ASCii ${line}) -eq $(Char2ASCii ${2}) ]
    then
        cntChar=$(expr ${cntChar} + 1)
    fi
    done
    echo ${cntChar}    # Return count thougth character
}

#********************************************************************************
# Function Name        : chckIsNumb
# Function Description : check ASCii code of thougth character is number in ascii code Table.
# Parameter            : ASCii number
#                      : chckIsNumb ${ASCiiCode}
# Return               : true or false
# Example1             : chckIsNumb 48 -> true
# Example2             : chckIsNumb 50 -> true
# Example3             : chckIsNumb 67 -> false
#********************************************************************************
createListName()
{
    asciiA=$(Char2ASCii $3)
    asciiB=$(Char2ASCii $4)
    while [ $asciiA -le $asciiB ]
    do
     # "File_name_YYYYMMDD_[0-9]_[abc].txt" | sed s/YYYY/2009/g | sed s/MM/07/g | sed s/DD/21/g => File_name_20090721_[0-9]_[abc].txt
        echo "${1}$(ASCii2Char $asciiA)${2}" | sed s/YYYY/${sed_year4}/g | sed s/MM/${sed_mnth}/g | sed s/YY/${sed_year2}/g | sed s/DD/${sed_day}/g >> $5
    asciiA=$(expr $asciiA + 1)
    done
}

#********************************************************************************
# Function Name        : chckIsCharRange
# Function Description : check ASCii code of thougth character is character of numberic and character a - z in ascii code Table.
# Parameter            : ASCii code
#                      : chckIsNumb ${ASCiiCode}
# Return               : true or false
# Example1             : chckIsNumb 65 -> true
# Example2             : chckIsNumb 90 -> true
# Example3             : chckIsNumb 91 -> false    91 => "["
#********************************************************************************
chckIsCharRange()
{
    asciiCD=$1
    if ([ ${asciiCD} -ge 65 ] && [ ${asciiCD} -le 90 ]) ||
       ([ ${asciiCD} -ge 97 ] && [ ${asciiCD} -le 122 ]) ||
       ([ ${asciiCD} -ge 48 ] && [ ${asciiCD} -le 57 ])
    then
        echo true
    else
        echo false
    fi
}

#********************************************************************************
# Function Name        : Char2ASCii
# Function Description : convert character to ascii code .
# Parameter            : ASCii code
#                      : Char2ASCii character
# Return               : character
# Example1             : Char2ASCii 0 ->  48
# Example2             : Char2ASCii 2 ->  50
# Example3             : Char2ASCii 9 ->  67
#********************************************************************************
Char2ASCii()
{
#    return $(printf "%c" "${1}" | od -An -td1)
    echo $(printf "%c" "${1}" | od -An -td1)
}

#********************************************************************************
# Function Name        : ASCii2Char
# Function Description : convert ascii code to character.
# Parameter            : ASCii code
#                      : ASCii2Char ${ASCiiCode}
# Return               : character
# Example1             : ASCii2Char 48 -> 0
# Example2             : ASCii2Char 50 -> 2
# Example3             : ASCii2Char 67 -> 9
#********************************************************************************
ASCii2Char()
{
    echo $(echo "$1" | awk '{ printf("%c",$0); }')
#    return $(echo "$1" | awk '{ printf("%c",$0); }')
}

#********************************************************************************
# Function Name        : func_ListNameByRegEx
# Function Description : List all posiple name by regular expression.
# Parameter            : name containing regular Expression
# Usage                : func_ListNameByRegEx ${name containing regular Expression} ${output file}
# Return               : (text file)All Posible name
# Example1             : func_ListNameByRegEx "file_name_[abc].txt" -> file_name_a.txt
#                                                                      file_name_b.txt
#                                                                      file_name_c.txt
# Example2             : func_ListNameByRegEx "file_name_[a-b].txt" -> file_name_a.txt
#                                                                      file_name_b.txt
#                                                                      file_name_c.txt
# Example3             : func_ListNameByRegEx "file_name_[1-3].txt" -> file_name_1.txt
#                                                                      file_name_2.txt
#                                                                      file_name_3.txt
#********************************************************************************
func_ListNameByRegEx()
{
    Exp_file_name=$1
    tmpFileB=$2
    tmpFileA=${TempPath}/TMPOutboundFuncListNameByRegEx.`date +%Y%m%d%H%M%S`.$$.$RANDOM
    numStrtChar=$(countSpecifyChar "${Exp_file_name}" "[")
    numEndChar=$(countSpecifyChar "${Exp_file_name}" "[")

    if [ ${numStrtChar} -ne ${numEndChar} ]
    then
        echo "Please check Format File name(Regular Expression Wrong!)"
        echo "This Function support only Regular [int-int], [char-char] and [char1char2chari...]."
        exit 1
    else
        echo "${Exp_file_name}" > ${tmpFileB}
        i=1
        while [ $i -le ${numStrtChar} ]
        do
            while read line
            do
            CheckFormatRegex "${line}" "${tmpFileA}"
            done < ${tmpFileB}
            cat ${tmpFileA} > ${tmpFileB}
            rm -f ${tmpFileA}
            i=$(expr $i + 1)
        done
    fi
    rm -f ${tmpFileA}
}

#********************************************************************************
# Function Name        : Get_Requir_FTP_Value
# Function Description : get require value for Transfer File
# Parameter            : No
#********************************************************************************
Get_Requir_Data()
{
    # get following value
    #    -- Host Name for search IP, user, pass from configfile
    #    -- Target Path FTP



    # SCRIPTS=`echo "
    # SELECT
    #     TRIM(COALESCE(A.CTL_ID,'')) || ',' ||
    #     TRIM(COALESCE(A.FILE_ID,'')) || ',' ||
    #     TRIM(COALESCE(B.Pathname,'')) || TRIM(COALESCE(A.QUEUENAME,'')) || ',' ||
    #     TRIM(COALESCE(A.DATA_FILENAME,'')) || TRIM(COALESCE(A.DATAFILESUFFIX,'')) || ',' ||
    #     TRIM(COALESCE(A.SPLITROWS,'N/A')) || ',' ||
    #     TRIM(COALESCE(A.EXPORT_HOSTNAME,'')) || ',' ||
    #     TRIM(COALESCE(A.EXPORT_PATHNAME,'')) || ',' ||
	# 	TRIM(COALESCE(A.HEADER_FLAG,'N')) || ',' ||
    #     TRIM(CAST(BDTE.BUSINESSDATE AS FORMAT 'YYYY-MM-DD'))(TITLE '')
    #     FROM ${CTLVWDB}.CTLFW_System_File A
    # JOIN ${CTLVWDB}.CTLFW_System B
    #   ON A.CTL_ID = B.CTL_ID
    #     JOIN ${CTLVWDB}.CTLFW_BUSINESSDATE BDTE
    #   ON A.BUSINESSDATEKEY = BDTE.BUSINESSDATEKEY
    # WHERE A.CTL_ID = '${CTL_ID}'
    #   AND A.FILE_ID = ${FILE_ID};"`

    # G-Able by Suebsakul.A 2020-08-30
    # Load variable for dynamic sql
    #  . ${ConfigPathVC}/VC_DB_CONFIG.conf

    ##### Get Configuration for MySQL
    . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf


    SCRIPTS=${SQL_Get_Requir_Data}

    FileTempA="${OutboundLogPath}/Outbound_Split_File_${PROCESS_NAME}.tmp"
    . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "${SCRIPTS}" -ef "${FileTempA}" -lf "${LogTemp}"

    if [ $? -ne 0 ]
    then
        iecho "INF: See Log File (${LogTemp})" | tee -a ${LOGFILE}
        Func_ErrorExit 3013
    fi

    ConTrols_ID=`awk -F',' '{print $1}' ${FileTempA}`
    Files_ID=`awk -F',' '{print $2}' ${FileTempA}`
    #if ctl_id = 200 export to Pathname or ctl_id <> 200 export to Pathname & Queuename
    if [ ${ConTrols_ID} -eq 200 ]
    then
    OutFilePath=`awk -F',' '{print $10}' ${FileTempA}`
    else
    OutFilePath=`awk -F',' '{print $3}' ${FileTempA}`
    fi
    OutFileName=`awk -F',' '{print $4}' ${FileTempA}`
    SPLITROWS=`awk -F',' '{print $5}' ${FileTempA}`
    HostName=`awk -F',' '{print $6}' ${FileTempA}`
    TrgtPath=`awk -F',' '{print $7}' ${FileTempA}`
    HEADER_FLAG=`awk -F',' '{print $8}' ${FileTempA}`
    BUSINESSDATE=`awk -F',' '{print $9}' ${FileTempA}`

    ArraySplitByColumns=`awk -F',' '{print $11}' ${FileTempA}`
    CTLFileName=`awk -F',' '{print $12}' ${FileTempA}`


    BUSINESSDATE=${BUSINESS_DATE:-${BUSINESSDATE}}

    if [ ! ${ConTrols_ID} ] || [ ! ${Files_ID} ]
    then
        iecho "WRN: please check the registration of file, becuase can not find any details of it in registation table"
        exit 1
    fi
}

#********************************************************************************
# Function Name        : Func_Set_BusinessDate_Month
# Function Description : Set business date for month.
# Parameter            : No
#********************************************************************************
Func_Set_BusinessDate_Month()
{
#   FileTempA="${OutboundLogPath}/Outbound_Check_${TABLE_NAME}.tmp"
    FileTempA="${OutboundLogPath}/Outbound_Check_${TABLE_NAME}_`date +%Y%m%d%H%M%S`.$$.$RANDOM.tmp"

    #. ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "SELECT (GREG_MTH_ID - 1)AS '', ((GREG_MTH_ID - 1) MOD 100)AS '',(GREG_MTH_ID - 2)AS '', ((GREG_MTH_ID - 2) MOD 100)AS '' FROM ${TGTVWDB}.GEOG_CLDR WHERE GREG_DT_DT = DATE'${BUSINESS_DATE}' + 1;" -ef "${FileTempA}" -lf "${LogTemp}"

    # G-Able by Suebsakul.A 2020-09-01
    # Load variable for dynamic sql
    #  . ${ConfigPathVC}/VC_DB_CONFIG.conf

    ##### Get Configuration for MySQL
    . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf



    SQLcmd=${SQL_GET_Monthly}


    . ${MasterBteq} -db "${DB}" -md "command" -cm "${SQLcmd}" -ef "${FileTempA}" -lf "${LogTemp}"

    G_MNTH=`cat ${FileTempA} | awk '{print $1}'`
    mnth=`cat ${FileTempA} | awk '{print $2}'`
    PREV_G_MNTH=`cat ${FileTempA} | awk '{print $3}'`
    prev_mnth=`cat ${FileTempA} | awk '{print $4}'`
    rm -f ${FileTempA}

    if [ ${mnth} -eq 0 ]
    then
        G_MNTH=`expr ${G_MNTH} - 88`
        PREV_G_MNTH=`expr ${PREV_G_MNTH} - 88`
    fi

    if [ ${prev_mnth} -eq 0 ]
    then
        PREV_G_MNTH=`expr ${PREV_G_MNTH} - 88`
    fi
    #  . ${ConfigPathVC}/VC_DB_CONFIG.conf

    ##### Get Configuration for MySQL
    . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf


    SQLcmd=${SQL_GET_Maxdate}

    . ${MasterBteq} -db "${DB}" -md "command" -cm "${SQLcmd}" -ef "${FileTempA}" -lf "${LogTemp}"

    # . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "SELECT MAX(GREG_DT_DT)(FORMAT 'YYYY-MM-DD')(TITLE '') FROM ${TGTVWDB}.GEOG_CLDR WHERE GREG_MTH_ID = ${G_MNTH};" -ef "${FileTempA}" -lf "${LogTemp}"
    BUSINESS_DATE=`cat ${FileTempA} | awk '{print $1}'`
    rm -f ${FileTempA}

    #  . ${ConfigPathVC}/VC_DB_CONFIG.conf

    ##### Get Configuration for MySQL
    . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf

    SQLcmd=${SQL_GET_PREV_Maxdate}

    . ${MasterBteq} -db "${DB}" -md "command" -cm "${SQLcmd}" -ef "${FileTempA}" -lf "${LogTemp}"

    # . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "SELECT MAX(GREG_DT_DT)(FORMAT 'YYYY-MM-DD')(TITLE '') FROM ${TGTVWDB}.GEOG_CLDR WHERE GREG_MTH_ID = ${PREV_G_MNTH};" -ef "${FileTempA}" -lf "${LogTemp}"
    PREV_BUSINESSDATE=`cat ${FileTempA} | awk '{print $1}'`
    rm -f ${FileTempA}

    Byear=`echo ${BUSINESS_DATE} | cut -c1-4`
    Bmnth=`echo ${BUSINESS_DATE} | cut -c6-7`

    ### Find End Date Of Month
    START_OF_MONTH=01
    # END_OF_MONTH=`cal ${Bmnth} ${Byear} | grep . | fmt -1 | tail -1`

    ### EDIT Find End Date Of Month BY G_ABLE TEAM
    END_OF_MONTH=`cal "${Bmnth}" "${Byear}"  | fmt -1 | tr -d ' ' | grep ^[1-9] | tail -1`

    END_OF_MONTH=${Byear}-${Bmnth}-${END_OF_MONTH}
    START_OF_MONTH=${Byear}-${Bmnth}-${START_OF_MONTH}
}

#********************************************************************************
# Function Name        : Func_Set_BusinessDate_Week
# Function Description : Set business date for week.
# Parameter            : No
#********************************************************************************
Func_Set_BusinessDate_Week()
{
#   FileTempA="${LogFilePath}/Outbound_Check_${TABLE_NAME}.tmp"
    FileTempA="${LogFilePath}/Outbound_Check_${TABLE_NAME}_`date +%Y%m%d%H%M%S`.$$.$RANDOM.tmp"

    # G-Able by Chompoonut.C 2020-09-01
    # Load variable for dynamic sql
    #  . ${ConfigPathVC}/VC_DB_CONFIG.conf

    ##### Get Configuration for MySQL
    . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf


    SQLcmd=${SQL_GET_Weekly}

  . ${MasterBteq} -db "${DB}" -md "command" -cm "${SQLcmd}" -ef "${FileTempA}" -lf "${LogTemp}"

    # . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "SELECT (GREG_WK_ID - 1)AS '', ((GREG_WK_ID - 1) MOD 100)AS '' FROM ${TGTVWDB}.GEOG_CLDR WHERE GREG_DT_DT = DATE'${BUSINESS_DATE}' + 1;" -ef "${FileTempA}" -lf "${LogTemp}"

    G_WEEK=`cat ${FileTempA} | awk '{print $1}'`
    week=`cat ${FileTempA} | awk '{print $2}'`
    rm -f ${FileTempA}

    if [ ${week} -eq 0 ]
    then
        G_WEEK=`expr ${G_WEEK} - 47`
    fi
    #. ${ConfigPathVC}/VC_DB_CONFIG.conf
    #SQLcmd_W1=${SQL_GET_BUSINESS_DATE_W1}
    #SQLcmd_W2=${SQL_GET_BUSINESS_DATE_W2}

    SQLcmd_W1="SELECT NVL(CAST(TO_CHAR(GREG_DT_DT,'YYYY-MM-DD') AS VARCHAR(10)),'') FROM ${DB_AGG}.GEOG_CLDR WHERE DAY_OF_WK_NUM = 1 AND GREG_WK_ID = ${G_WEEK};"
    . ${MasterBteq} -db "${DB}" -md "command" -cm "${SQLcmd_W1}" -ef "${FileTempA}" -lf "${LogTemp}"
    BUSINESS_DATE_W1=`cat ${FileTempA} | awk '{print $1}'`
    rm -f ${FileTempA}
    SQLcmd_W2="SELECT NVL(CAST(TO_CHAR(GREG_DT_DT,'YYYY-MM-DD') AS VARCHAR(10)),'') FROM ${DB_AGG}.GEOG_CLDR WHERE DAY_OF_WK_NUM = 7 AND GREG_WK_ID = ${G_WEEK};"
    . ${MasterBteq} -db "${DB}" -md "command" -cm "${SQLcmd_W2}" -ef "${FileTempA}" -lf "${LogTemp}"
    BUSINESS_DATE_W2=`cat ${FileTempA} | awk '{print $1}'`
    rm -f ${FileTempA}

    if ! [ ${BUSINESS_DATE_W2} ]
    then
        G_WEEK=`expr ${G_WEEK} - 1`
        SQLcmd_W1="SELECT NVL(CAST(TO_CHAR(GREG_DT_DT,'YYYY-MM-DD') AS VARCHAR(10)),'') FROM ${DB_AGG}.GEOG_CLDR WHERE DAY_OF_WK_NUM = 1 AND GREG_WK_ID = ${G_WEEK};"
        . ${MasterBteq} -db "${DB}" -md "command" -cm "${SQLcmd_W1}" -ef "${FileTempA}" -lf "${LogTemp}"
        BUSINESS_DATE_W1=`cat ${FileTempA} | awk '{print $1}'`
        rm -f ${FileTempA}
        SQLcmd_W2="SELECT NVL(CAST(TO_CHAR(GREG_DT_DT,'YYYY-MM-DD') AS VARCHAR(10)),'') FROM ${DB_AGG}.GEOG_CLDR WHERE DAY_OF_WK_NUM = 7 AND GREG_WK_ID = ${G_WEEK};"
        . ${MasterBteq} -db "${DB}" -md "command" -cm "${SQLcmd_W2}" -ef "${FileTempA}" -lf "${LogTemp}"
        BUSINESS_DATE_W2=`cat ${FileTempA} | awk '{print $1}'`
        rm -f ${FileTempA}
    fi

    if ! [ ${BUSINESS_DATE_W1} ]
    then
        G_WEEK=`expr ${G_WEEK} - 48`
        SQLcmd_W1="SELECT NVL(CAST(TO_CHAR(GREG_DT_DT,'YYYY-MM-DD') AS VARCHAR(10)),'') FROM ${DB_AGG}.GEOG_CLDR WHERE DAY_OF_WK_NUM = 1 AND GREG_WK_ID = ${G_WEEK};"
        . ${MasterBteq} -db "${DB}" -md "command" -cm "${SQLcmd_W1}" -ef "${FileTempA}" -lf "${LogTemp}"
        BUSINESS_DATE_W1=`cat ${FileTempA} | awk '{print $1}'`
        rm -f ${FileTempA}
    fi

    BUSINESS_DATE=${BUSINESS_DATE_W2}
}

#********************************************************************************
# Function Name        : Func_Set_Cycle
# Function Description : Set Cycle number follow business date.
# Parameter            : No
#********************************************************************************
Func_Set_Cycle()
{
    CYCLE_MNTH=`echo ${BUSINESS_DATE} | cut -c6-7`
    CYCLE_YEAR=`echo ${BUSINESS_DATE} | cut -c1-4`
    case `echo ${BUSINESS_DATE} | cut -c9-10` in
        "01" | "02" | "03" | "04" ) CYCLE_NO=1 ;;
        "05" | "06" | "07" | "08" ) CYCLE_NO=2 ;;
        "09" | "10" | "11" | "12" ) CYCLE_NO=3 ;;
        "13" | "14" | "15" | "16" ) CYCLE_NO=4 ;;
        "17" | "18" | "19" | "20" ) CYCLE_NO=5 ;;
        "21" | "22" | "23" | "24" ) CYCLE_NO=6 ;;
        "25" | "26" | "27" | "28" ) CYCLE_NO=7 ;;
        * ) CYCLE_NO=0 ;;
    esac
}

#********************************************************************************
# Function Name       : Func_Load_Outbound
# Function Description: Load Data To Semantic Layer Table
# Parameter           : No
#********************************************************************************
Func_Load_Outbound()
{
    iecho "INF: Start Loading Outbound (${TABLE_NAME})." | tee -a ${LOGFILE}
    iecho "INF: See Log File (${OutboundLogPath}/Export_${TABLE_NAME}.log)" | tee -a ${LOGFILE}


    FileTemp=${TempPath}/OutboundFilename.`date +%Y%m%d%H%M%S`.$$.$RANDOM

    # . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "SELECT FILE_ID AS '',BUSINESSDATEKEY AS '' FROM ${CTLVWDB}.CTLFW_FILE_PROCESS WHERE PROCESS_NAME ='${PROCESS_NAME}';"  -ef "${FileTemp}" -lf "${OutboundLogPath}/Export_${TABLE_NAME}.log"

    # G-Able by Suebsakul.A 2020-08-30
    # Load variable for dynamic sql
    #  . ${ConfigPathVC}/VC_DB_CONFIG.conf

    ##### Get Configuration for MySQL
    . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf


    SQLcmd=${SQL_Get_FILE_ID_and_BUSINESSDATEKEY}

    . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "${SQLcmd}"  -ef "${FileTemp}" -lf "${OutboundLogPath}/Export_${TABLE_NAME}.log"

    FILE_ID=`awk '{print $1}'  ${FileTemp} `
    BUSINESSDATEKEY=`awk '{print $2}'  ${FileTemp}`

    iecho  "INF: CTL_ID = ${CTL_ID} FILE_ID = ${FILE_ID} BUSINESDATEKEY = ${BUSINESSDATEKEY}"  | tee -a ${LOGFILE}

    Get_Requir_Data

    out_file_bracket=`echo ${OutFileName} | grep "{" | cut -d"{" -f2 | cut -d"}" -f1`
    if [ "z${out_file_bracket}" = "z" ]
    then
            OUTBOUND_DATE=${BUSINESS_DATE}
            #OutFileName=${OutFileName}
    else
        replace_bracket=`echo "{${out_file_bracket}}"`
        out_file_bracket=`echo "${out_file_bracket}" | nawk '{print tolower($0)}'`

        if [ `echo "${out_file_bracket}" | nawk '{print substr($0,0,1)}'` == "c" ]
        then
                chk_bracket=`echo ${out_file_bracket} | cut -d"c" -f2`
                curr_date=`date +%Y-%m-%d`

            if [ "${chk_bracket}" == "0" ] || [ "${chk_bracket}" == "" ]
            then
                OUTBOUND_DATE=${curr_date}
            else
                chk_bracket_operator=`echo ${chk_bracket} | sed 's/+//g'`
                OUTBOUND_DATE=`Func_ShiftDate ${curr_date} "${chk_bracket_operator}"`
            fi



        elif [ `echo "${out_file_bracket}" | nawk '{print substr($0,0,1)}'` == "b" ]
        then
                chk_bracket=`echo ${out_file_bracket} | cut -d"b" -f2`

                if [ "${chk_bracket}" == "0" ] || [ "${chk_bracket}" == "" ]
                then
                    OUTBOUND_DATE=${BUSINESS_DATE}
                else
                    chk_bracket_operator=`echo ${chk_bracket} | sed 's/+//g'`
                    OUTBOUND_DATE=`Func_ShiftDate ${BUSINESS_DATE} "${chk_bracket_operator}"`
                fi

        elif [ `echo "${out_file_bracket}" | nawk '{print substr($0,0,1)}'` == "m" ]
        then
            chk_bracket=`echo ${out_file_bracket} | cut -d"m" -f2`

            if [ "${chk_bracket}" == "0" ] || [ "${chk_bracket}" == "" ]
            then
                OUTBOUND_DATE=${START_OF_MONTH}
            else
                chk_bracket_operator=`echo ${chk_bracket} | sed 's/+//g'`
                OUTBOUND_DATE=`Func_ShiftDate ${START_OF_MONTH} "${chk_bracket_operator}"`
            fi


        else
            iecho  "ERR: Pattern Bracket in output file name Incorrect. please check control framework."  | tee -a ${LOGFILE}
            exit 1
        fi

        OutFileName=`echo ${OutFileName} | sed 's/'"${replace_bracket}"'//g'`
    fi

    sed_year4=`echo ${OUTBOUND_DATE} | awk -F'-' '{print $1}'`
    sed_year2=`echo ${sed_year4} | cut -c3-4`
    sed_mnth=`echo ${OUTBOUND_DATE} | awk -F'-' '{print $2}'`
    sed_yearmnth=${sed_year4}${sed_mnth}
    sed_mnthyear=${sed_mnth}${sed_year4}
    sed_day=`echo ${OUTBOUND_DATE} | awk -F'-' '{print $3}'`
    full_date=`echo ${sed_year4}${sed_mnth}${sed_day}`
    full_cdate=`echo ${sed_day}${sed_mnth}${sed_year4}`

    FullFileName=$(echo "${OutFilePath}${OutFileName}")
    FullFileName=$(echo "${FullFileName}" |sed -e 's/yyyymmdd/'${full_date}'/g' -e 's/YYYYMMDD/'${full_date}'/g')
    FullFileName=$(echo "${FullFileName}" |sed -e 's/ddmmyyyy/'${full_cdate}'/g' -e 's/DDMMYYYY/'${full_cdate}'/g')
    FullFileName=$(echo "${FullFileName}" |sed -e 's/yyyymm/'${sed_yearmnth}'/g' -e 's/YYYYMM/'${sed_yearmnth}'/g') #sed yearmonth
    FullFileName=$(echo "${FullFileName}" |sed -e 's/mmyyyy/'${sed_mnthyear}'/g' -e 's/MMYYYY/'${sed_mnthyear}'/g')
    FullFileName=$(echo "${FullFileName}" |sed -e 's/yyyy/'${sed_year4}'/g' -e 's/YYYY/'${sed_year4}'/g')
    FullFileName=$(echo "${FullFileName}" |sed -e 's/yy/'${sed_year2}'/g' -e 's/YY/'${sed_year2}'/g')
    #FullFileName=$(echo "${FullFileName}" |sed -e 's/mm/'${sed_mnth}'/g' -e 's/MM/'${sed_mnth}'/g')
    #FullFileName=$(echo "${FullFileName}" |sed -e 's/dd/'${sed_day}'/g' -e 's/DD/'${sed_day}'/g')
    FullFileName=$(echo "${FullFileName}" |sed  's/CYCLENO/'${CYCLE_NO}'/g' ) #sed  cycle
    FileName=$(basename "${FullFileName}" )
    PathName=$(dirname "${FullFileName}" )"/"
   if [ "${FullFileName}" == "" ]; then
     iecho  "ERR: Can not get output file name. please check control framework."  | tee -a ${LOGFILE}
     exit 1
   fi
   #echo ${PathName}
   ###### Check Path Already Exists #######
   if ! test -d ${PathName} ; then
     iecho "INF: Making directory: ${PathName}" | tee -a ${LOGFILE}
     mkdir -p ${PathName}
   fi


    TMPOutboundFuncSplit=${TempPath}/TMPOutboundFuncSplit.`date +%Y%m%d%H%M%S`.$$.$RANDOM
    if [ $(countSpecifyChar "${FileName}" "[") -gt 0 ]
    then
        func_ListNameByRegEx "${FileName}" "${TMPOutboundFuncSplit}"
    FullFileName="${PathName}$(head -1 ${TMPOutboundFuncSplit}).tmp"
    fi

    rm -f ${FileTemp}

    iecho  "FullFileName = ${FullFileName}"  | tee -a ${LOGFILE}

    #echo "${OutboundPath}/Export_${TABLE_NAME}.sh"
    if [ -f "${OutboundPath}/Export_${TABLE_NAME}.sh" ];
    then
        iecho  "Found file      : ${OutboundPath}/Export_${TABLE_NAME}.sh"
        iecho  "Execute command : ${OutboundPath}/Export_${TABLE_NAME}.sh \"${PROCESS_NAME}\" \"${DB}\" \"${TABLE_NAME}\" \"${FullFileName}\" \"${OutboundLogPath}/Export_${TABLE_NAME}.log\" \"${BUSINESSDATE}\""
        . ${OutboundPath}/Export_${TABLE_NAME}.sh "${PROCESS_NAME}" "${DB}" "${TABLE_NAME}" "${FullFileName}" "${OutboundLogPath}/Export_${TABLE_NAME}.log" "${BUSINESSDATE}"
    elif ! [ ${SEUSER} ] && ! [ ${SEPWD} ]; then
        iecho  "Found file      : ${OutboundPath}/Export_${TABLE_NAME}.sql"
        iecho  "Execute command : ${MasterFxp} -tb ${TABLE_NAME} -db ${DB} -md runfile -rf  \"${OutboundPath}/Export_${TABLE_NAME}.sql\" -ef ${FullFileName} -lf ${OutboundLogPath}/Export_${TABLE_NAME}.log"
        . ${MasterFxp} -tb ${TABLE_NAME} -db ${DB} -md runfile -rf  "${OutboundPath}/Export_${TABLE_NAME}.sql" -ef ${FullFileName} -lf ${OutboundLogPath}/Export_${TABLE_NAME}.log
    else
        iecho  "Found file      : ${OutboundPath}/Export_${TABLE_NAME}.sql"
        iecho  "Execute command : ${MasterFxp} -tb ${TABLE_NAME} -db ${DB} -md runfile -rf \"${OutboundPath}/Export_${TABLE_NAME}.sql\" -ef ${FullFileName} -lf ${OutboundLogPath}/Export_${TABLE_NAME}.log -ur ${SEUSER} -pw ${SEPWD}"
        . ${MasterFxp} -tb ${TABLE_NAME} -db ${DB} -md runfile -rf "${OutboundPath}/Export_${TABLE_NAME}.sql" -ef ${FullFileName} -lf ${OutboundLogPath}/Export_${TABLE_NAME}.log -ur ${SEUSER} -pw ${SEPWD}
    fi

    RETURN_CODE=$?

    #G-Able Debug
    Func_Debug_Step "RETURN_CODE" "${RETURN_CODE}"
    Func_Debug_Step "FullFileName" "${FullFileName}"

    # Use only forok on Development
    # By G-Able
    if [ -z "${FullFileName}" ];
    then
        FullFileName=${TMPOutboundFuncSplit}

        # delte file in case file have size more than 0 byte
        if [ -f "${FullFileName}" ];
        then
            rm -rf ${FullFileName}
        fi
        touch ${FullFileName}
    fi
    #End G-Able Debug

    # Comment 2020-11-13 by G-Able support case FullFilename more than 1 file
    #ACTIVITY_COUNT=`wc -l ${FullFileName} | awk '{print$1}'`

    ACTIVITY_COUNT=`wc -l ${FullFileName} | tail -1 | awk '{print$1}'`

    if [ ${HEADER_FLAG} = 'Y' ]
    then
        # G-Able comment move to previous
        # ACTIVITY_COUNT=`wc -l ${FullFileName} |awk '{print$1}'`

        # Add by G-Able 2020-09-03
        RECORD_COUNT=`expr $ACTIVITY_COUNT - 1`
        if [ ${RECORD_COUNT} -lt 0 ]
	    then
	        RECORD_COUNT=0
	    fi

        TOTAL_ROWS_INSERT=${RECORD_COUNT}
    else
        TOTAL_ROWS_INSERT=${ACTIVITY_COUNT}
    fi

    #G-Able Debug
    Func_Debug_Step "TOTAL_ROWS_INSERT" "${TOTAL_ROWS_INSERT}"
    Func_Debug_Step "RECORD_COUNT" "${RECORD_COUNT}"
    #End G-Able Debug

    if [ ${RETURN_CODE} -eq 0 ]
    then
#      iecho "INF: OutputFile (${FullFileName})"  | tee -a ${LOGFILEOutbound}
      iecho "INF: Loading Outbound (${TABLE_NAME}) Successful.                            " | tee -a ${LOGFILE}
      iecho "INF: See Log File (${OutboundLogPath}/Export_${TABLE_NAME}.log)" | tee -a ${LOGFILE}
#      EXPORT_FILE_COUNT=$(wc -l ${FullFileName}|awk '{print $1}')
#      CMD="EXEC ${CTLMCDB}.CTLFW_REGISTER_EXTRACT('${CTL_ID}',${FILE_ID},'${FileName}','',DATE'${BUSINESS_DATE}',DATE'$(date +%Y-%m-%d)',$(date +%M%H%S),$(date +%H%M%S),${TOTAL_ROWS_INSERT},${EXPORT_FILE_COUNT});"
#       . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "${CMD}"  -ef "${FileTemp}" -lf "${OutboundLogPath}/Export_${TABLE_NAME}.log"

    # DELETE CTLFW_SYSTEM_FILE_EXTRACT
    # Add new log fiel to Table
    #  . ${ConfigPathVC}/VC_DB_CONFIG.conf

    ##### Get Configuration for MySQL
    . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf

  . ${MasterBteq} -md "mysql_command" -cm "${SQL_DELETE_CTLFW_SYSTEM_FILE_EXTRACT}" -lf "${OutboundLogPath}/Export_${TABLE_NAME}.log"

       CMDFILE="${OutboundLogPath}/${PROCESS_NAME}_Register_Export_File.temp"

    #G-Able Debug
    Func_Debug_Step "CMDFILE" "${CMDFILE}"
    #End G-Able Debug

       rm -f ${CMDFILE}
       fileseq=1
       iecho "INF: OutputFile :" | tee -a ${LOGFILE}
#echo ${FullFileName}
       for FName in ${FullFileName}
       do
           iecho "       ${fileseq}. ${FName}" | tee -a ${LOGFILE}
           #FileName=$(basename ${FName})
	       FileName=${FName}
#echo ${FileName}
           EXPORT_FILE_COUNT=$(wc -l ${FName} | nawk '{print $1}')

           #comment by G-Able 2020-12-07
           #echo "EXEC ${CTLMCDB}.CTLFW_REGISTER_EXTRACT('${CTL_ID}',${FILE_ID},'${FileName}','',DATE'${BUSINESS_DATE}',DATE'$(date +%Y-%m-%d)',$(date +%M%H%S),$(date +%H%M%S),${TOTAL_ROWS_INSERT},${EXPORT_FILE_COUNT});" >> ${CMDFILE}

           #  . ${ConfigPathVC}/VC_DB_CONFIG.conf

           ##### Get Configuration for MySQL
           . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf

           echo ${SQL_EXEC_CTLFW_REGISTER_EXTRACT} >> ${CMDFILE}

           let fileseq=${fileseq}+1
       done

       iecho "INF: Log File :" | tee -a ${LOGFILE}
       fileseq=1
       for LogName in ${iFullLogName}
       do
           iLogName=$(echo "$(basename ${LogName%.*})")
           iFullLogName=${LogName}
           iecho "       ${fileseq}. ${LogName}" | tee -a ${LOGFILE}

            #  . ${ConfigPathVC}/VC_DB_CONFIG.conf

            ##### Get Configuration for MySQL
            . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf

           echo ${SQL_EXEC_UPD_LOG_CTLFW_REGISTER_EXTRACT} >>  ${CMDFILE}

           let fileseq=${fileseq}+1
       done

#echo ${CMDFILE}

       . ${MasterBteq} -db "${DB}" -md "runfile" -rf "${CMDFILE}" -lf "${OutboundLogPath}/Export_${TABLE_NAME}.log"

       RETURN_CODE=$?
       if [ ${RETURN_CODE} -eq 0 ]
       then
            iecho "INF: Register Extract File (${TABLE_NAME}) Successful.                            " | tee -a ${LOGFILE}
            rm -f ${FileTemp}
       else
            iecho "ERR: Register Extract File (${TABLE_NAME}) Failed.                                " | tee -a ${LOGFILE}
            iecho "INF: See Log File (${OutboundLogPath}/Export_${TABLE_NAME}.log)" | tee -a ${LOGFILE}
            iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
            Func_ErrorExit 3007
       fi


      # rm -f ${CMDFILE}

      #Func_Collect_Statistic ${DB} ${TABLE_NAME}
    else
      iecho "ERR: Loading Outbound (${TABLE_NAME}) Failed.                                " | tee -a ${LOGFILE}
      iecho "INF: See Log File (${OutboundLogPath}/Export_${TABLE_NAME}.log)" | tee -a ${LOGFILE}

      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
      Func_ErrorExit 3006
    fi

}

#********************************************************************************
# Function Name        : Func_Compress_File
# Function Description : gzip output file.
# Parameter            : No
#********************************************************************************
Func_Compress_File() {
iecho ${SPLIT_FILENAMELIST}
if [ -f ${SPLIT_FILENAMELIST} ]
then
    FileSeq="*"
    FullFileName=$(echo ${FullFileName} | sed s/_[xX][xX]*_/_${FileSeq}_/g | sed s/_[xX][xX]*/_${FileSeq}/g | sed s/[xX][xX]*_/${FileSeq}_/g)
    rm -f ${FullFileName}*.gz
    #iecho ${FullFileName}
    gzip ${FullFileName}
else
    rm -f ${FullFileName}*.gz
    gzip ${FullFileName}
fi
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
    iecho "INF: gzip File ${FullFileName} "                                             | tee -a ${LOGFILE}
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}

   FullFileName=${FullFileName}.gz
   rm -r ${iLogPathName}

  #  . ${ConfigPathVC}/VC_DB_CONFIG.conf

  ##### Get Configuration for MySQL
  . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf


  . ${MasterBteq} -md "mysql_command" -cm "${SQL_DELETE_CTLFW_SYSTEM_FILE_EXTRACT}" -lf "${OutboundLogPath}/Export_${TABLE_NAME}.log"

  CMDFILE="${OutboundLogPath}/${PROCESS_NAME}_Register_Export_File_gz.temp"
  rm -f ${CMDFILE}
  fileseq=1
  iecho "INF: OutputFile :" | tee -a ${LOGFILE}

  for FName in ${FullFileName}
  do
  iecho "       ${fileseq}. ${FName}" | tee -a ${LOGFILE}
  FileName=${FName}
  EXPORT_FILE_COUNT=$(wc -l ${FName} | nawk '{print $1}')

  #  . ${ConfigPathVC}/VC_DB_CONFIG.conf

  ##### Get Configuration for MySQL
  . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf

  echo ${SQL_EXEC_CTLFW_REGISTER_EXTRACT} >> ${CMDFILE}

    let fileseq=${fileseq}+1
     done

       iecho "INF: Log File :" | tee -a ${LOGFILE}
       fileseq=1
       for LogName in ${iFullLogName}
       do
           iLogName=$(echo "$(basename ${LogName%.*})")
           iFullLogName=${LogName}
           iecho "       ${fileseq}. ${LogName}" | tee -a ${LOGFILE}

           #  . ${ConfigPathVC}/VC_DB_CONFIG.conf

           ##### Get Configuration for MySQL
           . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf

           echo ${SQL_EXEC_UPD_LOG_CTLFW_REGISTER_EXTRACT} >>  ${CMDFILE}

           let fileseq=${fileseq}+1
       done

       . ${MasterBteq} -db "${DB}" -md "runfile" -rf "${CMDFILE}" -lf "${OutboundLogPath}/Export_${TABLE_NAME}.log"

       RETURN_CODE=$?

       if [ ${RETURN_CODE} -eq 0 ]
       then
            iecho "INF: Register Extract File (${TABLE_NAME}) Successful.                            " | tee -a ${LOGFILE}
            rm -f ${FileTemp}
       else
            iecho "ERR: Register Extract File (${TABLE_NAME}) Failed.                                " | tee -a ${LOGFILE}
            iecho "INF: See Log File (${OutboundLogPath}/Export_${TABLE_NAME}.log)" | tee -a ${LOGFILE}
            iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
            Func_ErrorExit 3007
       fi

}


#********************************************************************************
# Function Name        : Func_SplitOutbound
# Function Description : Split File Ountbound.
# Parameter            : No
#********************************************************************************
Func_SplitOutbound()
{
    # This variable set from function Get_Requir_Data
    #    ConTrols_ID, Files_ID, OutFilePath, OutFileName, SPLITROWS, HostName, TrgtPath

    SPLIT_FILENAMELIST=''
    iecho "INF: Starting Split File Process." | tee -a ${LOGFILE}
    iecho "INF: Splitting A File  : ${OutFileName}" | tee -a ${LOGFILE}
    if [ "${SPLITROWS}" == "N/A" ]
    then
        NumberFile=$(wc -l ${TMPOutboundFuncSplit} | awk '{print $1}')
        SPLITROW=$(Func_ApproximateRecordSplit ${TOTAL_ROWS_INSERT} ${NumberFile})
    else
        SPLITROW=${SPLITROWS}
    fi
    iecho "INF: Number of lines in each File : ${SPLITROW}" | tee -a ${LOGFILE}

    if [ ${SPLITROW} -gt 0 ]
    then
        # Split File
        TMEPSPLTFILE="${FullFileName}_splt."
        if [ -f ${FullFileName} ]
        then
            split -l ${SPLITROW} ${FullFileName} ${TMEPSPLTFILE}
        else
            echo "No such file or directory: ${FullFileName}"
            exit 1
        fi

     # Rename split file follow specify on registaion table
        if [ ! -f ${TMPOutboundFuncSplit} ]
        then
            FileSeq=1
            ls -1 ${TMEPSPLTFILE}* |
            while read line
            do
               ToFileName=$(echo ${FullFileName} | sed s/_[xX][xX]*_/_${FileSeq}_/g | sed s/_[xX][xX]*/_${FileSeq}/g | sed s/[xX][xX]*_/${FileSeq}_/g)
                `mv ${line} ${ToFileName}`
                SPLIT_FILENAMELIST="${SPLIT_FILENAMELIST} ${ToFileName}"
                iecho "INF: TO A FILE  ${FileSeq}: ${ToFileName}" | tee -a ${LOGFILE}
                FileSeq=$(expr ${FileSeq} + 1)
            done
        # Remove Source Split File
            rm -f ${FullFileName}
        else
            if [ ${NumberFile} -eq $(ls -l ${TMEPSPLTFILE}* | wc -l) ]
            then
                nLine=1
                ls -1 ${TMEPSPLTFILE}* |
                while read line
                do
                `mv ${line} ${PathName}$(awk NR==${nLine} ${TMPOutboundFuncSplit})`
                SPLIT_FILENAMELIST="${SPLIT_FILENAMELIST} ${PathName}$(awk NR==${nLine} ${TMPOutboundFuncSplit})"
                iecho "INF: TO A FILE  ${nLine}: ${PathName}$(awk NR==${nLine} ${TMPOutboundFuncSplit})" | tee -a ${LOGFILE}
                nLine=$(expr ${nLine} + 1)
                done
            # Remove Source Split File
                rm -f ${FullFileName}
            else
                iecho "The number of splited file is not equal to the number of specific file on CTLFW System File(DATA_FILENAME)"
                rm -f ${TMEPSPLTFILE}*
                exit 1
            fi
        fi
    else
       iecho "Can not split this file because number of record is: ${SPLITROW}" | tee -a ${LOGFILE}
       mv ${FullFileName} "${PathName}$(head -1 ${TMPOutboundFuncSplit})"
       SPLIT_FILENAMELIST="${SPLIT_FILENAMELIST} ${PathName}$(head -1 ${TMPOutboundFuncSplit})"
    fi
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
    rm -f ${TMPOutboundFuncSplit}
}

#********************************************************************************
# Function Name        : Func_Split_WishHeader
# Function Description : Split File Ountbound.
# Parameter            : No
#********************************************************************************
Func_Split_WishHeader()
{
    # This variable set from function Get_Requir_Data
    #    ConTrols_ID, Files_ID, OutFilePath, OutFileName, SPLITROWS, HostName, TrgtPath

    # EXPORT_FILE_COUNT = 1 Header File
    #iecho ${EXPORT_FILE_COUNT}
    if [ ${EXPORT_FILE_COUNT} != 1 ]
    then
    SPLIT_FILENAMELIST=''
    iecho "INF: Starting Split File Process." | tee -a ${LOGFILE}
    iecho "INF: Splitting A File  : ${OutFileName}" | tee -a ${LOGFILE}

        if [ "${SPLITROWS}" == "N/A" ]
        then
            NumberFile=$(wc -l ${TMPOutboundFuncSplit} | awk '{print $1}')
            SPLITROW=$(Func_ApproximateRecordSplit ${TOTAL_ROWS_INSERT} ${NumberFile})
        else
            SPLITROW=${SPLITROWS}
        fi

    iecho "INF: Number of lines in each File : $(expr ${SPLITROW} + 1)" | tee -a ${LOGFILE}

        if [ ${SPLITROW} -gt 0 ]
        then
        # Split File
        TMEPSPLTFILE="${FullFileName}_splt."
        TMPFILE="${FullFileName}_tmp."
    iecho `wc -l ${FullFileName} |awk '{print$1}'`
            #Keep Header
            if [ ${HEADER_FLAG} = 'Y' ]
            then
            HEADER=$(echo $(head -1 ${FullFileName}))
            sed '1d' ${FullFileName} > ${TMPFILE}


            rm -f ${FullFileName}
            mv ${TMPFILE} ${FullFileName}
            fi

            #Ovier limit split
            OV_limit=`wc -l ${FullFileName} |awk '{print$1}'`
            iecho "NUmber of Records ${OV_limit}" | tee -a ${LOGFILE}
            OV_limit=$(expr ${OV_limit} / ${SPLITROW} + 1)
            iecho "Estimated Output File : ${OV_limit} Files" | tee -a ${LOGFILE}
            if [ ${OV_limit} -gt 676 ]
            then
            	iecho "Start : Ovier limit split"
            	OV_limit=$(expr ${SPLITROW} \* 675)
            	iecho "Estimated Records Split : ${OV_limit} Files" | tee -a ${LOGFILE}

            	split -l ${OV_limit} ${FullFileName} ${TMEPSPLTFILE}

            	iecho "End : Ovier limit Split success."


            	OV_limit_Seq=1
            	ls -1 ${TMEPSPLTFILE}* |
            	while read line1
            	do
            	#iecho "Start : Split File ${line1} ."
            		TMEPSPLTFILE_NEW="${FullFileName}_splt.${OV_limit_Seq}."
            		split -l ${SPLITROW} ${line1} ${TMEPSPLTFILE_NEW}
            		OV_limit_Seq=$(expr ${OV_limit_Seq} + 1)
            	#iecho "End : Split File ${line1} success."
            		rm -f ${line1}

            	done

            else
            #Split Row
            	if [ -f ${FullFileName} ]
            	then
            	split -l ${SPLITROW} ${FullFileName} ${TMEPSPLTFILE}

            	else
            	echo "No such file or directory: ${FullFileName}" | tee -a ${LOGFILE}
            	exit 1
            	fi
            fi


            # Rename split file follow specify on registaion table
            if [ ! -f ${TMPOutboundFuncSplit} ]
            then
            FileSeq=1
            ls -1 ${TMEPSPLTFILE}* |

                while read line
                do

                ToFileName=$(echo ${FullFileName} | sed s/_[xX][xX]*_/_${FileSeq}_/g | sed s/_[xX][xX]*/_${FileSeq}/g | sed s/[xX][xX]*_/${FileSeq}_/g)
                ToFileNameNew=${ToFileName}.new

                `mv ${line} ${ToFileName}`
                `(echo "${HEADER}" ; cat ${ToFileName}) > ${ToFileNameNew}`

                rm -f ${ToFileName}
                mv ${ToFileNameNew} ${ToFileName}

                SPLIT_FILENAMELIST="${SPLIT_FILENAMELIST} ${ToFileName}"

                iecho "INF: TO A FILE  ${FileSeq}: ${ToFileName}" | tee -a ${LOGFILE}

                FileSeq=$(expr ${FileSeq} + 1)
                done
            #FileSeq=$(expr ${FileSeq} - 1)
            #iecho "INF: TO A FILE  1 : ${FileSeq}" | tee -a ${LOGFILE}
            # Remove Source Split File
            rm -f ${FullFileName}

            else
                if [ ${NumberFile} -eq $(ls -l ${TMEPSPLTFILE}* | wc -l) ]
                then
                nLine=1
                ls -1 ${TMEPSPLTFILE}* |

                    while read line
                    do
                    `mv ${line} ${PathName}$(awk NR==${nLine} ${TMPOutboundFuncSplit})`
                    SPLIT_FILENAMELIST="${SPLIT_FILENAMELIST} ${PathName}$(awk NR==${nLine} ${TMPOutboundFuncSplit})"
                    iecho "INF: TO A FILE  ${nLine}: ${PathName}$(awk NR==${nLine} ${TMPOutboundFuncSplit})" | tee -a ${LOGFILE}
                    nLine=$(expr ${nLine} + 1)
                    done

                # Remove Source Split File
                rm -f ${FullFileName}

                else
                iecho "The number of splited file is not equal to the number of specific file on CTLFW System File(DATA_FILENAME)"
                rm -f ${TMEPSPLTFILE}*
                exit 1
                fi
            fi
        else
        iecho "Can not split this file because number of record is: ${SPLITROW}" | tee -a ${LOGFILE}
        mv ${FullFileName} "${PathName}$(head -1 ${TMPOutboundFuncSplit})"
        SPLIT_FILENAMELIST="${SPLIT_FILENAMELIST} ${PathName}$(head -1 ${TMPOutboundFuncSplit})"
        fi
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
    rm -f ${TMPOutboundFuncSplit}

    else
    FullFileNameNew=$(echo "${FullFileName}" | sed s/_[xX][xX]\./_1./g)
    mv ${FullFileName} "${FullFileNameNew}"
    rm -f ${FullFileName}
    fi

}


#********************************************************************************
# Function Name        : Func_Replicate_Exp_File
# Function Description : Replicate Export File Ountbound To Other Target Path.
# Parameter            : No
#********************************************************************************
Func_Replicate_Exp_File()
{
    # This variable set from function Get_Requir_Data
    # ConTrols_ID, Files_ID, OutFilePath, OutFileName, SPLITROWS, HostName, TrgtPath
    # Check exist Target replicate directory
    iecho "INF: Starting replication file process." | tee -a ${LOGFILE}
#    TGTCPFILEPATH=$(echo ${TrgtPath} | sed s/YYYY/${sed_year4}/g | sed s/MM/${sed_mnth}/g | sed s/YY/${sed_year2}/g | sed s/DD/${sed_day}/g)
#    SRCFILENAME=$(echo ${OutFileName} | sed s/YYYY/${sed_year4}/g | sed s/MM/${sed_mnth}/g | sed s/YY/${sed_year2}/g | sed s/DD/${sed_day}/g | sed s/_[xX][xX]*_/_*_/g | sed s/_[xX][xX]*/_*/g | sed s/[xX][xX]*_/*_/g | sed s/_[cC]_/_${CYCLE_NO}_/g | sed s/_[cC]/_${CYCLE_NO}/g)
#    SRCFILEPATH=$(echo ${OutFilePath} | sed s/YYYY/${sed_year4}/g | sed s/MM/${sed_mnth}/g | sed s/YY/${sed_year2}/g | sed s/DD/${sed_day}/g)

    for LineOfPath in $(echo "${TrgtPath}"|sed 's/|/ /g')
    do
       TGTCPFILEPATH="$(echo ${LineOfPath})"
       TGTCPFILEPATH="$(echo "${TGTCPFILEPATH}" |sed 's/YYYYMMDD/'${full_date}'/g')"
       TGTCPFILEPATH="$(echo "${TGTCPFILEPATH}" |sed 's/YYYYMM/'${sed_yearmnth}'/g')" #sed yearmonth
       TGTCPFILEPATH="$(echo "${TGTCPFILEPATH}" |sed 's/YYYY/'${sed_year4}'/g')"
       TGTCPFILEPATH="$(echo "${TGTCPFILEPATH}" |sed 's/YY/'${sed_year2}'/g')"
       TGTCPFILEPATH="$(echo "${TGTCPFILEPATH}" |sed 's/MM/'${sed_mnth}'/g')"
       TGTCPFILEPATH="$(echo "${TGTCPFILEPATH}" |sed 's/DD/'${sed_day}'/g')"

       if [ -d ${TGTCPFILEPATH} ]
       then
#         if [ $(ls -1 ${FullFileName} | awk NR==1) == "" ]
          if ! [ "${FullFileName}" ]
      then
         iecho "ERR: No such File: $(ls -1 ${SRCFILEPATH}${SRCFILENAME})." | tee -a ${LOGFILE}
         iecho "WRN: Please check your source file." | tee -a ${LOGFILE}
             iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
      fi
      iecho "INF: Replicate File From :" | tee -a ${LOGFILE}
#         ls -1 ${FullFileName} |
#      while read line
      Fileseq=1
      for line in ${FullFileName}
      do
         fileNamecp=$(basename ${line})
         TGTCPFILEPATH=$(echo ${TGTCPFILEPATH} | sed 's/\/$//g')"/"
             cp ${line} ${TGTCPFILEPATH}
         if [ $? -eq 0 ]
         then
                iecho "       ${Fileseq}. ${line}, Success" | tee -a ${LOGFILE}
             else
            iecho "       ${Fileseq}. ${line}, Failed" | tee -a ${LOGFILE}
                iecho "ERR: Replicate File Failed" | tee -a ${LOGFILE}
                exit 1
         fi
         let Fileseq=${Fileseq}+1
      done
          iecho "INF:                To  : ${TGTCPFILEPATH}" | tee -a ${LOGFILE}
       else
          # make target directory
      iecho "ERR: Target Directory doesn't exist.: ${TGTCPFILEPATH}." | tee -a ${LOGFILE}
      iecho "WRN: Please check your directory." | tee -a ${LOGFILE}
          iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
      exit 1
       fi
       iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
   done
}

#********************************************************************************
# Function Name        : Func_wLogExport_Outbound
# Function Description : Write Log Export File
# Parameter            : No
#********************************************************************************
Func_wLogExport_Outbound()
{
   #Check File: ${FullFileName}
   if ! [ -f ${FullFileName} ]
   then
       iecho "ERR: Not found Export file (${FullFileName}) !!" | tee -a ${LOGFILE}
       exit 1
   fi

   if ! [ -f ${iFullLogName} ] || [ "${iFullLogName}" = "" ]
   then
       iLogPathName=${OutFilePath}LOG/
       iLogFileName=$(echo "${OutFileName}" |sed -e 's/\..*/.log/g')

       ####### Check Path Already Exists #######    -- remove for fix bug 20101221
       #if ! test -d ${iLogPathName} ; then
       #  iecho "INF: Making directory: ${iLogPathName}"   | tee -a ${LOGFILE}
       #  mkdir -p ${iLogPathName}
       #fi

       iFullLogName=$(echo "${iLogPathName}${iLogFileName}")
       iFullLogName=$(echo "${iFullLogName}" |sed -e 's/yyyymmdd/'${full_date}'/g' -e 's/YYYYMMDD/'${full_date}'/g')
       iFullLogName=$(echo "${iFullLogName}" |sed -e 's/ddmmyyyy/'${full_cdate}'/g' -e 's/DDMMYYYY/'${full_cdate}'/g')
       iFullLogName=$(echo "${iFullLogName}" |sed -e 's/yyyymm/'${sed_yearmnth}'/g' -e 's/YYYYMM/'${sed_yearmnth}'/g') #sed yearmonth
       iFullLogName=$(echo "${iFullLogName}" |sed -e 's/mmyyyy/'${sed_mnthyear}'/g' -e 's/MMYYYY/'${sed_mnthyear}'/g') #sed yearmonth
       iFullLogName=$(echo "${iFullLogName}" |sed -e 's/yyyy/'${sed_year4}'/g' -e 's/YYYY/'${sed_year4}'/g')
       iFullLogName=$(echo "${iFullLogName}" |sed -e 's/yy/'${sed_year2}'/g' -e 's/YY/'${sed_year2}'/g')
       #iFullLogName=$(echo "${iFullLogName}" |sed -e 's/mm/'${sed_mnth}'/g' -e 's/MM/'${sed_mnth}'/g')
       #iFullLogName=$(echo "${iFullLogName}" |sed -e 's/dd/'${sed_day}'/g' -e 's/DD/'${sed_day}'/g')
       iFullLogName=$(echo "${iFullLogName}" |sed -e 's/_[Xx][Xx]\./'.'/g')

       iLogPathName=$(dirname "${iFullLogName}" )"/"

       ###### Check Path Already Exists #######  -- add for fix bug 20101221
       if ! test -d ${iLogPathName} ; then
         iecho "INF: Making directory: ${iLogPathName}"   | tee -a ${LOGFILE}
         mkdir -p ${iLogPathName}
      fi

      if [ "${iFullLogName}" == "" ]; then
         iecho  "ERR: Can not get output file name. please check control framework."   | tee -a ${LOGFILE}
         exit 1
      fi

      rm -f ${iFullLogName}

      CURRDTTM=`date +%Y%m%d%H%M%S`
      #  iROW=`wc -l ${FullFileName} |awk '{print$1}'`
      iROW=${TOTAL_ROWS_INSERT}
      iBYTE=`ls -l ${FullFileName} |awk '{f=f+$5} END {printf"%30.0f",f}' | awk '{print $1}'`
      echo "${CURRDTTM} ${PROCESS_NAME} ==> ${iBYTE} bytes Unloaded ${iROW} Records" > ${iFullLogName}

      # Add new log fiel to Table
      #. ${ConfigPathVC}/VC_DB_CONFIG.conf

      ##### Get Configuration for MySQL
      . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf

      #echo ${SQL_EXEC_CTLFW_LOG_REGISTER_EXTRACT}
      . ${MasterBteq} -md "mysql_command" -cm "${SQL_EXEC_CTLFW_LOG_REGISTER_EXTRACT}" -lf "${OutboundLogPath}/Export_${TABLE_NAME}.log"

      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
      iecho "INF: See Export Log File (${iFullLogName})" | tee -a ${LOGFILE}
   fi
}

#********************************************************************************
# Function Name        : Func_Check_Outbound_Expire
# Function Description :
# Parameter            : No
#********************************************************************************
Func_Check_Outbound_Expire()
{
#   FileTemp="${OutboundLogPath}/Outbound_Expr_${TABLE_NAME}.tmp"
    FileTemp="${OutboundLogPath}/Outbound_Expr_${TABLE_NAME}_`date +%Y%m%d%H%M%S`.$$.$RANDOM.tmp"

    # . ${MasterBteq} -tb ${TABLE_NAME} -db "${DB}" -md "mysql_command" -cm "SELECT 'X' AS CHK,ACTIVE_FLAG,COALESCE(OWNER_EMAIL,'NoDef'),FILENAME
    #                                                                  FROM ${CTLVRDB}.CTLFW_SYSTEM_FILE_OWNER
    #                                                                  WHERE PROCESS_NAME='${PROCESS_NAME}';" -ef "${FileTemp}" -lf "${TempDBLog}"

    # G-Able by Suebsakul.A 2020-08-30
    # Load variable for dynamic sql
    #. ${ConfigPathVC}/VC_DB_CONFIG.conf


    ##### Get Configuration for MySQL
    . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf

    SQLcmd=${SQL_Check_Outbound_Expire}

    . ${MasterBteq} -tb ${TABLE_NAME} -db "${DB}" -md "mysql_command" -cm "${SQLcmd}" -ef "${FileTemp}" -lf "${TempDBLog}"

    if [ $? -ne 0 ]
    then
      iecho "ERR: Check outbound expire fail" | tee -a ${LOGFILE}
      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
      rm -f ${FileTemp}
      exit 1
    fi

    # G-Able by Suebsakul.A 2020-08-30
    # Func_Debug_Step "1" "${1}"
    # Func_Debug_Step "FileTemp" "${FileTemp}"
    # cat ${FileTemp}
    # exit 1

    actvflag=`awk '($1=="X") {print $2}' ${FileTemp}`
    ownrmail=`awk '($1=="X") {print $3}' ${FileTemp}`
    outbfile=`awk '($1=="X") {print $4}' ${FileTemp}`

    if [ "z${ownrmail}" == "z" ]
    then
      iecho "ERR: The outbound file owner don't registerd in CTLFW_SYSTEM_FILE_OWNER      " | tee -a ${LOGFILE}
      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
      rm -f ${FileTemp}
      exit 1
    elif [ "z${actvflag}" == "zN" ]
    then
      iecho "WRN: The Outbound file ${outbfile} was expired                               " | tee -a ${LOGFILE}
      iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
      rm -f ${FileTemp}
      exit 0
    fi

}

#********************************************************************************
# Function Name        : Func_gpg_File
# Function Description : gpg output file.
# Parameter            : No
#********************************************************************************
Func_gpg_File() {
# ======================================================== #
# Convert iso-8859-11 to UTF-8                             #
# ======================================================== #
  FILE_ENCODE=$(file ${FullFileName} | awk '{print $2}')
  new_file=${FullFileName}.new
  echo ${FILE_ENCODE}
  #cp ${FullFileName} ${FullFileName}.old
  if [ ${FILE_ENCODE} = "ISO-8859" ]
  then
  #add -sc ignore character
   echo "iconv"
   iconv -f iso-8859-11 -t UTF-8 ${FullFileName} > ${new_file}
 
   #iconv -f ${FILE_ENCODE} -t UTF-8 ${FullFileName} > ${new_file}
  else
   mv ${FullFileName} ${new_file}
  fi
  #remove gpg
  rm -f ${FullFileName}
  #change name
  FullFileName=`echo ${FullFileName} | sed 's/.gpg//g'`
 
  mv ${new_file} ${FullFileName}
 
  ACTIVITY_COUNT=`wc -l ${FullFileName} | tail -1 | awk '{print$1}'`
# ======================================================== #
# GNU Privacy Guard
# ======================================================== #
GPG_FILE_NAME="${FullFileName}.gpg"
gpg --always-trust --batch --yes --output ${GPG_FILE_NAME} -r itdp-di@truecorp.co.th --encrypt ${FullFileName}


CTRL_FILE_NAME="${GPG_FILE_NAME}.ctrl"

GPG_NAME="$(basename ${FullFileName})"

echo "${GPG_NAME}|${ACTIVITY_COUNT}" > ${CTRL_FILE_NAME}

FullFileName="${GPG_FILE_NAME} ${CTRL_FILE_NAME}"

# ======================================================== #
# Register ctlfw system file extract
# ======================================================== #
  ##### Get Configuration for MySQL
  . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf
# delete file original in system file extract
  . ${MasterBteq} -md "mysql_command" -cm "${SQL_DELETE_CTLFW_SYSTEM_FILE_EXTRACT}" -lf "${OutboundLogPath}/Export_${TABLE_NAME}.log"

# insert file gpg to ctlfw system file extract
  CMDFILE="${OutboundLogPath}/${PROCESS_NAME}_Register_Export_File_gpg.temp"
  rm -f ${CMDFILE}
  fileseq=1
  iecho "INF: OutputFile :" | tee -a ${LOGFILE}

  for FName in ${FullFileName}
  do
  iecho "       ${fileseq}. ${FName}" | tee -a ${LOGFILE}
  FileName=${FName}
  EXPORT_FILE_COUNT=$(wc -l ${FName} | nawk '{print $1}')

  #  . ${ConfigPathVC}/VC_DB_CONFIG.conf

  ##### Get Configuration for MySQL
  . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf

  echo ${SQL_EXEC_CTLFW_REGISTER_EXTRACT} >> ${CMDFILE}

  let fileseq=${fileseq}+1
  done

   iecho "INF: Log File :" | tee -a ${LOGFILE}
   fileseq=1
   for LogName in ${iFullLogName}
   do
       iLogName=$(echo "$(basename ${LogName%.*})")
       iFullLogName=${LogName}
       iecho "       ${fileseq}. ${LogName}" | tee -a ${LOGFILE}

       ##### Get Configuration for MySQL
       . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf

       echo ${SQL_EXEC_UPD_LOG_CTLFW_REGISTER_EXTRACT} >>  ${CMDFILE}

       let fileseq=${fileseq}+1
   done

   . ${MasterBteq} -db "${DB}" -md "runfile" -rf "${CMDFILE}" -lf "${OutboundLogPath}/Export_${TABLE_NAME}.log"

   RETURN_CODE=$?

   if [ ${RETURN_CODE} -eq 0 ]
   then
        iecho "INF: Register Extract File (${TABLE_NAME}) Successful.                            " | tee -a ${LOGFILE}
        rm -f ${FileTemp}
   else
        iecho "ERR: Register Extract File (${TABLE_NAME}) Failed.                                " | tee -a ${LOGFILE}
        iecho "INF: See Log File (${OutboundLogPath}/Export_${TABLE_NAME}.log)" | tee -a ${LOGFILE}
        iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
        Func_ErrorExit 3007
   fi
}

#********************************************************************************
# Function Name        : Func_Split_ByColumns
# Function Description : Split File Ountbound.
# Parameter            : No
#********************************************************************************
Func_Split_ByColumns()
{
    #define delimeter
    DELIMETER="\|"

    #Check File: ${FullFileName}
    if ! [ -f ${FullFileName} ]
    then
        iecho "ERR: Not found Export file (${FullFileName}) !!" | tee -a ${LOGFILE}
        exit 1
    fi

    FullName=$(basename -- "$FullFileName")
    Extension="${FullName##*.}"
    FName="${FullName%%.*}"
    PathName="${FullFileName%/*}"
    FILE_PREFIX="${PathName}/${FName}_split_"
    FILE_SUFFIX=".split"
    FullOriginalFileName=$FullFileName

    #Check File: ${ArraySplitByColumns}
    if [ -z "${ArraySplitByColumns}" ]
    then
        iecho "ERR: Not found Variable Split by Columns (${ArraySplitByColumns}) on table: CTLFW_SYSTEM_FILE->ARR_SPI_BY_COLS :  !!" | tee -a ${LOGFILE}
        exit 1
    else
        SPLIT_VALUE=${ArraySplitByColumns}
    fi

    if [ -z "${FILE_PREFIX}" ]
    then
        iecho "ERR: Not found Variable prefix file (${FILE_PREFIX}) !!" | tee -a ${LOGFILE}
        exit 1
    fi

    if [ -z "${FILE_SUFFIX}" ]
    then
        iecho "ERR: Not found Variable suffix file (${FILE_SUFFIX}) !!" | tee -a ${LOGFILE}
        exit 1
    fi

    #delete file prefix's split
    iecho "INF: Delete temp Split File (${FILE_PREFIX}*.split)                                         " | tee -a ${LOGFILE}
    rm -f "${FILE_PREFIX}*.split"

    HEADER_VALUE=`head -1 ${FullFileName}`

    iecho "INF: File Data Header: ${HEADER_VALUE})                                                 " | tee -a ${LOGFILE}
    iecho "INF: Split File by Columns : ${SPLIT_VALUE})                                            " | tee -a ${LOGFILE}

    awk_conf=""
    for isplit_col in ${SPLIT_VALUE//${DELIMETER}/ }
    do
        position=1

        for list_header in ${HEADER_VALUE//${DELIMETER}/ }
        do
            # compare columns and get position of columns
            flag=0
            if [ "${isplit_col}" == "${list_header}" ]; then
                # echo "[$position] $list_header"
                awk_conf="${awk_conf},$position"
                flag=1
                break
            fi
            ((position=position+1))
        done

        if [ $flag -eq 0 ]; then
            iecho "ERR: Not found columns: ${isplit_col} for split on Output files !!" | tee -a ${LOGFILE}
            exit 1
        fi

    done

    # replace option awk command
    awk_conf=$(echo "\$${awk_conf:1}" | sed "s/,/ \"_\" \$/g")

    # echo "awk_conf : $awk_conf"

    # awk -F'|' 'NR>1 {print > ("split_" $4 "_" $5 "_" $6 "_after.txt")}' ${FullFileName}
    aws_str=$(echo "awk -F'|' 'NR>1 {print > (\"${FILE_PREFIX}\" ${awk_conf} \"${FILE_SUFFIX}\")}' ${FullFileName}")

    # execute command
    # echo "Command execute: ${aws_str}"
    iecho "INF: Command split execute: ${aws_str}                                              " | tee -a ${LOGFILE}
    eval ${aws_str}

    RETURN_CODE=$?

    if [ ${RETURN_CODE} -ne 0 ]
    then
        iecho "ERR: Can't split File (${TABLE_NAME}) Failed.                                " | tee -a ${LOGFILE}
        iecho "INF: See Log File (${OutboundLogPath}/Export_${TABLE_NAME}.log)" | tee -a ${LOGFILE}
        iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
        Func_ErrorExit 3007
    fi

    # Add header to split file
    # list_files="${FILE_PREFIX}*${FILE_SUFFIX}"
    icount=1
    total_data=0

    CMDFILE="${OutboundLogPath}/${PROCESS_NAME}_Register_Export_File_split.temp"
    rm -f ${CMDFILE}

    #Remove export main file
    ##### Get Configuration for MySQL
    . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf

    echo ${SQL_DELETE_CTLFW_SYSTEM_FILE_EXTRACT} >>  ${CMDFILE}

    OUTPUT_FILES=""
    for file in ${FILE_PREFIX}*${FILE_SUFFIX}
    do
        sed -i "1s/^/${HEADER_VALUE}\n/" $file

        #rename external .split to actual
        newfilename=$(echo $file | sed -e "s/.split$/.${Extension}/g" -e 's/\_split\_/_/g')
        mv $file $newfilename

        iecho "INF: Add Header to Split File ${icount}. ${newfilename}                                " | tee -a ${LOGFILE}

        #concat output split files
        OUTPUT_FILES+="|${newfilename}"

        line_no=$(wc -l $newfilename | nawk '{print $1}')

        #generate ctl file if columns CTLFILESUFFIX not blank or NULL
        if [ ! -z "${CTLFileName}" ]
        then

            FullName=$(basename -- "$newfilename")

            newfilename_ctl=$(echo ${newfilename}${CTLFileName})
            echo "${FullName}|${line_no}" > $newfilename_ctl
            iecho "INF: Write CTL File ${newfilename_ctl}                                " | tee -a ${LOGFILE}
        fi

        #Register new file on control table
        FileName=${newfilename}
        iFullLogName=${newfilename_ctl}
        TOTAL_ROWS_INSERT=${line_no}

        ##### Get Configuration for MySQL
        . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf

        echo ${SQL_EXEC_CTLFW_REGISTER_EXTRACT} >>  ${CMDFILE}


        ((total_data=total_data+line_no))
        ((icount=icount+1))
    done

   . ${MasterBteq} -db "${DB}" -md "runfile" -rf "${CMDFILE}" -lf "${OutboundLogPath}/Export_${TABLE_NAME}.log"

   RETURN_CODE=$?

   if [ ${RETURN_CODE} -eq 0 ]
   then
        iecho "INF: Register Split File (${TABLE_NAME}) Successful.                            " | tee -a ${LOGFILE}

        rm -f ${FileTemp}
        rm -f ${FullOriginalFileName}
   else
        iecho "ERR: Register Extract File (${TABLE_NAME}) Failed.                                " | tee -a ${LOGFILE}
        iecho "INF: See Log File (${OutboundLogPath}/Export_${TABLE_NAME}.log)" | tee -a ${LOGFILE}
        iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
        Func_ErrorExit 3007
   fi

    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
    iecho "SUMMARY    "                                                                 | tee -a ${LOGFILE}
    iecho "Total Rows After Split OutBound     : ${total_data}"                         | tee -a ${LOGFILE}
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}


    #remove 1 charecter first & last
    OUTPUT_FILES="${OUTPUT_FILES:1}"

}

#########################################################################################################
###                                                                                                   ###
#                                       <<()  Main Program  ()>>                                        #
###                                                                                                   ###
#########################################################################################################

ChkParam $@ # -- Check input parameter

LOGFILE="${ProcessLogPath}/${PROCESS_NAME}.log"

LOGFILEOutbound="${OutboundLogPath}/${PROCESS_NAME}.log"

LogTemp="${OutboundLogPath}/Outbound_${PROCESS_NAME}.tmp"
TempDBLog="${OutboundLogPath}/Outbound_bteq_log_${PROCESS_NAME}.tmp"

Func_Display_Header

# G-Able Debug
# Start
# End

Func_Get_TableName_Step "${PROCESS_NAME}"
if [ $? -ne 0 ]
then
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
  Func_ErrorExit 3008
fi

# G-Able Debug
# Start
Func_Debug_Step "BUSINESS_DATE" ${BUSINESS_DATE}
# End

if ! [ ${BUSINESS_DATE} ]
then
    Func_Set_Process_ID "${PROCESS_NAME}"
    if [ $? -ne 0 ]
    then
        Func_ErrorExit 3003
    fi
        BUSINESS_DATE=${BUSINESSDATE}
else
    Func_Set_Process_ID_Repair   # => This Funciton not return business date
    year=`echo ${BUSINESS_DATE} | cut -c1-4`
    mnth=`echo ${BUSINESS_DATE} | cut -c5-6`
    day=`echo ${BUSINESS_DATE} | cut -c7-8`
    BUSINESS_DATE="${year}-${mnth}-${day}"
fi

TFCAQWDB_TEST=`Func_Get_Database_Name "qwtfca" "TARGETDB"`
CMNVMDB_TEST=`Func_Get_Database_Name "comnse" "VIEWLOADDB"`      #View Maintainance Common.
CMNVRDB=`Func_Get_Database_Name "comnse" "VIEWDB"`          #View Read Common.
OLPDB=`Func_Get_Database_Name "olapse" "VIEWDB"`            #View Read Common.
IMGVRDB=`Func_Get_Database_Name "gcfr_img" "VIEWDB"`        #View Read ODS Image.
MN_TGTVDB=`Func_Get_Database_Name "mining" "VIEWDB"`
OPSVRDB=`Func_Get_Database_Name "opsse" "VIEWDB"`           #View Read OPS Image.
ODSVRDB=`Func_Get_Database_Name "edw" "ODSDB"` #View Read ODS EDW
CMPVRDB=`Func_Get_Database_Name "cmpse" "VIEWDB"`  #View Read Campaign.

# G-Able Debug
# Start

if [ ! $DEBUG_STEP ] || [ $DEBUG_STEP -eq 2 ]; then
    OLPDB="DTDVTA_A_PDUVROLP_A"
    IMGVRDB="DTDVTA_A_PDIVREDW_A"
    MN_TGTVDB="DTDVTA_A_PDUVRMN_A"
    OPSVRDB="DTDVTA_MN_A_PDUVROPS_A"
    ODSVRDB="DTDVTB_A_PDOVREDW_A"
    CMPVRDB="DTDVTA_A_PDUVRCMP_A"
fi

echo "BUSINESS_DATE: ${BUSINESS_DATE}"
echo "TFCAQWDB_TEST: ${TFCAQWDB_TEST}"
echo "CMNVMDB_TEST: ${CMNVMDB_TEST}"
echo "CMNVRDB: ${CMNVRDB}"
echo "OLPDB: ${OLPDB}"
echo "IMGVRDB: ${IMGVRDB}"
echo "MN_TGTVDB: ${MN_TGTVDB}"
echo "OPSVRDB: ${OPSVRDB}"
echo "ODSVRDB: ${ODSVRDB}"
echo "CMPVRDB: ${CMPVRDB}"
echo "CMPVRDB: ${CMPVRDB}"
# End

##TFCA_BUSSINESSDATE=`Func_ShiftDate ${BUSINESS_DATE} "0" "YYYYMMDD"`
##Prcss_Type=`echo ${PROCESS_NAME} | awk '{print substr($0,length($0),1)}' | tr '[:upper:]'`
Prcss_Type=`echo ${PROCESS_NAME} | awk '{print substr($0,length($0),1)}' | tr '[:lower:]' '[:upper:]'`
if [ "${Prcss_Type}" == "M" ]
then
    Func_Set_BusinessDate_Month

    # Return START_OF_MONTH END_OF_MONTH
fi

if [ "${Prcss_Type}" == "W" ]
then
    Func_Set_BusinessDate_Week
fi
G_MNTH=`echo ${BUSINESS_DATE} | cut -c1-4,6-7`
G_YEAR=`echo ${BUSINESS_DATE} | cut -c1-4`

if [ "${Prcss_Type}" == "C" ]
then
    Func_Set_Cycle
fi

iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
iecho "Get Parameter                                                              " | tee -a ${LOGFILE}
iecho "Database Name     : ${DB}                                                  " | tee -a ${LOGFILE}
iecho "Table Name        : ${TABLE_NAME}                                          " | tee -a ${LOGFILE}
iecho "Business Date     : ${BUSINESS_DATE}                                       " | tee -a ${LOGFILE}
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}

if test ${C_FLAG} = 0
then
  iecho "INF: Skip checking loaded source files status.                     " | tee -a ${LOGFILE}
else
  iecho "INF: Checking loaded source files status.                          " | tee -a ${LOGFILE}
  #Func_Check_oSemantic
  iecho "INF: All source files had been loaded.                             " | tee -a ${LOGFILE}
fi

BYPASS_VAL=${BYPASS_VAL:-"N"}

if [ ${BYPASS_VAL} = "N" ]
then
  if test $Prcss_Type = M
  then
      . ${ScriptPath}/ValidateProcess.sh ${PROCESS_NAME} ${END_OF_MONTH}
      chkvalerr=$?
      if [ ${chkvalerr} -eq 1 ]
      then
         iecho "ERR: Return Code ${chkvalerr} " | tee -a ${LOGFILE}
         return 1
      fi

  fi
fi

#:- Call funtion to check outbound Expire register and Active Flag

Func_Check_Outbound_Expire

BUSINESSDATE=${BUSINESS_DATE}

FileTemp=${TempPath}/OutboundFilename.`date +%Y%m%d%H%M%S`.$$.$RANDOM

# G-Able Debug
# Start
echo ${MasterBteq}
# End

# . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "SELECT TRANSFORM_TYPE AS '' FROM ${CTLVWDB}.CTLFW_PROCESS WHERE PROCESS_NAME ='${PROCESS_NAME}';"  -ef "${FileTemp}" -lf "${OutboundLogPath}/Export_${TABLE_NAME}.log"

# G-Able by Suebsakul.A 2020-08-30
# Load variable for dynamic sql
#. ${ConfigPathVC}/VC_DB_CONFIG.conf

  ##### Get Configuration for MySQL
. ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf

SQLcmd=${SQL_Get_TRANSFORM_TYPE}

. ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "${SQLcmd}"  -ef "${FileTemp}" -lf "${OutboundLogPath}/Export_${TABLE_NAME}.log"

TRF_TYPE=`awk '{print $1}'  ${FileTemp} `

rm -f ${FileTemp}

# If transform type equal 10 is Export and Split Output File
if [ ${TRF_TYPE} -eq 12 ]
then
    #:- Call Function Export File -:#
    Func_Load_Outbound
    Func_Loading_Display_Summary
    #:- Call Write Log Export File -:#
     Func_wLogExport_Outbound
    # Call Function Split File
    Func_SplitOutbound
# If transform type equal 12 is Export and Replicate Export File To other Path
elif [ ${TRF_TYPE} -eq 13 ]
then
    #:- Call Function Export File -:#
     Func_Load_Outbound
     Func_Loading_Display_Summary
    #:- Call Write Log Export File -:#
     Func_wLogExport_Outbound
    # Call Function Replicate Export File to other Path
    #G-ABLE TEAM COMMEND NOT CP FILE TO PATH EXPORT
    #  Func_Replicate_Exp_File
# If transform type equal 12 is Export then Replicate Export File To other Path and Split Output File
elif [ ${TRF_TYPE} -eq 14 ]
then
  #:- Call Function Export File -:#
    Func_Load_Outbound
    Func_Loading_Display_Summary
  #:- Call Write Log Export File -:#
    Func_wLogExport_Outbound
  # Call Function Split File
    Func_SplitOutbound
  # Call Function Replicate Export File to other Path
  #G-ABLE TEAM COMMEND NOT CP FILE TO PATH EXPORT
    # Func_Replicate_Exp_File
# If transform type equal 15 is Export then send SMS (only DTAC user)
elif [ ${TRF_TYPE} -eq 15 ]
then
    #:- Call Function Export File -:#
    Func_Load_Outbound
    Func_Loading_Display_Summary
    Func_wLogExport_Outbound
    # Sending SMS
    ksh ${ScriptPath}/Master_Send_SMS.sh "${FullFileName}" "${LOGFILE}"
    if [ $? -ne 0 ]
    then
       exit 8
    fi
elif [ ${TRF_TYPE} -eq 16 ]
then
    # Call Function Export File #
    Func_Load_Outbound
    Func_Loading_Display_Summary
    # Call Write Log Export File #
    #Func_wLogExport_Outbound
    # Call Function Zip File #
    Func_Compress_File

elif [ ${TRF_TYPE} -eq 17 ]
then
    # Call Function Export File #
    Func_Load_Outbound
    Func_Loading_Display_Summary
    # Call Write Log Export File #
    #Func_wLogExport_Outbound
    # Call Function Split File #
    Func_SplitOutbound
    # Call Function Zip File #
    Func_Compress_File

elif [ ${TRF_TYPE} -eq 18 ]
then
    # Call Function Export File #
    Func_Load_Outbound
    Func_Loading_Display_Summary
    # Call Write Log Export File #
    Func_wLogExport_Outbound
    # Call Function Split File Wish Header#
    Func_Split_WishHeader

elif [ ${TRF_TYPE} -eq 19 ]
then
    # Call Function Export File #
    Func_Load_Outbound
    Func_Loading_Display_Summary
    # Call Write Log Export File #
    Func_wLogExport_Outbound
    # Call Function gpg File #
    Func_gpg_File

elif [ ${TRF_TYPE} -eq 20 ]
then
    # Call Function Export File #
    Func_Load_Outbound
    Func_Loading_Display_Summary

    # Call Write Log Export File #
    Func_wLogExport_Outbound

    # Call Function Split File by Columns#
    OUTPUT_FILES=""
    Func_Split_ByColumns

else
### Else Only Export File ###
 #:- Call Function Export File -:#
    Func_Load_Outbound
    Func_Loading_Display_Summary
    Func_wLogExport_Outbound
fi

# Supports encrypt GPG
if [ -f "${OutboundPath}/Export_GPG_${TABLE_NAME}.sh" ];
then
    iecho  "Found file      : ${OutboundPath}/Export_GPG_${TABLE_NAME}.sh"
    iecho  "Execute command : ${OutboundPath}/Export_GPG_${TABLE_NAME}.sh \"${OUTPUT_FILES}\" \"${LOGFILE}\" \"${BUSINESSDATE}\""

    . ${OutboundPath}/Export_GPG_${TABLE_NAME}.sh "${OUTPUT_FILES}" "${LOGFILE}" "${BUSINESSDATE}"

    if [ $? -ne 0 ]
    then
        iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
        Func_ErrorExit 3007
    fi

    ##### Get Configuration for MySQL
    . ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf

    SQLcmd=${SQL_UPDATE_GPG_CTLFW_SYSTEM_FILE_EXTRACT}

    . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "${SQLcmd}"  -ef "${FileTemp}" -lf "${OutboundLogPath}/Export_${TABLE_NAME}.log"

fi

rm -f ${TempDBLog}

Func_ExportOutbound_Complete

if [ $? -ne 0 ]
then
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++\n" | tee -a ${LOGFILE}
  Func_ErrorExit 3007
fi

iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
echo "" | tee -a ${LOGFILE}

rm -f ${LogTemp}
return ${RETURN_CODE}

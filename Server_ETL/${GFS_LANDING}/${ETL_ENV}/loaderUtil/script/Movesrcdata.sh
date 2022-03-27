
##################################################################################################
# DESCRIPTION  : COMMON FUNCTION USE IN SCRIPTS
##################################################################################################

iecho()
{
    echo "$(date +[%Y-%m-%d][%H:%M:%S]): $@"
}

MoveDataFile()
{ 
  list_file=$1

  for file_name in `echo ${list_file}`
  do
    mv ${SRC_DATA_PATHNAME}/${file_name} ${TGT_DATA_PATHNAME}
    if [ $? -ne 0 ];
    then
      iecho "ERROR: mv: cannot stat ${SRC_DATA_PATHNAME}/${file_name} : No such file or directory" | tee -a ${LOG_PROCESS} 2>&1
      move_flag="FALSE"
    else
      iecho "Move file ${SRC_DATA_PATHNAME}/${file_name} ... success"  | tee -a ${LOG_PROCESS} 2>&1
    fi
  done
}

MoveControlFile()
{
  list_file=$1

  for file_name in `echo ${list_file}`
  do
    mv ${SRC_CONTROL_PATHNAME}/${file_name} ${TGT_CONTROL_PATHNAME}
    if [ $? -ne 0 ];
    then
      iecho "ERROR: mv: cannot stat ${SRC_CONTROL_PATHNAME}/${file_name} : No such file or directory" | tee -a ${LOG_PROCESS} 2>&1
      move_flag="FALSE"
    else
      iecho "Move file ${SRC_CONTROL_PATHNAME}/${file_name} ... success"  | tee -a ${LOG_PROCESS} 2>&1
    fi
  done
}


CopyDataFile()
{ 
  list_file=$1

  for file_name in `echo ${list_file}`
  do
    cp ${SRC_DATA_PATHNAME}/${file_name} ${TGT_DATA_PATHNAME}
    if [ $? -ne 0 ];
    then
      iecho "ERROR: cp: cannot stat ${SRC_DATA_PATHNAME}/${file_name} : No such file or directory" | tee -a ${LOG_PROCESS} 2>&1
      move_flag="FALSE"
    else
      iecho "Copy file ${SRC_DATA_PATHNAME}/${file_name} ... success"  | tee -a ${LOG_PROCESS} 2>&1
    fi
  done
}


CopyControlFile()
{
  list_file=$1

  for file_name in `echo ${list_file}`
  do
    cp ${SRC_CONTROL_PATHNAME}/${file_name} ${TGT_CONTROL_PATHNAME}
    if [ $? -ne 0 ];
    then
      iecho "ERROR: cp: cannot stat ${SRC_CONTROL_PATHNAME}/${file_name} : No such file or directory" | tee -a ${LOG_PROCESS} 2>&1
      move_flag="FALSE"
    else
      iecho "Copy file ${SRC_CONTROL_PATHNAME}/${file_name} ... success"  | tee -a ${LOG_PROCESS} 2>&1
    fi
  done
}
##################################################################################################
# PROGRAM VARIABLE
##################################################################################################

FEEDNAME=$1
DATA_DATE=$2

PROGRAM_NAME=$(basename $0)

HOME_PATH=/gfs_landing1/dtac/loaderUtil
SCRIPT_PATH=${HOME_PATH}/script
LOG_PATH=${HOME_PATH}/logs
FEEDLIST=${SCRIPT_PATH}/feedlist/${PROGRAM_NAME%.*}.feedlist
LOG_PROCESS_PATH=${LOG_PATH}/LOG_PROCESS/$(date +'%Y%m%d')

if [ -z ${DATA_DATE} ]
then
  cal_date=$(grep ^${FEEDNAME}"|" ${FEEDLIST} | awk -F'|' '{print $9}')
  if [ "${cal_date}" == "NOT_SET" ]
  then
    DATA_DATE=$(date -d "- 0 day" +'%Y%m%d')
  else
    if [ ! -z ${cal_date} ] ;
    then
      DATA_DATE=$(date -d "${cal_date} day" +'%Y%m%d')
    fi
  fi
fi

DATA_MONTH=$(date -d "${DATA_DATE}" +'%Y%m')
CURRTIMESTAMP=$(date +'%Y%m%d%H%M%S')
LOG_PROCESS=${LOG_PROCESS_PATH}/${FEEDNAME}_${DATA_DATE}_${CURRTIMESTAMP}.log

list_file_move=${LOG_PATH}/${FEEDNAME}_${CURRTIMESTAMP}.txt

case ${cal_date} in
  (*day)
    BUSINESS_DATE=${DATA_DATE}
    ;;
  (*month)
    BUSINESS_DATE=${DATA_MONTH}
    ;;
esac

##################################################################################################
# MAIN PROGRAM
##################################################################################################

mkdir -p ${LOG_PROCESS_PATH}
if [ $? -ne 0 ];
then
  iecho "ERROR: Cannot create log directory (${LOG_PROCESS_PATH})"
  exit 8
else
  chmod 755 ${LOG_PROCESS_PATH}
fi

if [ $(grep -c ^${FEEDNAME}"|" ${FEEDLIST}) -ne 1 ];
then
  iecho "ERROR: job ${FEEDNAME} is duplicate or missing in feed config (${FEEDLIST})" | tee -a ${LOG_PROCESS} 2>&1
  exit 8
fi

SRC_DATA_FILENAME=$(grep ^${FEEDNAME}"|" ${FEEDLIST} | awk -F'|' '{print $2}' | sed 's/<YYYYMMDD>/'${DATA_DATE}'/g' | sed 's/<YYYYMM>/'${DATA_MONTH}'/g')
SRC_DATA_EXTNAME=$(grep ^${FEEDNAME}"|" ${FEEDLIST} | awk -F'|' '{print $3}')
SRC_CONTROL_EXTNAME=$(grep ^${FEEDNAME}"|" ${FEEDLIST} | awk -F'|' '{print $4}')
SRC_DATA_PATHNAME=$(grep ^${FEEDNAME}"|" ${FEEDLIST} | awk -F'|' '{print $5}' | sed 's/<YYYYMMDD>/'${DATA_DATE}'/g' | sed 's/<YYYYMM>/'${DATA_MONTH}'/g')
SRC_CONTROL_PATHNAME=$(grep ^${FEEDNAME}"|" ${FEEDLIST} | awk -F'|' '{print $6}' | sed 's/<YYYYMMDD>/'${DATA_DATE}'/g' | sed 's/<YYYYMM>/'${DATA_MONTH}'/g')
TGT_DATA_PATHNAME=$(grep ^${FEEDNAME}"|" ${FEEDLIST} | awk -F'|' '{print $7}' | sed 's/<YYYYMMDD>/'${DATA_DATE}'/g' | sed 's/<YYYYMM>/'${DATA_MONTH}'/g')
TGT_CONTROL_PATHNAME=$(grep ^${FEEDNAME}"|" ${FEEDLIST} | awk -F'|' '{print $8}' | sed 's/<YYYYMMDD>/'${DATA_DATE}'/g' | sed 's/<YYYYMM>/'${DATA_MONTH}'/g')
TYPE_MOVE_FILE=$(grep ^${FEEDNAME}"|" ${FEEDLIST} | awk -F'|' '{print $10}' | sed 's/<YYYYMMDD>/'${DATA_DATE}'/g' | sed 's/<YYYYMM>/'${DATA_MONTH}'/g')
# List files & Verify Config
if [ "${SRC_CONTROL_EXTNAME}" == "NOT_SET" ] || [ -z "${SRC_CONTROL_EXTNAME}" ]
then
  control_flag="N"

  ls ${SRC_DATA_PATHNAME}/${SRC_DATA_FILENAME}${SRC_DATA_EXTNAME} | awk -F"/" '{print $NF}' > ${list_file_move} 

  if [ "${SRC_DATA_FILENAME}" == "NOT_SET" ] || [ -z "${SRC_DATA_FILENAME}" ] || [ "${SRC_DATA_EXTNAME}" == "NOT_SET" ] || [ -z "${SRC_DATA_EXTNAME}" ] || [ "${SRC_DATA_PATHNAME}" == "NOT_SET" ] || [ -z "${SRC_DATA_PATHNAME}" ] || [ "${TGT_DATA_PATHNAME}" == "NOT_SET" ] || [ -z "${TGT_DATA_PATHNAME}" ]
  then
    verify_config_flag="FALSE"
  fi
else
  control_flag="Y"

  ls ${SRC_DATA_PATHNAME}/${SRC_DATA_FILENAME}${SRC_CONTROL_EXTNAME} | awk -F"/" '{print $NF}' > ${list_file_move}

  if [ "${SRC_DATA_FILENAME}" == "NOT_SET" ] || [ -z "${SRC_DATA_FILENAME}" ] || [ "${SRC_DATA_EXTNAME}" == "NOT_SET" ] || [ -z "${SRC_DATA_EXTNAME}" ] || [ "${SRC_DATA_PATHNAME}" == "NOT_SET" ] || [ -z "${SRC_DATA_PATHNAME}" ] || [ "${TGT_DATA_PATHNAME}" == "NOT_SET" ] || [ -z "${TGT_DATA_PATHNAME}" ] || [ "${SRC_CONTROL_EXTNAME}" == "NOT_SET" ] || [ -z "${SRC_CONTROL_EXTNAME}" ] || [ "${SRC_CONTROL_PATHNAME}" == "NOT_SET" ] || [ -z "${SRC_CONTROL_PATHNAME}" ] || [ "${TGT_CONTROL_PATHNAME}" == "NOT_SET" ] || [ -z "${TGT_CONTROL_PATHNAME}" ]
  then
    verify_config_flag="FALSE"
  fi
fi

count_file=`wc -l ${list_file_move} | awk '{print $1}'`
if [ -z ${count_file} ]
then
  count_file=0
fi

iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"   | tee -a ${LOG_PROCESS} 2>&1
iecho "             START PROCESS (${PROGRAM_NAME})"                               | tee -a ${LOG_PROCESS} 2>&1
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"   | tee -a ${LOG_PROCESS} 2>&1
iecho "INPUT PARAMETER"                                             | tee -a ${LOG_PROCESS} 2>&1
iecho "  FEED NANE           : ${FEEDNAME}"                         | tee -a ${LOG_PROCESS} 2>&1
iecho "  BUSINESS DATE       : ${BUSINESS_DATE}"                    | tee -a ${LOG_PROCESS} 2>&1
iecho "  LOG PROCESS         : ${LOG_PROCESS}"                      | tee -a ${LOG_PROCESS} 2>&1
iecho "  FEED CONFIG         : ${FEEDLIST}"                         | tee -a ${LOG_PROCESS} 2>&1
iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"   | tee -a ${LOG_PROCESS} 2>&1
iecho "FEED CONFIGURATION "                                         | tee -a ${LOG_PROCESS} 2>&1
iecho "  SRC_DATA_FILENAME   : ${SRC_DATA_FILENAME:-NOT_SET}"       | tee -a ${LOG_PROCESS} 2>&1
iecho "  SRC_DATA_EXTNAME    : ${SRC_DATA_EXTNAME:-NOT_SET}"        | tee -a ${LOG_PROCESS} 2>&1
iecho "  SRC_CONTROL_EXTNAME : ${SRC_CONTROL_EXTNAME:-NOT_SET}"     | tee -a ${LOG_PROCESS} 2>&1
iecho "  SRC_DATA_PATHNAME   : ${SRC_DATA_PATHNAME:-NOT_SET}"       | tee -a ${LOG_PROCESS} 2>&1
iecho "  SRC_CONTROL_PATHNAME: ${SRC_CONTROL_PATHNAME:-NOT_SET}"    | tee -a ${LOG_PROCESS} 2>&1
iecho "  TGT_DATA_PATHNAME   : ${TGT_DATA_PATHNAME:-NOT_SET}"       | tee -a ${LOG_PROCESS} 2>&1
iecho "  TGT_CONTROL_PATHNAME: ${TGT_CONTROL_PATHNAME:-NOT_SET}"    | tee -a ${LOG_PROCESS} 2>&1
iecho "  TYPE_MOVE_FILE		 : ${TYPE_MOVE_FILE:-NOT_SET}"    		| tee -a ${LOG_PROCESS} 2>&1
iecho "  COUNT DATA FILE     : ${count_file}"                       | tee -a ${LOG_PROCESS} 2>&1
iecho "--------------------------------------------------------------------------"  | tee -a ${LOG_PROCESS} 2>&1

# Verify Config
if [ "${verify_config_flag}" == "FALSE" ]
then
  iecho "ERROR: Please check feed config. Some require configuration values are missing" | tee -a ${LOG_PROCESS} 2>&1
  exit 8
fi

if [ ${count_file} -eq 0 ]
then
  iecho "WARNING: There is no file to move, please check the source file." | tee -a ${LOG_PROCESS} 2>&1
  exit 0
fi

#######################################
# DESCRIPTION  : Move file
#######################################

if [ ! -d ${TGT_DATA_PATHNAME} ];
then
  mkdir -p ${TGT_DATA_PATHNAME}
  if [ $? -ne 0 ];
  then
    iecho "ERROR: Cannot create ${TGT_DATA_PATHNAME}" | tee -a ${LOG_PROCESS} 2>&1
    exit 8
  else
    chmod 755 ${TGT_DATA_PATHNAME}
  fi
fi

if [ "${TYPE_MOVE_FILE}" == "MOVE" ] 
then 
move_flag=0
if [ "${control_flag}" == "Y" ]
then
  if [ ! -d ${TGT_CONTROL_PATHNAME} ];
  then
    mkdir -p ${TGT_CONTROL_PATHNAME}
    if [ $? -ne 0 ];
    then
      iecho "ERROR: Cannot create ${TGT_CONTROL_PATHNAME}" | tee -a ${LOG_PROCESS} 2>&1
      exit 8
    else
      chmod 755 ${TGT_CONTROL_PATHNAME}
    fi
  fi

  list_file_control=`cat ${list_file_move}`
  list_file_data=`cat ${list_file_move} | sed "s/${SRC_CONTROL_EXTNAME}/${SRC_DATA_EXTNAME}/g"`

  MoveDataFile "${list_file_data}"
  MoveControlFile "${list_file_control}"
else
  list_file_data=`cat ${list_file_move}`

  MoveDataFile "${list_file_data}"
fi

rm -f ${list_file_move}

if [ ${move_flag} -eq 1 ]
then
  echo "FAIL - move files"
  exit 8
else
  iecho "--------------------------------------------------------------------------"  | tee -a ${LOG_PROCESS} 2>&12>&1
  iecho "MOVE FILES SUCCESS" | tee -a ${LOG_PROCESS} 2>&1
  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"   | tee -a ${LOG_PROCESS} 2>&1
  echo  "OK|0 - Move file success."
  exit 0
fi

	elif [ "${TYPE_MOVE_FILE}" == "COPY" ] 
	then 
	copy_flag=0
		if [ "${control_flag}" == "Y" ]
		then
		  if [ ! -d ${TGT_CONTROL_PATHNAME} ];
		  then
			mkdir -p ${TGT_CONTROL_PATHNAME}
			if [ $? -ne 0 ];
			then
			  iecho "ERROR: Cannot create ${TGT_CONTROL_PATHNAME}" | tee -a ${LOG_PROCESS} 2>&1
			  exit 8
			else
			  chmod 755 ${TGT_CONTROL_PATHNAME}
			fi
		  fi

		  list_file_control=`cat ${list_file_move}`
		  list_file_data=`cat ${list_file_move} | sed "s/${SRC_CONTROL_EXTNAME}/${SRC_DATA_EXTNAME}/g"`

		  CopyDataFile "${list_file_data}"
		  CopyControlFile "${list_file_control}"
		
		  chmod 755 ${TGT_DATA_PATHNAME}/${file_name} 
		  chmod 755 ${TGT_CONTROL_PATHNAME}/${file_name} 
		else
		  list_file_data=`cat ${list_file_move}`

		  CopyDataFile "${list_file_data}"
		  chmod 755 ${TGT_DATA_PATHNAME}/${file_name} 
		fi

		rm -f ${list_file_move}

		if [ ${copy_flag} -eq 1 ]
		then
		  echo "FAIL - copy files"
		  exit 8
		else
		  iecho "--------------------------------------------------------------------------"  | tee -a ${LOG_PROCESS} 2>&12>&1
		  iecho "COPY FILES SUCCESS" | tee -a ${LOG_PROCESS} 2>&1
		  iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"   | tee -a ${LOG_PROCESS} 2>&1
		  echo  "OK|0 - copy file success."
		  exit 0
		fi
else
		iecho "ERROR: Please check feed config. Some require configuration values are missing" | tee -a ${LOG_PROCESS} 2>&1
		exit 8
fi

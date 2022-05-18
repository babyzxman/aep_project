#!/bin/ksh
. ~${LOGNAME}/EDW.cfg


############ Get Configuration file ##########

##### Get Configuration file #####
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

#  . ${ConfigPathVC}/VC_DB_CONFIG.conf

  ##### Get Configuration for MySQL
. ${TDENV}/EDW/CONF/MYSQL/MSQL_DB_CONFIG.conf


Func_Check_Jvm(){
LOOP_Check=0
while [ $LOOP_Check -lt ${TIME_RUN} ]
do
SQL_CHECK_JVM=(`$VSQL_PATH -At -c "
SELECT
    (NVL(SUM(EXTERNAL_MEMORY_KB), 0)/ 1024 / 1024)::DECIMAL(2)|| ' ' || TO_CHAR(NVL(SUM(EXTERNAL_MEMORY_KB), 0),'FM9,999,999,999')
FROM
    V_MONITOR.sessions ;"`)

if [ ${SQL_CHECK_JVM[0]} -gt 1${Limit_Memory} ]
then
    iecho "Warning: Don't Run Script Because Number Package JVM Over limit ${SQL_CHECK_JVM[1]} ."
    sleep 0
    let LOOP_Check=LOOP_Check+1
else 
    return 0
fi
done

return 9
}


#MAIN   Export_MTD_ANAPLAN_DTAC.sh Export_IFRS15_NEW_SBSCRPN.sh
File_SQL="/gfs_landing1/dtac/Outbound_Process/EDW/Scripts/TD/Outbound/Export_IFRS15_NEW_SBSCRPN.sh"
Check_Privacy=`grep -i "DTPVTB.SECUREACCESS" ${File_SQL} |wc -l`

if [ $Check_Privacy -gt 0 ]
then
    Func_Check_Jvm  
fi

RETURN_CODE=$?

if [ $RETURN_CODE -gt 0 ]
then
    iecho "ERR: Don't Run Script Because Number Package JVM Over limit ${SQL_CHECK_JVM[1]}."
    return 9
fi

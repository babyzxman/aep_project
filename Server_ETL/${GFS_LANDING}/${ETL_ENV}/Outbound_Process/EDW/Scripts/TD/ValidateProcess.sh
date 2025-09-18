#!/bin/ksh
##################################################################################################
# SCRIPT NAME : ValidateProcess.sh
# DESCRIPTION : Shell script for Validate Process Daily before run Semantic monthly
# AUTHOR      : Sompol
# CREATED DATE: 28/07/2010
# USAGE       :
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
# 2010-07-28 : Limp Bizkit - First creation
# CHANGED REVISION
# 2012-10-05 : Thanapol Palakadit - Increase update_time both process status 0 and 99
# 2016-08-15 :  Piyanat K.             - FixIM216261-Updated conmand : chknum=`echo  ${Chk_Mnth_Durn}*7  |bc`
#
##################################################################################################


############ Get Varible Parameter ##########
. ~${LOGNAME}/EDW.cfg

##### Get Configuration file #####
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc


#########################
GetDaysInMonth()
{
  inputperd=$1

  typeset -Z4 perdyear=`echo ${inputperd} | cut -c1-4`
  typeset -Z2 perdmnth=`echo ${inputperd} | cut -c6-7`

  typeset -Z2 ndays

  case ${perdmnth} in
    01) ndays=31 ;;
    02) ndays=28 ; [ $(expr ${perdyear} % 4) -eq 0 ] && ndays=29 ;; # already validate leap year
    03) ndays=31 ;;
    04) ndays=30 ;;
    05) ndays=31 ;;
    06) ndays=30 ;;
    07) ndays=31 ;;
    08) ndays=31 ;;
    09) ndays=30 ;;
    10) ndays=31 ;;
    11) ndays=30 ;;
    12) ndays=31 ;;
     *) echo "ERR: invalid month values (${perdmnth})"; return 1 ;;
  esac

  echo ${ndays}
}



MonthAdd()
{
  typeset inputdate=$1
  typeset ndaysadd=$2


  typeset -Z4 returnyear=`echo ${inputdate} | cut -c1-4`
  typeset -Z2 returnmnth=`echo ${inputdate} | cut -c5-6`



 dayloop=1

  while [ ${dayloop} -le ${ndaysadd} ]
  do


        returnmnth=`expr ${returnmnth} - 1`
        if [ ${returnmnth} -eq 0 ]
        then
          returnmnth=12
          returnyear=`expr ${returnyear} - 1`
        fi

      let dayloop=dayloop+1

  done

  echo "${returnyear}-${returnmnth}"
}


PrintUsage()
{
  echo "Case Validate Semantic Process "
  echo "usage: $0  <PROCESS NAME> [Businessdate]"
  echo "parameter:"
  echo "PROCESSNAME         :PROCESS NAME"
  echo "END_OF_MONTH      :END_OF_MONTH  (Format YYYY-MM-DD)"
  echo "Case Validate Before Run Other Process"
  echo "usage: $0  <VALIDATE NAME> [DATE] (VALDATE FLAG)"
  echo "parameter:"
  echo "VALIDATE NAME      :VALIDATE NAME"
  echo "DATE                     :DATE  (Format YYYYMMDD)"
  echo "d or c                     :VALIDATE DAILY PROCESS OR CYCLE PROCESS"
}


if [ $# -lt 2 ]
then
  PrintUsage
  exit 0
else
  PROCESS_NAME=$1
  END_OF_MONTH=$2
  V_FLAG=$3

  if [ "z${V_FLAG}" != "z"  ]
  then
     Eyear=`echo ${END_OF_MONTH}|cut -c1-4    `
     Emonth=`echo ${END_OF_MONTH}|cut -c5-6    `
     END_OF_MONTH=`MonthAdd ${Eyear}${Emonth} 1`
     END_OF_MONTH="${END_OF_MONTH}-"`GetDaysInMonth ${END_OF_MONTH}`
  fi

fi


#################### MAIN ####################


LOGFILE=${LOGFILE:-${TDENV}/EDW/LOG/TD/ValidateProcess_${PROCESS_NAME}.log}
LogTemp=${TempPath}/ValidateProcess_${PROCESS_NAME}.log

CTLFWDB=`grep ctlfw\| ${ConfigPath}/Database_Configuration.cfg | grep -v ^# | cut -f3 -d'|'`

#### Step Chk Process for Validate ####

tempfile=${TempPath}/validate_mnth_${PROCESS_NAME}.`date +%Y%m%d%H%M%S`.$$.$RANDOM

#  SCRIPT=`echo " select     trim(MNTH_VLD.MNTH_PROC)||'|'||
# 										   trim(MNTH_VLD.DAIL_PROC)||'|'||
# 											trim(MNTH_VLD.MNTH_DURN)||'|'||
# 											trim(MNTH_VLD.FLAG) AS ''
#                  from ${CTLFWDB}.CTLFW_MNTHLY_VLD MNTH_VLD
#                  where MNTH_VLD.MNTH_PROC = '${PROCESS_NAME}' and trim(MNTH_VLD.FLAG)='Y' ;"`

#  SCRIPT=`echo " select     trim(MNTH_VLD.MNTH_PROC)||'|'||
# 										   trim(MNTH_VLD.DAIL_PROC)||'|'||
# 											MNTH_VLD.MNTH_DURN||'|'||
# 											trim(MNTH_VLD.FLAG) AS ''
#                       from ${DB_CONTROL}.CTLFW_MNTHLY_VLD MNTH_VLD
#                  where MNTH_VLD.MNTH_PROC = '${PROCESS_NAME}' and trim(MNTH_VLD.FLAG)='Y' ;"`

 # 2025-08-17
 SCRIPT=`echo " select     trim(MNTH_VLD.MNTH_PROC)||'|'||
										   trim(MNTH_VLD.DAIL_PROC)||'|'||
											trim(MNTH_VLD.MNTH_DURN)||'|'||
											trim(MNTH_VLD.FLAG) AS 'output'
                 from ${CTLFWDB}.CTLFW_MNTHLY_VLD MNTH_VLD
                 where MNTH_VLD.MNTH_PROC = '${PROCESS_NAME}' and trim(MNTH_VLD.FLAG)='Y' ;"`


  # 2025-08-17
  #. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${tempfile}" -lf "${LogTemp}"

  # 2025-08-17
  # change to database mysql
  . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "${SCRIPT}" -ef "${tempfile}" -lf "${LogTemp}"



  if [ $? -ne 0 ]
  then

    iecho "ERR: Can't check Validate Process " | tee -a ${LOGFILE}
    return 1

  fi

  getvalidate=`wc -l ${tempfile} |awk '{print $1}'`

  if [ ${getvalidate} -eq 0 ]
  then
    rm ${tempfile}
    return 0
  fi

  #echo ${getvalidate}
  #cat ${tempfile}


  SMonth=`echo ${END_OF_MONTH}|cut -c1-4,6-7`

  Flagerr=0

  cat ${tempfile}|
  while read tmp
  do

  	Process_Dail=`echo ${tmp}|awk -F"|" '{print $2}'`
  	Chk_Mnth_Durn=`echo ${tmp}|awk -F"|" '{print $3}'`
 	Chk_Mnth_Durn=${Chk_Mnth_Durn:-1}
  	let Def_Mnth_Durn=Chk_Mnth_Durn-1


   chknumdate=${TempPath}/validate_mnth_chknum.`date +%Y%m%d%H%M%S`.$$.$RANDOM

  	STARTDATE=`MonthAdd ${SMonth} ${Def_Mnth_Durn}`
  	STARTDATE="${STARTDATE}-01"

  	 iecho "INF: Validate Process ${Process_Dail} in Period ${STARTDATE} TO ${END_OF_MONTH}"| tee -a ${LOGFILE}

  	 SCRIPT=`echo " select   (DATE'${END_OF_MONTH}' - DATE'${STARTDATE}' ) +1 AS ''
              ;"`

  . ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${chknumdate}" -lf "${LogTemp}"

        if [ $? -ne 0 ]
        then

           iecho "ERR: Can't check Validate Process " | tee -a ${LOGFILE}
           return 1

        fi

    chknum=`cat  ${chknumdate}`
    #echo ${chknum}

    char_process=`echo ${Process_Dail}|wc -c|awk '{print $1-1}' `
    type_process=`echo ${Process_Dail}|cut -c${char_process}`

      V_FLAG=${V_FLAG:-"xxx"}
      CONDITION=`echo ""`

      if [ ${V_FLAG} = "c" ]||[ ${type_process} = "C" ]
      then
        #chknum=`echo ${Chk_Mnth_Durn}*7 |bc`
	chknum=`echo “${Chk_Mnth_Durn}*7” |bc`
        CONDITION=`echo "and extract(day from GREG_DT_DT  ) in ('04','08','12','16','20','24','28') "`
      fi

    iecho "INF: Process ${Process_Dail} in duration have ${chknum} day" | tee -a ${LOGFILE}

    # SCRIPT=`echo "select count(*) AS ''
    #                        from
    #                          (select * from (
    #                            select st.process_name ,st.process_id ,st.businessdate,st.process_state,trim(TO_CHAR(CAST (st.update_date as date ), 'YYYYMMDD'))||st.update_time as st_dt
    #                            ,row_number() over  (partition by    st.process_name ,st.businessdate,st.process_state order by  st.update_date   desc, st.update_time  desc ) AS ROW_NUMB
    #                            from ${DB_CONTROL}.ctlfw_process_id_hist  st
    #                            where st.process_name = '${Process_Dail}'
    #                                      and st.process_state = '0' and st.businessdate between date'${STARTDATE}' and date'${END_OF_MONTH}'
    #                           -- qualify row_number() over  (partition by    st.process_name ,st.businessdate,st.process_state order by  st.update_date   desc, st.update_time  desc )=1
    #                          ) T
    #                          where T.ROW_NUMB=1
    #                          ) startprocess
    #                         INNER JOIN
    #                          (select * from (
    #                            select en.process_name ,en.process_id ,en.businessdate,en.process_state,trim(TO_CHAR(CAST (en.update_date as date), 'YYYYMMDD'))||en.update_time as en_dt
    #                            ,row_number() over  (partition by    en.process_name  ,en.businessdate,en.process_state order by  en.update_date   desc, en.update_time   desc ) AS ROW_NUMB
    #                            from ${DB_CONTROL}.ctlfw_process_id_hist en
    #                            where en.process_name = '${Process_Dail}'
    #                                      and en.process_state = '99' and en.businessdate between date'${STARTDATE}' and date'${END_OF_MONTH}'
    #                           -- qualify row_number() over  (partition by    en.process_name  ,en.businessdate,en.process_state order by  en.update_date   desc, en.update_time   desc )=1
    #                           ) T
    #                          where T.ROW_NUMB=1
    #                           ) endprocess
    #                           ON startprocess.process_name = endprocess.process_name and
    #                           startprocess.process_id = endprocess.process_id   and
    #                           startprocess.businessdate = endprocess.businessdate
    #                             ;"`

    # 2025-08-17
    # change to database mysql
    SCRIPT=`echo "select count(*) AS 'output'
                  from
                  (
                      select
                        st.process_name , st.process_id , st.businessdate, st.process_state,
                        CONCAT(DATE_FORMAT(st.update_date,'%Y%m%d'),' ',DATE_FORMAT(st.update_time,'%H:%i:%S')) as  st_dt
                      from
                        ${CTLFWDB}.CTLFW_PROCESS_ID_HIST st
                      where
                        st.process_name = '${Process_Dail}'
                        and st.process_state = '0'
                        and st.businessdate between date'${STARTDATE}' and date'${END_OF_MONTH}'
                      order by st.update_date desc, st.process_name , st.businessdate, st.process_state limit 1
                  ) startprocess
                  INNER JOIN (
                      select
                        en.process_name , en.process_id , en.businessdate, en.process_state,
                          CONCAT(DATE_FORMAT(en.update_date,'%Y%m%d'),' ',DATE_FORMAT(en.update_time,'%H:%i:%S')) as  en_dt
                      from
                        ${CTLFWDB}.CTLFW_PROCESS_ID_HIST en
                      where
                        en.process_name = '${Process_Dail}'
                        and en.process_state = '99'
                        and en.businessdate between date'${STARTDATE}' and date'${END_OF_MONTH}'
                      order by en.update_date desc, en.process_name , en.businessdate, en.process_state limit 1
                  ) endprocess
                  ON
                      startprocess.process_name = endprocess.process_name
                  and startprocess.process_id   = endprocess.process_id
                  and startprocess.businessdate = endprocess.businessdate;"`


  # . ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${chknumdate}" -lf "${LogTemp}"
  # 2025-08-17
  # change to database mysql
  . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "${SCRIPT}" -ef "${chknumdate}" -lf "${LogTemp}"


        if [ $? -ne 0 ]
        then

           iecho "ERR: Can't check Process in ctlfw_process_id_hist Validate Process " | tee -a ${LOGFILE}
           return 1

        fi
    #echo ${SCRIPT}
     chknumfinish_proc=`cat  ${chknumdate}`

      iecho "INF: Check Process ${Process_Dail} in ctlfw_process_id_hist finish ${chknumfinish_proc} day" | tee -a ${LOGFILE}


     UVREDW=`grep ^semantic\| ${CONFIG_PATH}/Database_Configuration.cfg|cut -f7 -d'|'`

     if [ ${chknum} -ne ${chknumfinish_proc} ]
     then
         iecho "ERR: Check Validate Process Fail " | tee -a ${LOGFILE}


          #  SCRIPT=`echo "select    coalesce(date_Process.GREG_DT_DT::VARCHAR(30),'')||'|'|| coalesce(trim(process.process_name),'')||'|'||coalesce(process.st_businessdate::VARCHAR(30),'')||'|'||coalesce(process.st_dt ,'')  ||'|'||coalesce(process.en_dt,'') AS ''
          #                     from ( select  GREG_DT_DT from   ${UVREDW}.GEOG_CLDR
          #                           where GREG_DT_DT between date'${STARTDATE}' and date'${END_OF_MONTH}'    ${CONDITION}   ) date_process
          #                           left join
          #                    (
          #                  select startprocess.process_name,startprocess.st_businessdate,endprocess.en_businessdate ,startprocess.st_dt   ,endprocess.en_dt
          #                  from
          #                    (select * from (
          #                      select st.process_name ,st.process_id ,st.businessdate as st_businessdate,st.process_state,trim(TO_CHAR(CAST(st.update_date as date), 'YYYYMMDD'))||' '||TO_CHAR(st.update_time, '99:99:99' ) as st_dt
          #                      ,row_number() over  (partition by    st.process_name ,st.businessdate,st.process_state order by  st.update_date   desc ) AS ROW_NUMB
          #                      from ${DB_CONTROL}.ctlfw_process_id_hist  st
          #                      where st.process_name = '${Process_Dail}'
          #                                and st.process_state = '0' and st.businessdate between date'${STARTDATE}' and date'${END_OF_MONTH}'
          #                     -- qualify row_number() over  (partition by    st.process_name ,st.businessdate,st.process_state order by  st.update_date   desc )=1
          #                     ) T
          #                     where T.ROW_NUMB=1
          #                    ) startprocess
          #                   LEFT JOIN
          #                    (select * from (
          #                      select en.process_name ,en.process_id ,en.businessdate as  en_businessdate,en.process_state,trim(TO_CHAR(CAST(en.update_date as date), 'YYYYMMDD'))||' '||TO_CHAR(en.update_time, '99:99:99' ) as en_dt
          #                      ,row_number() over  (partition by    en.process_name  ,en.businessdate,en.process_state order by  en.update_date   desc ) AS ROW_NUMB
          #                      from ${DB_CONTROL}.ctlfw_process_id_hist en
          #                      where en.process_name = '${Process_Dail}'
          #                                and en.process_state = '99' and en.businessdate between date'${STARTDATE}' and date'${END_OF_MONTH}'
          #                     -- qualify row_number() over  (partition by    en.process_name  ,en.businessdate,en.process_state order by  en.update_date   desc )=1
          #                     ) T
          #                     where T.ROW_NUMB=1
          #                     ) endprocess
          #                     ON startprocess.process_name = endprocess.process_name and
          #                     startprocess.process_id = endprocess.process_id   and
          #                     startprocess.st_businessdate = endprocess.en_businessdate             )               process
          #                     on date_process.GREG_DT_DT = PROCESS.st_businessdate
          #                     where PROCESS.st_businessdate is null or PROCESS.en_businessdate is null
          #                     order by date_Process.GREG_DT_DT   ;"`

    # 2025-08-17
    # change to database mysql
           SCRIPT=`echo " select
                                concat(concat(coalesce(DATE_FORMAT(date_process.GREG_DT_DT,'%Y-%m-%d'),''),'|',coalesce(trim(process.process_name),''),'|',coalesce(DATE_FORMAT(process.st_businessdate,'%Y-%m-%d'),'')),'|',CONVERT(coalesce(process.st_dt,'') USING utf8mb4),'|',CONVERT(coalesce(process.en_dt,'') USING utf8mb4)) AS 'output'
                          from (
                                  select
                                      GREG_DT_DT
                                  from
                                      ${CTLFWDB}.GEOG_CLDR
                                  where
                                    GREG_DT_DT between date'${STARTDATE}'
                                  and date'${END_OF_MONTH}'
                                  ${CONDITION}
                          ) date_process
                          left join (
                                      select
                                          startprocess.process_name
                                          ,startprocess.st_businessdate
                                          ,endprocess.en_businessdate
                                          ,startprocess.st_dt
                                          ,endprocess.en_dt
                                      from
                                      (
                                                select
                                                    st.process_name
                                                    ,st.process_id
                                                    ,st.businessdate as st_businessdate
                                                    ,st.process_state
                                                    ,CONCAT(DATE_FORMAT(st.update_date,'%Y%m%d'),' ',DATE_FORMAT(st.update_time,'%H:%i:%S')) as  st_dt
                                                from
                                                  ${CTLFWDB}.CTLFW_PROCESS_ID_HIST st
                                                where
                                                  st.process_name = '${Process_Dail}'
                                                  and st.process_state = '0'
                                                  and st.businessdate between date'${STARTDATE}' and date'${END_OF_MONTH}'
                                                order by st.update_date desc, st.process_name , st.businessdate, st.process_state limit 1
                                      ) startprocess
                                      LEFT JOIN (
                                                select
                                                    en.process_name
                                                    ,en.process_id
                                                    ,en.businessdate as en_businessdate
                                                    ,en.process_state
                                                    ,CONCAT(DATE_FORMAT(en.update_date,'%Y%m%d'),' ',DATE_FORMAT(en.update_time,'%H:%i:%S')) as  en_dt
                                                from
                                                  ${CTLFWDB}.CTLFW_PROCESS_ID_HIST en
                                                where
                                                  en.process_name = '${Process_Dail}'
                                                  and en.process_state = '99'
                                                  and en.businessdate between date'${STARTDATE}' and date'${END_OF_MONTH}'
                                                order by en.update_date desc, en.process_name , en.businessdate, en.process_state limit 1
                                              ) endprocess
                                              ON
                                                  startprocess.process_name = endprocess.process_name
                                              and startprocess.process_id = endprocess.process_id
                                              and startprocess.st_businessdate = endprocess.en_businessdate
                                      ) process
                                      on
                                          date_process.GREG_DT_DT = process.st_businessdate
                          where
                              process.st_businessdate is null
                          or process.en_businessdate is null
                          order by date_process.GREG_DT_DT;"`




        #  . ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${chknumdate}" -lf "${LogTemp}"
        # 2025-08-17
        # change to database mysql
         . ${MasterBteq} -db "${DB}" -md "mysql_command" -cm "${SCRIPT}" -ef "${chknumdate}" -lf "${LogTemp}"

        if [ $? -ne 0 ]
        then

           iecho "ERR: Can't check DATE Fail in Validate Process " | tee -a ${LOGFILE}
          # echo ${LogTemp}
           return 1

        fi

        cat  ${chknumdate}|
        while read tmp
        do
         iecho "ERR: Fail IN ${tmp}"  | tee -a ${LOGFILE}

         done
         Flagerr=1
     fi


  done

   rm ${chknumdate}
   rm ${tempfile}
   rm ${LogTemp}

   return ${Flagerr}

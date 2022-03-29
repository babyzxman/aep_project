#!/bin/bash
# cd 
# shopt -s expand_aliases
# alias vsql='vsql -h host.docker.internal -U dbadmin'
# cd /landing1/dtac-dev/MigrateOutbound/EDW/Scripts/TD
#function run script
runscript(){
OutboundPath='Outbound'

    #set value variable
    Table_Names="$1"
    businessdate="$2"
    run_skip="$3"
    Process_Name="$4"
    lot_path="$5"

    #check config run or skip process
    case "${run_skip}" in
        RUN*)
            #echo $run_skip
            #echo $busin
            #echo "[$lot_path]"
            if [ -f "${OutboundPath}/Export_${Table_Names}.sh" ];
            then
                echo "               [$(date +%Y-%m-%d)][$(date +%H:%M:%S)] RUN  PROCESS ----> ${Process_Name}                     "
                ksh Master_Export_Outbound.sh -pn ${Process_Name} -bd $busin > $lot_path/${Process_Name}.txt 2>&1 &
                sleep 3
                return 3
            elif [ -f "${OutboundPath}/Export_${Table_Names}.sql" ];
            then
                echo "               [$(date +%Y-%m-%d)][$(date +%H:%M:%S)] RUN  PROCESS ----> ${Process_Name}                     "
                ksh Master_Export_Outbound.sh -pn ${Process_Name} -bd $busin > $lot_path/${Process_Name}.txt 2>&1 &
                sleep 3
                return 3
            fi
            ;;
        SKIP*)
            echo "               [$(date +%Y-%m-%d)][$(date +%H:%M:%S)] SKIP PROCESS ----> ${Process_Name}                     "
            return 0
            ;;
        *)
            return 0
            ;;
        esac
}

i=0
echo "*****************************************************************************"
echo "                               START RUN PROCESS                             "

if [ $# -gt 0 ]
then
    munti=$1
else 
    munti=5
fi

#loop run process
vsql -At -c  "SELECT /*+label(outbound_script)*/ NVL(T_Tblname,'') FROM DTPVTL.CTLFW_Process" | while read Table_Names
do
    #read process name
    Process_Name=`vsql -At -c  "SELECT Process_Name FROM DTPVTL.CTLFW_Process Where T_Tblname = '${Table_Names}'"`

    #read business date config and run or skip script
    busin=`cat businessdaterun.csv|grep "$Process_Name" |cut -d, -f2`
    run_skip=`cat businessdaterun.csv|grep "$Process_Name" |cut -d, -f3`
    lot_numb=`cat businessdaterun.csv|grep "$Process_Name" |cut -d, -f4`

    #set path lot 1,2,3
    case "${lot_numb}" in 
        1*)
            lot_path="Errorlog/lot1"
            ;;

        2*)
            lot_path="Errorlog/lot2"
            ;;
        3*)
            lot_path="Errorlog/lot3"
            ;;
        *)
            lot_path="Errorlog"
            ;;
    esac
    
    #call function
    runscript $Table_Names $busin $run_skip $Process_Name $lot_path
    if [ $? -eq 3 ]
    then
        let i=i+1
    fi
    #echo $i
    #set munti run script
    if (( $i%$munti == 0))
    then
        wait
    fi
done
    wait
    #ksh auto_run_masster_check_unit_test.sh
    #wait
    #ksh list.list
    #wait
    #ksh list.list2
    #wait
    #ksh list.list3
    #wait
    ksh list_UT.list
    wait
    echo "                             SUCCESS RUN PROCESS                             "
    echo "*****************************************************************************"

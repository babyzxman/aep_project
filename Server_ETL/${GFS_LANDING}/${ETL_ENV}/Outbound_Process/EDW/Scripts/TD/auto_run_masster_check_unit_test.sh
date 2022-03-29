#!/bin/ksh

. ~${LOGNAME}/EDW.cfg
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc
awk 'NR>1' businessdaterun.csv | while read x
do 
    Process_Name=`echo $x | cut -d, -f1`
    lot_numb=`echo $x | cut -d, -f4`
    bu_date=`echo $x | cut -d, -f2`
    case "${lot_numb}" in 
         #1*)
          #  iecho "$Process_Name is running"
           # ksh Master_Check_Unit_Test.sh -pn ${Process_Name} -bd ${bu_date} > Unit_Test/lot1/${Process_Name}.txt 2>&1 
            #;;

        # 2*) 
         #    iecho "$Process_Name is running"
          #   ksh Master_Check_Unit_Test.sh -pn ${Process_Name} -bd ${bu_date} > Unit_Test/lot2/${Process_Name}.txt 2>&1
           #  ;;
         3*)
              iecho "$Process_Name is running"
             ksh Master_Check_Unit_Test.sh -pn ${Process_Name} -bd ${bu_date} > Unit_Test/lot3/${Process_Name}.txt 2>&1
            ;;
        *)
            iecho "Skip"
            ;;
    esac
   
    wait
done

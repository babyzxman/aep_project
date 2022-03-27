#!/bin/bash
if [ $# -gt 0 ]
then
    daterun=$1
    while true
    do
        datetime=`date "+%H%M"`
        if [ $datetime -gt $daterun ]
        then 
            nohup ksh auto_run_process.sh 1 &
            exit 1
        fi
        # echo "1"
        sleep 1800
    done
else 
    daterun=2200
    while true
    do
        datetime=`date "+%H%M"`
        if [ $datetime -gt $daterun ]
        then 
            nohup ksh auto_run_process.sh 1 &
            exit 1
        fi
        # echo "1"
        sleep 1800
    done
fi

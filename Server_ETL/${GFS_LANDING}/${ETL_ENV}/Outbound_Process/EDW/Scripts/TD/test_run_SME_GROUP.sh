#!/bin/bash
 while true
    do
        ksh Master_Export_Outbound.sh -pn P_OB_SME_GROUP_M -bd 20201031 > test_run_SME_GROUP/P_OB_SME_GROUP_M_$(date '+%Y%m%d_%H%M').txt 2>&1  &
        #echo "from" > test_run_SME_GROUP/P_OB_SME_GROUP_M_$(date '+%Y%m%d_%H%M').txt 2>&1
        sleep 3600
    done
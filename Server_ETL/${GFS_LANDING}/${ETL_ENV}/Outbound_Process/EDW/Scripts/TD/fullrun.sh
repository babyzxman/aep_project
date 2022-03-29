#!/bin/bash
PC_Name=('P_OB_CBS_CRLMT_MAX_DTAC_BUSS_C'
'P_OB_CBS_CRLMT_MAX_DTAC_INDI_C'
'P_OB_CBS_CRLMT_MAX_DTN_BUSS_C'
'P_OB_CBS_CRLMT_MAX_DTN_INDI_C'
'P_OB_CBS_CR_SEG_DTAC_BUSS_C'
'P_OB_CBS_CR_SEG_DTAC_INDI_C'
'P_OB_CBS_CR_SEG_DTN_BUSS_C'
'P_OB_CBS_CR_SEG_DTN_INDI_C'
'P_OB_CBS_DUNNING_GRP_DTAC_C'
'P_OB_CBS_DUNNING_GRP_DTN_C'
'P_OB_CORP_USG_REVN_CUST_M'
'P_OB_DAIL_NPS_SURVEY_D'
'P_OB_DAIL_NPS_SURVEY_NTWK_D'
'P_OB_MNTH_ANAPLAN_DTAC_M'
'P_OB_MNTH_ANAPLAN_DTN_M'
'P_OB_MNTH_INV_HIST_M'
'P_OB_MNTH_PMT_HIST_M'
'P_OB_MNTH_TRAFFICBYBAND_DTAC_M'
'P_OB_MNTH_TRAFFICBYBAND_DTN_M'
'P_OB_MTD_ANAPLAN_DTAC_D'
'P_OB_MTD_ANAPLAN_DTN_D'
'P_OB_SME_GROUP_M'
'P_OB_SME_SUBSCRIBER_M'
)

len=${#PC_Name[@]}

for (( i=0; i<$len; i++ )); do

    ./Master_Export_Outbound.sh -pn "${PC_Name[$i]}" -bd 20200701  > Errorlog/"${PC_Name[$i]}"".txt" 2>&1 &
    echo "_______________[ LOADING...]_______________|"
    echo -e "${PC_Name[$i]}"
    echo "___________________________________________|"
    let i=i+1
    
    ./Master_Export_Outbound.sh -pn "${PC_Name[$i]}" -bd 20200701 > Errorlog/"${PC_Name[$i]}"".txt" 2>&1 &
    echo "_______________[ LOADING...]_______________|"
    echo -e "${PC_Name[$i]}"
    echo "___________________________________________|"
    let i=i+1

    ./Master_Export_Outbound.sh -pn "${PC_Name[$i]}" -bd 20200701 > Errorlog/"${PC_Name[$i]}"".txt" 2>&1 &
    echo "_______________[ LOADING...]_______________|"
    echo -e "${PC_Name[$i]}"
    echo "___________________________________________|"
    let i=i+1

    ./Master_Export_Outbound.sh -pn "${PC_Name[$i]}" -bd 20200701 > Errorlog/"${PC_Name[$i]}"".txt" 2>&1 &
    echo "_______________[ LOADING...]_______________|"
    echo -e "${PC_Name[$i]}"
    echo "___________________________________________|"
    let i=i+1

    ./Master_Export_Outbound.sh -pn "${PC_Name[$i]}" -bd 20200701 > Errorlog/"${PC_Name[$i]}"".txt" 2>&1 &
    echo "_______________[ LOADING...]_______________|"
    echo -e "${PC_Name[$i]}"
    echo "___________________________________________|"
    let i=i+1

    ./Master_Export_Outbound.sh -pn "${PC_Name[$i]}" -bd 20200701 > Errorlog/"${PC_Name[$i]}"".txt" 2>&1 &
    echo "_______________[ LOADING...]_______________|"
    echo -e "${PC_Name[$i]}"
    echo "___________________________________________|"
    wait

    echo "- - - - - - - - - - - - - - - - - - - - - -"
    echo "                  SUCCESS                  "
    echo "- - - - - - - - - - - - - - - - - - - - - -"

done

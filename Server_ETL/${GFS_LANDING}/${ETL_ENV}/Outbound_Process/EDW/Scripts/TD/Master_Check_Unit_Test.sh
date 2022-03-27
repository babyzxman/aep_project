#!/bin/ksh
. ~${LOGNAME}/EDW.cfg
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc
Skip=0
PN_SPECIAL=( "P_OB_CMS_PRSM_TXN_D" "P_OB_DAIL_CSHCARD_NOT_ALLC_D" "P_OB_DAIL_CSHCARD_PNDG_GRN_D" "P_OB_DIM_SUBR_STG_SEG_M" "P_OB_DIM_SUBR_STG_SEG_PO_M" "P_OB_IFRS15_CHNG_SBSCRPN_D" "P_OB_IFRS15_NEW_SBSCRPN_D" "P_OB_IFRS15_UPD_BLOCK_DT_D" "P_OB_BM_INSR_RWRD_M" "P_OB_BM_FRM_REVN_M" "P_OB_BM_FRM_REVN_M" "P_OB_BM_INSR_RWRD_M" "P_OB_ALRT_DRHY_CC_BEF_D"
    "P_OB_PP_BM_ARPU_M" "P_OB_SMS_LONRO_BONUS_12M_M" "P_OB_SIM_EXPR_D" "P_OB_SMS_LONRO_BONUS_M" "P_OB_SME_SALESMAN_M" "P_OB_WIFI_INSTALLMENT_DET_D" "P_OB_TELP_REGS_D"
    "P_OB_PDE_POP_D" "P_OB_DNA_CUST_PROF_D" "P_OB_DTN_NUM_RET_W" "P_OB_BI_IRTAPOUT_D" "P_OB_CMP_DYNAMIC_PROF_D" "P_OB_SIM_REPC_MENT_D" "P_OB_BI_POSTPAID_ACCOUNT_C"
    "P_OB_PKG_MAST_CMP_D" "P_OB_BI_PP2PO_DYNAMIC_CL_D")
PN_SPECIAL_PATH=("/gfs_landing1/OUTPUT/DRS/PROSERM/" "/gfs_landing1/OUTPUT/USERDATA/ALLC_CARD/" "/gfs_landing1/OUTPUT/USERDATA/ALLC_CARD/" "/gfs_landing1/OUTPUT/CMPGN/CRISIS/SEGMENT/" "/gfs_landing1/OUTPUT/CMPGN/CRISIS/SEGMENT/" "/gfs_landing1/OUTPUT/IFRS15/" "/gfs_landing1/OUTPUT/IFRS15/" "/gfs_landing1/OUTPUT/IFRS15/" "/gfs_landing1/OUTPUT/DTAC_REWARD/REGS_LIFECARE/" "/gfs_landing1/OUTPUT/DTAC_REWARD/DVC_BONS/" "/gfs_landing1/OUTPUT/DTAC_REWARD/DVC_BONS/" "/gfs_landing1/OUTPUT/DTAC_REWARD/REGS_LIFECARE/" "/gfs_landing1/OUTPUT/DR_HAPPY/20201101/"
    "/gfs_landing1/OUTPUT/DTAC_REWARD/CMPGN/" "/gfs_landing1/OUTPUT/SMSC/" "/gfs_landing1/OUTPUT/SIM_EXPR/20210125/"
    "/gfs_landing1/OUTPUT/SMSC/" "/gfs_landing1/OUTPUT/USERDATA/SME/" "/gfs_landing1/OUTPUT/USERDATA/WIFI_INSTALLMENT/" "/gfs_landing1/OUTPUT/OUTBOUND/TELEPHONE/"
    "/gfs_landing1/OUTPUT/MNP/20200930/" "/gfs_landing1/OUTPUT/DNA/" "/gfs_landing1/OUTPUT/OUTBOUND/MNP_NumberReturn/"
    "/gfs_landing1/OUTPUT/GFA/RA/" "/gfs_landing1/OUTPUT/CMP/DYNAMIC_PROFILE/" "/gfs_landing1/OUTPUT/OUTBOUND/SIM_Replacement/" "/gfs_landing1/OUTPUT/GFA/RA/"
    "/gfs_landing1/OUTPUT/CMP/PKG_MASTER/" "/gfs_landing1/OUTPUT/CBS/DUNNING/DTN/DYNAMIC_CL/20210131/")
PN_SPECIAL_FILE=("CMS_ProsermTransaction_20210109.txt" "CSHCARD_NOT_ALLC_20200701.txt" "CSHCARD_PENDING_GRN_20200701.txt" "dim_subr_stg_seg.txt" "dim_subr_stg_seg_po.txt" "20200701_IFRS15_CHANGE_SUBSCRIPTION.TXT" "20200701_IFRS15_NEW_SUBSCRIPTION.TXT" "20200701_IFRS15_UPDATE_BLOCK_DATE.TXT" "BM_INSR_RWRD_20210104_2159.txt" "BM_FRM_REVN_20210104.txt" "BM_FRM_REVN_20210105.txt" "BM_INSR_RWRD_20210105_1309.txt" "alrt_nwsb_cc_bef_20201101.txt"
    "202101_PP_BM_ARPU.txt" "SMS_DAT_SAVING_20210202_1000_001.dat" "SIM_EXPIRE_20210125.txt" "SMS_DAT_SAVING_20210111_1000_001.dat" "SME_SALESMAN_202010.csv" "WIFI_INSTALLMENT_202010_DET_C1_6.csv" "REGISTER_202020-07-022020-07-022020-07-02.TXT"
    "PDE_20200824.txt" "DNA_CUST_PROFILE_20210110.txt" "DTN_NumberReturn_20210201.dat" "20210125093725_BI_IRTAPOUT.txt" "CMP_DYNAMIC_PROF_20201021.txt" "SIMReplacement_20201230.txt" "20210219003252_BI_POSTPAID_ACCOUNT_C1.txt" "package_master20210131.csv"
    "20210131_BI_PP2PO_DYNAMIC_CL.DAT")

PN_CUT_LSAT_COL=("P_OB_CBS_DUNNING_GRP_DTN_C")

ERROR_CD_NOT_PARAMETER=9000
ERROR_DESC_NOT_PARAMETER="Not found Parameter's"

ERROR_CD_NOT_FOUND_PROCESS=9001
ERROR_DESC_NOT_FOUND_PROCESS="The process name could not be found."

ERROR_DESC_NOT_FORMAT_BD="Incorrect date format !! [YYYYMMDD]"
ERROR_CD_NOT_FORMAT_BD=9002

Usage() {
    echo "usage: Master_Check_Unit_Test.sh -pn <process_name> [ -bd <business_date> -ma ] "
    echo "option:"
    echo "   -pn : Process Name      REQUIRED"
    echo "   -bd : Business Date     FORMAT  : YYYYMMDD"
    echo "   -ma : Add 1 month, only process name with _M."
    echo ""
}
Func_Display_Header() {
    iecho "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
    iecho "+                              M A I N                                   +" | tee -a ${LOGFILE}
    iecho "+                     Master_Check_Unit_Test.sh                          +" | tee -a ${LOGFILE}
    iecho "++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
    iecho "Parameter                                                                 " | tee -a ${LOGFILE}
    iecho "Process Name      : ${PROCESS_NAME}                                       " | tee -a ${LOGFILE}
    if [ ${BUSINESS_DATE} ]; then
        iecho "Business Date     : ${BUSINESS_DATE}                                       " | tee -a ${LOGFILE}
    fi
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
    # iecho "INF: Process Log File is (${LOGFILE})." | tee -a ${LOGFILE}
}
Func_Loading_Display_Summary() {
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
    iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
    # iecho "STATUS    " | tee -a ${LOGFILE}
    # iecho "Success  : ${S_Success}"
    # iecho "False    : ${S_False}"
    # iecho "Skip     : ${S_Skip}"
    # iecho "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++" | tee -a ${LOGFILE}
}
Func_Display_Step_Start() {
    iecho "----------------------------------------------" | tee -a ${LOGFILE}
    iecho "Scenario $1 : $2 START"
    iecho "----------------------------------------------" | tee -a ${LOGFILE}
}
Func_Display_Step_End() {
    iecho "----------------------------------------------" | tee -a ${LOGFILE}
    iecho "Scenario $1 : $2 END"
    iecho "----------------------------------------------" | tee -a ${LOGFILE}
}
Func_Replace_Date() {

    TEXT_REP=$1
    if ! [ ${BUSINESS_DATE} ]; then
        case ${TEXT_REP} in
        *YYYYMMDD*)
            OUTPUT=$(echo ${TEXT_REP} | sed "s/YYYYMMDD/$(date '+%Y%m%d')/")
            case ${OUTPUT} in
            *HHMMSS*)
                OUTPUT=$(echo ${OUTPUT} | sed "s/HHMMSS/$(date '+%H%M%S')/")
                echo ${OUTPUT}
                ;;
            *HHMM*)
                OUTPUT=$(echo ${OUTPUT} | sed "s/HHMM/$(date '+%H%M')/")
                echo ${OUTPUT}
                ;;
            *hhmmss*)
                OUTPUT=$(echo ${OUTPUT} | sed "s/hhmmss/$(date '+%H%M%S')/")
                echo ${OUTPUT}
                ;;
            *) echo ${OUTPUT} ;;
            esac
            ;;
        *YYYYMM*)
            OUTPUT=$(echo ${TEXT_REP} | sed "s/YYYYMM/$(date '+%Y%m')/")
            echo ${OUTPUT}
            ;;
        *MMYYYY*)
            OUTPUT=$(echo ${TEXT_REP} | sed "s/MMYYYY/$(date '+%m%Y')/")
            echo ${OUTPUT}
            ;;
        *yyyymmdd*)
            OUTPUT=$(echo ${TEXT_REP} | sed "s/yyyymmdd/$(date '+%Y%m%d')/")
            echo ${OUTPUT}
            ;;
        *) echo ${TEXT_REP} ;;
        esac
    else
        # date=($(echo "${BUSINESS_DATE}" | tr "-" " "))
        # Y=${date[0]}
        # M=${date[1]}
        # D=${date[2]}
        #  date=($(echo "${BUSINESS_DATE}" | cut -c1-4)$(echo "${BUSINESS_DATE}" | cut -c5-6)$(echo "${BUSINESS_DATE}" | cut -c7-8))
        Y=$(echo "${BUSINESS_DATE}" | cut -c1-4)
        M=$(echo "${BUSINESS_DATE}" | cut -c5-6)
        if [ $2 ]; then
            if [ ${ADD_MONTH} ]; then
                M=$((${M} + 1))
                if [ $((${M})) -lt 10 ]; then
                    M="0${M}"
                fi
                if [ ${M} -gt 12 ]; then
                    M="01"
                    Y=$((${Y} + 1))
                fi
            fi
        fi
        D=$(echo "${BUSINESS_DATE}" | cut -c7-8)

        case ${TEXT_REP} in
        *YYYYMMDD*)
            OUTPUT=$(echo ${TEXT_REP} | sed "s/YYYYMMDD/${Y}${M}${D}/")
            case ${OUTPUT} in
            *HHMMSS*)
                OUTPUT=$(echo ${OUTPUT} | sed "s/HHMMSS/*/")
                echo ${OUTPUT}
                ;;
            *HHMM*)
                OUTPUT=$(echo ${OUTPUT} | sed "s/HHMM/*/")
                echo ${OUTPUT}
                ;;
            *hhmmss*)
                OUTPUT=$(echo ${OUTPUT} | sed "s/hhmmss/*/")
                echo ${OUTPUT}
                ;;
            *) echo ${OUTPUT} ;;
            esac
            ;;
        *YYYYMM*)
            OUTPUT=$(echo ${TEXT_REP} | sed "s/YYYYMM/${Y}${M}/")
            echo ${OUTPUT}
            ;;
        *MMYYYY*)
            OUTPUT=$(echo ${TEXT_REP} | sed "s/MMYYYY/${M}${Y}/")
            echo ${OUTPUT}
            ;;
        *yyyymmdd*)
            OUTPUT=$(echo ${TEXT_REP} | sed "s/yyyymmdd/${Y}${M}${D}/")
            echo ${OUTPUT}
            ;;
        *) echo ${TEXT_REP} ;;
        esac
    fi
}
Func_Check_File() {
    if [ "$3" = "data" ]; then
        CMD_FIND_DATA_PRO="find $1"
        RESULT_FIND_DATA_PRO="$(find $1 2>&1)"
        RE_CODE_1=$?
        CMD_FIND_DATA_DEV="find $2"
        RESULT_FIND_DATA_DEV="$(find $2 2>&1)"
        RE_CODE_2=$?
    else
        CMD_FIND_CONT_PRO="find $1"
        RESULT_FIND_CONT_PRO="$(find $1 2>&1)"
        RE_CODE_1=$?
        CMD_FIND_CONT_DEV="find $2"
        RESULT_FIND_CONT_DEV="$(find $2 2>&1)"
        RE_CODE_2=$?
    fi

    if [ ${RE_CODE_1} -gt 0 ]; then
        if [ "$3" = "data" ]; then
            CMD_FIND_DATA_PRO="find $1.gz"
            RESULT_FIND_DATA_PRO="$(find $1.gz 2>&1)"
            RE_CODE_1=$?
            TYPE_ZIP="zip"
        else
            CMD_FIND_CONT_PRO="find $1.gz"
            RESULT_FIND_CONT_PRO="$(find $1.gz 2>&1)"
            RE_CODE_1=$?
        fi
    fi
    if [ ${RE_CODE_1} -eq 0 -a ${RE_CODE_2} -eq 0 ]; then

        if [ "$3" = "data" ]; then
            # FIND_P=("${RESULT_FIND_DATA_PRO}")
            # FIND_D=("${RESULT_FIND_DATA_DEV}")
            # for fp in ${FIND_P[@]}; do

            #     if [ ${TYPE_ZIP} ]; then
            #         file_ps=$(basename ${fp})
            #         cp ${fp} ${PATH_FOLDER_PRO}tmp/
            #         gunzip ${PATH_FOLDER_PRO}tmp/${file_ps}
            #         file_ps="$(echo ${file_ps} | sed -e 's/.gz$//') "
            #         head -100 ${file_ps} >${PATH_FOLDER_PRO}tmp/PRO_CHK.txt

            #     else
            #         head -100 ${fp} >${PATH_FOLDER_PRO}tmp/PRO_CHK.txt
            #     fi
            #     for fd in ${FIND_D[@]}; do
            #         head -100 ${fd} >${PATH_FOLDER_PRO}tmp/DEV_CHK.txt
            #         res=$(diff ${PATH_FOLDER_PRO}tmp/PRO_CHK.txt ${PATH_FOLDER_PRO}tmp/DEV_CHK.txt | wc -l)
            #         if [ ${res} -eq 0 ]; then
            #             FIND_PS="${fp}"
            #             FIND_DS="${fd}"
            #             continue 2
            #         fi
            #         # if [ ${fpc} = ${fdc} ]; then
            #         #     FIND_PS="${fp}"
            #         #     FIND_DS="${fd}"
            #         #     continue 2
            #         # fi
            #     done
            # done
            # if [ ${FIND_PS} ]; then
            #     RESULT_FIND_DATA_PRO="${FIND_PS}"
            #     RESULT_FIND_DATA_DEV="${FIND_DS}"
            # else     fi
            RESULT_FIND_DATA_PRO=$(echo "${RESULT_FIND_DATA_PRO}" | sort -n | head -1)
            RESULT_FIND_DATA_DEV=$(echo "${RESULT_FIND_DATA_DEV}" | sort -n | head -1)

            FILE_D="Success"
        else
            RESULT_FIND_CONT_PRO=$(echo "${RESULT_FIND_CONT_PRO}" | sort -n | head -1)
            RESULT_FIND_CONT_DEV=$(echo "${RESULT_FIND_CONT_DEV}" | sort -n | head -1)
            FILE_C="Success"
        fi

    else
        if [ "$3" = "data" ]; then
            FILE_D="False"
        else
            FILE_C="False"
        fi
    fi
}
Func_Check_Folder() {
    if [ -d $1 ]; then
        echo "Success"
    else
        echo "False"
    fi
}
Func_Information() {
    echo "[-----INFORMATIOM-----]"
    echo "  PROCESS_NAME : ${PROCESS_NAME}"
    echo "  DATA_FILE : ${DATA_FILE}"
    echo "  CONTROL_FILE : ${CONTROL_FILE}"
    echo "  DELIMETER : ${DELIMETER}"
    echo "  HEADER : ${HEADER}"
    echo "  PATH_PRO : ${PATH_FOLDER_PRO}"
    echo "  PATH_DEV : ${PATH_FOLDER_DEV}"
    echo "[---------------------]"
}
Func_Check_Delimeter() {
    path=$2
    deli=$1
    iecho "     CMD : grep \".*${deli}.*\" ${path}"
    iecho "     Result : $(grep ".*${deli}.*" ${path} | head -n 5)"
    grep ".*${deli}.*" ${path} >/dev/null
    RETRUN_CODE=$?
    if [ $RETRUN_CODE != 0 ]; then
        # iecho "Status : False"
        DELIME_S="False"
        # Skip=1
    else
        # iecho "Status : True"
        DELIME_S="Success"
    fi

}
Func_Check_Header() {
    if [ "${HEADER}" = "Y" ]; then
        HEAD_PRO=$(head -n 1 $1)
        HEAD_DEV=$(head -n 1 $2)
        iecho " - Check Header File"
        iecho "     * Header File on PRO"
        iecho "         CMD : head -n 1 $1"
        iecho "         Result : ${HEAD_PRO}"
        iecho "     * Header File on DEV"
        iecho "         CMD : head -n 1 $2"
        iecho "         Result : ${HEAD_DEV}"
        if [ "${HEAD_PRO}" = "${HEAD_DEV}" ]; then
            # iecho "Status : True"
            HEAD_S="Success"
        else
            # iecho "Status : False"
            HEAD_S="False"
            # Skip=1
        fi
    else
        iecho "Check Header File : Skip"
        HEAD_S="Success"
    fi

}
Func_Check_True_False_File() {
    data=($(echo $1 | tr ":" " "))
    cont=($(echo $2 | tr ":" " "))
    false_data=0
    false_cont=0
    if [ ${#data[@]} -gt 0 ]; then
        for r in ${data[@]}; do
            if [ ${r} = "False" ]; then
                false_data=1
                continue
            fi
        done
    else
        false_data=1
    fi
    if [ ${#cont[@]} -gt 0 ]; then
        for rc in ${cont[@]}; do
            if [ ${rc} = "False" ]; then

                false_cont=1
                continue
            fi
        done
    else
        false_cont=1
    fi
    if [ ${false_data} == "0" -a ${false_cont} == "0" ]; then
        iecho "Status : Success"
    elif [ ${false_data} == "0" -a ${false_cont} == "1" ]; then
        iecho "Status : Success with control log false"
    else
        iecho "Status : False"
        Skip=1
    fi
}
Func_Check_True_False() {
    if [ "$1" = "Success" -a "$2" = "Success" ]; then
        iecho "Status : Success"
    else
        iecho "Status : False"

    fi
}
Func_Check_File_Many() {

    cd $1
    # if [[ $2 != *\d{8}* ]]; then
    #     FILE_CFM=$(echo $2 | tr)
    # fi
    LIST_D=($(find $2* 2>/dev/null))
    if [ ${#LIST_D[@]} -gt 0 ]; then
        for LD in ${LIST_D[@]}; do
            if [[ ${LD} != *\d{8}* ]]; then
                FILE_CFM=$(echo $2 | tr)
            fi
        done
        if [ $3 = "data" ]; then
            LIST_DATA=(${LIST_D[@]})
        else
            LIST_CONT=(${LIST_D[@]})
        fi
    fi
}
Func_Display_Detail_File_Data() {
    iecho "       PRO : ${PATH_DATA_PRO}"
    iecho "          > CMD : ${CMD_FIND_DATA_PRO}"
    iecho "          > Result : ${RESULT_FIND_DATA_PRO}"
    iecho "       DEV : ${PATH_DATA_DEV}"
    iecho "          > CMD : ${CMD_FIND_DATA_DEV}"
    iecho "          > Result :  ${RESULT_FIND_DATA_DEV}"
}
Func_Display_Detail_File_Cont() {
    iecho "       PRO : ${PATH_CONT_PRO}"
    iecho "          > CMD : ${CMD_FIND_CONT_PRO}"
    iecho "          > Result : ${RESULT_FIND_CONT_PRO}"
    iecho "       DEV : ${PATH_CONT_DEV}"
    iecho "          > CMD : ${CMD_FIND_CONT_DEV}"
    iecho "          > Result :  ${RESULT_FIND_CONT_DEV}"
}
Func_Pull_BD_DEPEN() {
    if ! [ ${BUSINESS_DATE} ]; then
        BUSINESS_DATE="$(date '+%Y%m%d')"
    fi
}
if [ $# -gt 0 ]; then
    index=1
    while [ ${index} -le $# ]; do
        eval "CMD=\${$index}"
        let index=index+1
        case ${CMD} in
        "-pn")
            eval "PROCESS_NAME=\${$index}"
            let index=index+1
            ;;
        "-bd")
            eval "BUSINESS_DATE=\${$index}"
            let index=index+1
            ;;
        "-ma")
            ADD_MONTH="add"
            let index=index+1
            ;;
        *)
            Usage
            exit ${ERROR_CD_NOT_PARAMETER}
            ;;
        esac
    done
    if ! [ ${PROCESS_NAME} ]; then
        echo "${ERROR_DESC_NOT_PARAMETER}"
        exit ${ERROR_CD_NOT_PARAMETER}
    fi
    # if [ ${BUSINESS_DATE} ]; then
    #     echo "[${BUSINESS_DATE}]"
    #     if [[ ! ${BUSINESS_DATE} =~ \d{8} ]]; then
    #         echo "${ERROR_DESC_NOT_FORMAT_BD}"
    #         exit ${ERROR_CD_NOT_FORMAT_BD}
    #     fi
    # fi
else
    Usage
    exit ${ERROR_CD_NOT_PARAMETER}
fi
grep "${PROCESS_NAME}" spac.csv >/dev/null
RETRUN_CODE=$?
if [ ${RETRUN_CODE} -ne 0 ]; then
    iecho "${ERROR_DESC_NOT_FOUND_PROCESS}"
    exit ${ERROR_CD_NOT_FOUND_PROCESS}
fi

INFORMATION=($(grep "${PROCESS_NAME}" spac.csv | cut -d, -f1,5,8,9,11,12,15,16 | tr "," " "))
DATA_FILE="${INFORMATION[0]}"
if [[ "${DATA_FILE}" == *.csv ]]; then
    INFORMATION=($(grep "${PROCESS_NAME}" spac.csv | cut -d, -f1,5,6,10,12,13,16,17 | tr "," " "))
    DELIMETER=","
else
    DELIMETER="${INFORMATION[2]}"
fi

if [[ ${PROCESS_NAME} = 'P_OB_SME_SALESMAN_M' ]]
then
    DELIMETER="|"
fi


JOB_TYPE="${INFORMATION[1]}"
CONTROL_FILE="${INFORMATION[6]}${INFORMATION[7]}"
PATH_FOLDER_DEV=$(echo "${INFORMATION[4]}${INFORMATION[5]}" | sed "s/PROD\/EDW/gfs_landing1/")
PATH_FOLDER_PRO="/gfs_landing1/dtac/OUTBOUND_DATA_TEST/"

HEADER="${INFORMATION[3]}"

if [[ "${PROCESS_NAME}" == *_M ]]; then
    DATA_FILE=$(Func_Replace_Date ${DATA_FILE} "month")
    CONTROL_FILE=$(Func_Replace_Date ${CONTROL_FILE} "month")
else
    DATA_FILE=$(Func_Replace_Date ${DATA_FILE})
    CONTROL_FILE=$(Func_Replace_Date ${CONTROL_FILE})
fi
PATH_FOLDER_DEV=$(Func_Replace_Date ${PATH_FOLDER_DEV})
PATH_DATA_PRO="${PATH_FOLDER_PRO}${DATA_FILE}"
PATH_CONT_PRO="${PATH_FOLDER_PRO}${CONTROL_FILE}"
PATH_DATA_DEV="${PATH_FOLDER_DEV}${DATA_FILE}"
PATH_CONT_DEV="${PATH_FOLDER_DEV}LOG/${CONTROL_FILE}"

ipn=0
for pn in ${PN_SPECIAL[@]}; do
    if [ ${PROCESS_NAME} = ${pn} ]; then
        PATH_FOLDER_DEV=${PN_SPECIAL_PATH[$ipn]}
        DATA_FILE=${PN_SPECIAL_FILE[$ipn]}
    fi
    ((ipn = $ipn + 1))
done

PATH_DATA_DEV="${PATH_FOLDER_DEV}${DATA_FILE}"
PATH_CONT_DEV="${PATH_FOLDER_DEV}LOG/${CONTROL_FILE}"

Func_Display_Header
# Func_Information

Func_Display_Step_Start "1" "Verify Job scheduling "
iecho "Description :"
iecho "    Job Type : ${JOB_TYPE}"
iecho "    Load Type : Case1"
iecho "    Load Interval : ${JOB_TYPE}"
iecho "    Data Filter : Based on Load Type"
iecho "    Process Name : ${PROCESS_NAME}"
iecho ""
Func_Pull_BD_DEPEN
iecho "Check Dependency"
iecho "    CMD : ./Master_Check_Dependency.sh -pn ${PROCESS_NAME} -bd ${BUSINESS_DATE}"
./Master_Check_Dependency.sh -pn ${PROCESS_NAME} -bd ${BUSINESS_DATE}
RETRUN_CODE=$?
if [ $RETRUN_CODE != 0 ]; then
    # iecho "Return code : ${RETRUN_CODE}"
    iecho "Status : False"
else
    iecho "Status : Success"
fi
Func_Display_Step_End "1" "Verify Job scheduling "
iecho ""

# Func_Display_Step_Start "2.a" "Verify Job scheduling Dependency False"
# if [[ ${Skip} == 0 ]]; then
#     iecho "Something"
# else
#     iecho ""
#     iecho "Skip"
#     iecho ""
# fi
# Func_Display_Step_End "2.a" "Verify Job scheduling Dependency False"
# iecho ""

# Func_Display_Step_Start "2.b" "Verify Job scheduling Dependency on T3 False"
# if [[ ${Skip} == 0 ]]; then
#     iecho "Something"
# else
#     iecho ""
#     iecho "Skip"
#     iecho ""
# fi
# Func_Display_Step_End "2.b" "Verify Job scheduling Dependency on T3 False"
# iecho ""

Func_Display_Step_Start "3" "Verify File Name"
if [[ ${Skip} == 0 ]]; then

    FILE_LS=$(echo ${DATA_FILE} | perl -pe "s/\d+/*/")

    iecho "Description :"
    iecho " - Check Fond File Data (.txt and .gz) " #: ${FILE_D}
    iecho "       Detail file in folder ${PATH_FOLDER_PRO}"
    iecho "       >>> $(ls ${PATH_FOLDER_PRO}${FILE_LS}*)"

    # Func_Check_File_Many ${PATH_FOLDER_PRO} ${DATA_FILE} "data"

    Func_Check_File "${PATH_DATA_PRO}" "${PATH_DATA_DEV}" "data"
    Func_Display_Detail_File_Data
    Result_F_Data+=(${FILE_D})

    R_F_Data=$(echo ${Result_F_Data[@]} | tr " " ":")
    if [ ${CONTROL_FILE} ]; then
        # Func_Check_File_Many ${PATH_FOLDER_PRO} ${CONTROL_FILE} "cont"
        iecho " - Check Fond File Control (.txt and .gz) " #: ${FILE_C}
        Func_Check_File "${PATH_CONT_PRO}" "${PATH_CONT_DEV}" "cont"
        Func_Display_Detail_File_Cont
        Result_F_Cont+=(${FILE_C})

        R_F_Cont=$(echo ${Result_F_Cont[@]} | tr " " ":")
        Func_Check_True_False_File ${R_F_Data} ${R_F_Cont}
    else
        FILE_C=("Success")
        Result_F_Cont+=(${FILE_C})

        R_F_Cont=$(echo ${Result_F_Cont[@]} | tr " " ":")
        Func_Check_True_False_File ${R_F_Data} ${R_F_Cont}
    fi
else
    iecho ""
    iecho "Skip"
    iecho ""
fi
Func_Display_Step_End "3" "Verify File Name"
iecho ""

Func_Display_Step_Start "4" "Verify File Generation Path"
if [[ ${Skip} == 0 ]]; then
    FOLDER_P=$(Func_Check_Folder ${PATH_FOLDER_PRO})
    FOLDER_D=$(Func_Check_Folder ${PATH_FOLDER_DEV})
    iecho "Description :"
    iecho " - Check Folder PRO : ${FOLDER_P}"
    iecho "       PATH : ${PATH_FOLDER_PRO}"
    iecho " - Check File DEV : ${FOLDER_D}"
    iecho "       PATH : ${PATH_FOLDER_DEV}"
    Func_Check_True_False ${FOLDER_P} ${FOLDER_D}
else
    iecho ""
    iecho "Skip"
    iecho ""
fi
Func_Display_Step_End "4" "Verify File Generation Path"
iecho ""

if [[ ${Skip} == 0 ]]; then
    FILEGZ=($(basename "${RESULT_FIND_DATA_PRO}"))
    if [ ${TYPE_ZIP} ]; then
        cp ${RESULT_FIND_DATA_PRO} ${PATH_FOLDER_PRO}tmp/
        # chmod 744 ${PATH_FOLDER_PRO}tmp/${FILEGZ}
        gunzip ${PATH_FOLDER_PRO}tmp/${FILEGZ}
        FILEGZ="$(echo ${FILEGZ} | sed -e 's/.gz$//') "
        PATH_DATA_PRO="${PATH_FOLDER_PRO}tmp/${FILEGZ}"
        PATH_DATA_DEV=${RESULT_FIND_DATA_DEV}
    else
        PATH_DATA_PRO="${PATH_FOLDER_PRO}${FILEGZ}"
        PATH_DATA_DEV=${RESULT_FIND_DATA_DEV}
    fi
fi

Func_Display_Step_Start "5" "Verify File Format"
if [[ ${Skip} == 0 ]]; then
    iecho "Description :"
    SIZE_DEV_D=$(ls -l ${PATH_DATA_DEV} | awk '{print $5}')
    SIZE_PRO_D=$(ls -l ${PATH_DATA_PRO} | awk '{print $5}')
    iecho " - Check Format Data [ DELIMETER : ${DELIMETER} ]"
    if [ ${SIZE_DEV_D} -eq 0 -a ${SIZE_PRO_D} -eq 0 ]; then
        iecho ""
        iecho "         Skip "
        iecho ""
        DELIME_S="Success"
    else
        Func_Check_Delimeter ${DELIMETER} ${PATH_DATA_DEV}
    fi
    Func_Check_Header ${PATH_DATA_PRO} ${PATH_DATA_DEV}
    Func_Check_True_False ${DELIME_S} ${HEAD_S}
else
    iecho ""
    iecho "Skip"
    iecho ""
fi
Func_Display_Step_End "5" "Verify File Format"
iecho ""

Func_Display_Step_Start "6" "Verify Record Count between source and target"
if [[ ${Skip} == 0 ]]; then

    iecho "Description : "
    ROW_DEV=$(cat ${PATH_DATA_DEV} | wc -l)
    ROW_PRO=$(cat ${PATH_DATA_PRO} | wc -l)
    iecho " - Check Row File on PRO"
    iecho "     CMD : cat ${PATH_DATA_PRO} | wc -l"
    iecho "     Result : ${ROW_PRO}"
    iecho " - Check Row File on DEV"
    iecho "     CMD : cat ${PATH_DATA_DEV} | wc -l"
    iecho "     Result : ${ROW_DEV}"
    if [ ${ROW_DEV} = ${ROW_PRO} ]; then
        iecho "Status : Success "
    else
        iecho "Status : False "
    fi
else
    iecho ""
    iecho "Skip"
    iecho ""
fi
Func_Display_Step_End "6" "Verify Record Count between source and target"
iecho ""

Func_Display_Step_Start "7" "Verify the SFTP Process"
# if [[ ${Skip} == 0 ]]; then
#     iecho "Something"
# else
iecho ""
iecho "Skip"
iecho ""
# fi
Func_Display_Step_End "7" "Verify the SFTP Process"
iecho ""

Func_Display_Step_Start "8" "Verify content of file (Size, Content) "
if [[ ${Skip} == 0 ]]; then

    SIZE_DEV=$(ls -l --block-size=M ${PATH_DATA_DEV} | awk '{print $5}')
    SIZE_PRO=$(ls -l --block-size=M ${PATH_DATA_PRO} | awk '{print $5}')
    iecho "Description : "
    iecho " - Check File Size on PRO"
    iecho "     CMD : ls -l --block-size=M ${PATH_DATA_PRO} | awk '{print \$5}'"
    iecho "     Result : ${SIZE_PRO}"
    # iecho "PRO File ${DATA_FILE} Size : ${SIZE_PRO}"

    iecho " - Check File Size on DEV"
    iecho "     CMD : ls -l --block-size=M ${PATH_DATA_DEV}  | awk '{print \$5}'"
    iecho "     Result : ${SIZE_DEV}"
    iecho " - Check Encoding Type File"
    iecho "     PRO"
    iecho "        CMD : file ${PATH_DATA_PRO}"
    iecho "        Result : $(file ${PATH_DATA_PRO})"
    iecho "     DEV"
    iecho "        CMD : file ${PATH_DATA_DEV}"
    iecho "        Result : $(file ${PATH_DATA_DEV})"
    iecho " - Check Content in File ( First 100 lines )"
    if [ ${PROCESS_NAME} = "P_OB_OMR_CMPGNHIST_CONTACT_D" ]; then
        iecho ""
        iecho "         Skip "
        iecho ""
        deffer=0
    else
        for pnclc in ${PN_CUT_LSAT_COL[@]}; do
            if [ ${PROCESS_NAME} = ${pnclc} ]; then
                PN_CLC=1
            fi
        done
        if [ ${PN_CLC} ]; then
            sort ${PATH_DATA_PRO} | awk 'NR<101' | awk -F'|' '{print $1 "|" $2 "|" $3}' >${PATH_FOLDER_PRO}tmp/PRO.txt
            sort ${RESULT_FIND_DATA_DEV} | awk 'NR<101' | awk -F'|' '{print $1 "|" $2 "|" $3}' >${PATH_FOLDER_PRO}tmp/DEV.txt
        else
            sort ${PATH_DATA_PRO} | awk 'NR<101' >${PATH_FOLDER_PRO}tmp/PRO.txt
            sort ${RESULT_FIND_DATA_DEV} | awk 'NR<101' >${PATH_FOLDER_PRO}tmp/DEV.txt
        fi
        diff ${PATH_FOLDER_PRO}tmp/PRO.txt ${PATH_FOLDER_PRO}tmp/DEV.txt | sed "1d" >${PATH_FOLDER_PRO}tmp/result_diff.txt
        deffer=$(cat ${PATH_FOLDER_PRO}tmp/result_diff.txt | wc -l)
        iecho "     Example, the first 10 lines of a file."
        iecho "        File ${PATH_DATA_PRO}"
        iecho "             
$(head -10 ${PATH_FOLDER_PRO}tmp/PRO.txt 2>&1)"
        iecho "        File ${PATH_DATA_DEV}"
        iecho "             
$(head -10 ${PATH_FOLDER_PRO}tmp/DEV.txt 2>&1)"
        iecho ""
        iecho "     Result diff the first 200 lines of a file."
        iecho "        
$(head -200  ${PATH_FOLDER_PRO}tmp/result_diff.txt)"
        iecho ""
        iecho "     CMD : diff ${PATH_DATA_PRO} ${PATH_DATA_DEV} | wc -l"
        iecho "     Result : ${deffer}"
    fi
    if [ ${SIZE_DEV} = ${SIZE_PRO} -a ${deffer} -eq 0 ]; then

        iecho "Status : Success "
    else
        iecho "Status : False "
        # Skip=1
    fi
else
    iecho ""
    iecho "Skip"
    iecho ""
fi
Func_Display_Step_End "8" "Verify content of file (Size, Content) "
iecho ""

Func_Display_Step_Start "9" "Verify Audit table Validation"
# if [[ ${Skip} == 0 ]]; then
#     iecho "Something"
# else
iecho ""
iecho "Skip"
iecho ""
# fi
Func_Display_Step_End "9" "Verify Audit table Validation"
iecho ""

Func_Display_Step_Start "10" "Log table Validation "
# if [[ ${Skip} == 0 ]]; then
#     DETAIL_PRO=$(cat ${PATH_CONT_PRO})
#     DETAIL_DEV=$(cat ${PATH_CONT_DEV})
#     iecho "Description : "
#     iecho "   CMD : cat ${PATH_CONT_PRO} "
#     iecho "   Result : ${DETAIL_PRO}"
#     iecho "   CMD : cat ${PATH_CONT_DEV} "
#     iecho "   Result : ${DETAIL_DEV}"

#     if [ ${DETAIL_PRO} = ${DETAIL_DEV} ]; then
#         iecho "Status : True "
#     else
#         iecho "Status : False "
#         Skip=1
#     fi
# else
iecho ""
iecho "Skip"
iecho ""
# fi
Func_Display_Step_End "10" "Log table Validation "
iecho ""

Func_Display_Step_Start "11" "Verify Context Table entries & Source Table Names"
# if [[ ${Skip} == 0 ]]; then
#     iecho "Something"
# else
iecho ""
iecho "Skip"
iecho ""
# fi
Func_Display_Step_End "11" "Verify Context Table entries & Source Table Names"
iecho ""

Func_Display_Step_Start "12" "Verify the job conductor "
# if [[ ${Skip} == 0 ]]; then
#     iecho "Something"
# else
iecho ""
iecho "Skip"
iecho ""
# fi
Func_Display_Step_End "12" "Verify the job conductor "
iecho ""

if [ "${TYPE_ZIP}" == "zip" ]; then
    rm -f /gfs_landing1/dtac/OUTBOUND_DATA_TEST/tmp/*
    #rm ${PATH_DATA_PRO}
fi

Func_Loading_Display_Summary

###### PROCESS NAME TEST
# header P_OB_DAIL_PO_ADV_PKG_D
# P_OB_ACTIVE_D

# ls -l --block-size=M Advance_Package_20201218.txt | awk '{print $5}'

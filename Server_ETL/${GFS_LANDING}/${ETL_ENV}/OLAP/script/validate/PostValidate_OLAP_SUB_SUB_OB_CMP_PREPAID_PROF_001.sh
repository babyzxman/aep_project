#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_SUB_SUB_OB_CMP_PREPAID_PROF_001.sh
# Parameter      :
# Project        :
# Area           : Billing
# Summary period :
# Author         : Naruebej H.
# Date Created   : 2020-11-06
##########################################################################################
#  Change History:
#  Date            Changed By                     Descriptions
#  ---------------------------------------------------------------------------------------
#  2023-04-04      Watcharin KO.                  Disabled check column LATEST_FREE_JAKWAN_DT
##########################################################################################

. ${HOME}/setpath.sh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_Global_Environment.ksh
. ${PATH_OLAP_CONFIG}/Ebiz_OLAP_BILL_Configuration.ksh

if [ $# -ne 2 ]
then
echo "usage: ksh $(basename $0) <PROCESS_NAME> <DATA_DATE>"
exit 1
fi

PROCESS_NAME=$1
DATA_DATE=$2

MNTH_ID=$(echo ${DATA_DATE} | cut -c1-6)

CheckFlag="Y"
FileTemp=Temp_PostVal_${PROCESS_NAME}_${DATA_DATE}_$$.tmp
TempOutput=Temp_Output_PostVal_${PROCESS_NAME}_${DATA_DATE}_$$.tmp
CntInVal=0

mailto="Panida@dtac.co.th,
kumpol.srijaroen@dtac.co.th,
NatchaW@dtac.co.th,
SawitreeTha@dtac.co.th,
siwanuch.saksornchai@dtac.co.th,
buncha.sirimart@dtac.co.th,
chonlawit.chuwait@dtac.co.th,
chananyu.trisattayathisathan@dtac.co.th,
NoppadonK@dtac.co.th,
PrasitI@dtac.co.th,
sorapong.jirapong@dtac.co.th,
sudarat.vongsuwaparp@dtac.co.th,
bharadorn@knowesis.com,
prapat@knowesis.com,
nichapha@knowesis.com,
anon@knowesis.com,
thanatsinee@knowesis.com,
punnarat@knowesis.com"

ccto="dtn.aep@g-able.com,
thanid.thampaisarn@dtac.co.th,
manthana.thongkam@dtac.co.th"
#porntipS@dtac.co.th,
#jutharat.manassakorn@dtac.co.th"

bccto=""

sendmailx()
{
    SUBJECT="AEP Outbound: Prepaid Profile null alert! (${PROCESS_NAME}: ${DATA_DATE} )"
#    mailto="manthana.thongkam@dtac.co.th,porntipS@dtac.co.th,jutharat.manassakorn@dtac.co.th,chananyu.trisattayathisathan@dtac.co.th"

#    echo "Sending email to outbound owner"

    Tempmail=Temp_mail_${PROCESS_NAME}_${DATA_DATE}_$$.tmp
    # Make mail body
    echo "Dear All" >> ${Tempmail}
    echo "" >> ${Tempmail}
    echo "The following columns of the outbound process are all null." | sed 's/^/\t/g' >> ${Tempmail}
#    cat ${1} | sed 's/^/\t\t/g' >> ${Tempmail}
cat ${1} >> ${Tempmail}
    echo "" >> ${Tempmail}
    echo "Best Regards," >> ${Tempmail}
    echo "" >> ${Tempmail}
    echo "This is aotomatic mail not reply." >> ${Tempmail}

    mailx -s "${SUBJECT}" -c "${ccto}" -b "${bccto}" "${mailto}" < ${Tempmail}
#mailx -s "${SUBJECT}" -b "${bccto}" "naruebej@diserve.co.th"  < ${Tempmail}
    rm -f ${Tempmail}
}

mailhtml()
{
outputFile="file.txt"
(  
echo "From: biadm@dtac.co.th"  
echo "To: naruebej@diserve.co.th"  
echo "MIME-Version: 1.0"  
echo "Subject: Test"   
echo "Content-Type: text/html"   
cat $outputFile  
) | sendmail -t

}
############# Main #############
LineNO=1

COLUMNLIST="SUBR_ID|SUBR_ID IS NOT NULL|Y
MSISDN|MSISDN IS NOT NULL|Y
ACCT_ID|ACCT_ID IS NOT NULL|Y
ACCT_CLASS_CD|ACCT_CLASS_CD IS NOT NULL|Y
SBSCRPN_CLASS_CD|SBSCRPN_CLASS_CD IS NOT NULL|N
DOB|DOB IS NOT NULL|Y
SPCL_SEG_ID|SPCL_SEG_ID IS NOT NULL|Y
ACCT_TYPE_NM|ACCT_TYPE_NM IS NOT NULL|Y
IN_STAT_CD|IN_STAT_CD IS NOT NULL|Y
CCB_STAT_CD|CCB_STAT_CD IS NOT NULL|Y
FRST_SWTCH_ON_DT|FRST_SWTCH_ON_DT IS NOT NULL|Y
SWTCH_ON_DT|SWTCH_ON_DT IS NOT NULL|Y
SIM_SPCL_TYPE_CD|SIM_SPCL_TYPE_CD IS NOT NULL|Y
LAST_AOU_DAY|LAST_AOU_DAY IS NOT NULL|Y
LAST_AOU_MNTH|LAST_AOU_MNTH IS NOT NULL|Y
PKG_CD|PKG_CD IS NOT NULL|Y
PKG_GRP|PKG_GRP IS NOT NULL|Y
DVC_TYPE|DVC_TYPE IS NOT NULL|Y
DVC_GRP|DVC_GRP IS NOT NULL|Y
PREF_SMS_CNTC_LANG|PREF_SMS_CNTC_LANG IS NOT NULL|Y
BAR_SMS_FLG|BAR_SMS_FLG IS NOT NULL|Y
BAR_PRMSG_FLG|BAR_PRMSG_FLG IS NOT NULL|Y
STG_SEG_CTRL_FLG|STG_SEG_CTRL_FLG IS NOT NULL|Y
DATA_VOL_MB_L30D|DATA_VOL_MB_L30D IS NOT NULL|Y
NO_ADDL_PKG_60D|NO_ADDL_PKG_60D IS NOT NULL|Y
PP_FRUAD_ID_FLG|PP_FRUAD_ID_FLG IS NOT NULL|Y
AS_OF_DT|AS_OF_DT IS NOT NULL|Y
INCM_SLNT_DAY|INCM_SLNT_DAY IS NOT NULL|Y
CMP_SWTCH_ON_DT|CMP_SWTCH_ON_DT IS NOT NULL|Y
REVN_30D_BEF_SLNT|REVN_30D_BEF_SLNT <> 0|Y
REVN_31T60D|REVN_31T60D <> 0|Y
VC_REVN_31T60D|VC_REVN_31T60D <> 0|Y
DATA_REVN_31T60D|DATA_REVN_31T60D <> 0|Y
ARPU_AVG_3M|ARPU_AVG_3M <> 0|Y
DATA_TOPPING_AMT_31T60D|DATA_TOPPING_AMT_31T60D IS NOT NULL|Y
VC_TOPPING_AMT_31T60D|VC_TOPPING_AMT_31T60D IS NOT NULL|Y
COMBO_TOPPING_AMT_31T60D|COMBO_TOPPING_AMT_31T60D IS NOT NULL|Y
SIM_SPCL_TYPE|SIM_SPCL_TYPE IS NOT NULL|Y
DVC_DUAL_SIM_CAPABLE|DVC_DUAL_SIM_CAPABLE IS NOT NULL|Y
DATA_VOL_MB_L7D|DATA_VOL_MB_L7D IS NOT NULL|Y
VC_ONNET_MOU_L30D|VC_ONNET_MOU_L30D IS NOT NULL|Y
VC_OFFNET_MOU_L30D|VC_OFFNET_MOU_L30D IS NOT NULL|Y
DATA_VOL_MB_31T60D|DATA_VOL_MB_31T60D IS NOT NULL|Y
VC_ONNET_MOU_31T60D|VC_ONNET_MOU_31T60D IS NOT NULL|Y
VC_OFFNET_MOU_31T60D|VC_OFFNET_MOU_31T60D IS NOT NULL|Y
SWTC_ON_RSN_SRC_CD|SWTC_ON_RSN_SRC_CD IS NOT NULL|Y
DTAC_RWRD_SEGMENT|DTAC_RWRD_SEGMENT IS NOT NULL|Y
DATA_REV_ACTV_DAY_L30D|DATA_REV_ACTV_DAY_L30D IS NOT NULL|Y
VC_REV_ACTV_DAY_L30D|VC_REV_ACTV_DAY_L30D IS NOT NULL|Y
DATA_VC_REV_ACTV_L30D|DATA_VC_REV_ACTV_L30D IS NOT NULL|Y
DATA_USG_AMT_L30D|DATA_USG_AMT_L30D IS NOT NULL|Y
DATA_PKG_SBSCRPN_AMT_L30D|DATA_PKG_SBSCRPN_AMT_L30D IS NOT NULL|Y
VC_USG_AMT_L30D|VC_USG_AMT_L30D IS NOT NULL|Y
VC_PKG_SBSCRPN_AMT_L30D|VC_PKG_SBSCRPN_AMT_L30D IS NOT NULL|Y
SBSCRPN_PKG_LATEST_ACTY_DT|SBSCRPN_PKG_LATEST_ACTY_DT IS NOT NULL|Y
SLNT_OUTG_LATEST_ACTY_DT|SLNT_OUTG_LATEST_ACTY_DT IS NOT NULL|Y
CNST_STTS|CNST_STTS IS NOT NULL|Y
EOC_SEGMENT|EOC_SEGMENT IS NOT NULL|N
PKG_DISCOUNT_FLG|PKG_DISCOUNT_FLG IS NOT NULL|Y
EOC_DVC_PKG_END_DTTM|EOC_DVC_PKG_END_DTTM IS NOT NULL|N
LONG_VALD_DATA_PKG_END_DT|LONG_VALD_DATA_PKG_END_DT IS NOT NULL|Y
DVC_OS|DVC_OS IS NOT NULL|Y
DVC_BRAND|DVC_BRAND IS NOT NULL|Y
ACQUSITION_ELIG_END_DTTM|ACQUSITION_ELIG_END_DTTM IS NOT NULL|Y
LOAN_CR_LMT_AMT|LOAN_CR_LMT_AMT IS NOT NULL|Y
IN_CE_DTTM|IN_CE_DTTM IS NOT NULL|Y
USE_JAIDEE_SERVICE_FLG|USE_JAIDEE_SERVICE_FLG IS NOT NULL|Y
SOS_ELIGIBLE_FLG|SOS_ELIGIBLE_FLG IS NOT NULL|Y
AUTO_BORROW_FLG|AUTO_BORROW_FLG IS NOT NULL|Y
SLNT_OUTG_DAY_BF_NBTC10GB|SLNT_OUTG_DAY_BF_NBTC10GB IS NOT NULL|Y
DATA_REVN_LAST3M|DATA_REVN_LAST3M IS NOT NULL|Y
NBTC_FREE10GB_RESULT_CD|NBTC_FREE10GB_RESULT_CD IS NOT NULL|N
LATEST_FREE_JAKWAN_DT|LATEST_FREE_JAKWAN_DT IS NOT NULL|N
CONSENT_NONTELCO_SERVICE|CONSENT_NONTELCO_SERVICE <> 'N/A'|Y
LIFESTYLE_SEGMENT|LIFESTYLE_SEGMENT IS NOT NULL|Y
OUTG_ACTV_DAY_L30D|OUTG_ACTV_DAY_L30D IS NOT NULL|Y
MAX_REFILL_AMT_L60D|MAX_REFILL_AMT_L60D IS NOT NULL|Y
CMPGN_BANK_RFLL_CNT|CMPGN_BANK_RFLL_CNT IS NOT NULL|N
AUTO_RCUR_SUSP_PKG_CD|AUTO_RCUR_SUSP_PKG_CD IS NOT NULL|Y
WINBACK_OFFER_CODE|WINBACK_OFFER_CODE IS NOT NULL|Y
SLNT_2WAY_LATEST_ACTY_DT|SLNT_2WAY_LATEST_ACTY_DT IS NOT NULL|Y
TOPP_DROP_STOP_FLG|TOPP_DROP_STOP_FLG IS NOT NULL|Y
MAX_LONG_VALD_DATA_COMBO_PKG_END_DT|MAX_LONG_VALD_DATA_COMBO_PKG_END_DT IS NOT NULL|N
SWEET_HEART_FLAG|SWEET_HEART_FLAG IS NOT NULL|N
BAR_NET_FLAG|BAR_NET_FLAG IS NOT NULL|N
"

printf "${COLUMNLIST}" |
while IFS="\n" read -r CHK_COLUMN
do
    CHCKFLG=$(echo "${CHK_COLUMN}" | awk -F"|" '{print $3}')
    #CLMNELEMN=($(echo "${CHK_COLUMN}" | sed 's/,/ /g'))
    CHCKCOLNM=$(echo "${CHK_COLUMN}" | awk -F"|" '{print $1}')
    CHCHCONDI=$(echo "${CHK_COLUMN}" | awk -F"|" '{print $2}')

    ## VALIDATE DATA
    if [ "${CHCKFLG}" == "Y" ]
    then
    
       MSG="Check null in ${CHCKCOLNM} column"
    
        VALID_QUERY=$(echo "
        SELECT CASE WHEN COUNT(*)>=1 THEN 'Y' ELSE 'N' END
        FROM (
          SELECT ${CHCKCOLNM}
          FROM ${DB_AGG}.OB_CMP_PREPAID_PROF
          WHERE ${CHCHCONDI}
          LIMIT 1
        ) A
        ")
    
        #ksh ${PATH_ENGINE}/Ebiz_OLAP_ValidateSQL.ksh ${PROCESS_NAME} ${DATA_DATE} "${VALID_QUERY}" "${MSG}"
        vsql -qtc "${VALID_QUERY}" -o ${TempOutput}

        if [ $? -ne 0 ]
        then
           exit 8
        fi

        CheckFlag=$(cat ${TempOutput} | awk '{print $1}')    
        if [ ${CheckFlag} = "N" ]
        then
            CntInVal=$(echo ${CntInVal} + 1 | bc)
            #echo "Column: ${CHK_COLUMN} NOT OK" | tee -a ${FileTemp}
            #printf 'Column => %-80sNOT OK\n' ${CHK_COLUMN}  | tee -a ${FileTemp}
            STR_STTS="Inacculate"
            printf '%3s.Column => %-60s%30s\n' "${LineNO}" "${CHCKCOLNM}" "${STR_STTS}" |  tee -a ${FileTemp}
        else
            #echo "Column: ${CHK_COLUMN} OK" | tee -a ${FileTemp}
            #printf 'Column => %-80sOK\n' ${CHK_COLUMN} 
            STR_STTS="Accurate"
            printf '%3s.Column => %-60s%30s\n' "${LineNO}" "${CHCKCOLNM}" "${STR_STTS}" 
        fi
        
    else
        printf '%3s.Column => %-60s%30s\n' "${LineNO}" "${CHCKCOLNM}" "NOT CHECK"
    fi
    LineNO=$(echo ${LineNO} + 1 | bc)
done 

if [ ${CntInVal} -gt 0 ]
then
    echo "Alert mail to file's owner."
    sendmailx ${FileTemp}
    #mailhtml ${FileTemp}
    exit 4
fi

rm -f ${FileTemp} ${TempOutput}


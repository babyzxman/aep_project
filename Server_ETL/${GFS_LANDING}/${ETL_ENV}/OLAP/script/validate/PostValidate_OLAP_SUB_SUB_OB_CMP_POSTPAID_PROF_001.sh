#!/bin/bash
##########################################################################################
# Script Name    : PostValidate_OLAP_SUB_SUB_OB_CMP_PREPAID_PROF_001.sh
# Parameter      :
# Project        :
# Area           : Billing
# Summary period :
# Author         : Naruebej H.
# Date Created   : 2020-11-06
#1.0	Krailas S. 	Add column validate not null  (PREFER_VALID,Y PREFER_VALID_DATA,Y PREFER_VALID_VC,Y SEGMENT_VC_TYPE,Y SEGMENT_DATA_TYPE,Y)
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
manthana.thongkam@dtac.co.th,
porntipS@dtac.co.th,
jutharat.manassakorn@dtac.co.th"

bccto=""

sendmailx()
{
    SUBJECT="AEP Outbound: Postpaid Profile null alert! (${PROCESS_NAME}: ${DATA_DATE} )"
#    mailto="manthana.thongkam@dtac.co.th,porntipS@dtac.co.th,jutharat.manassakorn@dtac.co.th,chananyu.trisattayathisathan@dtac.co.th"

    echo "Sending email to outbound owner"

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

COLUMNLIST=" SUBR_ID,N
 MSISDN,N
 ACCT_ID,N
 MODEL_VC_QUOTA,N
 MODEL_DATA_QUOTA_MB,N
 DOM_REV,N
 OVER_PACK_FL,N
 MODEL_PKG_SEGMENT,N
 SEGMENT_UP_TYPE,N
 MODEL_PKG_CD,N
 MODEL_PKG_CD,N
 OFFER_UP_PKGGRP_1,N
 OFFER_UP_PKGCD_1,N
 OFFER_UP_PKGGRP_2,N
 OFFER_UP_PKGCD_2,N
 OFFER_UP_PKGGRP_3,N
 OFFER_UP_PKGCD_3,N
 MOST_BUY_VC_PKGCD,N
 MOST_BUY_VC_PKG_TYPE,N
 MOST_BUY_VC_WEIGHT,N
 MOST_BUY_DATA_PKGCD,N
 MOST_BUY_DATA_PKG_TYPE,N
 MOST_BUY_DATA_WEIGHT,N
 RECENT_BUY_VC_PKGCD,N
 RECENT_BUY_VC_PKG_TYPE,N
 RECENT_BUY_VC_WEIGHT,N
 RECENT_BUY_DATA_PKGCD,N
 RECENT_BUY_DATA_PKG_TYPE,N
 RECENT_BUY_DATA_WEIGHT,N
 MIN_VC_PRICE,N
 MIN_VC_TOP_FEEPERDAY,N
 MIN_VC_TOP_USGPERDAY,N
 MIN_DATA_PRICE,N
 MIN_DATA_TOP_FEEPERDAY,N
 MIN_DATA_TOP_USGPERDAY_MB,N
 MIN_DATA_TOP_USGPERDAY_MIN,N
 MAX_VC_TOP_FEEPERMIN,N
 MAX_DATA_TOP_FEEPERMB,N
 SEGMENT_TYPE,N
 PKG_FEE,N
 SCORE_ORDER,N
 USG_DATA_MB,N
 USG_MOU_ONNET,N
 USG_MOU_OFFNET,N
 UNBILL_DATA,N
 UNBILL_AMT_OFFNET,N
 UNBILL_AMT_ONNET,N
 UNBILL_CURR_DT,N
 MNTH1_ID,N
 MNTH1_VC_DOM_MOU,N
 MNTH1_DATA_VOL_DOM_MB,N
 MNTH2_ID,N
 MNTH2_VC_DOM_MOU,N
 MNTH2_DATA_VOL_DOM_MB,N
 MNTH3_ID,N
 MNTH3_VC_DOM_MOU,N
 MNTH3_DATA_VOL_DOM_MB,N
 ACCT_CLASS_CD,N
 SBSCRPN_CLASS_CD,N
 CCB_STAT_CD,N
 DVC_TYPE,N
 DVC_CLASS,N
 PREF_SMS_CNTC_LANG,N
 BAR_SMS_FLG,N
 BAR_PRMSG_FLG,N
 AS_OF_DT,N
 CMP_SWTCH_ON_DT,Y
 DVC_DUAL_SIM_CAPABLE,N
 ACCT_LAST_INFO_DTTM,Y
 DTAC_RWRD_SEGMENT,N
 CNST_STTS,N
 EOC_SEGMENT,N
 EOC_PROACT_PKG_END_DTTM,N
 EOC_REACT_PKG_END_DTTM,N
 EOC_DVC_PKG_END_DTTM,N
 VC_PKG_FEE,N
 DATA_PKG_FEE,N
 OFFER_C_PKGGRP_1,N
 OFFER_C_PKGCD_1,N
 SEGMENT_C_TYPE,N
 INFO_C_FL,N
 MODEL_PKG_CD_1,N
 OFFER_R_PKGGRP_1,N
 OFFER_R_PKGCD_1,N
 SEGMENT_R_TYPE,N
 INFO_R_FL,N
 MODEL_PKG_CD_2,N
 CURR_MAIN_PKG_STRT_DTTM,N
 OFFER_ONTOP_C_PKGCD_1,N
 OFFER_UPSS_PKGGRP_1,N
 OFFER_UPSS_PKGGRP_2,N
 DVC_OS,N
 SIM_SPCL_TYPE_CD,N
 DVC_BRAND,N
 IR_ZONE_CD,N
 MIN_SMP_FEE,N
 MIN_VOICE_FEE,N
 MIN_DATA_FEE,N
 VC_USAGE_BAND,N
 DATA_USAGE_BAND,N
 CONSENT_NONTELCO_SERVICE,N
 NEXT_UPSELL_PKG_FLG,N
 DIGITAL_PAYMENT_FLG,N
 RECURRING_PAYMENT_FLG,N
 LIFESTYLE_SEGMENT,N
 FIRST_SWTCHON_DATE,Y
 BIRTHDAY_DATE,Y
 OFFER_ONTOP_R_PKGCD_1,N
 CREDIT_SCORE,N
 OFFER_BUY_DVC_CARE_FLG,N
 PO_FRAUD_FLG,N
 BAR_CPA_FLG,N
 PREFER_VALID,Y
 PREFER_VALID_DATA,Y
 PREFER_VALID_VC,Y
 SEGMENT_VC_TYPE,Y
 SEGMENT_DATA_TYPE,Y"

for CHK_COLUMN in ${COLUMNLIST}
do
    CLMNELEMN=($(echo "${CHK_COLUMN}" | sed 's/,/ /g'))
    ## VALIDATE DATA
    
    if [ "${CLMNELEMN[1]}" == "Y" ]
    then
    
       MSG="Check null in ${CLMNELEMN[0]} column"
    
        VALID_QUERY=$(echo "
        SELECT CASE WHEN COUNT(*)>=1 THEN 'Y' ELSE 'N' END
        FROM (
          SELECT ${CLMNELEMN[0]}
          FROM ${DB_AGG}.OB_CMP_POSTPAID_PROF
          WHERE ${CLMNELEMN[0]} IS NOT NULL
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
            STR_STTS="NOT OK, It's null."
            printf '%3s.Column => %-60s%30s\n' "${LineNO}" "${CLMNELEMN[0]}" "${STR_STTS}" |  tee -a ${FileTemp}
        else
            #echo "Column: ${CHK_COLUMN} OK" | tee -a ${FileTemp}
            #printf 'Column => %-80sOK\n' ${CHK_COLUMN} 
            STR_STTS="OK."
            printf '%3s.Column => %-60s%30s\n' "${LineNO}" "${CLMNELEMN[0]}" "${STR_STTS}" 
        fi
    else
        printf '%3s.Column => %-60s%30s\n' "${LineNO}" "${CLMNELEMN[0]}" "NOT CHECK"
    fi
    LineNO=$(echo ${LineNO} + 1 | bc)
done 

if [ ${CntInVal} -gt 0 ]
then
    sendmail ${FileTemp}
    exit 4
fi

rm -f ${FileTemp} ${TempOutput}


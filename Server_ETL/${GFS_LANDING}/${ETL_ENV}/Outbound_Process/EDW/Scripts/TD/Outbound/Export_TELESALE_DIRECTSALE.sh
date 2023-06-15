#!/bin/ksh
##################################################################################################
#
# DESCRIPTION		: Export_TELESALE_DIRECTSALE.sh
# AUTHOR	        : Kanokwan R.
# CREATED DATE		: 2022-12-20
# FILE_NAME		    : TELESALE_DIRECTSALE_${YYYYMMDD}.txt.gpg
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
# 2023-03-16 Kanokwan R.     change conditon from SALES_RESULT AS SALES_RESULT to WRAPUP_RESULT_LV1 AS SALES_RESULT
# 2023-03-22 Kanokwan R.     add mail and change condition LEAD_CHNL IN ('Walk In','Self Service') to LEAD_CHNL = 'Walk In'
# 2023-03-28 Kanokwan R.     rename column SALES_RESULT to SALES_RESULT_LV1 and add column SALES_RESULT_LV2
# 2023-05-23 Kanokwan R.     add column CMPGN_TRNS_ID
# 2023-06-15 Kanokwan R.     add mail : Wanicha.K@dtac.co.th;PitchanunP@dtac.co.th
##################################################################################################


############ Get Varible Parameter ##########
. ~${LOGNAME}/EDW.cfg

############ Get Configuration file ##########

##### Get Configuration file #####
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc
. ${TDENV}/EDW/CONF/TD/Database_Component.inc

TOTAL_ROWS=0

#PROGNAME=`basename $0`

Usage()
{
        echo "usage: ${PROGNAME} [Process Name][Database Name] [Table Name] [Export File] [Log File] [Business Date] [Split Rows]"
}

if [ $# -ge 6 ];
then
        PROCESS_NAME=$1
        DB=$2
        TABLE_NAME=$3
        EXPORT_FILE=$4
        LOG_FILE_EXPORT=$5
        BUSINESSDATE=$6
        SplitRows=$7
else
        Usage
        return 9
fi

PathName=$(dirname "${EXPORT_FILE}")

LogTemp="${OutboundLogPath}/LOG_${PROCESS_NAME}.temp"
FileTempA="${OutboundLogPath}/File_${PROCESS_NAME}.temp"



#LOGFILE="${ProcessLogPath}/${PROCESS_NAME}.log"
#LOGFILEOutbound="${OutboundLogPath}/${PROCESS_NAME}.log"


#Output_path="/gfs_landing1/OUTPUT/CMP"

rm -f ${LogTemp} ${FileTempA}



BD_MNTH=`echo ${BUSINESS_DATE} | cut -c6-7`
BD_YEAR=`echo ${BUSINESS_DATE} | cut -c1-4`
BD_DAY=`echo ${BUSINESS_DATE} | cut -c9-10`
YYYYMMDD=`echo ${BD_YEAR}${BD_MNTH}${BD_DAY}`
HH=`date "+%T"| cut -c1-2`
MM=`date "+%T"| cut -c4-5`
SS=`date "+%T"| cut -c7-8`
HHMMSS=`echo ${HH}${MM}${SS}`

DATE_DATE=`echo ${BUSINESSDATE}`
DATADATE=$(echo "${BUSINESSDATE}"|sed 's/-//g')


#### EXPORT file register_mmyyyy.txt #### 
FileName="TELESALE_DIRECTSALE_${YYYYMMDD}.csv"
#FullFileName="${Output_path}/${FileName}"
FullFileName=`echo "${PathName}/${FileName}"`

ExpQry=`echo "

select 'TRANSACTION_DATE'
,'TRANSACTION_TIME'
,'TYPE'
,'CHANNELS'
,'RETAILER_CODE'
,'EMAIL'
,'AGENT_LOCATION'
,'AGENT_USERNAME'
,'CUSTOMER_FIRST_NAME'
,'CUSTOMER_LAST_NAME'
,'CUSTOMER_CONTACT_NO1'
,'CUSTOMER_CONTACT_NO2'
,'SUBSCRIBER_TYPE'
,'INTERESTED_PACKAGE_PLAN'
,'CONTACT_DATE'
,'CONTACT_NO'
,'CONTACT_RESULT'
,'CONTACT_BY'
,'UNREACHED_REASON'
,'ORDER_BY'
,'ORDER_DATE'
,'ACTUAL_PKG_CODE'
,'ACTUAL_PKG_NAME'
,'SALES_RESULT_LV1'
,'SALES_RESULT_LV2'
,'CONSENT_IVR_STATUS'
,'INSTALLATION_DATE'
,'STATUS'
,'INSTALLATION_FAIL_REASON'
,'CAMPAIGN_TRANSACTION_ID';

--Data
  SELECT    CAST(LEAD_CRTD_DATE AS DATE) AS TRANSACTION_DATE
           ,TO_CHAR(LEAD_CRTD_DATE,'HH24:MI') AS TRANSACTION_TIME
           ,LEAD_CHNL  AS TYPE
           ,DTAC_AGENT_CHNL        AS CHANNELS
           ,DTAC_AGENT_PRTNR_CD    AS RETAILER_CODE
           ,VoltageSecureAccess(DTAC_AGENT USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf') AS EMAIL
           ,DTAC_AGENT_PRTNR_NM    AS AGENT_LOCATION
           ,DTAC_AGENT_USER_CD       AS AGENT_USERNAME
           ,VoltageSecureAccess(CUST_NM USING PARAMETERS format='PREDEFINED::UNICODE_BASE32K', config_dfs_path='/voltagesecure/conf') AS CUSTOMER_FIRST_NAME
           ,VoltageSecureAccess(CUST_NM USING PARAMETERS format='PREDEFINED::UNICODE_BASE32K', config_dfs_path='/voltagesecure/conf') AS CUSTOMER_LAST_NAME
           ,VoltageSecureAccess(CUST_CONTACT_NUM1 USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf') AS CUSTOMER_CONTACT_NO1
		   ,VoltageSecureAccess(CUST_CONTACT_NUM2 USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf') AS CUSTOMER_CONTACT_NO2
           ,SUBSCRIBER_TYPE       AS SUBSCRIBER_TYPE
           ,INTEREST_PROD         AS INTERESTED_PACKAGE_PLAN
           ,CAST(CALL_DTTM AS DATE) AS CONTACT_DATE
           ,VoltageSecureAccess(CUST_CONTACT_NUM USING PARAMETERS format='AlphaNumeric', config_dfs_path='/voltagesecure/conf') AS CONTACT_NO
           ,CONTACTABLE           AS CONTACT_RESULT
           ,TELESALE_AGENT_ID     AS CONTACT_BY
           ,CALL_RESULT           AS UNREACHED_REASON
           ,PRTNR_CD              AS ORDER_BY
           ,ORDER_DATE            AS ORDER_DATE
           ,PROMO_CD              AS ACTUAL_PKG_CODE
           ,PROMO_DESC            AS ACTUAL_PKG_NAME
           ,WRAPUP_RESULT_LV1          AS SALES_RESULT_LV1
           ,WRAPUP_RESULT_LV2          AS SALES_RESULT_LV2
           ,CALL_CONSENT_RESULT      AS CONSENT_IVR_STATUS
           ,INSTALLATION_DATE     AS INSTALLATION_DATE
           ,ORDER_STATUS          AS STATUS
           ,CNCL_RSN              AS INSTALLATION_FAIL_REASON
           ,CMPGN_TRNS_ID AS CAMPAIGN_TRANSACTION_ID
    FROM ${DB_AGG}.DAIL_CMPGN_TELESALE AS A
    WHERE CAST(LEAD_CRTD_DATE AS DATE) BETWEEN DATE'${DATE_DATE}' -59 AND  DATE'${DATE_DATE}'
 AND DAY_ID =  DATE'${DATE_DATE}'
 AND   LEAD_CHNL = 'Walk In';
"`

rm -f ${FullFileName}

# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
#-- Export File --#
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${FullFileName}" -lf "${LOG_FILE_EXPORT}"


RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}
#TOTAL_ROWS_INSERT=${ACTIVITY_COUNT}
#iecho "RETURN CODE = ${RETURN_CODE}"
iecho "TOTAL ROWS = ${ACTIVITY_COUNT}"

# ======================================================== #
# Convert UTF                                              #
# ======================================================== #
#new_file=${FullFileName}.new
#iconv -f iso-8859-11 -t UTF-8 ${FullFileName} > ${new_file}  
#mv ${new_file} ${FullFileName}


if [ ${TOTAL_ROWS} -gt 1 ]
then 
  #iecho "INF: Sending mail ..."
  # ======================================================== #
  # Send mail                                                #
  # ======================================================== #
  
      message_body=${OutboundLogPath}/Mail_content_${PROCESS_NAME}.html
    rm -f ${message_body}

# Create HTML for send e-mail
(
echo "<html>"
echo "<body>"
echo "Dear all,"
echo "<br/>"
echo "<p>&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;Please kindly see the attached file.</p>"
echo ""
echo "<br/>"
echo "This email has been generated automatically from BI System. Please do not reply to this email. Any questions, please contact TechMDTACL2@TechMahindra.com."
echo "<br/>"
echo "<br/>"
echo "<p>Best Regards,<br/>"
echo "BI Data Management Team.<br/></p>"
echo ""
echo "</body>"
echo "</html>"
) > ${message_body}

echo ${message_body}
  
  #mail_to="VDPPBK03@dtac.co.th"
  #mail_cc="manthana.thongkam@dtac.co.th"
  #mail_bcc="paradee.leelasettakul@dtac.co.th"
  
  mail_to="PeerapatW@dtac.co.th;SuwimonTi@dtac.co.th;Puntrika@dtac.co.th;Nitipat@dtac.co.th;Voraphon@dtac.co.th;TradeCampaign@dtac.co.th;PhusadeeP@dtac.co.th;TassaneT@dtac.co.th;RangsanJ@dtac.co.th;KanokwaP@dtac.co.th;JirapanR@dtac.co.th;Pakavadee@dtac.co.th;SilachaW@dtac.co.th;Sarisa.T@dtac.co.th;Pornsarun@dtac.co.th;KanyaL@dtac.co.th;Kannika@dtac.co.th;ranitta.suksong@dtac.co.th;Wanicha.K@dtac.co.th;PitchanunP@dtac.co.th"
  mail_cc=""
  mail_bcc="manthana.thongkam@dtac.co.th;TechMDTACL2@TechMahindra.com"
  
  mail_subj="FMC Lead : Outbound Report as of ${DATADATE}"
 
  mutt -e "set content_type=text/html" -s "${mail_subj}" -c "${mail_cc}" -b "${mail_bcc}" -a "${FullFileName}" -- "${mail_to}" < ${message_body} 
  
fi


#!/bin/ksh
##################################################################################################
# SCRIPT NAME      :
# DESCRIPTION      : export file to landing zone for commission
# AUTHOR           : Kosin Y
# CREATED DATE     : 2021-04-28
##################################################################################################
# CHANGED REVISION
# 2021-06-22 : Change .sql To .sh and Convert encoding
# Wasin P.	2021-12-23 : adding DTAC ID
##################################################################################################


#-- Get Varible Parameter --#
. ~${LOGNAME}/EDW.cfg

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc


TOTAL_ROWS=0

Usage()
{
  echo "usage: ${PROGNAME} [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]"
}

if [ $# -eq 6 ]
then
  PROCESS_NAME=$1
  DB=$2
  TABLE_NAME=$3
  EXPORT_FILE_NAME=$4
  LOG_FILE_EXPORT=$5
  BUSINESSDATE=$6
else
  Usage
  return 9
fi

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Database_Component.inc


# ================================================================================== #
# Export Path Name: /gfs_landing1/OUTPUT/DGT/                                        #
# Export File Name: updownsell_Digital_YYYYMMDD.csv                                  #
# ================================================================================== #

    ExpQry="
            --Header
            SELECT 
            'DTAC_ID'
            ,'DAY_ID'
            ,'MNTH_ID'
            ,'SUBR_ID'
            ,'CURR_SBSCRPN_ID'
            ,'ACCT_CLASS_CD'
            ,'TELP_TYPE'
            ,'CURR_SWON_DT'
            ,'SWON_RSN_CD'
            ,'SWON_RSN_NM'
            ,'AOU_POST'
            ,'SWOF_DT'
            ,'CURR_SBSCRPN_STAT_CD'
            ,'SBSCRPN_LAST_SSPND_CD'
            ,'SBSCRPN_LAST_SSPND_DT'
            ,'AGENT_CD'
            ,'RTR_CD'
            ,'RTR_NM'
            ,'PREV_MNTH_PKG_CD'
            ,'PREV_MNTH_PKG_NM'
            ,'CURR_PKG_CD'
            ,'CURR_PKG_NM'
            ,'CURR_PKG_FEE_SHRE'
            ,'CURR_NO_OF_SHRE_SUBR'
            ,'CURR_PKG_FEE_DISCT'
            ,'CURR_PKG_STRT_DTTM'
            ,'CURR_PKG_END_DTTM'
            ,'CURR_PKG_APPL_DTTM'
            ,'UPSLL_CHNL_GRP'
            ,'UPSLL_CHNL_CAT'
            ,'UPSL_CHNL_TYPE'
            ,'UPSLL_CHNL_SYSTEM'
            ,'DOM_REVN_AMNT'
            ,'DOM_AVG3_REVN_AMNT'
            ,'AF_DOM_REVN_AMNT'
            ,'INCNTV_FEE_2_FEE_SHRE'
            ,'INCNTV_FEE_2_FEE_DISCT'
            ,'INCNTV_DOM_REVN_2_FEE'
            ,'INCNTV_DOM_AVG3_REVN_2_FEE'
            ,'INCNTV_DOM_AVG3_2_FEE_DISCT'
            ,'INCNTV_DOM_AVG3_2_AF_DOM_REVN'
            ,'IN_BASKET_FLG'
            ,'CHG_MAIN_REASON'
            ,'RETENTION_FLG'
            ,'DVC_ACTIVE_FLG'
            ,'DVC_END3M_FLG'
            ,'NICE_NUMBER_FLG'
            ,'NICE_END3M_FLG'
            ,'PROMO_END_2M_FLG'
            ,'F2F_INDICATOR'
            ,'F2F_DISCT_INDICATOR'
            ,'A2F_INDICATOR'
            ,'A2F_DISCT_INDICATOR'
            ,'A2A_INDICATOR'
            ,'UPSL_PKG_TYPE'
            ,'MEASURE_FLAG'
            ;
            
            --DATA
            SELECT 
                COALESCE(TO_CHAR(DTID.DTAC_ID),'') AS DTAC_ID
                ,COALESCE(TO_CHAR(A.DAY_ID),'') AS DAY_ID
                ,COALESCE(TO_CHAR(A.MNTH_ID),'') AS MNTH_ID
                ,COALESCE(TO_CHAR(A.SUBR_ID),'') AS SUBR_ID
                ,COALESCE(TO_CHAR(A.CURR_SBSCRPN_ID),'') AS CURR_SBSCRPN_ID
                ,COALESCE(TO_CHAR(A.ACCT_CLASS_CD),'') AS ACCT_CLASS_CD
                ,COALESCE(TO_CHAR(A.TELP_TYPE),'') AS TELP_TYPE
                ,COALESCE(TO_CHAR(A.CURR_SWON_DT),'') AS CURR_SWON_DT
                ,COALESCE(TO_CHAR(A.SWON_RSN_CD),'') AS SWON_RSN_CD
                ,COALESCE(TO_CHAR(A.SWON_RSN_NM),'') AS SWON_RSN_NM
                ,COALESCE(TO_CHAR(A.AOU_POST),'') AS AOU_POST
                ,COALESCE(TO_CHAR(A.SWOF_DT),'') AS SWOF_DT
                ,COALESCE(TO_CHAR(A.CURR_SBSCRPN_STAT_CD),'') AS CURR_SBSCRPN_STAT_CD
                ,COALESCE(TO_CHAR(A.SBSCRPN_LAST_SSPND_CD),'') AS SBSCRPN_LAST_SSPND_CD
                ,COALESCE(TO_CHAR(A.SBSCRPN_LAST_SSPND_DT),'') AS SBSCRPN_LAST_SSPND_DT
                ,COALESCE(TO_CHAR(A.AGENT_CD),'') AS AGENT_CD
                ,COALESCE(TO_CHAR(A.RTR_CD),'') AS RTR_CD
                ,COALESCE(TO_CHAR(A.RTR_NM),'') AS RTR_NM
                ,COALESCE(TO_CHAR(A.PREV_MNTH_PKG_CD),'') AS PREV_MNTH_PKG_CD
                ,COALESCE(TO_CHAR(A.PREV_MNTH_PKG_NM),'') AS PREV_MNTH_PKG_NM
                ,COALESCE(TO_CHAR(A.CURR_PKG_CD),'') AS CURR_PKG_CD
                ,COALESCE(TO_CHAR(A.CURR_PKG_NM),'') AS CURR_PKG_NM
                ,COALESCE(TO_CHAR(A.CURR_PKG_FEE_SHRE::DECIMAL(18,8)),'') AS CURR_PKG_FEE_SHRE
                ,COALESCE(TO_CHAR(A.CURR_NO_OF_SHRE_SUBR),'') AS CURR_NO_OF_SHRE_SUBR
                ,COALESCE(TO_CHAR(A.CURR_PKG_FEE_DISCT::DECIMAL(18,8)),'') AS CURR_PKG_FEE_DISCT
                ,COALESCE(TO_CHAR(A.CURR_PKG_STRT_DTTM),'') AS CURR_PKG_STRT_DTTM
                ,COALESCE(TO_CHAR(A.CURR_PKG_END_DTTM),'') AS CURR_PKG_END_DTTM
                ,COALESCE(TO_CHAR(A.CURR_PKG_APPL_DTTM),'') AS CURR_PKG_APPL_DTTM
                ,COALESCE(TO_CHAR(A.UPSLL_CHNL_GRP),'') AS UPSLL_CHNL_GRP
                ,COALESCE(TO_CHAR(A.UPSLL_CHNL_CAT),'') AS UPSLL_CHNL_CAT
                ,COALESCE(TO_CHAR(A.UPSL_CHNL_TYPE),'') AS UPSL_CHNL_TYPE
                ,COALESCE(TO_CHAR(A.UPSLL_CHNL_SYSTEM),'') AS UPSLL_CHNL_SYSTEM
                ,COALESCE(TO_CHAR(A.DOM_REVN_AMNT::DECIMAL(18,4)),'') AS DOM_REVN_AMNT
                ,COALESCE(TO_CHAR(A.DOM_AVG3_REVN_AMNT::DECIMAL(18,4)),'') AS DOM_AVG3_REVN_AMNT
                ,COALESCE(TO_CHAR(A.AF_DOM_REVN_AMNT::DECIMAL(18,4)),'') AS AF_DOM_REVN_AMNT
                ,COALESCE(TO_CHAR(A.INCNTV_FEE_2_FEE_SHRE::DECIMAL(18,8)),'') AS INCNTV_FEE_2_FEE_SHRE
                ,COALESCE(TO_CHAR(A.INCNTV_FEE_2_FEE_DISCT::DECIMAL(18,8)),'') AS INCNTV_FEE_2_FEE_DISCT
                ,COALESCE(TO_CHAR(A.INCNTV_DOM_REVN_2_FEE::DECIMAL(18,8)),'') AS INCNTV_DOM_REVN_2_FEE
                ,COALESCE(TO_CHAR(A.INCNTV_DOM_AVG3_REVN_2_FEE::DECIMAL(18,8)),'') AS INCNTV_DOM_AVG3_REVN_2_FEE
                ,COALESCE(TO_CHAR(A.INCNTV_DOM_AVG3_2_FEE_DISCT::DECIMAL(18,8)),'') AS INCNTV_DOM_AVG3_2_FEE_DISCT
                ,COALESCE(TO_CHAR(A.INCNTV_DOM_AVG3_2_AF_DOM_REVN::DECIMAL(18,8)),'') AS INCNTV_DOM_AVG3_2_AF_DOM_REVN
                ,COALESCE(TO_CHAR(A.IN_BASKET_FLG),'') AS IN_BASKET_FLG
                ,COALESCE(TO_CHAR(A.CHG_MAIN_REASON),'') AS CHG_MAIN_REASON
                ,COALESCE(TO_CHAR(A.RETENTION_FLG),'') AS RETENTION_FLG
                ,COALESCE(TO_CHAR(A.DVC_ACTIVE_FLG),'') AS DVC_ACTIVE_FLG
                ,COALESCE(TO_CHAR(A.DVC_END3M_FLG),'') AS DVC_END3M_FLG
                ,COALESCE(TO_CHAR(A.NICE_NUMBER_FLG),'') AS NICE_NUMBER_FLG
                ,COALESCE(TO_CHAR(A.NICE_END3M_FLG),'') AS NICE_END3M_FLG
                ,COALESCE(TO_CHAR(A.PROMO_END_2M_FLG),'') AS PROMO_END_2M_FLG
                ,COALESCE(TO_CHAR(A.F2F_INDICATOR),'') AS F2F_INDICATOR
                ,COALESCE(TO_CHAR(A.F2F_DISCT_INDICATOR),'') AS F2F_DISCT_INDICATOR 
                ,COALESCE(TO_CHAR(A.A2F_INDICATOR),'') AS A2F_INDICATOR
                ,COALESCE(TO_CHAR(A.A2F_DISCT_INDICATOR),'') AS A2F_DISCT_INDICATOR
                ,COALESCE(TO_CHAR(A.A2A_INDICATOR),'') AS A2A_INDICATOR
                ,COALESCE(TO_CHAR(A.UPSL_PKG_TYPE),'') AS UPSL_PKG_TYPE
                ,COALESCE(TO_CHAR(A.MEASURE_FLAG),'') AS MEASURE_FLAG
            FROM ${OLPDB}.DAIL_POP_PKG_UPSLL AS A
            LEFT JOIN (SELECT SBSCRPN_ID
                              ,DTACID AS DTAC_ID
                    FROM  ${DB_BASE}.DWR_MDD_DTAC_ID_DAILY_DATA DCID
                    LIMIT 1 OVER(PARTITION BY DCID.SBSCRPN_ID ORDER BY DCID.TIMESTAMP DESC)) AS DTID
            ON DTID.SBSCRPN_ID = A.CURR_SBSCRPN_ID
            WHERE BUSINESS_DATE = DATE '${BUSINESSDATE}' 
            AND UPSLL_CHNL_CAT = 'Digital' 
            AND UPSL_PKG_TYPE = 'Main'
            AND CURR_SBSCRPN_STAT_CD IN ('A', 'S')
            AND ACCT_CLASS_CD = 'I'
            AND MEASURE_FLAG = 'Y' ;
    "

    # ======================================================== #
    # Call FastExport Mode for Export data from Teradata table #
    # ======================================================== #
    . ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}.tmp" -lf "${LOG_FILE_EXPORT}"
 
    RETURN_CODE=$?
    TOTAL_ROWS=$(expr ${TOTAL_ROWS:-0} + ${ACTIVITY_COUNT:-0} )

    if [ ${RETURN_CODE} -ne 0 ]
    then
      iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
      iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
      return 9
    fi

    # ======================================================== #
    # Convert character set to unicode #                       #
    # ======================================================== #

    ##for unicode supported version
    #SSH_HOSTNAME="10.94.9.26"   #NICKEL7
    SSH_HOSTNAME="nickel7"
    #SSH_HOSTNAME="10.89.88.205" #NICKEL17
    CURR_USR=$(ps -o user= -p $$ | awk '{print $1}')

    #scp  ${EXPORT_FILE_NAME}.tmp ${CURR_USR}@${SSH_HOSTNAME}:${PathName}
    xfile=$(file ${EXPORT_FILE_NAME}.tmp  | awk '{print $2}')
    iecho $xfile
    # Comment by G-Able disapble ssh remote command iconv to local iconver 2020-09-29
    # ssh ${CURR_USR}@${SSH_HOSTNAME} "iconv -f ISO885911 -t UTF16 ${EXPORT_FILE_NAME}.tmp > ${EXPORT_FILE_NAME}"
    #iconv -f ISO885911 -t UTF16 ${EXPORT_FILE_NAME}.tmp > ${EXPORT_FILE_NAME}

    iconv -f iso-8859-11 -sc -t utf-8 -sc ${EXPORT_FILE_NAME}.tmp > ${EXPORT_FILE_NAME}
    #iconv -f utf-8 -sc -t utf-16 ${EXPORT_FILE_NAME}.utf8 > ${EXPORT_FILE_NAME}
    if [ $? -ne 0 ]
    then
       iecho "ERR: Convert file ${EXPORT_FILE_NAME}.tmp to ${EXPORT_FILE_NAME} failed" | tee -a ${LOGFILE}
       rm -f ${EXPORT_FILE_NAME}.tmp
       #rm - ${EXPORT_FILE_NAME}.utf8
    else
       rm -f ${EXPORT_FILE_NAME}.tmp
       #rm - ${EXPORT_FILE_NAME}.utf8
       #echo "OMR_AnalyticData_POST_${YYYYMM}_${FILE_NO}.txt|${ACTIVITY_COUNT}" > ${EXPORT_CTRL_FILE_NAME}
    fi
ACTIVITY_COUNT=${TOTAL_ROWS}

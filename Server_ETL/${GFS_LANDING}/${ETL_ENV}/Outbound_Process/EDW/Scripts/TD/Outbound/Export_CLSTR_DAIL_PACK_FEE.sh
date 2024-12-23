#!/bin/ksh
#=================================================================================================
# DESCRIPTION  : Generate Email for Process P_OB_CLSTR_DAIL_PACK_FEE_D
# AUTHOR       : Sasipin S.
# CREATED DATE : 2021-07-29
# USAGE        : Export_CLSTR_DAIL_PACK_FEE.sh
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
# 1.0                    Initial Version
# 2.0     2023-10-26     Watcharin KO.         Remove condition PKGP_TYPE and Add&Remove email
#                                              Modify step alert mail 
#=================================================================================================

#-- Get Varible Parameter --#
. ~${LOGNAME}/EDW.cfg

#-- Get Configuration file --#
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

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


ExpQry=`echo "
SELECT * FROM ( 
SELECT 'Package_Group_Code','Package_Group_Name'
UNION ALL 
SELECT
        CAST(PKGP_CODE AS VARCHAR(10)) AS Package_Group_Code,
        CAST(PKGP_DESC_ENG AS VARCHAR(100)) AS Package_Group_Name
FROM DTPVTB.DWR_CCB_CS_PKGP_PCN
WHERE /*PKGP_TYPE = '10'
AND */ PKGP_CODE IN
        (SELECT DPF.PKGP_CD
        FROM DTPVTA.CLSTR_DAIL_PACK_FEE AS DPF
        LEFT JOIN DTPVTA.ODS_DEF_CLSTR_PACK_FEE AS CPF
        ON   DPF.PKGP_CD = CPF.PKGP_CD
        WHERE CPF.PKGP_CD IS NULL
        AND DPF.DAY_ID BETWEEN LAST_DAY(ADD_MONTHS(DATE'${BUSINESSDATE}',-3)) + 1
        AND DATE'${BUSINESSDATE}'
        GROUP BY 1)
GROUP BY 1,2) AS MAIN ORDER BY 1 DESC ;
"`

# ======================================================== #
# Call FastExport Mode for Export data from Vertica table #
# ======================================================== #

. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}" -lf "${LOG_FILE_EXPORT}"
RETURN_CODE=$?
TOTAL_ROWS=$( echo "${ACTIVITY_COUNT} -1" | bc)


if [ ${RETURN_CODE} -ne 0 ]
then
    iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
return 9
fi


# ======================================================== #
# Check Row count For Generating Result 
# ======================================================== #
RUN_DATE=`date +"%Y-%m-%d %T"`
CHECK_ROW=$(cat  ${EXPORT_FILE_NAME} | wc -l | sed 's/ //g')
echo ${RUN_DATE}
echo ${CHECK_ROW}
echo ${EXPORT_FILE_NAME}
if [ ${CHECK_ROW} -gt 1 ]
then
    MESSAGE_BODY="ERR: Audit Records...Failed , Please see the attachment."
else
    MESSAGE_BODY="INF: Audit Records...Pass"
fi


mailsubj="[Audit] Incomplete on Process : Missing source data Postpaid package fee value "
#message_body="Please find the Report of Cash card activated in Other channels during   to "
htmlfile=/gfs_landing1/OUTPUT/OUTBOUND/UAT_AEP/AEP/Mail_content_${PROCESS_NAME}.html

#iecho "INF: generate notify information ..."
(
echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
echo "+						M A I N"
echo "+					Master_Export_Outbound.sh"
echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
echo "Process Name		: P_OB_CLSTR_DAIL_PACK_FEE_D"
echo "Business Date		: ${BUSINESSDATE}"
echo "Execution Date		: ${RUN_DATE}"
echo "Log Process		: ${LOG_FILE_EXPORT}"
echo "+++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++++"
echo "Log Details		: ${MESSAGE_BODY}"
) > ${htmlfile}

if [ ${CHECK_ROW} -gt 1 ]
then
#        mutt -e "set Content-Type: text/html" -s "${mailsubj}" "jurairatS@dtac.co.th; panitthV@dtac.co.th; manthana.thongkam@dtac.co.th; wichaya.kongkua@dtac.co.th; thanid.thampaisarn@dtac.co.th; porntipS@dtac.co.th" -a ${EXPORT_FILE_NAME} -b "sasipin@inteltion.com;"  < ${htmlfile}
        mutt -e "set Content-Type: text/html" -s "${mailsubj}" "wichaya.kongkua@dtac.co.th; keechanun@dtac.co.th; auangkwan.phonjuntarasungnoen@truecorp.co.th; Phimonrat@truecorp.co.th; Molruedee_Pon@truecorp.co.th;" -a ${EXPORT_FILE_NAME} -c "anon.yindesook@dtac.co.th" -b "vddserv01@dtac.co.th" < ${htmlfile}
#else
#        mutt -e "set Content-Type: text/html" -s "${mailsubj}" "jurairatS@dtac.co.th; panitthV@dtac.co.th; manthana.thongkam@dtac.co.th; wichaya.kongkua@dtac.co.th; thanid.thampaisarn@dtac.co.th; porntipS@dtac.co.th" -b "sasipin@inteltion.com;"  < ${htmlfile}
fi


    #sendmail -i -t < ${htmlfile}
    mailstts=$?

    #:- remove temporary file
    #rm -f ${htmlfile}

if [ $? -ne 0 ]
then
        iecho "ERR: Send Mail CLSTR_DAIL_PACK_FEE, failed" | tee -a ${LOGFILE}
        return 1
else 
    #:- remove temporary file
    rm -f ${htmlfile}
fi




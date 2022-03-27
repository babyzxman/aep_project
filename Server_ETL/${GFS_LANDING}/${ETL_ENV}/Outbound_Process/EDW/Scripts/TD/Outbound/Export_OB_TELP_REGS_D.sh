#!/bin/ksh
##################################################################################################
#
# DESCRIPTION		: Export_OB_TELP_REGS.sh
# AUTHOR			: NAKORN D.
# CREATED DATE		: 2009-01-10
# USAGE			: Export_OB_TELP_REGS.sh [Process Name][Database Name] [Table Name] [Export File] [Log File] [Business Date]
#-------------------------------------------------------------------------------------------------
# 2010-05-13	- Laddawan T. :change format filename   -***"Critical Not rerun process"***
# 2010-06-17	- Laddawan T. :change file name support "Rerun process"
##################################################################################################


############ Get Varible Parameter ##########
. ~${LOGNAME}/EDW.cfg

############ Get Configuration file ##########

##### Get Configuration file #####
. ${TDENV}/EDW/CONF/TD/Global_Configuration.inc

TOTAL_ROWS=0

PROGNAME=`basename $0`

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



LOGFILE="${ProcessLogPath}/${PROCESS_NAME}.log"
LOGFILEOutbound="${OutboundLogPath}/${PROCESS_NAME}.log"

#EDIT BY G-ABLE TEAM CHANGE PATH
# Output_path="${TDENV}/EDW/OUTPUT/OUTBOUND/TELEPHONE"
Output_path="/gfs_landing1/OUTPUT/OUTBOUND/TELEPHONE"

rm -f ${LogTemp} ${FileTempA}


####format file name business +1 (support case rerun) ####
TGT_FILE="${LogFilePath}/tgt.tmp"
MV_FILE_F="${LogFilePath}/mv_f.tmp"
MV_FILE="${LogFilePath}/mv.tmp"

SCRIPT=`echo "SELECT CAST('${BUSINESSDATE}' AS DATE) + 1;"`
. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${TGT_FILE}" -lf "${LOGFILE}"


cat  ${TGT_FILE} | tail -1 > ${MV_FILE}
MV_FILE_FACT=`cat ${MV_FILE} | sed -e 's/^ *//' -e 's/ *$//'`
Year_T="$(echo "${MV_FILE_FACT}" | cut -d'/' -f1)"
Year="20"${Year_T}
Month="$(echo "${MV_FILE_FACT}" | cut -d'/' -f2)"
Day="$(echo "${MV_FILE_FACT}" | cut -d'/' -f3)"

YYYY=`echo ${BUSINESSDATE} | awk -F'-' '{print $1}'`
MM=`echo ${BUSINESSDATE} | awk -F'-' '{print $2}'`
DD=`echo ${BUSINESSDATE} | awk -F'-' '{print $3}'`
YYYYMMDD="${YYYY}${MM}${DD}"



#### Delete Log File #### 
rm -f ${LOGFILE} ${TGT_FILE}  ${MV_FILE}
rm -f ${LOGFILE2}
 

#### EXPORT file register_yyyymmdd.txt #### 
FileName="REGISTER_${YYYY}${MM}${DD}.TXT"
FullFileName="${PathName}/${FileName}"




#LOGFILE2="${Output_path}/LOG_REGISTER_${Year}${Month}${Day}.TXT"
#FILE_NAME2=$(basename ${FileName})
#START_DATE=`date +[%Y-%m-%d][%T]`
#FINISH_DATE=`date +[%Y-%m-%d][%T]`

# G-Able comment
# Obsolted process into table ${STGDB}.OB_TELP_REGS
# 2021-01-16
# ExportSql="SELECT  COALESCE(CAST(PACK_TYPE_CD  AS VARCHAR(255)),'')||'|'||COALESCE(CAST(PACK_TYPE_GRP_NM AS VARCHAR(255)),'')||'|'||COALESCE(CAST(REGION_CD  AS VARCHAR(255)),'')||'|'||COALESCE(CAST(COUNT(*) AS VARCHAR(255)),'')||'|'||COALESCE(TO_CHAR(SWTCH_ON_DT,'YYYY/MM/DD'),'')||'' AS ''
# FROM ${STGDB}.OB_TELP_REGS
# GROUP BY  TO_CHAR(SWTCH_ON_DT, 'YYYY/MM/DD'),PACK_TYPE_CD,REGION_CD,PACK_TYPE_GRP_NM;"
ExportSql="
            SELECT
                COALESCE(CAST(PACK_TYPE_CD AS VARCHAR(255)),
                '')|| '|' || COALESCE(CAST(PACK_TYPE_GRP_NM AS VARCHAR(255)),
                '')|| '|' || COALESCE(CAST(REGION_CD AS VARCHAR(255)),
                '')|| '|' || COALESCE(CAST(COUNT(*) AS VARCHAR(255)),
                '')|| '|' || COALESCE(TO_CHAR(SWTCH_ON_DT, 'YYYY/MM/DD'),
                '')|| '' AS ''
            FROM
            (
                SELECT
                    -- PCN.SBSCRPN_ID                       ,
                    -- PCN.SWON_AREA_CODE  AS GEOG_AREA_ID   ,
                    PCN.SWON_DTTM       AS SWTCH_ON_DT    ,
                    -- PCN.CUST_NUMB       AS ACCT_ID        ,
                    PCN.SWON_AREA_CODE  AS REGION_CD      ,
                    -- PCN.SUBR_NUMB       AS ACCES_METH_VAS ,
                    -- SPKD.PACK_CODE      AS OFFER_ID       ,
                    PK.PACK_TYPE_CD     AS PACK_TYPE_CD   ,
                    PK.PACK_TYPE_GRP_NM AS PACK_TYPE_GRP_NM
                FROM
                    ${DB_BASE}.DWR_CCB_CS_SUBR_PCN PCN
                    INNER JOIN
                        ${DB_BASE}.DWR_CCB_CS_SPKD_PCN SPKD
                        ON
                            PCN.SBSCRPN_ID     = SPKD.SBSCRPN_ID
                            AND SPKD.PACK_TYPE = '10'
                            AND PCN.SWON_DTTM BETWEEN SPKD.PACK_STRT_DTTM AND COALESCE(SPKD.PACK_END_DTTM , '9999-12-31 23:59:59')
                    INNER JOIN
                        ${DB_AGG}.MAPP_PACK PK
                        ON
                            '02' || SPKD.PACK_CODE = PK.OFFER_ID
                WHERE
                    CAST(SWON_DTTM AS DATE) = '${BUSINESSDATE}'
            ) T
            GROUP BY
                TO_CHAR(SWTCH_ON_DT, 'YYYY/MM/DD'),
                PACK_TYPE_CD,
                REGION_CD,
                PACK_TYPE_GRP_NM;"

. ${MasterFxp} -db "${DB}" -tb "OB_TELP_REGS" -md "command" -cm "${ExportSql}" -ef "${FullFileName}" -lf "${LOG_FILE_EXPORT}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LogTemp})" | tee -a ${LOGFILE}
    return 9
elif [ -z ${FileName2} ];
then
    TOTAL_ROWS_INSERT=0
else
    TOTAL_ROWS_INSERT=$(wc -l ${FileName2})
   ## mv "${FileName}" "${FileName}"
    FullFileName="${FileName}"
    iecho "INF: Export Outbound file finished."
fi

###unix2dos ${FileName2}  ${FileName2}

##wait for scripts multi ftp ##
#NROW_TARGET=`cat ${FileName}| wc -l | awk '{print $1}'`
#echo "Log File"${LOGFILE2}
#echo "START${START_DATE}"> ${LOGFILE2}
#echo "===================================================" >> ${LOGFILE2}
#echo "TEXT_NAME                              TOTAL_RECORD" >> ${LOGFILE2}
#echo "===================================================" >> ${LOGFILE2}
#printf "%-30s %+20s\n" ${FILE_NAME2} ${NROW_TARGET}    >> ${LOGFILE2}
#echo "===================================================" >> ${LOGFILE2}
#echo "FINISH${FINISH_DATE}">> ${LOGFILE2}
#cat ${LOGFILE2}
#unix2dos ${LOGFILE2} ${LOGFILE2}



#!/bin/ksh
#=================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_EFM_SUBR_IVR_D
# AUTHOR       : BUSSAKORN W.
# CREATED DATE : 2014-06-30
# USAGE        : Export_OB_EFM_SUBR_IVR.sh [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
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

# ======================================================================== #
# Replace CURRDATE with current date                                       #
# Validate data  SNP_SBSCRPN,SNP_ACCOUNT                                   #
# ======================================================================== #

FullFileName=`echo "${EXPORT_FILE_NAME}"`
LOG_FILE_EXPORT=`echo "${LOG_FILE_EXPORT}"`
TABLE_NAME=${TABLE_NAME}
 
# ======================================================================== #
# Replace CURRDATE with current date                                       #
# Export Path Name:                                                        #
# Export File Name: CCB_CURRDATE_PP_Preact_PCN_MODNUM.DAT                  #
# ======================================================================== #


#-- Get CCBDB --#
CONFIG_PATH=${HOME_PATH}/EDW/CONF/TD
CONFIG_NAME="Database_Configuration.cfg"

DASDB=`grep ^dasse\| ${CONFIG_PATH}/${CONFIG_NAME}|cut -f7 -d'|'`

ExpQry=`echo "
                   
SELECT
    COALESCE(CAST(SUBSTR(DTPVTB.SECUREACCESS('AlphaNumeric',CS_SUBR.SUBR_NUMB),3,9) AS                                                                                        VARCHAR(255)),'') AS SUBR_NUMB      ,
    COALESCE(CAST(CS_SUBR.CUST_NUMB AS                                                                                                    VARCHAR(255)),'') AS CUST_NUMB      ,
    COALESCE(CAST(TRIM(COALESCE(CS_SUBR.TITL,''))||''||TRIM(COALESCE(DTPVTB.SECUREACCESS('Unicode',CS_SUBR.FRST_NAME),''))||' '||TRIM(COALESCE(DTPVTB.SECUREACCESS('Unicode',CS_SUBR.LAST_NAME),'')) AS VARCHAR(255)),'') AS CUST_NAM       ,
    COALESCE(CAST(CS_SUBR.BLPD_CODE AS                                                                                                    VARCHAR(255)),'') AS BLPD_CODE      ,
    COALESCE(CAST(ACCT.ACCT_CLASS_CD AS                                                                                                   VARCHAR(255)),'') AS CUST_TYPE_CODE ,
    COALESCE(CAST(SBS.SBSCRPN_CLASS_CD AS                                                                                                 VARCHAR(255)),'') AS SUBR_TYPE_CODE ,
    COALESCE(CAST(SEG.SEG_SRC_ID AS                                                                                                       VARCHAR(255)),'') AS GOOD_STTS      ,
    COALESCE(TO_CHAR(SBS.SWON_DT,'dd/mm/yyyy'),'')                                                                                                          AS SWON_DATE      ,
    COALESCE(CAST(CS_SUBR.SWON_AREA_CODE AS VARCHAR(255)),'')                                                                                               AS SWON_AREA_CODE ,
    COALESCE(CAST(SBS.CURR_PKG_CD AS        VARCHAR(255)),'')                                                                                               AS PACK_CODE      ,
    COALESCE(TO_CHAR(SBS.CURR_PKG_START_DT,'dd/mm/yyyy'),'')                                                                                                AS PACK_CURR_STRT ,
    COALESCE(CAST(SBS.SBSCRPN_STAT_CD AS       VARCHAR(255)),'')                                                                                                  AS SUBR_STTS      ,
    COALESCE(CAST(SBS.SBSCRPN_LAST_SSPND_CD AS VARCHAR(255)),'')                                                                                                  AS SUSP_RESN_CODE ,
    COALESCE(TO_CHAR(SBS.SWOF_DT,'dd/mm/yyyy'),'')                                                                                                                AS SWOF_DATE      ,
    COALESCE(CAST(SBS.MNP_PORT_IN_FLAG AS                                                                               VARCHAR(255)),'')                                                                                                       AS MNP_FLAG       ,
    COALESCE(CAST('T' AS                                                                                                VARCHAR(255)),'')                                                                                                       AS TEL_TYPE       ,
    COALESCE(TO_CHAR((REVN.REVN_USG_PRP)*100/107 + (REVN.REVN_FEE_PRP)*100/107+ (REVN.REVN_BILL) + (REVN.REVN_NON_BILL),'FM999990.9990'),'')                                                                                                    AS ARPU           ,
    COALESCE(CAST(LOCN_MAST.ZONE_EN AS                                                                                  VARCHAR(255)),'')                                                                                                       AS TOPMOST_REGN   ,
    COALESCE(CAST(LOCN_MAST.PROVINCE_EN AS                                                                              VARCHAR(255)),'')                                                                                                       AS TOPMOST_PROV   ,
    COALESCE(CAST(SBS.CURR_PKG_NM AS                                                                                    VARCHAR(255)),'')                                                                                                       AS PACK_NM        ,
    COALESCE(CAST(SBS.COMP_CD AS                                                                                        VARCHAR(255)),'')                                                                                                       AS COMP_CD        ,
    COALESCE(CAST(DTPVTB.SECUREACCESS('AlphaNumeric',CS_SUBR.EMAL_ADDR) AS                                                   VARCHAR(255)),'')                                                                                                       AS EMAIL_ADDR     ,
    COALESCE(TO_CHAR(SBS.PREV_DTAC_SWON_DT,'dd/mm/yyyy'),'')                                                                                                                                                                                    AS PREV_DTAC_SWON_DT
FROM
    (
        SELECT
            CUST_NUMB                               ,
            SUBR_NUMB                               ,
            CAST(LAST_CHNG_DTTM AS DATE) AS CHNG_DT ,
            LAST_CHNG_DTTM                          ,
            TITL                                    ,
            FRST_NAME                               ,
            LAST_NAME                               ,
            BLPD_CODE                               ,
            SWON_AREA_CODE                          ,
            EMAL_ADDR
        FROM
            ${TGTVDB}.ODS_CCB_CS_SUBR_AMPS
        WHERE
            LAST_CHNG_DTTM::DATE                       = DATE '${BUSINESSDATE}'
            AND TELP_TYPE                              = 'T'
            AND COALESCE(SWOF_DTTM::DATE,DATE '9999-12-31') >= DATE '${BUSINESSDATE}'
        UNION
        SELECT
            CUST_NUMB                               ,
            SUBR_NUMB                               ,
            CAST(LAST_CHNG_DTTM AS DATE) AS CHNG_DT ,
            LAST_CHNG_DTTM                          ,
            TITL                                    ,
            FRST_NAME                               ,
            LAST_NAME                               ,
            BLPD_CODE                               ,
            SWON_AREA_CODE                          ,
            EMAL_ADDR
        FROM
            ${TGTVDB}.ODS_CCB_CS_SUBR_PCN
        WHERE
            LAST_CHNG_DTTM::DATE                       = DATE '${BUSINESSDATE}'
            AND TELP_TYPE                              = 'T'
            AND COALESCE(SWOF_DTTM::DATE,DATE '9999-12-31') >= DATE '${BUSINESSDATE}'
        UNION
        SELECT
            CUST_NUMB                               ,
            SUBR_NUMB                               ,
            CAST(LAST_CHNG_DTTM AS DATE) AS CHNG_DT ,
            LAST_CHNG_DTTM                          ,
            TITL                                    ,
            FRST_NAME                               ,
            LAST_NAME                               ,
            BLPD_CODE                               ,
            SWON_AREA_CODE                          ,
            EMAL_ADDR
        FROM
            ${TGTVDB}.ODS_CCB_CS_SUBR_SNGL
        WHERE
            LAST_CHNG_DTTM::DATE                       = DATE '${BUSINESSDATE}'
            AND TELP_TYPE                              = 'T'
            AND COALESCE(SWOF_DTTM::DATE,DATE '9999-12-31') >= DATE '${BUSINESSDATE}'
        UNION
        SELECT
            CUST_NUMB                               ,
            SUBR_NUMB                               ,
            CAST(LAST_CHNG_DTTM AS DATE) AS CHNG_DT ,
            LAST_CHNG_DTTM                          ,
            TITL                                    ,
            FRST_NAME                               ,
            LAST_NAME                               ,
            BLPD_CODE                               ,
            SWON_AREA_CODE                          ,
            EMAL_ADDR
        FROM
            ${TGTVDB}.ODS_CCB_CS_SUBR_IEC
        WHERE
            LAST_CHNG_DTTM::DATE                       = DATE '${BUSINESSDATE}'
            AND TELP_TYPE                              = 'T'
            AND COALESCE(SWOF_DTTM::DATE,DATE '9999-12-31') >= DATE '${BUSINESSDATE}'
    )
    AS CS_SUBR
    LEFT JOIN
        ${TODSDB}.SNP_SBSCRPN_POP AS SBS
        ON
            CS_SUBR.CUST_NUMB     = SBS.ACCT_ID
            AND CS_SUBR.SUBR_NUMB = SBS.MSISDN
            AND SBS.DAY_ID        = DATE '${BUSINESSDATE}'
    LEFT JOIN
        ${TODSDB}.SNP_ACCOUNT_POP AS ACCT
        ON
            SBS.ACCT_ID     = ACCT.ACCT_ID
            AND ACCT.DAY_ID = DATE '${BUSINESSDATE}'
            
    -- LEFT JOIN ${TXVDB}.ACCT_SEG_HIST AS ACCT_HIST
    -- ON SBS.ACCT_ID = ACCT_HIST.ACCT_ID
    -- AND CS_SUBR.LAST_CHNG_DTTM >= ACCT_HIST.REC_START_DT
    -- AND CS_SUBR.LAST_CHNG_DTTM <=  ACCT_HIST.REC_END_DT
    -- AND ACCT_HIST.SEG_GRP_CD = 3
    -- LEFT JOIN
    --     ${TXVDB}.MKT_SEG AS SEG
    --     ON
    --         ACCT_HIST.SEG_ID            = SEG.SEG_ID
    --         AND SEG.SEG_GRP_CD          = 3
    --         AND CS_SUBR.LAST_CHNG_DTTM >= SEG.REC_START_DT
    --         AND CS_SUBR.LAST_CHNG_DTTM <= SEG.REC_END_DT

    LEFT JOIN ${DB_BASE}.DWR_CCB_CS_CUST CS_CUST
    ON  SBS.ACCT_ID = CS_CUST.CUST_NUMB

    LEFT JOIN ${DB_BASE}.DEF_MKT_SEG SEG
    ON SEG.SEG_SRC_ID = CS_CUST.GOOD_STTS
    AND SEG.SEG_GRP_CD = '3'


    LEFT JOIN
        ${OLPDB}.SBSCRPN_LOGIC AS SBSLG
        ON
            SBS.SBSCRPN_ID = SBSLG.CURR_SBSCRPN_ID
    LEFT JOIN
            (SELECT * FROM ${OLPDB}.FCT_MNTH_REVN WHERE REVN_DT = (SELECT MAX(REVN_DT) FROM ${OLPDB}.FCT_MNTH_REVN)) AS REVN
        ON
            SBSLG.SUBR_ID = REVN.SUBR_ID
    -- AND REVN.REVN_DT = (SELECT MAX(REVN_DT) FROM ${OLPDB}.FCT_MNTH_REVN)
    LEFT JOIN
        (
            SELECT
                SUBR_ID                                   ,
                COALESCE(L4W_PROVNC_CD,'-1') AS PROVNC_CD ,
                COALESCE(L4W_AMPHUR_CD,'-1') AS AMPHUR_CD ,
                COALESCE(L4W_TMBN_CD,'-1')   AS TMBN_CD   ,
                ACCT_TYPE_CD
            FROM
                ${OLPDB}.SNP_DAIL_SUBR_LOCN
            WHERE
                DT = DATE'${BUSINESSDATE}'
        )
        AS LOCN
        ON
            SBSLG.SUBR_ID = LOCN.SUBR_ID
    LEFT JOIN
        ${DASDB}.CLSTR_MAST_POPP AS LOCN_MAST
        ON
            LOCN.PROVNC_CD        = LOCN_MAST.PROVINCE_CD
            AND LOCN.AMPHUR_CD    = LOCN_MAST.AMPHUR_CD
            AND LOCN.TMBN_CD      = LOCN_MAST.TUMBON_CD
            AND LOCN.ACCT_TYPE_CD = LOCN_MAST.ACCT_TYPE_CD

UNION ALL

SELECT
    COALESCE(CAST(SUBSTR(DTPVTB.SECUREACCESS('AlphaNumeric',CS_SUBR.SUBR_NUMB),3,9) AS                                                                                        VARCHAR(255)),'') AS SUBR_NUMB      ,
    COALESCE(CAST(CS_SUBR.CUST_NUMB AS                                                                                                    VARCHAR(255)),'') AS CUST_NUMB      ,
    COALESCE(CAST(TRIM(COALESCE(CS_SUBR.TITL,''))||''||TRIM(COALESCE(DTPVTB.SECUREACCESS('Unicode',CS_SUBR.FRST_NAME),''))||' '||TRIM(COALESCE(DTPVTB.SECUREACCESS('Unicode',CS_SUBR.LAST_NAME),'')) AS VARCHAR(255)),'') AS CUST_NAM       ,
    COALESCE(CAST(CS_SUBR.BLPD_CODE AS                                                                                                    VARCHAR(255)),'') AS BLPD_CODE      ,
    COALESCE(CAST(ACCT.ACCT_CLASS_CD AS                                                                                                   VARCHAR(255)),'') AS CUST_TYPE_CODE ,
    COALESCE(CAST(SBS.SBSCRPN_CLASS_CD AS                                                                                                 VARCHAR(255)),'') AS SUBR_TYPE_CODE ,
    COALESCE(CAST(SEG.SEG_SRC_ID AS                                                                                                       VARCHAR(255)),'') AS GOOD_STTS      ,
    COALESCE(TO_CHAR(SBS.SWON_DT,'dd/mm/yyyy'),'')                                                                                                          AS SWON_DATE      ,
    COALESCE(CAST(CS_SUBR.SWON_AREA_CODE AS VARCHAR(255)),'')                                                                                               AS SWON_AREA_CODE ,
    COALESCE(CAST(SBS.CURR_PKG_CD AS        VARCHAR(255)),'')                                                                                               AS PACK_CODE      ,
    COALESCE(TO_CHAR(SBS.CURR_PKG_START_DT,'dd/mm/yyyy'),'')                                                                                                AS PACK_CURR_STRT ,
    COALESCE(CAST(SBS.SBSCRPN_STAT_CD AS       VARCHAR(255)),'')                                                                                                  AS SUBR_STTS      ,
    COALESCE(CAST(SBS.SBSCRPN_LAST_SSPND_CD AS VARCHAR(255)),'')                                                                                                  AS SUSP_RESN_CODE ,
    COALESCE(TO_CHAR(SBS.SWOF_DT,'dd/mm/yyyy'),'')                                                                                                                AS SWOF_DATE      ,
    COALESCE(CAST(SBS.MNP_PORT_IN_FLAG AS                                                                               VARCHAR(255)),'')                                                                                                       AS MNP_FLAG       ,
    COALESCE(CAST('P' AS                                                                                                VARCHAR(255)),'')                                                                                                       AS TEL_TYPE       ,
    COALESCE(CAST((REVN.REVN_USG_PRP)*100/107 + (REVN.REVN_FEE_PRP)*100/107+ (REVN.REVN_BILL) + (REVN.REVN_NON_BILL) AS VARCHAR(255)),'')                                                                                                       AS ARPU           ,
    COALESCE(CAST(LOCN_MAST.ZONE_EN AS                                                                                  VARCHAR(255)),'')                                                                                                       AS TOPMOST_REGN   ,
    COALESCE(CAST(LOCN_MAST.PROVINCE_EN AS                                                                              VARCHAR(255)),'')                                                                                                       AS TOPMOST_PROV   ,
    COALESCE(CAST(SBS.CURR_PKG_NM AS                                                                                    VARCHAR(255)),'')                                                                                                       AS PACK_NM        ,
    COALESCE(CAST(SBS.COMP_CD AS                                                                                        VARCHAR(255)),'')                                                                                                       AS COMP_CD        ,
    COALESCE(CAST(CS_SUBR.EMAL_ADDR AS                                                                                  VARCHAR(255)),'')                                                                                                       AS EMAIL_ADDR     ,
    COALESCE(TO_CHAR(SBS.PREV_DTAC_SWON_DT,'dd/mm/yyyy'),'')                                                                                                                                                                                    AS PREV_DTAC_SWON_DT
FROM
    (
        SELECT
            CUST_NUMB                               ,
            SUBR_NUMB                               ,
            CAST(LAST_CHNG_DTTM AS DATE) AS CHNG_DT ,
            LAST_CHNG_DTTM                          ,
            TITL                                    ,
            FRST_NAME                               ,
            LAST_NAME                               ,
            BLPD_CODE                               ,
            SWON_AREA_CODE                          ,
            EMAL_ADDR
        FROM
            ${TGTVDB}.ODS_CCB_CS_SUBR_AMPS
        WHERE
            LAST_CHNG_DTTM::DATE                       = DATE '${BUSINESSDATE}'
            AND TELP_TYPE                              = 'P'
            AND COALESCE(SWOF_DTTM::DATE,DATE '9999-12-31') >= DATE '${BUSINESSDATE}'
        UNION
        SELECT
            CUST_NUMB                               ,
            SUBR_NUMB                               ,
            CAST(LAST_CHNG_DTTM AS DATE) AS CHNG_DT ,
            LAST_CHNG_DTTM                          ,
            TITL                                    ,
            FRST_NAME                               ,
            LAST_NAME                               ,
            BLPD_CODE                               ,
            SWON_AREA_CODE                          ,
            EMAL_ADDR
        FROM
            ${TGTVDB}.ODS_CCB_CS_SUBR_PCN
        WHERE
            LAST_CHNG_DTTM::DATE                       = DATE '${BUSINESSDATE}'
            AND TELP_TYPE                              = 'P'
            AND COALESCE(SWOF_DTTM::DATE,DATE '9999-12-31') >= DATE '${BUSINESSDATE}'
        UNION
        SELECT
            CUST_NUMB                               ,
            SUBR_NUMB                               ,
            CAST(LAST_CHNG_DTTM AS DATE) AS CHNG_DT ,
            LAST_CHNG_DTTM                          ,
            TITL                                    ,
            FRST_NAME                               ,
            LAST_NAME                               ,
            BLPD_CODE                               ,
            SWON_AREA_CODE                          ,
            EMAL_ADDR
        FROM
            ${TGTVDB}.ODS_CCB_CS_SUBR_SNGL
        WHERE
            LAST_CHNG_DTTM::DATE                       = DATE '${BUSINESSDATE}'
            AND TELP_TYPE                              = 'P'
            AND COALESCE(SWOF_DTTM::DATE,DATE '9999-12-31') >= DATE '${BUSINESSDATE}'
        UNION
        SELECT
            CUST_NUMB                               ,
            SUBR_NUMB                               ,
            CAST(LAST_CHNG_DTTM AS DATE) AS CHNG_DT ,
            LAST_CHNG_DTTM                          ,
            TITL                                    ,
            FRST_NAME                               ,
            LAST_NAME                               ,
            BLPD_CODE                               ,
            SWON_AREA_CODE                          ,
            EMAL_ADDR
        FROM
            ${TGTVDB}.ODS_CCB_CS_SUBR_IEC
        WHERE
            LAST_CHNG_DTTM::DATE                       = DATE '${BUSINESSDATE}'
            AND TELP_TYPE                              = 'P'
            AND COALESCE(SWOF_DTTM::DATE,DATE '9999-12-31') >= DATE '${BUSINESSDATE}'
    )
    AS CS_SUBR
    LEFT JOIN
        ${TODSDB}.SNP_SBSCRPN_PRP AS SBS
        ON
            CS_SUBR.CUST_NUMB     = SBS.ACCT_ID
            AND CS_SUBR.SUBR_NUMB = SBS.MSISDN
            AND SBS.DAY_ID        = DATE '${BUSINESSDATE}'
    LEFT JOIN
        ${TODSDB}.SNP_ACCOUNT_PRP AS ACCT
        ON
            SBS.ACCT_ID     = ACCT.ACCT_ID
            AND ACCT.DAY_ID = DATE '${BUSINESSDATE}'

    -- LEFT JOIN ${TXVDB}.ACCT_SEG_HIST AS ACCT_HIST
    -- ON SBS.ACCT_ID = ACCT_HIST.ACCT_ID
    -- AND CS_SUBR.LAST_CHNG_DTTM >= ACCT_HIST.REC_START_DT
    -- AND CS_SUBR.LAST_CHNG_DTTM <=  ACCT_HIST.REC_END_DT
    -- AND ACCT_HIST.SEG_GRP_CD = 3
    -- LEFT JOIN
    --     ${TXVDB}.MKT_SEG AS SEG
    --     ON
    --         ACCT_HIST.SEG_ID            = SEG.SEG_ID
    --         AND SEG.SEG_GRP_CD          = 3
    --         AND CS_SUBR.LAST_CHNG_DTTM >= SEG.REC_START_DT
    --         AND CS_SUBR.LAST_CHNG_DTTM <= SEG.REC_END_DT

    LEFT JOIN ${DB_BASE}.DWR_CCB_CS_CUST CS_CUST
    ON  SBS.ACCT_ID = CS_CUST.CUST_NUMB

    LEFT JOIN ${DB_BASE}.DEF_MKT_SEG SEG
    ON SEG.SEG_SRC_ID = CS_CUST.GOOD_STTS
    AND SEG.SEG_GRP_CD = '3'            
            
    LEFT JOIN
        ${OLPDB}.SBSCRPN_LOGIC AS SBSLG
        ON
            SBS.SBSCRPN_ID = SBSLG.CURR_SBSCRPN_ID
    LEFT JOIN
        (SELECT * FROM ${OLPDB}.FCT_MNTH_REVN WHERE REVN_DT = (SELECT MAX(REVN_DT) FROM ${OLPDB}.FCT_MNTH_REVN)) AS REVN
        ON
            SBSLG.SUBR_ID    = REVN.SUBR_ID
--            AND REVN.REVN_DT =
--            (
--                SELECT
--                    MAX(REVN_DT)
--                FROM
--                    ${OLPDB}.FCT_MNTH_REVN
--            )
            LEFT JOIN
                (
                    SELECT
                        SUBR_ID                                   ,
                        COALESCE(L4W_PROVNC_CD,'-1') AS PROVNC_CD ,
                        COALESCE(L4W_AMPHUR_CD,'-1') AS AMPHUR_CD ,
                        COALESCE(L4W_TMBN_CD,'-1')   AS TMBN_CD   ,
                        ACCT_TYPE_CD
                    FROM
                        ${OLPDB}.SNP_DAIL_SUBR_LOCN
                    WHERE
                        DT = DATE'${BUSINESSDATE}'
                )
                AS LOCN
                ON
                    SBSLG.SUBR_ID = LOCN.SUBR_ID
            LEFT JOIN
                ${DASDB}.CLSTR_MAST_POPP AS LOCN_MAST
                ON
                    LOCN.PROVNC_CD        = LOCN_MAST.PROVINCE_CD
                    AND LOCN.AMPHUR_CD    = LOCN_MAST.AMPHUR_CD
                    AND LOCN.TMBN_CD      = LOCN_MAST.TUMBON_CD
                    AND LOCN.ACCT_TYPE_CD = LOCN_MAST.ACCT_TYPE_CD
;
"`


# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
# ======================================================== #
. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${FullFileName}" -lf "${LOG_FILE_EXPORT}"

RETURN_CODE=$?
TOTAL_ROWS=${ACTIVITY_COUNT}

if [ ${RETURN_CODE} -ne 0 ]
then
  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
  return 9
fi

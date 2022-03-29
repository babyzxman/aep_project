#!/bin/ksh
#=================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_DRS_PACK_D
# AUTHOR       : PAWITRA N.
# CREATED DATE : 2013-11-14
# USAGE        : Export_OB_DRS_PACK.sh [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]
#-------------------------------------------------------------------------------------------------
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

FullFileName=`echo "${EXPORT_FILE_NAME}"`

ExpQry=`echo "
        SELECT
            COALESCE(CAST( A.PACK_CD AS     VARCHAR(255)),'') ,
            COALESCE(CAST( A.PACK_NM AS     VARCHAR(255)),'') ,
            COALESCE(CAST(A.PACK_TYPE_CD AS VARCHAR(255)),'') ,
            COALESCE(CAST(A.PACK_TYPE_NM AS VARCHAR(255)),'') ,
            COALESCE(CAST(CAST
                (
                    CASE
                        WHEN A.PACK_REGS_AMNT =0
                            THEN A.PACK_RCUR_AMNT
                            ELSE A.PACK_REGS_AMNT
                    END AS DECIMAL (18,2)
                )
            AS VARCHAR(255)),'')                                                                                      ,
            COALESCE(CAST(TO_CHAR(EFFC_DATE,'DD/MM/YYYY')||' '||'00:00:00' AS VARCHAR(255)),'')             ,
            COALESCE(CAST(TO_CHAR(EXPR_DATE,'DD/MM/YYYY')||' '||'00:00:00' AS VARCHAR(255)),'')             ,
            COALESCE(CAST(TO_CHAR(A.REC_START_DT,'DD/MM/YYYY HH:MI:SS') AS VARCHAR(255)),'') ,
            COALESCE(CAST(A.OFFER_CLASS_NM AS VARCHAR(255)),'')
        FROM
            (
                SELECT
                    B.PACK_CD                                      ,
                    B.PACK_NM                                      ,
                    B.PACK_TYPE_CD                                 ,
                    B.PACK_TYPE_NM                                 ,
                    B.EFFC_DATE                                    ,
                    B.EXPR_DATE                                    ,
                    B.REC_START_DT                                 ,
                    B.OFFER_CLASS_NM                               ,
                    ABS(ZEROIFNULL(C.REGS_AMNT)) AS PACK_REGS_AMNT ,
                    ABS(ZEROIFNULL(C.RCUR_AMNT)) AS PACK_RCUR_AMNT
                FROM
                    ${DB_AGG}.MAPP_PACK AS B
                    LEFT JOIN
                        ${DB_ODS}.DIM_CCB_CS_PKPT_PCN AS C
                        ON
                            B.PACK_CD       = C.PACK_CODE
                            AND C.FILE_DATE = '${BUSINESSDATE}'
                WHERE
                    B.TEL_TYPE_NM = 'PRE'
                    AND B.OFFER_CLASS_CD IN ('10','20', '30') -- 10:Main  20:Additional 30:Supplementary
                    AND SUBSTRING(B.OFFER_ID,1,2) = '02'
            )
            A;"`

# ExpQry=`echo "
# SELECT 
# COALESCE(CAST( A.PACK_CD AS VARCHAR(255)),'')
# ,COALESCE(CAST( A.PACK_NM  AS VARCHAR(255)),'')
# ,COALESCE(CAST(A.PACK_TYPE_CD AS VARCHAR(255)),'')
# ,COALESCE(CAST(A.PACK_TYPE_NM AS VARCHAR(255)),'')
# ,COALESCE(CAST(TO_CHAR((CASE WHEN A.PACK_REGS_AMNT =0 THEN A.PACK_RCUR_AMNT ELSE A.PACK_REGS_AMNT END)::DECIMAL (18,2),'FM999,999.99') AS VARCHAR(255)),'')
# ,COALESCE(TO_CHAR(EFFC_DATE,'DD/MM/YYYY')||' 00:00:00','')
# ,COALESCE(TO_CHAR(EXPR_DATE,'DD/MM/YYYY')||' 00:00:00','')
# ,COALESCE(TO_CHAR(CAST(COALESCE(A.REC_START_DT) AS CHAR(50))::TIMESTAMP(0),'DD/MM/YYYY HH:MI:SS'),'')
# ,COALESCE(CAST(A.OFFER_CLASS_NM AS VARCHAR(255)),'')

# FROM 
# (
# SELECT
# B.PACK_CD 
# ,B.PACK_NM  
# ,B.PACK_TYPE_CD 
# ,B.PACK_TYPE_NM 
# ,B.EFFC_DATE 
# ,B.EXPR_DATE 
# ,B.REC_START_DT 
# ,B.OFFER_CLASS_NM
# ,MAX(CASE WHEN F.DSCRPT_ROLE_TYPE_CD = '10' THEN COALESCE(ABS(G.DSCRPT_VAL),0.0000) ELSE 0.0000 END) PACK_REGS_AMNT
# ,MAX(CASE WHEN F.DSCRPT_ROLE_TYPE_CD = '11' THEN COALESCE(ABS(G.DSCRPT_VAL),0.0000) ELSE 0.0000 END) PACK_RCUR_AMNT

# FROM  ${TGTVDB}.MAPP_PACK  B 
# LEFT JOIN ${TXVDB}.OFFER O
# ON  B.OFFER_ID =  O.OFFER_ID
# AND DATE'${BUSINESSDATE}' BETWEEN CAST(O.REC_START_DT AS DATE)  AND CAST(O.REC_END_DT AS DATE)  
# LEFT JOIN   ${TXVDB}.OFFER_TRF_HIST C
# ON     B.OFFER_ID = C.OFFER_ID 
# AND DATE'${BUSINESSDATE}' BETWEEN CAST(C.REC_START_DT AS DATE)  AND CAST(C.REC_END_DT AS DATE)  

# LEFT JOIN   ${TXVDB}.CHRG_ITEM D
# ON     C.TRF_PLAN_ID = D.TRF_PLAN_ID
# LEFT JOIN   ${TXVDB}.DSCRPT_GRP E
# ON     D.DSCRPT_GRP_CD = E.DSCRPT_GRP_CD
# LEFT JOIN   ${TXVDB}.DSCRPT_GRP_XREF F
# ON     E.DSCRPT_GRP_CD = F.DSCRPT_GRP_CD
# AND DATE'${BUSINESSDATE}' BETWEEN CAST(F.REC_START_DT AS DATE)  AND CAST(F.REC_END_DT AS DATE)
# AND    F.DSCRPT_ROLE_TYPE_CD IN ('10','11')
# LEFT JOIN   ${TXVDB}.DSCRPT G
# ON     F.DSCRPT_CD = G.DSCRPT_CD  

# LEFT  JOIN ${TXVDB}.OFFER_PROD OP
# ON OP.OFFER_ID = B.OFFER_ID
# AND DATE'${BUSINESSDATE}' BETWEEN CAST(OP.REC_START_DT AS DATE)  AND CAST(OP.REC_END_DT AS DATE) 

# LEFT JOIN ${TXVDB}.PROD P
# ON P.PROD_ID = OP.PROD_ID

# WHERE  B.TEL_TYPE_NM  = 'PRE'
# AND P.PROD_SRC_CD = '02'   ---Product: PCN ---
# AND B.OFFER_CLASS_CD IN ('10','20','30')  -- 10:Main 	20:Additional 30:Supplementary


# GROUP BY 
# 1,2,3,4,5,6,7,8 ) A;"`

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
else
  unix2dos -ascii ${FullFileName} ${FullFileName}
fi

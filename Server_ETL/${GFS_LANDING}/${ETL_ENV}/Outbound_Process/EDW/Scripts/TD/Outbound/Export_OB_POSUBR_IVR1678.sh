#!/bin/ksh
#=================================================================================================
# DESCRIPTION  : Generate Output File For Process P_OB_POSUBR_IVR1678_D
# AUTHOR       : PARADEE L.
# CREATED DATE : 2010-11-26
# USAGE        : Export_OB_POSUBR_IVR1678.sh [ProcessName] [DatabaseName] [TableName] [ExportFile] [LogFile] [BusinessDate]
#-------------------------------------------------------------------------------------------------
# CHANGED REVISION
#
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
# Replace #RUN_MNTH# with current period                                   #
# Export Path Name: /PROD/EDW/OUTPUT/STARFISH/
# Export File Name: postpaid_subr_ivr.txt                        #
# ======================================================================== #

EXPORT_LIST_NAME=""
#TOTAL_ROWS=0

#for A in 0 1 2 3 4 5 6 7 8 9
#do
#	for B in 0 1
#	do
		EXPORT_FILE_NAME=$(echo "${FullFileName}" | awk -F'.' '{print $1}').txt
		EXPORT_LIST_NAME=$(echo "${EXPORT_LIST_NAME} ${EXPORT_FILE_NAME}")

		ExpQry=`echo "
                  SELECT       
                       COALESCE(CAST(SUBSTR(DTPVTB.SECUREACCESS('AlphaNumeric', A.MSISDN),3,11) AS VARCHAR(255)),'')
                      ,COALESCE(CAST(A.ACCT_ID AS VARCHAR(255)),'')
--                      ,CAST(TRIM(COALESCE(F.CUST_TITLE_NM,''))||''||TRIM(COALESCE(DTPVTB.SECUREACCESS('Unicode', F.CUST_FIRST_NM),''))||' '||TRIM(COALESCE(DTPVTB.SECUREACCESS('Unicode', F.CUST_LAST_NM),'')) AS VARCHAR(255))
                      ,CAST(TRIM(COALESCE(A.SBSCRPN_TITLE_NM,''))||''||TRIM(COALESCE(DTPVTB.SECUREACCESS('Unicode', A.SBSCRPN_FIRST_NM),''))||' '||
                                                                       TRIM(COALESCE(DTPVTB.SECUREACCESS('Unicode', A.SBSCRPN_LAST_NM),'')) AS VARCHAR(255))
                      ,COALESCE(CAST(SUBSTR(A.CURR_PKG_ID,0,3) AS VARCHAR(255)),'')
                      ,COALESCE(CAST(CASE WHEN F.ORG_PARTY_ID IS NOT NULL THEN 'C'
                                          WHEN substr(G.PACK_TYPE_CD,1,1) = 'S' THEN 'S'
                                          ELSE 'I'
                                      END AS VARCHAR(255)),'')
                      ,COALESCE(CAST(A.SBSCRPN_CLASS_CD AS VARCHAR(255)),'')
                      ,COALESCE(CAST(C.SEG_SRC_ID AS VARCHAR(255)),'')
                      ,COALESCE(TO_CHAR(A.SWON_DT,'DD/MM/YYYY'),'')
                      ,COALESCE(CAST(E.REGION_CD AS VARCHAR(255)),'')
                      ,COALESCE(CAST(A.CURR_PKG_CD AS VARCHAR(255)),'')
                      ,COALESCE(TO_CHAR(A.CURR_PKG_START_DT,'DD/MM/YYYY'),'')
                      ,COALESCE(CAST(A.SBSCRPN_STAT_CD AS VARCHAR(255)),'')
                      ,COALESCE(CAST(A.SBSCRPN_LAST_SSPND_CD AS VARCHAR(255)),'')
                      ,COALESCE(TO_CHAR(A.SWOF_DT,'DD/MM/YYYY'),'')
                      ,'' AS MR_COL
                  FROM ${TODSDB}.CURR_SBSCRPN_POP A
--                  LEFT JOIN ${TODSDB}.CURR_ACCOUNT_POP B
--                        ON A.ACCT_ID = B.ACCT_ID
--                        AND A.PARTY_ID = B.PARTY_ID
--                        AND A.DAY_ID = B.DAY_ID
                  LEFT JOIN ${TODSDB}.CURR_CUSTOMER F
                        ON A.PARTY_ID = F.PARTY_ID
                  LEFT JOIN ${TGTVDB}.MAPP_PACK G
                        ON A.CURR_PKG_ID = G.OFFER_ID
                  -- LEFT JOIN ${TXVDB}.SBSCRPN D
                  LEFT JOIN ${DB_COMMON}.SUB_D_PROFILE_SUBSCRIPTION_DAILY D
                        ON A.SBSCRPN_ID = D.SBSCRPN_ID
                        AND D.DAY_ID = A.DAY_ID       
                  LEFT JOIN ${TXVDB}.REGION E
                        -- ON D.GEOG_AREA_ID = E.REGION_ID
                        ON D.SWTCH_ON_AREA_ID = E.REGION_ID       
                  LEFT JOIN (
                              -- G-Able Migrateion to Vetica
                              -- 2021-01-16
                              -- SELECT A.ACCT_ID, B.SEG_SRC_ID
                              -- FROM ${TXVDB}.ACCT_SEG_HIST A
                              -- INNER JOIN ${TXVDB}.MKT_SEG B
                              --  ON A.SEG_ID = B.SEG_ID
                              -- WHERE A.SEG_GRP_CD = 3
                              -- AND A.REC_END_DT = '9999-12-31 23:59:59.000000'
                              -- AND B.REC_END_DT = '9999-12-31 23:59:59.000000'
                              SELECT
                                CS_CUST.CUST_NUMB ACCT_ID,
                                MKT_SEG.SEG_SRC_ID
                              FROM
                                ${DB_BASE}.DWR_CCB_CS_CUST CS_CUST
                              JOIN ${DB_BASE}.DEF_MKT_SEG MKT_SEG ON
                                MKT_SEG.SEG_SRC_ID = CS_CUST.GOOD_STTS
                              WHERE MKT_SEG.SEG_GRP_CD = 3
                            ) AS C
                  ON A.ACCT_ID = C.ACCT_ID ;
                  ;
		"`

		# ======================================================== #
		# Call FastExport Mode for Export data from Teradata table #
		# ======================================================== #
		. ${MasterFxp} -tb "${TABLE_NAME}" -db "${DB}" -md "command" -cm "${ExpQry}" -ef "${EXPORT_FILE_NAME}" -lf "${LOG_FILE_EXPORT}"

		RETURN_CODE=$?
		TOTAL_ROWS=$(echo "${ACTIVITY_COUNT:-0} + ${TOTAL_ROWS}" | bc)

		BUSINESS_DIR=$(echo $(dirname ${FullFileName}) | nawk -F'/' '{print $NF}')
		BASEFILENAME=$(basename ${FullFileName})

		if [ ${RETURN_CODE} -ne 0 ]
		then
		  iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
		  iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
		  rm -f ${MSGMENT_PATH}Export_${PROCESS_NAME}.log
		  return 9
		else
			echo "${BASEFILENAME}|${BUSINESS_DIR}|${TOTAL_ROWS}" > ${MSGMENT_PATH}Export_${PROCESS_NAME}.log
		fi

#	done
#done

FullFileName=$(echo "${EXPORT_LIST_NAME}")
ACTIVITY_COUNT=${TOTAL_ROWS}


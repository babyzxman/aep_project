#!/bin/ksh
##################################################################################################
# SCRIPT NAME      :
# DESCRIPTION      : Run Outbound file for CBS to support data of Credit Limit Adjustment
# AUTHOR           : Sasipa T.
# CREATED DATE     : 2019-10-24
#################################################################################################


#-- Get Variable Parameter --#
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

# ================================================================================== #
# Export Path Name: /PROD/EDW/OUTPUT/OUTBOUND/YYYYMMDD/                              #
# Export File Name: Top20All_<YYYYMM>.txt                                            #
# ================================================================================== #

ExpQry="
SELECT 'Cust Numb' 	
	  ,'Score Group' 	
	  ,'Current CL' 
	  ,'Average Inv' 
FROM (SELECT 1 AS dummy) A;

--PRE2POST
SELECT DISTINCT  
     COALESCE(TO_CHAR(SP.ACCT_ID),'') AS CUST_NUMB
    ,COALESCE(TO_CHAR(SCOR.SCORE_GROUP),'') AS SCORE_GROUP 
    ,COALESCE(to_char(AP.ACCT_CR_LMT_AMT::DECIMAL(18,2),'FM99999999990.999990'),'') AS CURRENT_CL 
    ,COALESCE(TO_CHAR(NULL),'') AS AVERAGE_INV 
FROM ${DB_AGG}.SNP_SBSCRPN_POP AS SP

INNER JOIN ${DB_AGG}.SNP_ACCOUNT_POP AS AP
ON SP.ACCT_ID = AP.ACCT_ID 
AND SP.DAY_ID = AP.DAY_ID

INNER JOIN ${DB_AGG}.SNP_CUSTOMER AS SC
ON AP.PARTY_ID = SC.PARTY_ID
AND AP.DAY_ID = SC.DAY_ID 

LEFT JOIN (
   SELECT CUST_NUMB   AS  ACCT_ID,
    LAST_CHNG_DTTM   AS  REC_START_DT,
    '9999-12-31 23:59:59'::date   AS  REC_END_DT,  
    CASE WHEN GRUP_SUBR_INDC = '1' THEN 2 ELSE 3 END AS BILL_PRSTN_TYPE_CD
   FROM ${DB_AGG}.ODS_CCB_CS_CUST ) AS ABPH
ON SP.ACCT_ID = ABPH.ACCT_ID
AND DATE '${BUSINESSDATE}' BETWEEN ABPH.REC_START_DT::DATE AND ABPH.REC_END_DT::DATE
AND ABPH.BILL_PRSTN_TYPE_CD = '2'

LEFT JOIN ${DB_AGG}.SBSCRPN_LOGIC AS SL
ON SP.SBSCRPN_ID = SL.CURR_SBSCRPN_ID

LEFT JOIN 
	( SELECT DISTINCT
		     A.SBSCRPN_ID
			,'Y' AS DVC_BNDL_FLG 
	  FROM ${DB_AGG}.DIM_PKG_SPLMNTRY AS A  
	  WHERE CREATE_DT = DATE '${BUSINESSDATE}' 
	  AND UPPER(PKG_NM) LIKE '%%DV%%BLOCK%%' --%% for programming in scripts, accutly in SQL will use only %% 
	  AND ACCT_TYPE_NM = 'Postpaid'
	) AS DIM
ON SP.SBSCRPN_ID = DIM.SBSCRPN_ID

LEFT JOIN 
	(SELECT * FROM (
		 SELECT 
		     SUBR_ID
		    ,SCORE_TYPE
		    ,SCORE_GROUP
		    ,CASE WHEN SCORE_TYPE = 'PP2PO DEVICE' THEN 'Y' ELSE 'N' END AS DVC_BNDL_FLG 
		    ,SCORE
		    ,CRTD_DTTM  
                    ,ROW_NUMBER() OVER (PARTITION BY SUBR_ID, SCORE_TYPE ORDER BY CRTD_DTTM DESC) AS ROW_NUMB
	  FROM ${DB_MN}.MN_PP2PO_SCOR
	  ) T
	  WHERE T.ROW_NUMB=1
	) AS SCOR
ON SL.SUBR_ID = SCOR.SUBR_ID
AND COALESCE(DIM.DVC_BNDL_FLG,'N')  = SCOR.DVC_BNDL_FLG

LEFT JOIN ${DB_BASE}.DWR_SBSCRPN_CREDIT_LIMIT_HIST AS SCLH
ON SP.SBSCRPN_ID = SCLH.SBSCRPN_ID
AND SCLH.CREDITTYPE = 3200

AND CAST('${BUSINESSDATE} 23:59:59' AS TIMESTAMP(0)) BETWEEN SCLH.RCRD_STRT_DT AND SCLH.RCRD_END_DT
AND '${BUSINESSDATE}' BETWEEN COALESCE(SCLH.SBSCRPN_CR_LMT_START_DT, CAST(SCLH.RCRD_STRT_DT AS DATE)) 
AND COALESCE(SCLH.SBSCRPN_CR_LMT_END_DT, CAST(SCLH.RCRD_END_DT AS DATE))

AND COALESCE(SCLH.CREDITAMOUNT, 9999999999.999900) <> 9999999999.999900 

WHERE 1=1
AND SP.DAY_ID = DATE '${BUSINESSDATE}'
AND AP.DAY_ID = DATE '${BUSINESSDATE}'
AND SC.DAY_ID = DATE '${BUSINESSDATE}'
AND TRUNC(SP.SWON_DT) = DATE '${BUSINESSDATE}'

AND SP.SWON_RSN_TYPE_NM = 'Prepaid to Postpaid'
AND AP.ACCT_STAT_CD NOT IN ('C', 'W')
AND SP.SBSCRPN_CLASS_CD NOT IN ('S', 'V') 
 
AND (SC.ORG_PARTY_ID IS NULL OR SC.ORG_PARTY_ID = 0)
AND (AP.CREDIT_CNTRL_FLAG = 0 OR AP.CREDIT_CNTRL_FLAG IS NULL)
AND ABPH.ACCT_ID IS NULL
AND SCLH.SBSCRPN_ID IS NULL
;

"
# ======================================================== #
# Call FastExport Mode for Export data from Teradata table #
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


ExportPath=${EXPORT_FILE_NAME%/*}
ExportDataFile=${EXPORT_FILE_NAME##*/} #get filename with extention
ExportCtlfile=${ExportDataFile%%.*} #get only filename without extention
FullCTLName=${ExportPath}/${ExportCtlfile}.CTL

echo "${ExportDataFile}|$TOTAL_ROWS" > ${FullCTLName}

FullFileName="${FullFileName} ${FullCTLName}"


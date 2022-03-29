#!/bin/ksh
##################################################################################################
#
# DESCRIPTION		: Export_REVENUE_AND_CHURN.sh
# AUTHOR	        : Nattawut K.
# CREATED DATE		: 2021-05-18
# FILE_NAME			: MNTHLY_REVENUE_AND_CHURN_YYYYMM.txt
#-------------------------------------------------------------------------------------------------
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


Output_path="/gfs_landing1/OUTPUT/USERDATA/SALEPREF"

rm -f ${LogTemp} ${FileTempA}



BD_MNTH=`echo ${BUSINESS_DATE} | cut -c6-7`
BD_YEAR=`echo ${BUSINESS_DATE} | cut -c1-4`
BD_DAY=`echo ${BUSINESS_DATE} | cut -c9-10`


#### EXPORT file register_yyyymmdd.txt #### 
FileName="MNTHLY_REVENUE_AND_CHURN_${BD_YEAR}${BD_MNTH}$.txt"
#FullFileName="${Output_path}/${FileName}"
FullFileName=`echo "${EXPORT_FILE}"`
OutLogPath="${Output_path}/LOG/"
iFullLogName="${OutLogPath}MNTHLY_REVENUE_AND_CHURN_${BD_YEAR}${BD_MNTH}.log"

if [ ! -d ${OutLogPath} ]
 then      
 
 iecho "INF: Making directory: ${OutLogPath}"   | tee -a ${LOGFILE}

mkdir ${OutLogPath} 

fi

SCRIPT="
------------------------------------------------------------------------------------------
----MONTH_CURR---
------------------------------------------------------------------------------------------

CREATE LOCAL TEMPORARY TABLE TEMP_MAST_DATE2 ON COMMIT PRESERVE ROWS AS 
(

SELECT ADD_MONTHS(CURRENT_DATE -1 - (extract (day from current_date-1) -1),-2) AS MNTH_FIRST,
	    ADD_MONTHS(( Current_date - EXTRACT(DAY FROM Current_date) +1),0)-1 AS MNTH_END

)SEGMENTED BY HASH(MNTH_FIRST)ALL NODES;


CREATE LOCAL TEMPORARY TABLE TEMP_CLSTR_MAST2 ON COMMIT PRESERVE ROWS AS 
(

SELECT *
FROM DTPVTA.CLSTR_MAST

)SEGMENTED BY HASH(PROVINCE_CD ,AMPHUR_CD ,TUMBON_CD)ALL NODES;

-------------------------------------------------------------------------------------------------
-----REVENUE_POST
-------------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_REV ON COMMIT PRESERVE ROWS AS 
(

SELECT
CASE WHEN A.ACCT_TYPE_CD = '1' THEN 'POSTPAID' ELSE NULL END AS ACCT_TYPE
, CAST(TO_CHAR(A.DAY_ID, 'YYYYMM') AS INT) AS MNTH_ID
, CASE WHEN A.ACCT_CLASS_CD = 'C' THEN 'Corporate'
			  WHEN A.ACCT_CLASS_CD = 'I' THEN 'Individual'
			  WHEN A.ACCT_CLASS_CD = 'S' THEN 'SME'
              END AS ACCT_CLASS_NM
, A.PROVNC_CD
, A.AMPHUR_CD
, A.TMBN_CD
,SUM(ZEROIFNULL(A.INDI_REVN_AF_SHAR_AMNT) + ZEROIFNULL(A.SME_REVN_AF_SHAR_AMNT) + ZEROIFNULL(A.CORP_REVN_AF_SHAR_AMNT)) AS REVN_AF_SHAR_AMNT	 

FROM DTPVTA.DAIL_POP_SUBR_REVN_CLT_TTL AS A

WHERE A.DAY_ID BETWEEN (SELECT MNTH_FIRST FROM TEMP_MAST_DATE2) AND (SELECT MNTH_END FROM TEMP_MAST_DATE2)

GROUP BY 1,2,3,4,5,6

)SEGMENTED BY HASH(PROVNC_CD,AMPHUR_CD,TMBN_CD)ALL NODES;

-------------------------------------------------------------------------------------------------
-----REVENUE_PRE
-------------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_REV_PP ON COMMIT PRESERVE ROWS AS 
(

SELECT
CASE WHEN A.ACCT_TYPE_CD = '0' THEN 'PREPAID' ELSE NULL END AS ACCT_TYPE
, CAST(TO_CHAR(A.DAY_ID, 'YYYYMM') AS INT) AS MNTH_ID
, CASE WHEN A.ACCT_CLASS_CD = 'C' THEN 'Corporate'
			  WHEN A.ACCT_CLASS_CD = 'I' THEN 'Individual'
			  WHEN A.ACCT_CLASS_CD = 'S' THEN 'SME'
              END AS ACCT_CLASS_NM
, A.PROVNC_CD
, A.AMPHUR_CD
, A.TMBN_CD
, SUM(A.REVN_AF_SHAR) AS REVN_AF_SHAR_AMNT	

FROM DTPVTA.CLSTR_DAIL_SUBR_PP_REVN_TTL  AS A

WHERE A.DAY_ID BETWEEN (SELECT MNTH_FIRST FROM TEMP_MAST_DATE2) AND (SELECT MNTH_END FROM TEMP_MAST_DATE2)

GROUP BY 1,2,3,4,5,6

)SEGMENTED BY HASH(PROVNC_CD,AMPHUR_CD,TMBN_CD)ALL NODES;

-----INSERT---
INSERT INTO TEMP_REV
SELECT *
FROM TEMP_REV_PP 
;

-------------------------------------------------------------------------------------------------
-----CHURN_PRE
-------------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_CHURN_PP ON COMMIT PRESERVE ROWS AS 
(

SELECT
CAST(TO_CHAR(A.DAY_ID, 'YYYYMM') AS INT) AS MNTH_ID
, CASE WHEN A.ACCT_TYPE_CD = '0' THEN 'PREPAID' 
			  WHEN A.ACCT_TYPE_CD = '1' THEN 'POSTPAID'
			  ELSE NULL END AS ACCT_TYPE
, CASE WHEN A.ACCT_CLASS_CD = 'C' THEN 'Corporate'
			  WHEN A.ACCT_CLASS_CD = 'I' THEN 'Individual'
			  WHEN A.ACCT_CLASS_CD = 'S' THEN 'SME'
			  END AS ACCT_CLASS_NM
, A.PROVNC_CD
, A.AMPHUR_CD
, A.TMBN_CD
, CASE WHEN A.ACCT_TYPE_CD = 0 THEN 
    COALESCE(SUM(A.INACT_SUB_PRE),0) + COALESCE(SUM(A.PORT_OUT ),0) + COALESCE(SUM(A.PP2PO),0) - COALESCE(SUM(A.REACT_PRE),0) + COALESCE(SUM(A.CLSE_CHURN),0) + COALESCE(SUM(A.FRC_CHURN),0) - COALESCE(SUM(A.INACT_OUT_PRE),0) 
  ELSE 
    COALESCE(SUM(A.PORT_OUT ),0) + COALESCE(SUM(A.PO2PP),0) + COALESCE(SUM(A.CLSE_CHURN),0) + COALESCE(SUM(A.FRC_CHURN),0) 
  END AS CHURN
, SUM(ZEROIFNULL(A.CLSE_CHURN)) AS CLSE_CHURN                                                                                                                                                                         
, SUM(ZEROIFNULL(A.FRC_CHURN)) AS FRC_CHURN                                                                                                                                      
, SUM(ZEROIFNULL(A.PORT_OUT)) AS PORT_OUT                                                                                                      
, SUM(ZEROIFNULL(A.PP2PO)) AS PP2PO
, SUM(ZEROIFNULL(A.PO2PP)) AS PO2PP
  
FROM DTPVTA.CLSTR_DAIL_NET_ADD AS A

WHERE A.DAY_ID BETWEEN (SELECT MNTH_FIRST FROM TEMP_MAST_DATE2) AND (SELECT MNTH_END FROM TEMP_MAST_DATE2)
AND A.ACCT_TYPE_CD = 0 /* Prepaid */ 

GROUP BY 1,2,3,4,5,6, A.ACCT_TYPE_CD

)SEGMENTED BY HASH(MNTH_ID,ACCT_TYPE,ACCT_CLASS_NM,PROVNC_CD,AMPHUR_CD,TMBN_CD)ALL NODES;

-------------------------------------------------------------------------------------------------
-----CHURN_P0ST
-------------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_CHURN_PO ON COMMIT PRESERVE ROWS AS 
(

SELECT
CAST(TO_CHAR(A.DAY_ID, 'YYYYMM') AS INT) AS MNTH_ID
, CASE WHEN A.ACCT_TYPE_CD = '0' THEN 'PREPAID' 
			  WHEN A.ACCT_TYPE_CD = '1' THEN 'POSTPAID'
			  ELSE NULL END AS ACCT_TYPE
, CASE WHEN A.ACCT_CLASS_CD = 'C' THEN 'Corporate'
			  WHEN A.ACCT_CLASS_CD = 'I' THEN 'Individual'
			  WHEN A.ACCT_CLASS_CD = 'S' THEN 'SME'
			  END AS ACCT_CLASS_NM
, A.PROVNC_CD
, A.AMPHUR_CD
, A.TMBN_CD                                                                                                                                                                                                        
, CASE WHEN A.ACCT_TYPE_CD = 0 THEN                                                                                                                                                                                            
    SUM(ZEROIFNULL(A.INACT_SUB_PRE) + ZEROIFNULL(A.PORT_OUT ) + ZEROIFNULL(A.PP2PO) - ZEROIFNULL(A.REACT_PRE) + ZEROIFNULL(A.CLSE_CHURN) + ZEROIFNULL(A.FRC_CHURN) - ZEROIFNULL(A.INACT_OUT_PRE))                                                                                                                                                                                          
  ELSE                                                                                                                                                                                         
    SUM(ZEROIFNULL(A.PORT_OUT) + ZEROIFNULL(A.PO2PP) + ZEROIFNULL(A.CLSE_CHURN) + ZEROIFNULL(A.FRC_CHURN))                                                                                                                                                                                                    
  END AS CHURN                                                                                                                                                                                         
, SUM(ZEROIFNULL(A.CLSE_CHURN)) AS CLSE_CHURN                                                                                                                                                    
, SUM(ZEROIFNULL(A.FRC_CHURN)) AS FRC_CHURN                                               
, SUM(ZEROIFNULL(A.PORT_OUT)) AS PORT_OUT                                                                                                                                                                       
, SUM(ZEROIFNULL(A.PP2PO)) AS PP2PO
, SUM(ZEROIFNULL(A.PO2PP)) AS PO2PP
  
FROM DTPVTA.CLSTR_DAIL_NET_ADD AS A

WHERE A.DAY_ID BETWEEN (SELECT MNTH_FIRST FROM TEMP_MAST_DATE2) AND (SELECT MNTH_END FROM TEMP_MAST_DATE2)
AND A.ACCT_TYPE_CD = 1 /* Postpaid */       

GROUP BY 1,2,3,4,5,6, A.ACCT_TYPE_CD

)SEGMENTED BY HASH(MNTH_ID,ACCT_TYPE,ACCT_CLASS_NM,PROVNC_CD,AMPHUR_CD,TMBN_CD)ALL NODES;


-----INSERT---
INSERT INTO TEMP_CHURN_PP
SELECT *
FROM TEMP_CHURN_PO
;

-------------------------------------------------------------------------------------------------
-----PRE_EXPORT
-------------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_EXPORT_REVENUE_AND_CHURN ON COMMIT PRESERVE ROWS AS 
(

SELECT
A.MNTH_ID
, A.ACCT_TYPE
, A.ACCT_CLASS_NM
, B.PP_CLSTR_CD
, B.PP_CLSTR_NM
, B.PO_CLSTR_CD
, B.PO_CLSTR_NM
, CASE WHEN B.PROVINCE_EN IS NULL THEN 'unknown' ELSE B.PROVINCE_EN END AS PROVINCE_EN
, CASE WHEN B.PROVINCE_TH IS NULL THEN 'unknown' ELSE B.PROVINCE_TH END AS PROVINCE_TH
, CASE WHEN B.AMPHUR_EN IS NULL THEN 'unknown' ELSE B.AMPHUR_EN END AS AMPHUR_EN
, CASE WHEN B.AMPHUR_TH IS NULL THEN 'unknown' ELSE B.AMPHUR_TH END AS AMPHUR_TH
, CASE WHEN B.TUMBON_EN IS NULL THEN 'unknown' ELSE B.TUMBON_EN END AS TUMBON_EN
, CASE WHEN B.TUMBON_TH IS NULL THEN 'unknown' ELSE B.TUMBON_TH  END AS TUMBON_TH
, A.REVN_AF_SHAR_AMNT
, C.CHURN
---, C.CLSE_CHURN
---, C.FRC_CHURN
---, C.PORT_OUT
---, C.PP2PO
---, C.PO2PP

FROM TEMP_REV AS A
LEFT OUTER JOIN TEMP_CHURN_PP AS C
ON A.MNTH_ID = C.MNTH_ID
AND A.ACCT_TYPE = C.ACCT_TYPE
AND A.ACCT_CLASS_NM = C.ACCT_CLASS_NM
AND A.PROVNC_CD = C.PROVNC_CD
AND A.AMPHUR_CD = C.AMPHUR_CD
AND A.TMBN_CD = C.TMBN_CD

LEFT OUTER JOIN TEMP_CLSTR_MAST2 AS B
ON A.PROVNC_CD = B.PROVINCE_CD
AND A.AMPHUR_CD = B.AMPHUR_CD
AND A.TMBN_CD = B.TUMBON_CD

GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15---,16,17,18,19,20

)SEGMENTED BY HASH(PROVINCE_EN,AMPHUR_EN,TUMBON_EN)ALL NODES;


DROP TABLE IF EXISTS  ${STGDB}.TEMP_EXPORT_REVENUE_AND_CHURN;

CREATE TABLE ${STGDB}.TEMP_EXPORT_REVENUE_AND_CHURN AS SELECT *  FROM TEMP_EXPORT_REVENUE_AND_CHURN;
"
. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi


ExpQry=`echo "


--Header
SELECT  'MNTH_ID'
,'ACCT_TYPE'
,'ACCT_CLASS_NM'
,'PP_CLSTR_CD'
,'PP_CLSTR_NM'
,'PO_CLSTR_CD'
,'PO_CLSTR_NM'
,'PROVINCE_EN'
,'PROVINCE_TH'
,'AMPHUR_EN'
,'AMPHUR_TH'
,'TUMBON_EN'
,'TUMBON_TH'
,'REVN_AF_SHAR_AMNT'
,'CHURN'

;

--Data
--- EXPORT ---
SELECT MNTH_ID
,ACCT_TYPE
,ACCT_CLASS_NM
,PP_CLSTR_CD
,PP_CLSTR_NM
,PO_CLSTR_CD
,PO_CLSTR_NM
,PROVINCE_EN
,PROVINCE_TH
,AMPHUR_EN
,AMPHUR_TH
,TUMBON_EN
,TUMBON_TH
,REVN_AF_SHAR_AMNT
,CHURN

 
 FROM ${STGDB}.TEMP_EXPORT_REVENUE_AND_CHURN 
;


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
#iecho "TOTAL ROWS = ${ACTIVITY_COUNT}"

if [ ${RETURN_CODE} -ne 0 ]
then
	 iecho "ERR: Export file Fail" | tee -a ${LOGFILE}
	 iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
	 return 9;
 fi


if [ ${TOTAL_ROWS} -eq 0 ]
then
    iecho "Remark: There are no data in selection. ::" | tee -a ${LOGFILE}
#	return 4;
fi

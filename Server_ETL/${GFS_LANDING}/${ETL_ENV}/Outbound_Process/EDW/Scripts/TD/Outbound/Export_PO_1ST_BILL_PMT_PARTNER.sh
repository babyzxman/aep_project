#!/bin/ksh
##################################################################################################
#
# DESCRIPTION		: Export_PO_1ST_BILL_PMT_PARTNER.sh
# AUTHOR	        : Nattawut K.
# CREATED DATE		: 2021-05-18
# FILE_NAME			: PO_1ST_BILL_PMT_PARTNER.txt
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


#### EXPORT file register.txt #### 
FileName="PO_1ST_BILL_PMT_PARTNER.txt"
#FullFileName="${Output_path}/${FileName}"
FullFileName=`echo "${EXPORT_FILE}"`
OutLogPath="${Output_path}/LOG/"
iFullLogName="${OutLogPath}PO_1ST_BILL_PMT_PARTNER.log"

if [ ! -d ${OutLogPath} ]
 then      
 
 iecho "INF: Making directory: ${OutLogPath}"   | tee -a ${LOGFILE}

mkdir ${OutLogPath} 

fi

SCRIPT="
------------------------------------------------------------------------------------------
----MONTH
------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_DATE_GA ON COMMIT PRESERVE ROWS AS 
(

SELECT ADD_MONTHS(CURRENT_DATE -2 - (extract (day from current_date-2) -1),-3) AS Month_2,
        ADD_MONTHS(( CURRENT_DATE -2 - EXTRACT(DAY FROM Current_date-2) +1),-1)-1 AS MNTH_END

)SEGMENTED BY HASH(Month_2)ALL NODES;


CREATE LOCAL TEMPORARY TABLE TEMP_MAST_Date ON COMMIT PRESERVE ROWS AS 
(

SELECT ADD_MONTHS(CURRENT_DATE -2 - (extract (day from current_date-2) -1),-3) AS Month_6

)SEGMENTED BY HASH(Month_6)ALL NODES;

------------------------------------------------------------------------------------------
----GA-
------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_GA ON COMMIT PRESERVE ROWS AS 
(

SELECT A.*
FROM  ${DB_AGG}.CLSTR_DAIL_NET_ADD AS A

WHERE A.DAY_ID BETWEEN  ( SELECT Month_2 FROM TEMP_DATE_GA) AND  ( SELECT MNTH_END FROM TEMP_DATE_GA) 
AND A.ACCT_TYPE_CD = 1 /* Postpaid */
AND (A.ACTVN > 0 OR A.PORT_IN > 0 OR A.PP2PO > 0 )

)SEGMENTED BY HASH(SBSCRPN_ID)ALL NODES;

------------------------------------------------------------------------------------------
-- INV_PAYMENT
------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_FIRST_BILL1_1 ON COMMIT PRESERVE ROWS AS 
(

SELECT
  ${DB_AGG}.INV_INFO.SBSCRPN_ID,
  ${DB_AGG}.INV_INFO.SUBR_NUMB,
  CAST(TO_CHAR((TO_DATE(${DB_AGG}.INV_INFO.INV_MNTH, 'YYYYMM')-1), 'YYYYMM') AS INT) AS GA_MNTH,
  CAST(${DB_AGG}.INV_INFO.INV_MNTH AS INT) AS INV_MNTH,
  ${DB_AGG}.INV_INFO.INV_AMNT AS INV_AMNT_IN_VAT,
  ${DB_AGG}.INV_INFO.PAID_AMNT,
  ${DB_AGG}.INV_INFO.PMT_METH,
  ${DB_AGG}.INV_INFO.PMT_CHNL,
  ${DB_AGG}.INV_INFO.PMT_BANK,
  MIN(CASE WHEN ${DB_AGG}.INV_INFO.INV_AMNT = 0 THEN 'F'ELSE ${DB_AGG}.INV_INFO.PAID_FLAG END) AS PAID_FLAG
  
FROM
  ${DB_AGG}.SNP_SBSCRPN_POP_UNV,
  ${DB_AGG}.DIM_TIME_DAY,
  ${DB_AGG}.SNP_ACCOUNT_POP 
LEFT JOIN ${DB_AGG}.INV_INFO 
ON ${DB_AGG}.SNP_ACCOUNT_POP.ACCT_ID=${DB_AGG}.INV_INFO.ACCT_ID,${DB_AGG}.SNP_CUSTOMER
  
WHERE
  ( ${DB_AGG}.SNP_CUSTOMER.DAY_ID=${DB_AGG}.SNP_ACCOUNT_POP.DAY_ID and ${DB_AGG}.SNP_CUSTOMER.PARTY_ID=${DB_AGG}.SNP_ACCOUNT_POP.PARTY_ID )
  AND  ( ${DB_AGG}.SNP_ACCOUNT_POP.DAY_ID=${DB_AGG}.SNP_SBSCRPN_POP_UNV.DAY_ID and ${DB_AGG}.SNP_ACCOUNT_POP.ACCT_ID=${DB_AGG}.SNP_SBSCRPN_POP_UNV.ACCT_ID )
  AND  ( ${DB_AGG}.DIM_TIME_DAY.TM_KEY=${DB_AGG}.SNP_CUSTOMER.DAY_ID )
  AND  ( CAST (${DB_AGG}.SNP_SBSCRPN_POP_UNV.SWON_DT AS DATE) BETWEEN (SELECT Month_6 FROM TEMP_MAST_Date) AND CURRENT_DATE
         AND CAST(${DB_AGG}.INV_INFO.INV_MNTH AS INT) > CAST((SELECT TO_CHAR(Month_6, 'YYYYMM') FROM TEMP_MAST_Date) AS INT)
         AND case when ${DB_AGG}.INV_INFO.INV_TYPE = '0' then 'Bill' else  'Non-Bill' end  =  'Bill'
         AND ${DB_AGG}.DIM_TIME_DAY.TM_KEY  =  CURRENT_DATE -2 )
     
GROUP BY 1,2,3,4,5,6,7,8,9

)SEGMENTED BY HASH(SBSCRPN_ID,GA_MNTH)ALL NODES;

------------------------------------------------------------------------------------------
---1st--
------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_FIRST_BILL ON COMMIT PRESERVE ROWS AS 
(
SELECT*
FROM(

SELECT
   A.SBSCRPN_ID,
   A.SUBR_NUMB,
   A.GA_MNTH,
   A.INV_MNTH,
   A.PAID_FLAG,
   A.INV_AMNT_IN_VAT,
   A.PAID_AMNT,
   A.PMT_CHNL,
   A.PMT_BANK,
   ROW_NUMBER() OVER(PARTITION BY A.SBSCRPN_ID ORDER BY A.INV_MNTH ASC) AS RANK_ORDER

FROM TEMP_FIRST_BILL1_1 AS A

GROUP BY 1,2,3,4,5,6,7,8,9

) AS FIRST_BILL
WHERE RANK_ORDER = 1

)SEGMENTED BY HASH(SBSCRPN_ID,GA_MNTH)ALL NODES;

------------------------------------------------------------------------------------------
---2nd--
------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_SECOND_BILL ON COMMIT PRESERVE ROWS AS 
(
SELECT *
FROM(

SELECT
   A.SBSCRPN_ID,
   A.SUBR_NUMB,
   A.GA_MNTH,
   A.INV_MNTH AS INV_MNTH_2nd,
   A.PAID_FLAG AS PAID_FLAG_2nd,
   A.INV_AMNT_IN_VAT AS INV_AMNT_IN_VAT_2nd,
   A.PAID_AMNT AS PAID_AMNT_2nd,
   A.PMT_CHNL,
   A.PMT_BANK,
   ROW_NUMBER() OVER(PARTITION BY A.SBSCRPN_ID ORDER BY A.INV_MNTH ASC)AS RANK_ORDER

FROM TEMP_FIRST_BILL1_1 AS A

GROUP BY 1,2,3,4,5,6,7,8,9
) AS SECOND_BILL
WHERE RANK_ORDER = 2

)SEGMENTED BY HASH(SBSCRPN_ID,GA_MNTH)ALL NODES;

------------------------------------------------------------------------------------------
---3rd--
------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_THIRD_BILL ON COMMIT PRESERVE ROWS AS 
(
SELECT*
FROM(

SELECT
   A.SBSCRPN_ID,
   A.SUBR_NUMB,
   A.GA_MNTH,
   A.INV_MNTH AS INV_MNTH_3rd,
   A.PAID_FLAG AS PAID_FLAG_3rd,
   A.INV_AMNT_IN_VAT AS INV_AMNT_IN_VAT_3rd,
   A.PAID_AMNT AS PAID_AMNT_3rd,
   A.PMT_CHNL,
   A.PMT_BANK,
   ROW_NUMBER() OVER(PARTITION BY A.SBSCRPN_ID ORDER BY A.INV_MNTH ASC) AS RANK_ORDER

FROM TEMP_FIRST_BILL1_1 AS A

GROUP BY 1,2,3,4,5,6,7,8,9

) AS SECOND_BILL
WHERE RANK_ORDER = 3

)SEGMENTED BY HASH(SBSCRPN_ID,GA_MNTH)ALL NODES;

------------------------------------------------------------------------------------------
----PRE_EXPORT
------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_PRE_EXPORT ON COMMIT PRESERVE ROWS AS 
(
SELECT
CAST(TO_CHAR(A.DAY_ID, 'YYYYMM') AS INT) AS MNTH_ID
, A.DAY_ID AS SWON_DT
, A1.ACCT_ID
, A1.MSISDN
, A1.FRST_PKG_CD
, A1.FRST_PKG_NM 
, A1.CURR_PKG_CD
, A1.CURR_PKG_NM
, A1.SBSCRPN_STAT_CD AS CCB_STAT
, OLAP.CCB_STAT_CD AS KPI_STAT
, A1.SWOF_BY
, A1.SWOF_RSN_CD
, A1.SWOF_RSN_NM
, CASE WHEN A.CHNL = 'Call center' THEN 'l) Call center'
             --   WHEN E.CHNL = 'OnlineMedia' THEN 'm) OnlineMedia'
              --  WHEN E.CHNL = 'OnlineStore' THEN 'n) OnlineStore'
              
                WHEN A.CHNL IN ('OnlineMedia','OnlineStore','Online') THEN 'm) Digital'
                
              --  WHEN E.CHNL = 'SelfService' THEN 'o) SelfService'
                WHEN A.CHNL = 'SelfService' THEN 'n) SelfService'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac center FOFO'  THEN 'a) FOFO'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac hall' AND MAP_RTR_SUB_TYPE <> 'Postpaid VAN' THEN 'b) dtac Hall'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac center COCO' THEN 'c) COCO'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac express' THEN 'd) dtac Express'
				WHEN MAP_PRTNR_CHNL_TYPE = 'Retail'  AND (UPPER(MAP_RTR_SUB_TYPE) LIKE '%BLUE SHOP%' OR UPPER(MAP_RTR_SUB_TYPE) LIKE '%SIM WHOLESALES%') THEN 'e) Blue Shop'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac hall' AND MAP_RTR_SUB_TYPE = 'Postpaid VAN' THEN 'f) Postpaid VAN'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Event' THEN 'g) Key Account'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'g) Key Account'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'h) Modern Trade'
                /*
                WHEN MAP_PRTNR_CHNL_TYPE = 'Telesales' THEN 'i) Telesale'
                WHEN SGMT_CD = 3000 AND COALESCE(CORP_M2M,'') = 0 THEN 'i) Telesale'
                WHEN SGMT_CD = 1000 AND COALESCE(CORP_M2M,'') = 0  THEN 'j) Corp'
                WHEN SGMT_CD IN (1000,3000) AND COALESCE(CORP_M2M,'') = 1 THEN 'k) Corp M2M'
           */
                
                WHEN MAP_PRTNR_CHNL_TYPE = 'SME' THEN 'i) SME'
                WHEN A.SGMT_CD = 3000 THEN 'i) SME'
                WHEN A.SGMT_CD = 1000 AND   COALESCE(A.CORP_M2M,0) = 0  THEN 'j) Corp'
                WHEN A.SGMT_CD = 1000 AND   COALESCE(A.CORP_M2M,0) = 1 THEN 'k) Corp M2M'
                
                   --  ELSE 'p) Others' 
                ELSE 'o) Others' 
  END AS CHANNEL
, D1.PRTNR_CD AS DTR_CD
, CASE WHEN (D1.PRTNR_CD = '50030884' AND UPPER(E1.PRTNR_NM) LIKE '%ITCITY%') THEN 'Computer System Connection International_ITCity' ELSE D1.PRTNR_NM END AS DTR_NM
---, E.PRTNR_CD  --- Normal----
, CASE WHEN E1.PRTNR_CD = '79065940' THEN '79065955' ELSE E1.PRTNR_CD END AS RTR_CD  --- Waiting for revise--
, E1.PRTNR_NM AS RTR_NM
, B.INV_MNTH
, B.PAID_FLAG
, B.INV_AMNT_IN_VAT
, B.PAID_AMNT
, C.INV_MNTH_2nd
, C.PAID_FLAG_2nd
, C.INV_AMNT_IN_VAT_2nd
, C.PAID_AMNT_2nd
, D.INV_MNTH_3rd
, D.PAID_FLAG_3rd
, D.INV_AMNT_IN_VAT_3rd
, D.PAID_AMNT_3rd
, CASE  WHEN A1.SBSCRPN_STAT_CD IN ('A','S') AND B.PAID_FLAG IN ('F') THEN 'PASS'
	    WHEN A1.SBSCRPN_STAT_CD IN ('C','O') AND A1.SWOF_RSN_CD IN ('5301','9002','9009') AND B.PAID_FLAG IN ('F') THEN 'PASS'
		WHEN A1.SBSCRPN_STAT_CD IN ('C','O') AND A1.SWOF_RSN_CD NOT IN ('1002','1021','1101','1393','1402','1407','1503','1504','1601','3000','5002','5004','5008') AND B.PAID_FLAG IN ('F') THEN 'PASS'
		WHEN A1.SBSCRPN_STAT_CD IN ('C','O') AND A1.SWOF_RSN_CD IN ('1002','1021','1101','1393','1402','1407','1503','1504','1601','3000','5002','5004','5008') AND B.PAID_FLAG IS NOT NULL THEN 'NOT_PASS'
		WHEN B.INV_MNTH IS NULL AND B.PAID_FLAG IS NULL THEN NULL
		ELSE 'NOT_PASS' END AS FLAG_1st_BILL
, CASE  WHEN A1.SBSCRPN_STAT_CD IN ('A','S') AND C.PAID_FLAG_2nd IN ('F') THEN 'PASS'
	    WHEN A1.SBSCRPN_STAT_CD IN ('C','O') AND A1.SWOF_RSN_CD IN ('5301','9002','9009') AND C.PAID_FLAG_2nd IN ('F') THEN 'PASS'
		WHEN A1.SBSCRPN_STAT_CD IN ('C','O') AND A1.SWOF_RSN_CD NOT IN ('1002','1021','1101','1393','1402','1407','1503','1504','1601','3000','5002','5004','5008') AND C.PAID_FLAG_2nd IN ('F') THEN 'PASS'
		WHEN A1.SBSCRPN_STAT_CD IN ('C','O') AND A1.SWOF_RSN_CD IN ('1002','1021','1101','1393','1402','1407','1503','1504','1601','3000','5002','5004','5008') AND C.PAID_FLAG_2nd IS NOT NULL THEN 'NOT_PASS'
		WHEN C.INV_MNTH_2nd IS NULL AND C.PAID_FLAG_2nd IS NULL THEN NULL
		ELSE 'NOT_PASS' END AS FLAG_2nd_BILL


FROM TEMP_GA AS A
LEFT OUTER JOIN ${DB_AGG}.CURR_SBSCRPN_POP AS A1
ON A.SBSCRPN_ID = A1.SBSCRPN_ID
--AND A1.DAY_ID = CURRENT_DATE -2

LEFT OUTER JOIN ${DB_AGG}.SNP_DAIL_SUBR_LOCN AS X  --- SUBR_ID
ON A.SUBR_ID = X.SUBR_ID
AND X.ACCT_TYPE = 'Postpaid'
AND X.DT= CURRENT_DATE -2

LEFT OUTER JOIN ${DB_AGG}.SNP_DAIL_SUBR_PROFL AS OLAP --- SUBR_ID
ON A.SUBR_ID = OLAP.SUBR_ID
AND OLAP.ACCT_TYPE_CD = 1 /* Postpaid */
AND OLAP.DT = CURRENT_DATE -2

LEFT OUTER JOIN ${DB_AGG}.CLSTR_DMS_PRTNR_MAPP_CHANNEL AS Z
ON A.RTR_ID = Z.PRTNR_ID

LEFT OUTER JOIN TEMP_FIRST_BILL AS B
ON A1.SBSCRPN_ID = B.SBSCRPN_ID

LEFT OUTER JOIN TEMP_SECOND_BILL AS C
ON A1.SBSCRPN_ID = C.SBSCRPN_ID

LEFT OUTER JOIN TEMP_THIRD_BILL AS D
ON A1.SBSCRPN_ID = D.SBSCRPN_ID

LEFT OUTER JOIN ${DB_AGG}.MAST_DMS_PRTNR_INFO AS D1
ON A.DTR_ID = D1.PRTNR_ID

LEFT OUTER JOIN ${DB_AGG}.MAST_DMS_PRTNR_INFO AS E1
ON A.RTR_ID = E1.PRTNR_ID

GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,27,28,29,30,31,32

)SEGMENTED BY HASH(MSISDN,MNTH_ID)ALL NODES;

------------------------------------------------------------------------------------------
----EXPORT
------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_EXPORT_PART ON COMMIT PRESERVE ROWS AS 
(

SELECT *
FROM TEMP_PRE_EXPORT
WHERE  CHANNEL IN ( 'g) Key Account','e) Blue Shop', 'o) Others' )

)SEGMENTED BY HASH(MSISDN,MNTH_ID)ALL NODES;

DROP TABLE IF EXISTS  ${STGDB}.TEMP_EXPORT_PART;

CREATE TABLE ${STGDB}.TEMP_EXPORT_PART AS SELECT *  FROM TEMP_EXPORT_PART;
"
. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi


ExpQry=`echo "


--Header
SELECT 'MNTH_ID'
,'SWON_DT'
,'ACCT_ID'
,'MSISDN'
,'FRST_PKG_CD'
,'FRST_PKG_NM'
,'CURR_PKG_CD'
,'CURR_PKG_NM'
,'CCB_STAT'
,'KPI_STAT'
,'SWOF_BY'
,'SWOF_RSN_CD'
,'SWOF_RSN_NM'
,'CHANNEL'
,'DTR_CD'
,'DTR_NM'
,'RTR_CD'
,'RTR_NM'
,'INV_MNTH'
,'PAID_FLAG'
,'INV_AMNT_IN_VAT'
,'PAID_AMNT'
,'INV_MNTH_2nd'
,'PAID_FLAG_2nd'
,'INV_AMNT_IN_VAT_2nd'
,'PAID_AMNT_2nd'
,'INV_MNTH_3rd'
,'PAID_FLAG_3rd'
,'INV_AMNT_IN_VAT_3rd'
,'PAID_AMNT_3rd'
,'FLAG_1st_BILL'
,'FLAG_2nd_BILL'

;

--Data
--- EXPORT ---
SELECT MNTH_ID
,SWON_DT
,ACCT_ID
,MSISDN
,FRST_PKG_CD
,FRST_PKG_NM
,CURR_PKG_CD
,CURR_PKG_NM
,CCB_STAT
,KPI_STAT
,SWOF_BY
,SWOF_RSN_CD
,SWOF_RSN_NM
,CHANNEL
,DTR_CD
,DTR_NM
,RTR_CD
,RTR_NM
,INV_MNTH
,PAID_FLAG
,INV_AMNT_IN_VAT
,PAID_AMNT
,INV_MNTH_2nd
,PAID_FLAG_2nd
,INV_AMNT_IN_VAT_2nd
,PAID_AMNT_2nd
,INV_MNTH_3rd
,PAID_FLAG_3rd
,INV_AMNT_IN_VAT_3rd
,PAID_AMNT_3rd
,FLAG_1st_BILL
,FLAG_2nd_BILL

FROM ${STGDB}.TEMP_EXPORT_PART AS A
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

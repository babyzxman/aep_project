#!/bin/ksh
##################################################################################################
#
# DESCRIPTION		: P_OB_PO_GA_ALL_CHNL_MOM_D.sh
# AUTHOR	        : Nattawut K.
# CREATED DATE		: 2021-05-07
# USAGE			: 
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
FileName="PO_GA_ALL_CHNL_DAILY_MOM.txt"
#FullFileName="${Output_path}/${FileName}"
FullFileName=`echo "${EXPORT_FILE}"`
OutLogPath="${Output_path}/LOG/"
iFullLogName="${OutLogPath}PO_GA_ALL_CHNL_DAILY_MOM.log"

if [ ! -d ${OutLogPath} ]
 then      
 
 iecho "INF: Making directory: ${OutLogPath}"   | tee -a ${LOGFILE}

mkdir ${OutLogPath} 

fi

SCRIPT="
------------------------------------------------------------------------------------------
-- Date
------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_DATE ON COMMIT PRESERVE ROWS AS 
(

SELECT ADD_MONTHS(CURRENT_DATE -1 - (extract (day from current_date-1) -1),-1) AS A
		, ADD_MONTHS(CURRENT_DATE,-1) -1 AS B
		, ADD_MONTHS(CURRENT_DATE -1 - (extract (day from current_date-1) -1),0) AS C

)SEGMENTED BY HASH(C)ALL NODES;

------------------------------------------------------------------------------------------
-- Master 
------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_MAST_DMS_PRTNR_INFO ON COMMIT PRESERVE ROWS AS 
(

SELECT *
FROM ${DB_AGG}.MAST_DMS_PRTNR_INFO

)SEGMENTED BY HASH(PRTNR_ID)ALL NODES;


CREATE LOCAL TEMPORARY TABLE TEMP_MAST_DMS_PRTNR_INFO_CHNL ON COMMIT PRESERVE ROWS AS 
(

SELECT *
FROM ${DB_AGG}.CLSTR_DMS_PRTNR_MAPP_CHANNEL

)SEGMENTED BY HASH(PRTNR_ID)ALL NODES;

CREATE LOCAL TEMPORARY TABLE TEMP_CLSTR_MAST ON COMMIT PRESERVE ROWS AS 
(

SELECT *
FROM ${DB_AGG}.CLSTR_MAST

)SEGMENTED BY HASH(PROVINCE_CD ,AMPHUR_CD ,TUMBON_CD)ALL NODES;

--ALL--
CREATE LOCAL TEMPORARY TABLE TEMP_MAST_DRS_SALES_HRCY ON COMMIT PRESERVE ROWS AS 
(

SELECT
A.DMS_RTR_PRTNR_ID,
A.DMS_RTR_CD,
MAX(CASE WHEN A.ZBH_NM LIKE '%Dummy%' THEN NULL ELSE A.ZBH_NM  END) AS ZBH,
MAX(CASE WHEN A.CBH_NM LIKE '%Dummy%' THEN NULL ELSE A.CBH_NM  END) AS CBH,
MAX(CASE WHEN A.SVH_NM LIKE '%Dummy%' THEN NULL ELSE A.SVH_NM  END) AS MGR,
MAX(CASE WHEN A.DTC_NM LIKE '%Dummy%' THEN NULL ELSE A.DTC_NM  END) AS BC

FROM ${DB_AGG}.MAST_DRS_SALES_HRCY AS A

WHERE A.ACCT_TYPE_CD = 1

GROUP BY 1,2

)SEGMENTED BY HASH(DMS_RTR_PRTNR_ID)ALL NODES;

--COCO--
CREATE LOCAL TEMPORARY TABLE TEMP_MAST_DRS_SALES_COCO ON COMMIT PRESERVE ROWS AS 
(

SELECT
A.DMS_RTR_PRTNR_ID,
A.DMS_RTR_CD,
MAX(CASE WHEN A.ZBH_NM LIKE '%Dummy%' THEN NULL ELSE A.ZBH_NM  END) AS ZBH,
MAX(CASE WHEN A.CBH_NM LIKE '%Dummy%' THEN NULL ELSE A.CBH_NM  END) AS CBH,
MAX(CASE WHEN A.SVH_NM LIKE '%Dummy%' THEN NULL ELSE A.SVH_NM  END) AS MGR,
MAX(CASE WHEN A.DTC_NM LIKE '%Dummy%' THEN NULL ELSE A.DTC_NM  END) AS BC

FROM ${DB_AGG}.MAST_DRS_SALES_HRCY AS A

WHERE A.ACCT_TYPE_CD = 1
AND UPPER(A.PRTNR_NM) LIKE '%COCO%'
AND A.SALES_ROLE = 'AMG'

GROUP BY 1,2

)SEGMENTED BY HASH(DMS_RTR_PRTNR_ID)ALL NODES;

--BLUESHOP--
CREATE LOCAL TEMPORARY TABLE TEMP_MAST_DRS_SALES_BS ON COMMIT PRESERVE ROWS AS 
(

SELECT
A.DMS_RTR_PRTNR_ID,
A.DMS_RTR_CD,
MAX(CASE WHEN A.ZBH_NM LIKE '%Dummy%' THEN NULL ELSE A.ZBH_NM  END) AS ZBH,
MAX(CASE WHEN A.CBH_NM LIKE '%Dummy%' THEN NULL ELSE A.CBH_NM  END) AS CBH,
MAX(CASE WHEN A.SVH_NM LIKE '%Dummy%' THEN NULL ELSE A.SVH_NM  END) AS MGR,
MAX(CASE WHEN A.DTC_NM LIKE '%Dummy%' THEN NULL ELSE A.DTC_NM  END) AS BC

FROM ${DB_AGG}.MAST_DRS_SALES_HRCY AS A

WHERE A.ACCT_TYPE_CD = 0

GROUP BY 1,2

)SEGMENTED BY HASH(DMS_RTR_PRTNR_ID)ALL NODES;

-- MAST REGION PREPAID POST VAN  BLUESHOP--
CREATE LOCAL TEMPORARY TABLE TEMP_MAST_DRS_SALES_PRE ON COMMIT PRESERVE ROWS AS 
(
SELECT			
A.DMS_RTR_PRTNR_ID,			
A.DMS_RTR_CD,
A.PRTNR_NM,
A.ACCT_TYPE_CD ,
MAX(CASE WHEN A.REGION_CD LIKE '%Dummy%' THEN NULL ELSE A.REGION_CD  END) AS REGION_CD,			
MAX(CASE WHEN A.REGION_NM LIKE '%Dummy%' THEN NULL ELSE A.REGION_NM  END) AS REGION_NM,			
MAX(CASE WHEN A.ZONE_CD LIKE '%Dummy%' THEN NULL ELSE A.ZONE_CD  END) AS ZONE_CD,			
MAX(CASE WHEN A.ZONE_NM LIKE '%Dummy%' THEN NULL ELSE A.ZONE_NM  END) AS ZONE_NM,	
MAX(CASE WHEN A.ZBH_NM LIKE '%Dummy%' THEN NULL ELSE A.ZBH_NM  END) AS ZBH,			
MAX(CASE WHEN A.CBH_NM LIKE '%Dummy%' THEN NULL ELSE A.CBH_NM  END) AS CBH,			
MAX(CASE WHEN A.SVH_NM LIKE '%Dummy%' THEN NULL ELSE A.SVH_NM  END) AS MGR,			
MAX(CASE WHEN A.DTC_NM LIKE '%Dummy%' THEN NULL ELSE A.DTC_NM  END) AS BC				
FROM  ${DB_AGG}.MAST_DRS_SALES_HRCY AS A			
WHERE A.ACCT_TYPE_CD = 0			
GROUP BY 1,2,3,4
)SEGMENTED BY HASH(DMS_RTR_PRTNR_ID)ALL NODES;

------------------------------------------------------------------------------------------
-- PO_GA
------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_PO_GA ON COMMIT PRESERVE ROWS AS 
(

SELECT A.*
,  CAST(TO_CHAR(A.DAY_ID, 'YYYYMM') AS INT) AS MNTH_ID

FROM ${DB_AGG}.CLSTR_DAIL_NET_ADD AS A

WHERE A.DAY_ID BETWEEN (SELECT A FROM TEMP_DATE) AND CURRENT_DATE -1  --Update--
AND A.ACCT_TYPE_CD = 1
AND (A.ACTVN > 0 OR A.PORT_IN > 0 OR A.PP2PO > 0)

)SEGMENTED BY HASH(SUBR_ID,SBSCRPN_ID)ALL NODES;

------------------------------------------------------------------------------------------
-- Pack FEE
------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_PACK_FEE ON COMMIT PRESERVE ROWS AS 
(

SELECT 
CAST(TO_CHAR(A.DAY_ID,'YYYYMM') AS INT) AS PACK_FEE_MNTH
,A.SUBR_ID
,A.SBSCRPN_ID
,SUM(ZEROIFNULL(B2.PACK_FEE) + ZEROIFNULL(A.DSCT_AMNT)) AS PACK_FEE

FROM ${DB_AGG}.CLSTR_DAIL_PACK_FEE AS A
LEFT OUTER JOIN ${DB_AGG}.ODS_DEF_CLSTR_PACK_FEE AS B2
ON A.PKGP_CD = B2.PKGP_CD
AND CAST(A.DAY_ID AS TIMESTAMP(0)) + INTERVAL '23:59:59' HOUR TO SECOND BETWEEN B2.REC_START_DT AND B2.REC_END_DT

WHERE 1=1
AND ----A.DAY_ID = current_date -1 --Update--
		  (A.DAY_ID = current_date -1 or 
	        (A.DAY_ID = ADD_MONTHS(CURRENT_DATE -1 - (extract (day from current_date-1) -1),1)-1
	        OR A.DAY_ID = ADD_MONTHS(CURRENT_DATE -1 - (extract (day from current_date-1) -1),0)-1
			)
		)
		
GROUP BY 1,2,3

)SEGMENTED BY HASH(SUBR_ID)ALL NODES;

------------------------------------------------------------------------------------------
-- PO GA 
------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_PO_GA_MAP ON COMMIT PRESERVE ROWS AS 
(

 SELECT 
 ---CAST(TO_CHAR(A.DAY_ID, 'YYYYMM') AS NUMERIC)AS MNTH_ID
 A.MNTH_ID
, CAST(A.DAY_ID AS DATE) AS DAY_ID
, CASE WHEN A.ACTVN > 0 THEN 'Sale' WHEN A.PORT_IN > 0 THEN 'Port In' WHEN A.PP2PO > 0 THEN 'Pre to Post' END AS SWON_TYPE
, CASE WHEN A.CHNL = 'Call center' THEN 'l) Call center'
                WHEN A.CHNL IN ('OnlineMedia','OnlineStore','Online') THEN 'm) Digital'
                WHEN A.CHNL = 'SelfService' THEN 'n) SelfService'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac center FOFO'  THEN 'a) FOFO'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac hall' AND MAP_RTR_SUB_TYPE <> 'Postpaid VAN' THEN 'b) dtac Hall'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac center COCO' THEN 'c) COCO'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac express' THEN 'd) dtac Express'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Retail' AND ( UPPER(MAP_RTR_SUB_TYPE) LIKE '%BLUE SHOP%' OR UPPER(MAP_RTR_SUB_TYPE) in ('FIGHTBACK – BLUE SHOP','FIGHTBACK – SIM WHOLESALES','FIGHTBACK & WIN BACK - BLUE SHOP','FIGHTBACK & WIN BACK - SIM WHOLESALES','SIM WHOLESALES','WIN BACK - BLUE SHOP')) THEN 'e) Blue Shop'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Branded' AND MAP_RTR_TYPE = 'dtac hall' AND MAP_RTR_SUB_TYPE = 'Postpaid VAN' THEN 'f) Postpaid VAN'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND MAP_RTR_TYPE = 'Van' AND MAP_RTR_SUB_TYPE = 'Van' THEN 'f) Postpaid VAN'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Event' THEN 'g) Key Account'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'g) Key Account'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Partner' AND MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'h) Modern Trade'
                WHEN MAP_PRTNR_CHNL_TYPE = 'SME' THEN 'i) SME'
                WHEN A.SGMT_CD = 3000 THEN 'i) SME'
                WHEN A.SGMT_CD = 1000 AND COALESCE(A.CORP_M2M,0) = 0 THEN 'j) Corp'
                WHEN A.SGMT_CD = 1000 AND COALESCE(A.CORP_M2M,0) = 1 THEN 'k) Corp M2M'
                ELSE 'o) Others' END AS CHANNEL
, D.PO_ZONE_EN
, D.PROVINCE_CD
, D.PROVINCE_EN
, D.AMPHUR_CD
, D.AMPHUR_EN
, D.TUMBON_CD
, D.TUMBON_EN
, G.PRTNR_CD AS DTR_CD
, CASE WHEN (G.PRTNR_CD = '50030884' AND UPPER(B.PRTNR_NM) LIKE '%ITCITY%') THEN 'Computer System Connection International_ITCity' ELSE G.PRTNR_NM END AS DTR_NM
, CASE WHEN B.PRTNR_CD  = '79065940' THEN '79065955' ELSE B.PRTNR_CD END AS RTR_CD
, B.PRTNR_NM AS RTR_NM
, C.MAP_RTR_SUB_TYPE
, COUNT(A.SUBR_ID) AS PO_GA
, SUM(F.PACK_FEE) AS PK_FEE

FROM TEMP_PO_GA AS A
LEFT OUTER JOIN TEMP_MAST_DMS_PRTNR_INFO AS B
ON A.RTR_ID = B.PRTNR_ID

LEFT OUTER JOIN TEMP_MAST_DMS_PRTNR_INFO_CHNL AS C
ON A.RTR_ID = C.PRTNR_ID

LEFT OUTER JOIN TEMP_CLSTR_MAST AS D
ON A.PROVNC_CD = D.PROVINCE_CD
AND A.AMPHUR_CD = D.AMPHUR_CD
AND A.TMBN_CD = D.TUMBON_CD

LEFT OUTER JOIN TEMP_PACK_FEE AS F
ON A.SUBR_ID = F.SUBR_ID
--ON A.SBSCRPN_ID = F.SBSCRPN_ID
AND A.MNTH_ID = F.PACK_FEE_MNTH

LEFT OUTER JOIN TEMP_MAST_DMS_PRTNR_INFO AS G
ON A.DTR_ID = G.PRTNR_ID

WHERE (A.DAY_ID BETWEEN (SELECT A FROM TEMP_DATE) AND (SELECT B FROM TEMP_DATE))
OR (A.DAY_ID BETWEEN (SELECT C FROM TEMP_DATE) AND CURRENT_DATE -1)  --Update--

GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16

)SEGMENTED BY HASH(RTR_CD)ALL NODES;

------------------------------------------------------------------------------------------
-- PO GA EXPORT
------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_PO_GA_EXPORT ON COMMIT PRESERVE ROWS AS 
(

 SELECT 
 A.MNTH_ID
, A.DAY_ID
, A.SWON_TYPE
, A. CHANNEL
, CASE WHEN A.CHANNEL IN ('e) Blue Shop') THEN I.ZONE_NM
       WHEN A.CHANNEL IN ('f) Postpaid VAN') THEN I.ZONE_NM
    ELSE A.PO_ZONE_EN END AS PO_ZONE_EN
, A.PROVINCE_CD
, A.PROVINCE_EN
, A.AMPHUR_CD
, A.AMPHUR_EN
, A.TUMBON_CD
, A.TUMBON_EN
, A.DTR_CD
, A.DTR_NM
, A.RTR_CD
, A.RTR_NM
, CASE WHEN A.CHANNEL IN ('c) COCO') THEN H.ZBH
	   WHEN A.CHANNEL IN ('e) Blue Shop') THEN I.ZBH
	   WHEN A.CHANNEL IN ('f) Postpaid VAN') THEN I.ZBH
	   ELSE E.ZBH END AS ZBH
, CASE WHEN A.CHANNEL IN ('c) COCO') THEN H.CBH
	   WHEN A.CHANNEL IN ('e) Blue Shop') THEN I.CBH
	   WHEN A.CHANNEL IN ('f) Postpaid VAN') THEN I.CBH
	   ELSE E.CBH END AS CBH
, CASE WHEN A.CHANNEL IN ('c) COCO') THEN H.MGR
	   WHEN A.CHANNEL IN ('e) Blue Shop') THEN I.MGR
	   WHEN A.CHANNEL IN ('f) Postpaid VAN') THEN I.MGR	   
	   ELSE E.MGR END AS MGR
, CASE WHEN A.CHANNEL IN ('c) COCO') THEN H.BC
	   WHEN A.CHANNEL IN ('e) Blue Shop') THEN I.BC
	   WHEN A.CHANNEL IN ('f) Postpaid VAN') THEN I.BC
	   ELSE E.BC END AS BC
, A.MAP_RTR_SUB_TYPE
, A.PO_GA
, A.PK_FEE

FROM TEMP_PO_GA_MAP AS A
LEFT OUTER JOIN TEMP_MAST_DRS_SALES_HRCY AS E
ON A.RTR_CD = E.DMS_RTR_CD

LEFT OUTER JOIN TEMP_MAST_DRS_SALES_COCO AS H
ON A.RTR_CD = H.DMS_RTR_CD

LEFT OUTER JOIN TEMP_MAST_DRS_SALES_PRE AS I
ON A.RTR_CD = I.DMS_RTR_CD

GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22

)SEGMENTED BY HASH(RTR_CD)ALL NODES;


DROP TABLE IF EXISTS  ${STGDB}.TEMP_PO_GA_EXPORT;

CREATE TABLE ${STGDB}.TEMP_PO_GA_EXPORT AS SELECT *  FROM TEMP_PO_GA_EXPORT;
"
. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi



header_file="
    'MNTH_ID'
    ,'DAY_ID'
    ,'SWON_TYPE'
    ,'CHANNEL'
    ,'PO_ZONE_EN'
    ,'PROVINCE_CD'
    ,'PROVINCE_EN'
    ,'AMPHUR_CD'
    ,'AMPHUR_EN'
    ,'TUMBON_CD'
    ,'TUMBON_EN'
    ,'DTR_CD'
    ,'DTR_NM'
    ,'RTR_CD'
    ,'RTR_NM'
    ,'ZBH'
    ,'CBH'
    ,'MGR'
    ,'BC'
    ,'MAP_RTR_SUB_TYPE'
    ,'PO_GA'
    ,'PK_FEE'
;"

ExpQry=`echo "
--Header
SELECT ${header_file};

--Data
SELECT
    COALESCE(TRIM(CAST(MNTH_ID AS VARCHAR(6))),'')
	,COALESCE(TRIM(CAST(TO_CHAR(DAY_ID  , 'YYYY-MM-DD') as VARCHAR(10))),'')
	,COALESCE(TRIM(CAST(SWON_TYPE AS VARCHAR(255))),'')
	,COALESCE(TRIM(CAST(CHANNEL AS VARCHAR(255))),'')
	,COALESCE(TRIM(CAST(PO_ZONE_EN AS VARCHAR(255))),'')
	,COALESCE(TRIM(CAST(PROVINCE_CD AS VARCHAR(255))),'')
	,COALESCE(TRIM(CAST(PROVINCE_EN AS VARCHAR(255))),'')
	,COALESCE(TRIM(CAST(AMPHUR_CD AS VARCHAR(255))),'')
	,COALESCE(TRIM(CAST(AMPHUR_EN AS VARCHAR(255))),'')
	,COALESCE(TRIM(CAST(TUMBON_CD AS VARCHAR(255))),'')
	,COALESCE(TRIM(CAST(TUMBON_EN AS VARCHAR(255))),'')
	,COALESCE(TRIM(CAST(DTR_CD AS VARCHAR(255))),'')
	,COALESCE(TRIM(CAST(DTR_NM AS VARCHAR(255))),'')
	,COALESCE(TRIM(CAST(RTR_CD AS VARCHAR(255))),'')
	,COALESCE(TRIM(CAST(RTR_NM AS VARCHAR(255))),'')
	,COALESCE(TRIM(CAST(ZBH AS VARCHAR(255))),'')
	,COALESCE(TRIM(CAST(CBH AS VARCHAR(255))),'')
	,COALESCE(TRIM(CAST(MGR AS VARCHAR(255))),'')
	,COALESCE(TRIM(CAST(BC AS VARCHAR(255))),'')
	,COALESCE(TRIM(CAST(MAP_RTR_SUB_TYPE AS VARCHAR(255))),'')
	,COALESCE(TRIM(CAST(PO_GA AS VARCHAR(255))),'')
	,COALESCE(TRIM(CAST(PK_FEE AS VARCHAR(255))),'')
	FROM ${STGDB}.TEMP_PO_GA_EXPORT ;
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
	 return 9
 fi


if [ ${TOTAL_ROWS} -eq 0 ]
then
    iecho "Remark: There are no data in selection. ::" | tee -a ${LOGFILE}
#	return 4
fi

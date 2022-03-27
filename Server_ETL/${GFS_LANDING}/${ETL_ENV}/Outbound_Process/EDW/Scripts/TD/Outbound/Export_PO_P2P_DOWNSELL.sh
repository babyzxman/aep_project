#!/bin/ksh
##################################################################################################
#
# DESCRIPTION		: Export_PO_P2P_DOWNSELL.sh
# AUTHOR	        : Nattawut K.
# CREATED DATE		: 2021-05-18
# FILE_NAME			: PO_P2P_DOWNSELL.txt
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
FileName="PO_P2P_DOWNSELL.txt"
#FullFileName="${Output_path}/${FileName}"
FullFileName=`echo "${EXPORT_FILE}"`
OutLogPath="${Output_path}/LOG/"
iFullLogName="${OutLogPath}PO_P2P_DOWNSELL.log"

if [ ! -d ${OutLogPath} ]
 then      
 
 iecho "INF: Making directory: ${OutLogPath}"   | tee -a ${LOGFILE}

mkdir ${OutLogPath} 

fi

SCRIPT="
-------------------------------------------------------------------------------
-----------------Pre2Post Subscriber Downsell---------------
-------------------------------------------------------------------------------

-----------Create Demographic Table---------------
CREATE LOCAL TEMPORARY TABLE TEMP_MAST_DMS_PRTNR_INFO ON COMMIT PRESERVE ROWS AS (

SELECT *
FROM DTPVTA.MAST_DMS_PRTNR_INFO

)SEGMENTED BY HASH(PRTNR_ID)ALL NODES;

CREATE LOCAL TEMPORARY TABLE TEMP_CLSTR_MAST ON COMMIT PRESERVE ROWS AS (

SELECT *
FROM DTPVTA.CLSTR_MAST

)SEGMENTED BY HASH(PROVINCE_CD ,AMPHUR_CD ,TUMBON_CD)ALL NODES;

CREATE LOCAL TEMPORARY TABLE TEMP_MAST_DMS_PRTNR_INFO_CHNL ON COMMIT PRESERVE ROWS AS (

SELECT *
FROM DTPVTA.CLSTR_DMS_PRTNR_MAPP_CHANNEL

)SEGMENTED BY HASH(PRTNR_ID)ALL NODES;

-----------------------------------------------------------------------
-------Create PP2PO SUBR CLUSTER----------
-----------------------------------------------------------------------
---DROP TABLE TEMP_PRE_PO_SUBR_GA;
CREATE LOCAL TEMPORARY TABLE TEMP_PRE_PO_SUBR_GA ON COMMIT PRESERVE ROWS AS (

SELECT  DISTINCT A.* 
,CASE	
	WHEN Channel IN ('COCO') THEN 'COCO'
	WHEN Channel IN ('dtac Hall') THEN 'Dtac Hall'
	WHEN Channel IN ('FOFO') THEN 'FOFO'
	WHEN Channel IN ('Call center') THEN 'Call Center' 
	WHEN Channel IN ('Postpaid VAN') THEN 'Postpaid Van'
	WHEN Channel IN ('On The Fly') 	THEN 'On The Fly USSD' 
	WHEN Channel IN ('DTACAPP & WEB') THEN 'DTACAPP & WEB'
    ELSE 'Other' 
END AS Channel2

FROM
        (
          SELECT CAST(TO_CHAR(CAST(A.DAY_ID AS DATE), 'YYYYMM') || '' AS INT) AS SWON_MNTH_ID
          , A.DAY_ID AS SWON_DT
          , 'Postpaid' AS ACCT_TYPE
          , CASE WHEN ACTVN > 0 THEN 'Sale' WHEN PORT_IN > 0 THEN 'Port In' WHEN PP2PO > 0 THEN 'Pre to Post' END AS SWON_TYPE
          , DTR.PRTNR_CD AS DTR_CD
          , DTR.PRTNR_NM AS DTR_NM
          , RTR.PRTNR_CD AS RTR_CD
          , RTR.PRTNR_NM AS RTR_NM
          , CASE WHEN ACCT_CLASS_CD = 'I' THEN 'Individual' WHEN ACCT_CLASS_CD = 'C' THEN 'Corperate' WHEN ACCT_CLASS_CD = 'S' THEN 'SME' END AS ACCT_CLASS_NM
         , CASE WHEN CHNL IN ('Call center',/*'OnlineMedia','OnlineStore',*/ 'SelfService') THEN CHNL
               WHEN CHNL IN ('OnlineMedia','OnlineStore','Online') THEN 'DTACAPP & WEB'/*Digital*/
               WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_TYPE = 'dtac center FOFO'  THEN 'FOFO'
               WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_TYPE = 'dtac hall' AND C.MAP_RTR_SUB_TYPE <> 'Postpaid VAN' THEN 'dtac Hall'
               WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_TYPE = 'dtac center COCO' THEN 'COCO'
               WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_TYPE = 'dtac express' THEN 'dtac Express'
                WHEN MAP_PRTNR_CHNL_TYPE = 'Retail' AND ( UPPER(MAP_RTR_SUB_TYPE) LIKE '%BLUE SHOP%' OR UPPER(MAP_RTR_SUB_TYPE) in ('FIGHTBACK – BLUE SHOP','FIGHTBACK – SIM WHOLESALES','FIGHTBACK & WIN BACK - BLUE SHOP','FIGHTBACK & WIN BACK - SIM WHOLESALES','SIM WHOLESALES','WIN BACK - BLUE SHOP')) THEN 'Blue Shop'
               WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_SUB_TYPE = 'Postpaid VAN' THEN 'Postpaid VAN'
               WHEN C.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND MAP_RTR_TYPE = 'Van' AND MAP_RTR_SUB_TYPE = 'Van' THEN 'Postpaid VAN'               
               WHEN C.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND C.MAP_PRTNR_CHNL_SUB_TYPE = 'Event' THEN 'Key Account'
               WHEN C.MAP_PRTNR_CHNL_TYPE = 'Partner' AND C.MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'Key Account'
               WHEN C.MAP_PRTNR_CHNL_TYPE = 'Partner' AND C.MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'Modern Trade'
               WHEN C.MAP_PRTNR_CHNL_TYPE = 'SME' THEN 'SME'
               WHEN SGMT_CD = 3000 THEN 'SME'
               WHEN SGMT_CD = 1000 AND COALESCE(CORP_M2M,0) = 0  THEN 'Corp'
               WHEN SGMT_CD = 1000 AND COALESCE(CORP_M2M,0) = 1 THEN 'Corp M2M'
               ELSE 'Others' 
               END AS CHANNEL 
          , A.SUBR_ID
          , A.OFFER_ID
          , A.ACCT_CLASS_CD
          , A.SWON_BY
          
          FROM DTPVTA.CLSTR_DAIL_NET_ADD AS A
          LEFT OUTER JOIN TEMP_MAST_DMS_PRTNR_INFO_CHNL AS C
          ON A.RTR_ID = C.PRTNR_ID
          
          LEFT OUTER JOIN TEMP_MAST_DMS_PRTNR_INFO AS DTR
          ON A.DTR_ID = DTR.PRTNR_ID
          
          LEFT OUTER JOIN TEMP_MAST_DMS_PRTNR_INFO AS RTR
          ON A.RTR_ID = RTR.PRTNR_ID
          
          WHERE A.DAY_ID BETWEEN LAST_DAY(add_months(current_date,-3))+1 AND LAST_DAY(add_months(current_date,0))
          AND ACCT_TYPE_CD = 1 /* Postpaid */
          AND PP2PO + ACTVN + PORT_IN > 0
        ) AS A

WHERE SWON_TYPE = 'Pre to Post' 

)SEGMENTED BY HASH(SUBR_ID)ALL NODES;

-----------------------------------------------------------------------
-------Create PP2PO SUBR CLUSTER----------
-----------------------------------------------------------------------
---DROP TABLE TEMP_PO_SUBR_GA;
CREATE LOCAL TEMPORARY TABLE TEMP_PO_SUBR_GA ON COMMIT PRESERVE ROWS AS (

SELECT *
FROM TEMP_PRE_PO_SUBR_GA
LIMIT 1 OVER(PARTITION BY SWON_MNTH_ID, SWON_DT,SUBR_ID ORDER BY RTR_NM DESC )


)SEGMENTED BY HASH(SUBR_ID)ALL NODES;

-------------------------------------------------------------------------------------------------------
---DROP TABLE TEMP_PO_SUBR_GA2;
CREATE LOCAL TEMPORARY TABLE TEMP_PO_SUBR_GA2 ON COMMIT PRESERVE ROWS AS (

SELECT
a.SWON_MNTH_ID
, a.SWON_DT
, C.FIRST_SWTCH_ON_DT
, a.SUBR_ID
, a.ACCT_CLASS_NM
, CASE
    WHEN CAST(SWON_DT AS DATE) - CAST(C.FIRST_SWTCH_ON_DT  AS DATE)  <= 30 THEN '1) >0-1M'
    WHEN CAST(SWON_DT AS DATE) - CAST(C.FIRST_SWTCH_ON_DT  AS DATE)  <= 60    THEN '2) >1-2M'    
    WHEN CAST(SWON_DT AS DATE) - CAST(C.FIRST_SWTCH_ON_DT  AS DATE)  <= 90    THEN '3) >2-3M'
    WHEN CAST(SWON_DT AS DATE) - CAST(C.FIRST_SWTCH_ON_DT  AS DATE)  <= 180   THEN '4) >3-6M'
    WHEN CAST(SWON_DT AS DATE) - CAST(C.FIRST_SWTCH_ON_DT  AS DATE)  <= 1*365 THEN '5) >6-12M'
    WHEN CAST(SWON_DT AS DATE) - CAST(C.FIRST_SWTCH_ON_DT  AS DATE)  <= 3*365 THEN '6) >1Y-3Y'
    WHEN CAST(SWON_DT AS DATE) - CAST(C.FIRST_SWTCH_ON_DT  AS DATE)  <= 5*365 THEN '7) >3Y-5Y'
    ELSE '8) >5Y'
  END AS AOU_BAND
, Channel2 AS Channel
, a.RTR_CD
, a.RTR_NM
, a.swon_by
, B.PKG_CD
, B.PKG_NM
, B.PKG_FEE
, ZEROIFNULL(D.AVG3M_DOM_REVN_AMT) AS AVG3M_DOM_REVN_AMT -------> Can use next year on Feb'2020

FROM TEMP_PO_SUBR_GA AS a
LEFT JOIN DTPVTA.DIM_OFFER AS b
ON a.offer_ID = b.offer_ID

INNER JOIN DTPVTA.DIM_SUBR_PROFL AS c
ON a.subr_ID = c.subr_ID

LEFT JOIN DTPVTA.SNP_MNTH_SUBR_PROFL AS D
ON a.subr_ID = D.SUBR_ID
AND CAST(TO_CHAR(add_MONTHS(SWON_DT,-1),'YYYYMM') AS INT) = D.mnth_ID
AND D.SUBR_PROFL_TYPE = 'EOM' 

)SEGMENTED BY HASH(SUBR_ID, SWON_MNTH_ID)ALL NODES;

----------------------------------------------------------------------------------
------Find Average3M Revenue Before PP2PO ---------
----------------------------------------------------------------------------------
/*---------Will not use this part next year------*/
---DROP TABLE AKE_VOL_PRE_SUBR_AVG3M_REVN;
CREATE LOCAL TEMPORARY TABLE AKE_VOL_PRE_SUBR_AVG3M_REVN ON COMMIT PRESERVE ROWS AS (

SELECT
CAST(TO_CHAR(A.REVN_DT,'YYYYMM') AS INT) AS REVN_MNTH
, A.SUBR_ID
, '0' AS ACCT_TYPE_CD
, SUM(CASE WHEN a.REVN_PROD_LVL1 = 'Domestic' THEN CHRG_AMT ELSE 0 END) AS DOM_CHRG_AMT
, SUM(CHRG_AMT) AS CHRG_AMT

FROM DTPVTA.FCT_DAIL_REVN_DETL AS A
INNER JOIN DTPVTA.DIM_PROD AS B
ON A.CHRG_PROD_ID = B.PROD_ID

INNER JOIN (SELECT SUBR_ID FROM TEMP_PO_SUBR_GA2 GROUP BY 1) AS C
ON A.SUBR_ID = C.SUBR_ID

WHERE A.REVN_DT BETWEEN LAST_DAY(add_months(current_date,-9))+1 
AND LAST_DAY(add_months(current_date,-1))+1
AND A.SUBR_TYPE = 'Prepaid'
AND  B.PROD_SUB_CAT LIKE('%VOICE%')
		
AND (( A.CHRG_AMT_TYPE IN ('Default Rate Usage','Excess Rate Usage','Subscription Fee (Main)') AND A.REVN_PROD_LVL2 IN ('Voice','Data'))
		OR ( A.CHRG_AMT_TYPE IN ('Subscription Fee (Additional)')
		AND ( B.PROD_CAT IN ('VOICE','DATA') OR ( B.PROD_CAT = 'COMBO' AND (B.PROD_SUB_CAT LIKE ('%VOICE%') OR B.PROD_SUB_CAT LIKE ('%DATA%')))) ))

GROUP BY 1,2

)SEGMENTED BY HASH(REVN_MNTH, SUBR_ID)ALL NODES;

-------------------------------------------------------------------------------------------------------
--DROP TABLE AKE_VOL_PRE_SUBR_AVG3M_REVN2;
CREATE LOCAL TEMPORARY TABLE AKE_VOL_PRE_SUBR_AVG3M_REVN2 ON COMMIT PRESERVE ROWS AS (

SELECT
a.*
, CASE WHEN ZEROIFNULL(b.CHRG_AMT) > 0 THEN b.REVN_MNTH ELSE CAST(TO_CHAR(ADD_MONTHS(TO_DATE(CAST(a.SWON_MNTH_ID AS VARCHAR(10)) ||'01', 'YYYYMMDD'),-1),'YYYYMM') AS INT) END AS MNS1_MNTH_ID_SNP
, ZEROIFNULL(b.CHRG_AMT) AS MNS1_DOM_REVN_AMT_SNP
, CASE WHEN ZEROIFNULL(b.CHRG_AMT) > 0 THEN 1 ELSE 0 END AS MNS1_USAGE_REVN_CNT 
, CASE WHEN ZEROIFNULL(b.CHRG_AMT) > 0 THEN C.REVN_MNTH ELSE CAST(TO_CHAR(ADD_MONTHS(TO_DATE(CAST(a.SWON_MNTH_ID AS VARCHAR(10)) ||'01', 'YYYYMMDD'),-2),'YYYYMM') AS INT) END AS MNS2_MNTH_ID_SNP
, ZEROIFNULL(C.CHRG_AMT) AS MNS2_DOM_REVN_AMT_SNP
, CASE WHEN ZEROIFNULL(C.CHRG_AMT) > 0 THEN 1 ELSE 0 END AS MNS2_USAGE_REVN_CNT 
, CASE WHEN ZEROIFNULL(D.CHRG_AMT) > 0 THEN D.REVN_MNTH ELSE CAST(TO_CHAR(ADD_MONTHS(TO_DATE(CAST(a.SWON_MNTH_ID AS VARCHAR(10)) ||'01', 'YYYYMMDD'),-3),'YYYYMM') AS INT) END AS MNS3_MNTH_ID_SNP
, ZEROIFNULL(D.CHRG_AMT) AS MNS3_DOM_REVN_AMT_SNP
, CASE WHEN ZEROIFNULL(D.CHRG_AMT) > 0 THEN 1 ELSE 0 END AS MNS3_USAGE_REVN_CNT

FROM (SELECT * FROM TEMP_PO_SUBR_GA2) AS a
LEFT JOIN AKE_VOL_PRE_SUBR_AVG3M_REVN AS b
ON a.subr_ID = b.subr_ID
AND B.REVN_MNTH = CAST(TO_CHAR(ADD_MONTHS(TO_DATE(CAST(a.SWON_MNTH_ID AS VARCHAR(10)) ||'01', 'YYYYMMDD'),-1),'YYYYMM') AS INT)

LEFT JOIN AKE_VOL_PRE_SUBR_AVG3M_REVN AS c
ON a.subr_ID = c.subr_ID
AND c.REVN_MNTH = CAST(TO_CHAR(ADD_MONTHS(TO_DATE(CAST(a.SWON_MNTH_ID AS VARCHAR(10)) ||'01', 'YYYYMMDD'),-2),'YYYYMM') AS INT)

LEFT JOIN AKE_VOL_PRE_SUBR_AVG3M_REVN AS d
ON a.subr_ID = d.subr_ID
AND d.REVN_MNTH = CAST(TO_CHAR(ADD_MONTHS(TO_DATE(CAST(a.SWON_MNTH_ID AS VARCHAR(10)) ||'01', 'YYYYMMDD'),-3),'YYYYMM') AS INT)

)SEGMENTED BY HASH(SWON_MNTH_ID, SWON_DT, SUBR_ID)ALL NODES;

---------------------------------------------------------------------------------------
-----------------------Device bundle Block Check--------------------
---------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TGT_SUBR ON COMMIT PRESERVE ROWS AS (

SELECT
SUBR_ID	
, CURR_SBSCRPN_ID AS ROOT_SBSCRPN_ID
, CURR_SBSCRPN_ID AS CURR_SBSCRPN_ID
, ACCT_ID
, MSISDN
, SBSCRPN_START_DT AS ROOT_SWON_DT

FROM DTPVTA.SBSCRPN_LOGIC

WHERE SWON_RSN LIKE '%Prepaid to Postpaid%'
AND SBSCRPN_START_DT BETWEEN LAST_DAY(add_months(current_date,-3))+1 AND LAST_DAY(add_months(current_date,0))

)SEGMENTED BY HASH(SUBR_ID)ALL NODES;

-------------------------------------------------------------------------------------
/*-----------------Check Device Block----------------------------*/
-------------------------------------------------------------------------------------
--DROP TABLE PP2PO_VOL_BLCK; 
CREATE LOCAL TEMPORARY TABLE PP2PO_VOL_BLCK ON COMMIT PRESERVE ROWS AS (
 
SELECT 
  A.ROOT_SBSCRPN_ID
, A.SUBR_ID
, A.MSISDN
, A.ROOT_SWON_DT
, SPLM.PKG_START_DT
, SPLM.PKG_END_DT
, SPLM.PKG_CD
, SPLM.PKG_NM
, SPLM.EXPR_FLAG
, SPLM.CREATE_DT
, SPLM.CREATE_BY
  
FROM TGT_SUBR AS A
INNER JOIN DTPVTA.DIM_PKG_SPLMNTRY AS SPLM
ON SPLM.SBSCRPN_ID = A.CURR_SBSCRPN_ID 

WHERE SPLM.ACCT_TYPE_NM = 'Postpaid'
AND SPLM.PKG_CD IN
(
'31003514',
'31003398',
'31003461',
'31003396',
'31003202',
'31003221',
'31003462',
'31003349',
'31003201',
'31003392',
'31003371',
'31003515',
'31003159',
'31003455',
'31003158',
'31003138',
'31003142',
'31003141',
'31003261',
'31003139',
'31003188',
'31003260',
'31003001',
'31003359',
'31003088',
'31003215',
'31003329',
'31003581',
'31003331',
'31003222',
'31003214',
'31003582',
'31003090',
'31003710',
'31003711',
'31003724',
'31003725',
'31003726',
'31003727',
'31003776',
'31003777',
'31003778',
'31003779',
'31003786',
'31003787',
'31003788',
'31003789'
)

AND SPLM.PKG_END_DT > SPLM.PKG_START_DT
AND CAST(SPLM.PKG_START_DT AS DATE) BETWEEN CAST(A.ROOT_SWON_DT AS DATE) AND (CAST(A.ROOT_SWON_DT AS DATE)+60)

LIMIT 1 OVER (PARTITION BY SPLM.SBSCRPN_ID ORDER BY SPLM.PKG_START_DT DESC)
                 
)SEGMENTED BY HASH(SUBR_ID)ALL NODES;

-------------------------------------------------------------------------------------
/*-----------------Create Device Table---------------------------*/
-------------------------------------------------------------------------------------
---DROP TABLE PP2PO_DVC_FINAL;
CREATE LOCAL TEMPORARY TABLE PP2PO_DVC_FINAL ON COMMIT PRESERVE ROWS AS (

SELECT
A.*
, CASE
 	--when SUPPLE.subr_id is not null and DVC_PCN.subr_id is not null then '01) Device Bundle'
 	WHEN SUPPLE.subr_id IS NOT NULL /*and DVC_BUNDLE.subr_id is not null*/ THEN '01) Device Bundle'
 	ELSE '02) Non-Device Bundle'
 END AS Device_Bundle_Flag

FROM
(SELECT
	SUBR_ID,
	CAST(ROOT_SWON_DT AS DATE) AS SBSCRPN_START_DT	
	FROM TGT_SUBR
	GROUP BY 1,2) AS A
	
LEFT JOIN
	(SELECT
	SUBR_ID,
	CAST(ROOT_SWON_DT AS DATE) AS SBSCRPN_START_DT	
	FROM PP2PO_VOL_BLCK
	GROUP BY 1,2) AS SUPPLE 
	
ON A.SUBR_ID = SUPPLE.SUBR_ID 
AND CAST(A.SBSCRPN_START_DT AS DATE) = SUPPLE.SBSCRPN_START_DT

)SEGMENTED BY HASH(SUBR_ID)ALL NODES;

-------------------------------------------------------------------------------------------------------
---DROP TABLE AKE_VOL_PRE_SUBR_AVG3M_REVN3_1;
CREATE LOCAL TEMPORARY TABLE AKE_VOL_PRE_SUBR_AVG3M_REVN3_1 ON COMMIT PRESERVE ROWS AS (

SELECT 
a.SWON_MNTH_ID
, a.SWON_DT
, a.SUBR_ID
, CASE WHEN MNS1_DOM_REVN_AMT_SNP >= 10 THEN 1 ELSE 0 END MNS1_TS_10
, CASE WHEN MNS1_DOM_REVN_AMT_SNP >= 10 THEN MNS1_DOM_REVN_AMT_SNP ELSE 0 END MNS1_TS_10_ARPU
, CASE WHEN MNS2_DOM_REVN_AMT_SNP >= 10 THEN 1 ELSE 0 END MNS2_TS_10
, CASE WHEN MNS2_DOM_REVN_AMT_SNP >= 10 THEN MNS2_DOM_REVN_AMT_SNP ELSE 0 END MNS2_TS_10_ARPU
, CASE WHEN MNS3_DOM_REVN_AMT_SNP >= 10 THEN 1 ELSE 0 END MNS3_TS_10
, CASE WHEN MNS3_DOM_REVN_AMT_SNP >= 10 THEN MNS3_DOM_REVN_AMT_SNP ELSE 0 END MNS3_TS_10_ARPU

FROM AKE_VOL_PRE_SUBR_AVG3M_REVN2 AS a

)SEGMENTED BY HASH(SWON_MNTH_ID, SWON_DT, SUBR_ID)ALL NODES;

---DROP TABLE AKE_VOL_PRE_SUBR_AVG3M_REVN3_2;
CREATE LOCAL TEMPORARY TABLE AKE_VOL_PRE_SUBR_AVG3M_REVN3_2 ON COMMIT PRESERVE ROWS AS (

SELECT 
a.SWON_MNTH_ID
, a.SWON_DT
, a.SUBR_ID
, a.MNS1_TS_10
, a.MNS1_TS_10_ARPU
, a.MNS2_TS_10
, a.MNS2_TS_10_ARPU
, a.MNS3_TS_10
, a.MNS3_TS_10_ARPU
, MNS1_TS_10_ARPU + MNS2_TS_10_ARPU + MNS3_TS_10_ARPU AS ARPU_MNTH_TS_10
, MNS1_TS_10 + MNS2_TS_10 + MNS3_TS_10 AS NO_ARPU_MNTH_TS_10

FROM AKE_VOL_PRE_SUBR_AVG3M_REVN3_1 AS a

)SEGMENTED BY HASH(SWON_MNTH_ID, SWON_DT, SUBR_ID)ALL NODES;

---DROP TABLE AKE_VOL_PRE_SUBR_AVG3M_REVN3;
CREATE LOCAL TEMPORARY TABLE AKE_VOL_PRE_SUBR_AVG3M_REVN3 ON COMMIT PRESERVE ROWS AS (

SELECT 
a.SWON_MNTH_ID
, a.SWON_DT
, a.SUBR_ID
, a.MNS1_TS_10
, a.MNS1_TS_10_ARPU
, a.MNS2_TS_10
, a.MNS2_TS_10_ARPU
, a.MNS3_TS_10
, a.MNS3_TS_10_ARPU
, a.ARPU_MNTH_TS_10
, a.NO_ARPU_MNTH_TS_10
, CASE WHEN NO_ARPU_MNTH_TS_10 = 0 THEN 0 ELSE ARPU_MNTH_TS_10/NO_ARPU_MNTH_TS_10 END AS AVG3M_TS10

FROM AKE_VOL_PRE_SUBR_AVG3M_REVN3_2 AS a

)SEGMENTED BY HASH(SWON_MNTH_ID, SWON_DT, SUBR_ID)ALL NODES;

-------------------------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_CLSTR_MAST_PP ON COMMIT PRESERVE ROWS AS (

SELECT
ZONE_EN
, CLSTR_CD
, PROVINCE_CD
, AMPHUR_CD
, TUMBON_CD
, CLSTR_NM
, PROVINCE_EN
, AMPHUR_EN

FROM DTPVTA.ODS_DEF_CLSTR_MAST_POPP

WHERE REC_END_DT = DATE'9999-12-31'
AND ACCT_TYPE_CD = 1

)SEGMENTED BY HASH(PROVINCE_CD, AMPHUR_CD, TUMBON_CD)ALL NODES;

-------------------------------------------------------------------------------------------------------
---DROP TABLE SHOP_ADDRESS;
CREATE LOCAL TEMPORARY TABLE SHOP_ADDRESS ON COMMIT PRESERVE ROWS AS (

SELECT
A.PRTNR_ID
, RTR_CD
, RTR_NM
, PROVINCE_EN
, ZONE_EN

FROM DTPVTA.MAST_DMS_PRTNR_ADDR  AS A

INNER JOIN DTPVTA.MAST_DMS_PRTNR_HRCY AS C
ON A.PRTNR_ID = C.PRTNR_ID

LEFT JOIN VOL_CLSTR_MAST_PP AS b
ON A.PROVINCE_CD = b.PROVINCE_CD
AND SUBSTR(CAST(A.AMPHUR_CD AS VARCHAR(100)),3,4) = b.AMPHUR_CD
AND SUBSTR(CAST(A.TAMBON_CD AS VARCHAR(100)),5,6) = b.TUMBON_CD

WHERE ADDR_TYPE = 'Shop Address'

GROUP BY A.PRTNR_ID, RTR_CD, RTR_NM, PROVINCE_EN, ZONE_EN

)SEGMENTED BY HASH(PRTNR_ID)ALL NODES;

------------------------------------------------------------------------------
-----------------------Console Table--------------------------------
------------------------------------------------------------------------------
---DROP TABLE PP2PO_DAIL;
CREATE LOCAL TEMPORARY TABLE PP2PO_DAIL ON COMMIT PRESERVE ROWS AS (

SELECT
SWON_MNTH_ID AS Pre2Post_MONTH                
, SWON_DT AS Pre2Post_DATE                    
, FIRST_SWTCH_ON_DT AS FIRST_SWITCH_ON_DATE           
, a.SUBR_ID                       
, ACCT_CLASS_NM AS ACCOUNT_CLASS_NAME                
, AOU_BAND
, COALESCE(Device_Bundle_Flag,'02) Non-Device Bundle') AS Device_Bundle_Flag
, Channel                       
, a.RTR_CD                        
, a.RTR_NM
, ZONE_EN
, PROVINCE_EN
, SWON_BY
, PKG_CD as PACKAGE_CODE                        
, PKG_NM as PACKAGE_NAME
, CASE 
	WHEN PKG_FEE > NEW_AVG3M_DOM_REVN_AMT THEN '01) Upsell'
	WHEN PKG_FEE = NEW_AVG3M_DOM_REVN_AMT THEN '02) Maintain'
	WHEN PKG_FEE < NEW_AVG3M_DOM_REVN_AMT THEN '03) Downsell'	
	END AS New_FEE_vs_PP_AVG3M_ARPU_GROUP
, PKG_FEE AS PACKAGE_FEE                       
, NEW_AVG3M_DOM_REVN_AMT AS AVERAGE_3M_ARPU 
, PKG_FEE - NEW_AVG3M_DOM_REVN_AMT AS ARPU2FEE
     
FROM
     (
     SELECT
     a.*
     , ZEROIFNULL(AVG3M_TS10) AS NEW_AVG3M_DOM_REVN_AMT
     
     FROM TEMP_PO_SUBR_GA2 AS a
     LEFT JOIN AKE_VOL_PRE_SUBR_AVG3M_REVN3 AS b
     ON a.subr_ID = b.subr_ID 
     AND a.SWON_MNTH_ID = b.SWON_MNTH_ID 
     ) AS a

LEFT JOIN (SELECT SUBR_ID, CAST(SBSCRPN_START_DT AS Date) AS SBSCRPN_START_DT, Device_Bundle_Flag FROM PP2PO_DVC_FINAL GROUP BY 1,2,3) DEVICE
ON a.SUBR_ID = DEVICE.SUBR_ID and a.SWON_DT = Device.SBSCRPN_START_DT

LEFT JOIN SHOP_ADDRESS SHOP
ON a.RTR_CD = SHOP.RTR_CD

)SEGMENTED BY HASH(Pre2Post_MONTH, Pre2Post_DATE, SUBR_ID)ALL NODES;

-------------------------------------------------------------------------------------
/*-----------------P2P Sum--------------------*/
-------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_P2P ON COMMIT PRESERVE ROWS AS (

SELECT
Pre2Post_MONTH
, Device_Bundle_Flag
, PACKAGE_CODE
, PACKAGE_NAME AS PP2PO_PKG_NAME
, CHANNEL 
, RTR_CD
, RTR_NM
, ZONE_EN
, PROVINCE_EN
, SWON_BY
, COUNT(SUBR_ID) AS NO_OF_SUBS
, SUM(CASE WHEN New_FEE_vs_PP_AVG3M_ARPU_GROUP = '01) Upsell' THEN 1 ELSE 0 END) AS Upsell_SUBS
, SUM(CASE WHEN New_FEE_vs_PP_AVG3M_ARPU_GROUP = '02) Maintain' THEN 1 ELSE 0 END) AS Maintain_SUBS
, SUM(CASE WHEN New_FEE_vs_PP_AVG3M_ARPU_GROUP = '03) Downsell' THEN 1 ELSE 0 END) AS Downsell_SUBS
, SUM(PACKAGE_FEE) AS PACKAGE_FEE
, SUM(AVERAGE_3M_ARPU) AS AVERAGE_3M_ARPU
, SUM(CASE WHEN New_FEE_vs_PP_AVG3M_ARPU_GROUP = '01) Upsell' THEN PACKAGE_FEE ELSE 0 END) AS Upsell_PP2PO_FEE
, SUM(CASE WHEN New_FEE_vs_PP_AVG3M_ARPU_GROUP = '02) Maintain' THEN PACKAGE_FEE ELSE 0 END) AS Maintain_PP2PO_FEE
, SUM(CASE WHEN New_FEE_vs_PP_AVG3M_ARPU_GROUP = '03) Downsell' THEN PACKAGE_FEE ELSE 0 END) AS Downsell_PP2PO_FEE
, SUM(CASE WHEN New_FEE_vs_PP_AVG3M_ARPU_GROUP = '01) Upsell' THEN AVERAGE_3M_ARPU ELSE 0 END) AS Upsell_AVG3M_REVN
, SUM(CASE WHEN New_FEE_vs_PP_AVG3M_ARPU_GROUP = '02) Maintain' THEN AVERAGE_3M_ARPU ELSE 0 END) AS Maintain_AVG3M_REVN
, SUM(CASE WHEN New_FEE_vs_PP_AVG3M_ARPU_GROUP = '03) Downsell' THEN AVERAGE_3M_ARPU ELSE 0 END) AS Downsell_AVG3M_REVN

FROM PP2PO_DAIL

WHERE CHANNEL IN ('COCO','FOFO','Dtac Hall')

GROUP BY
Pre2Post_MONTH
, Device_Bundle_Flag
, PACKAGE_CODE
, PACKAGE_NAME
, CHANNEL 
, RTR_CD
, RTR_NM
, ZONE_EN
, PROVINCE_EN
, SWON_BY

)SEGMENTED BY HASH(Pre2Post_MONTH)ALL NODES;

-------------------------------------------------------------------------------------
/*-----------------Result for use in Report--------------------*/
-------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE TEMP_P2P_EXPORT ON COMMIT PRESERVE ROWS AS (

SELECT
A.Pre2Post_MONTH
, A.DEVICE_BUNDLE_FLAG
, A.Channel
, A.RTR_CD
, A.RTR_NM
, A.ZONE_EN
, A.PROVINCE_EN
, A.SWON_BY
, A.PACKAGE_CODE
, A.PP2PO_PKG_NAME
, A.NO_OF_SUBS
, A.AVERAGE_3M_ARPU AS PP_AVG_3M_REVN
, A.PACKAGE_FEE AS P2P_PKG_FEE
, (A.AVERAGE_3M_ARPU)/NO_OF_SUBS AS PP_AVG_3M_ARPU
, (A.PACKAGE_FEE)/NO_OF_SUBS AS P2P_PKG_FEE_Per_Subs
, (A.PACKAGE_FEE - A.AVERAGE_3M_ARPU)/NO_OF_SUBS AS NET_P2P_ARPU2FEE
, A.Downsell_SUBS
, A.Downsell_AVG3M_REVN AS Downsell_PP_AVG3M_REVN
, A.Downsell_PP2PO_FEE AS Downsell_P2P_FEE
, CASE WHEN A.Downsell_SUBS = 0 THEN 0 ELSE (A.Downsell_AVG3M_REVN)/Downsell_SUBS END AS Downsell_PP_AVG_3M_ARPU
, CASE WHEN A.Downsell_SUBS = 0 THEN 0 ELSE (A.Downsell_PP2PO_FEE)/Downsell_SUBS END AS Downsell_P2P_PKG_FEE_Per_Subs
, CASE WHEN A.Downsell_SUBS = 0 THEN 0 ELSE (A.Downsell_PP2PO_FEE - A.Downsell_AVG3M_REVN)/Downsell_SUBS END AS NET_Downsell_P2P_ARPU2FEE

FROM TEMP_P2P AS A

GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22

)SEGMENTED BY HASH(Pre2Post_MONTH, RTR_CD)ALL NODES;


DROP TABLE IF EXISTS  ${STGDB}.TEMP_P2P_EXPORT;

CREATE TABLE ${STGDB}.TEMP_P2P_EXPORT AS SELECT *  FROM TEMP_P2P_EXPORT;
"
. ${MasterBteq} -db "${DB}" -md "command" -cm "${SCRIPT}" -ef "${LOG_FILE_EXPORT}" -lf "${LOG_FILE_EXPORT}"

if [ $? -ne 0 ]
then
    iecho "ERR: See Log File (${LOG_FILE_EXPORT})" | tee -a ${LOGFILE}
    return 9
fi


ExpQry=`echo "


--Header
SELECT 'Pre2Post_MONTH'
,'DEVICE_BUNDLE_FLAG'
,'Channel'
,'RTR_CD'
,'RTR_NM'
,'ZONE_EN'
,'PROVINCE_EN'
,'SWON_BY'
,'PACKAGE_CODE'
,'PP2PO_PKG_NAME'
,'NO_OF_SUBS'
,'PP_AVG_3M_REVN'
,'P2P_PKG_FEE'
,'PP_AVG_3M_ARPU'
,'P2P_PKG_FEE_Per_Subs'
,'NET_P2P_ARPU2FEE'
,'Downsell_SUBS'
,'Downsell_PP_AVG3M_REVN'
,'Downsell_P2P_FEE'
,'Downsell_PP_AVG_3M_ARPU'
,'Downsell_P2P_PKG_FEE_Per_Subs'
,'NET_Downsell_P2P_ARPU2FEE'
;

--Data
--- EXPORT ---
SELECT 
Pre2Post_MONTH
,DEVICE_BUNDLE_FLAG
,Channel
,RTR_CD
,RTR_NM
,ZONE_EN
,PROVINCE_EN
,SWON_BY
,PACKAGE_CODE
,PP2PO_PKG_NAME
,NO_OF_SUBS
,PP_AVG_3M_REVN
,P2P_PKG_FEE
,PP_AVG_3M_ARPU
,P2P_PKG_FEE_Per_Subs
,NET_P2P_ARPU2FEE
,Downsell_SUBS
,Downsell_PP_AVG3M_REVN
,Downsell_P2P_FEE
,Downsell_PP_AVG_3M_ARPU
,Downsell_P2P_PKG_FEE_Per_Subs
,NET_Downsell_P2P_ARPU2FEE
FROM ${STGDB}.TEMP_P2P_EXPORT 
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

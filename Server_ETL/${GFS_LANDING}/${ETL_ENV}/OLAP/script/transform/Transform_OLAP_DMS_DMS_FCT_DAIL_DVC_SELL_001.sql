/*#######################################################################
#  Script          :  Transform_OLAP_DMS_DMS_FCT_DAIL_DVC_SELL_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DMS_FCT_DAIL_DVC_SELL.sql
#  Team            :  BI
#  Developer       :  krailas S.
#  SA              :  Jenjira Leacha
#  Description     :  Subscription Profile Daily
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.DMS_FCT_DAIL_DVC_SELL
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0		Krailas S.	           16-12-2020	   Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

CREATE LOCAL TEMPORARY TABLE  VOL_PROMO_SBSCRPN_ID ON COMMIT PRESERVE ROWS AS (
SELECT DOCUMENT_NUMBER 
 ,IMEI_NUMBER 
 ,SBSCRPN_ID 
 ,PROMOTION_TYPE 
 
FROM DTPVTO.DWO_DCVRY_SELL_OUT 
WHERE FILE_DATE BETWEEN DATE'${DATE_DATE}'-3 AND DATE'${DATE_DATE}'
AND IMEI_NUMBER IS NOT NULL
LIMIT 1 OVER (PARTITION BY DOCUMENT_NUMBER,IMEI_NUMBER ORDER BY (CASE WHEN PROMOTION_TYPE = 'Package Promotion' 
 THEN 0 ELSE SBSCRPN_ID END) ASC) );

/*#######################################################################*/

CREATE LOCAL TEMPORARY TABLE  VOL_FCT_DAIL_DVC_SELL_DISC_01 ON COMMIT PRESERVE ROWS AS (
SELECT SELL_OUT.document_dttm ::DATE                    AS SELL_OUT_DT
            ,SELL_OUT.partner_code         AS PRTNR_ID
            ,SELL_OUT.transaction_type     AS TRNS_TYPE
            ,SELL_OUT.product_code                   AS PROD_SKU_ID
            ,SELL_OUT.imei_number AS IMEI_NUMB
            ,substr((${DB_BASE}.secureaccess('AlphaNumeric',SELL_OUT.imei_number)),1,8) AS IMEI_RNG
            ,SELL_OUT.package_code                  AS PKG_ID
            ,VOL_PRO_ID.SBSCRPN_ID AS PROMO_SBSCRPN_ID
            ,SELL_OUT.unit_amount          AS UNIT_PRICE
            ,CASE WHEN SELL_OUT.transaction_type = 'SR'
                  THEN -1
                  ELSE 1
                  END AS NO_OF_UNIT
            ,DISC.DISC_AMT  AS DISC_AMT
            ,SELL_OUT.sale_amount AS SELL_AMT
            ,'DISCOVERY' AS SOURCE_FLAG
            ,SELL_OUT.document_number AS TXN_ID
            ,DISC.TXN_LN_CNT AS TXN_LN_CNT
            

FROM DTPVTO.DWO_DCVRY_SELL_OUT SELL_OUT

INNER JOIN VOL_PROMO_SBSCRPN_ID VOL_PRO_ID
ON VOL_PRO_ID.DOCUMENT_NUMBER = SELL_OUT.DOCUMENT_NUMBER

LEFT JOIN (SELECT DOCUMENT_NUMBER,SUM(DISCOUNT_AMOUNT_LINE) AS DISC_AMT ,COUNT(DISTINCT IMEI_NUMBER) AS TXN_LN_CNT
	FROM DTPVTO.DWO_DCVRY_SELL_OUT  SELL_OUT_AMT
	WHERE FILE_DATE BETWEEN DATE'${DATE_DATE}'-3 AND DATE'${DATE_DATE}' 
	AND IMEI_NUMBER IS NOT NULL GROUP BY 1 ) DISC
	ON DISC.DOCUMENT_NUMBER = SELL_OUT.DOCUMENT_NUMBER

WHERE SELL_OUT.FILE_DATE BETWEEN DATE'${DATE_DATE}'-3 AND DATE'${DATE_DATE}' 
AND SELL_OUT.IMEI_NUMBER IS NOT NULL
LIMIT 1 OVER (PARTITION BY SELL_OUT.DOCUMENT_NUMBER,SELL_OUT.IMEI_NUMBER ORDER BY SELL_OUT.CREATED_DTTM DESC) );


/*#######################################################################*/

CREATE LOCAL TEMPORARY TABLE VOL_SBSCRPN_IMEI_HIST_DISC ON COMMIT PRESERVE ROWS AS (
    SELECT   VOL.IMEI_NUMB
            ,IMEI_HIST.SBSCRPN_ID
			,IMEI_HIST.RCRD_STRT_DT
FROM VOL_FCT_DAIL_DVC_SELL_DISC_01 VOL
    INNER JOIN DTPVTB.DWR_SBSCRPN_DEVICE_HIST IMEI_HIST
	ON VOL.IMEI_NUMB  = IMEI_HIST.IMEI_NUM
    AND IMEI_HIST.RCRD_STRT_DT >= VOL.SELL_OUT_DT
    LIMIT 1 OVER (PARTITION BY VOL.IMEI_NUMB ORDER BY IMEI_HIST.RCRD_STRT_DT ASC ));

   
/*#######################################################################*/

CREATE LOCAL TEMPORARY TABLE  VOL_FCT_DAIL_DVC_SELL_02 ON COMMIT PRESERVE ROWS AS (
    SELECT DVC_SELL_01.*
          ,COALESCE(DVC_SELL_01.PROMO_SBSCRPN_ID, SBSCRPN_IMEI_HIST.SBSCRPN_ID) AS SBSCRPN_ID
          
    FROM VOL_FCT_DAIL_DVC_SELL_DISC_01 DVC_SELL_01
    
    LEFT JOIN VOL_SBSCRPN_IMEI_HIST_DISC SBSCRPN_IMEI_HIST
        ON DVC_SELL_01.IMEI_NUMB = SBSCRPN_IMEI_HIST.IMEI_NUMB
        AND DVC_SELL_01.SELL_OUT_DT <= SBSCRPN_IMEI_HIST.RCRD_STRT_DT );
		
/*#######################################################################*/

CREATE LOCAL TEMPORARY TABLE  VOL_FCT_DAIL_DVC_SELL_DISC ON COMMIT PRESERVE ROWS AS (
    SELECT DVC_SELL_02.*
        ,SBSCRPN_LOGIC.ACCT_ID AS CUST_NUMB
        ,SBSCRPN_LOGIC.MSISDN  AS SUBR_NUMB
        ,SBSCRPN_LOGIC.SUBR_ID AS SUBR_ID
        ,CASE WHEN SWON_RSN.SWON_ANLS_NM = 'Port in switch on' THEN 'Y' ELSE 'N' END AS MNP_FLAG
        ,CASE WHEN SWON_RSN.SWON_RSN_TYPE_NM = 'Prepaid to Postpaid' THEN 'Y' ELSE 'N' END AS PRE2POST_FLAG
    FROM VOL_FCT_DAIL_DVC_SELL_02 DVC_SELL_02
    LEFT JOIN DTPVTA.SBSCRPN_LOGIC SBSCRPN_LOGIC
        ON DVC_SELL_02.SBSCRPN_ID = SBSCRPN_LOGIC.CURR_SBSCRPN_ID
    LEFT JOIN DTPVTC.SUB_D_KEY_MAP_DAILY SUB
        ON DVC_SELL_02.SBSCRPN_ID = SUB.SBSCRPN_ID
		AND SUB.DAY_ID = DATE'${DATE_DATE}' 
	LEFT JOIN DTPVTC.SUB_D_SWITCH_ON_RSN SWON_RSN
		ON SUB.SWTCH_ON_RSN_CD = SWON_RSN.SWON_RSN_CD );
		
/*#######################################################################*/

DELETE FROM ${DB_AGG}.FCT_DAIL_DVC_SELL
WHERE SELL_OUT_DT BETWEEN DATE'${DATE_DATE}'-3 AND DATE'${DATE_DATE}';


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
SELL_OUT_DT
,PRTNR_ID
,TRNS_TYPE
,PROD_SKU_ID
,IMEI_NUMB
,IMEI_RNG
,PKG_ID
,CUST_NUMB
,SUBR_NUMB
,SBSCRPN_ID
,SUBR_ID
,MNP_FLAG
,PRE2POST_FLAG
,UNIT_PRICE
,NO_OF_UNIT
,DISC_AMT
,SELL_AMT
,SOURCE_FLAG
,TXN_ID
,TXN_LN_CNT
,REC_START_DT
,REC_END_DT
,REC_DELETED_FLAG
,CTL_ID
,INS_PROC_NAME
,INS_TXF_BATCHID
,UPD_PROC_NAME
,UPD_TXF_BATCHID
,BUSINESS_DATE
)
SELECT SELL_OUT_DT
    ,PRTNR_ID
    ,CASE WHEN TRNS_TYPE = 'SL' THEN 'Sell' 
    	WHEN TRNS_TYPE = 'SR' THEN 'Return' END AS TRNS_TYPE
    ,PROD_SKU_ID
    ,IMEI_NUMB
    ,IMEI_RNG
    ,PKG_ID
    ,CUST_NUMB
    ,SUBR_NUMB
    ,SBSCRPN_ID
    ,SUBR_ID
    ,MNP_FLAG
    ,PRE2POST_FLAG
    ,UNIT_PRICE
    ,NO_OF_UNIT
    ,DISC_AMT
    ,SELL_AMT
    ,SOURCE_FLAG
    ,TXN_ID
    ,TXN_LN_CNT
	,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
	,'9999-12-31 23:59:59'::TIMESTAMP(0) AS REC_END_DT
	,'0' AS REC_DELETED_FLAG
	,'0' AS CTL_ID
	,null AS INS_PROC_NAME
	,null AS INS_TXF_BATCHID
	,null AS UPD_PROC_NAME
	,null AS UPD_TXF_BATCHID
	,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	
FROM VOL_FCT_DAIL_DVC_SELL_DISC  
WHERE SELL_OUT_DT BETWEEN DATE'${DATE_DATE}'-3 AND DATE'${DATE_DATE}';


/* -------------------------------------------------------------
 --Clear memory
----------------------------------------------------------------*/
SELECT RELEASE_JVM_MEMORY();  
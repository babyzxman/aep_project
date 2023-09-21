/*#######################################################################
#  Script          :  Transform_OLAP_DASH_DASH_POSTPAID_GA_SURVIVAL_001.sql
#  Project         :  DTAC - DASHBOARD
#  Process name    :  DASH_POSTPAID_GA_SURVIVAL
#  Team            :  BI
#  Developer       :  Kanokwan R.
#  SA              :  
#  Description     :  Dashboard
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  DTPVTA_DASH.TEMP_PO_SUBR_GA
                   :  DTPVTA_DASH.CVM_PO_GA_PACK_FEE
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_STAGE_CI} =  DTPVTT_CI
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  DTPVTC
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#      ${DB_DASH}     =  DTPVTA_DASH
#  ---------------------------------------------------------------------
#  Change History:
#  Version	Changed By		Date		Descriptions
#  ---------------------------------------------------------------------
#  1.0		Kanokwan R.	 2021-08-25	  Initial Version
#  1.1          Kanokwan R.      2021-11-19       Add condition Column CHANNEL (Postpaid VAN)
#  1.2     Chantanat R. 2023-09-21 Cancel Checking Data
#  ---------------------------------------------------------------------
########################################################################*/

--============================================================================
--------CHECK  Pre_validate 
--============================================================================

------------------------------------------------------------------------------
--TEMP DATE
------------------------------------------------------------------------------
CREATE LOCAL TEMP TABLE VOL_TEMP_DATE  ON COMMIT PRESERVE ROWS AS 
( SELECT CAST((('${DATE_DATE}'::DATE)) AS DATE)  AS RUN_DATE )
;

--============================================================================
--------DTPVTA.CLSTR_DAIL_NET_ADD
--============================================================================
------------------------------------------------------------------------------
--CHECK DATA DATE
------------------------------------------------------------------------------
/*
SELECT CASE WHEN ZEROIFNULL(SUM(1)) <= 0 THEN THROW_ERROR('2301: CLSTR_DAIL_NET_ADD data date not ready.') END AS VALIDATE_RESULT
FROM ( 
    	SELECT COUNT(DT) AS NDT
	      ,MAX(NDAY) AS MAX_NDAY
	FROM ( SELECT A.DAY_ID AS DT
                     ,MAX(C.NO_DAY) AS NDAY
               FROM DTPVTA.CLSTR_DAIL_NET_ADD AS A
               INNER JOIN VOL_TEMP_DATE AS B
               ON A.DAY_ID = B.RUN_DATE
               CROSS JOIN (SELECT COUNT(*) NO_DAY FROM VOL_TEMP_DATE) AS C
               WHERE ACCT_TYPE_CD = 1  
               GROUP BY 1
	     )AS X
	HAVING COUNT(DT) = MAX(NDAY)   
     ) AS TMP
;*/
	
------------------------------------------------------------------------------
--CHECK THRESHOLD
------------------------------------------------------------------------------	
/*
SELECT CASE WHEN ZEROIFNULL(SUM(1)) <= 0 THEN THROW_ERROR('2501: CLSTR_DAIL_NET_ADD out of trend.') END AS VALIDATE_RESULT
	  ,ZEROIFNULL(SUM(1))
	FROM ( 
           SELECT COUNT(DT) AS NDT
           ,MAX(NDAY) AS MAX_NDAY

           FROM (
                  SELECT A.DAY_ID AS DT
                  ,MAX(C.NO_DAY) AS NDAY
	              ,COUNT(*) AS NVAL
                  FROM DTPVTA.CLSTR_DAIL_NET_ADD AS A
                  INNER JOIN VOL_TEMP_DATE AS B
                  ON A.DAY_ID = B.RUN_DATE
	              CROSS JOIN (SELECT COUNT(*) NO_DAY FROM VOL_TEMP_DATE) AS C
	              WHERE ACCT_TYPE_CD = 1  
                  GROUP BY 1
				) AS X
           INNER JOIN DTPVTA_ADHOC.CVM_PROCESS_CONF AS Y
           ON X.NVAL BETWEEN Y.VAL_MIN AND Y.VAL_MAX
           AND Y.REPORT_NM = 'POSTPAID_GA_SURVIVAL'
           AND Y.PROCESS_CLASS = 'CHECK THRESHOLD'
           AND Y.OBJECT_NM = 'DTPVTA.CLSTR_DAIL_NET_ADD'
           AND Y.KEY_NM = 'NO_TRNS'
           HAVING COUNT(DT) = MAX(NDAY)
    ) AS TMP	
;*/

--============================================================================
--------CHECK DTPVTA.CLSTR_DAIL_PACK_FEE
--============================================================================
------------------------------------------------------------------------------
--CHECK DATA DATE
------------------------------------------------------------------------------
/*
SELECT CASE WHEN ZEROIFNULL(SUM(1)) <= 0 THEN THROW_ERROR('2302: CLSTR_DAIL_PACK_FEE data date not ready.') END AS VALIDATE_RESULT
FROM ( 
    	SELECT COUNT(DT) AS NDT
		,MAX(NDAY) AS MAX_NDAY
		FROM ( SELECT A.DAY_ID AS DT
                             ,MAX(C.NO_DAY) AS NDAY
                       FROM DTPVTA.CLSTR_DAIL_PACK_FEE AS A
                       INNER JOIN VOL_TEMP_DATE AS B
                       ON A.DAY_ID = B.RUN_DATE
                       CROSS JOIN (SELECT COUNT(*) NO_DAY FROM VOL_TEMP_DATE) AS C
                       GROUP BY 1
		     )AS X
	HAVING COUNT(DT) = MAX(NDAY)   
    ) AS TMP
;*/
	
------------------------------------------------------------------------------
--CHECK THRESHOLD
------------------------------------------------------------------------------	
/*
SELECT  CASE WHEN ZEROIFNULL(SUM(1)) <= 0 THEN THROW_ERROR('2502: CLSTR_DAIL_PACK_FEE out of trend.') END AS VALIDATE_RESULT
	      ,ZEROIFNULL(SUM(1))
	FROM ( 
           SELECT COUNT(DT) AS NDT
                 ,MAX(NDAY) AS MAX_NDAY

            FROM (
                 SELECT A.DAY_ID AS DT
                 ,MAX(C.NO_DAY) AS NDAY
                 ,COUNT(*) AS NVAL
                 FROM DTPVTA.CLSTR_DAIL_PACK_FEE AS A
                 INNER JOIN VOL_TEMP_DATE AS B
                 ON A.DAY_ID = B.RUN_DATE
            	 CROSS JOIN (SELECT COUNT(*) NO_DAY FROM VOL_TEMP_DATE) AS C
                 GROUP BY 1
                 )AS X
            INNER JOIN DTPVTA_ADHOC.CVM_PROCESS_CONF AS Y
            ON X.NVAL BETWEEN Y.VAL_MIN AND Y.VAL_MAX
            AND Y.REPORT_NM = 'POSTPAID_GA_SURVIVAL'
            AND Y.PROCESS_CLASS = 'CHECK THRESHOLD'
            AND Y.OBJECT_NM = 'DTPVTA.CLSTR_DAIL_PACK_FEE'
            AND Y.KEY_NM = 'NO_TRNS'
           HAVING COUNT(DT) = MAX(NDAY)
    ) AS TMP	
;*/


------------------------------------------------------------------------------------------
-- TARGET running date
------------------------------------------------------------------------------------------
CREATE LOCAL TEMP TABLE VOL_TEMP_RUN_DATE  ON COMMIT PRESERVE ROWS AS 
(   SELECT TS::DATE AS RUN_DATE 
		  ,CAST(TO_CHAR(TS::DATE, 'YYYYMM') AS INT) AS MNTH_ID	
		 
	FROM ( --##Normal 
		    SELECT CAST((('${DATE_DATE}'::DATE) - 10)+1 AS TIMESTAMP) AS TM -- Change -mm here
		    UNION 
		    SELECT CAST((('${DATE_DATE}'::DATE)) AS TIMESTAMP)  AS TM -- Change +mm here		
	     ) AS T 
	TIMESERIES TS AS '1 DAY' OVER (ORDER BY TM)
);


--========================================================================================
--## MAIN ETL
--========================================================================================
------------------------------------------------------------------------------------------
-- Update RTR Channel
------------------------------------------------------------------------------------------
CREATE LOCAL TEMP TABLE TEMP_CLSTR_MAST  ON COMMIT PRESERVE ROWS AS 
( SELECT PROVINCE_CD 
        ,AMPHUR_CD 
        ,TUMBON_CD
        ,PP_ZONE_EN   
        ,PO_ZONE_EN   
        ,PO_CLSTR_NM  
        ,PROVINCE_EN

  FROM ${DB_AGG}.CLSTR_MAST
  GROUP BY 1,2,3,4,5,6,7 
);

------------------------------------------------------------------------------------------
-- TEMPORARY TABLE --> TEMP_MAST_DMS_PRTNR_INFO
------------------------------------------------------------------------------------------
CREATE LOCAL TEMP TABLE TEMP_MAST_DMS_PRTNR_INFO  ON COMMIT PRESERVE ROWS AS 
(
  SELECT *
  FROM ${DB_AGG}.MAST_DMS_PRTNR_INFO
) ;

------------------------------------------------------------------------------------------
-- TEMPORARY TABLE --> TEMP_MAST_DMS_PRTNR_INFO_CHNL
------------------------------------------------------------------------------------------
CREATE LOCAL TEMP TABLE TEMP_MAST_DMS_PRTNR_INFO_CHNL  ON COMMIT PRESERVE ROWS AS 
( 
  SELECT *
  FROM ${DB_AGG}.CLSTR_DMS_PRTNR_MAPP_CHANNEL
);

------------------------------------------------------------------------------------------
-- Postpaid GA
------------------------------------------------------------------------------------------
DELETE FROM DTPVTA_DASH.TEMP_PO_SUBR_GA 
WHERE SWON_DT IN (SELECT RUN_DATE FROM VOL_TEMP_RUN_DATE);

INSERT INTO DTPVTA_DASH.TEMP_PO_SUBR_GA 						
(
   SWON_MNTH_ID                  
  ,SWON_DT    
  ,SBSCRPN_ID                    
  ,SUBR_ID   
  ,SWON_TYPE      
  ,ACCT_CLASS_NM 
  ,DTR_CD                        
  ,DTR_NM 
  ,RTR_CD 
  ,RTR_NM 
  ,REGION_EN 
  ,ZONE_EN   
  ,CLSTR_NM  
  ,PROVINCE_EN 
  ,CHANNEL   
  ,M2M_FLG
  ,DVC_BLOCK_FLG
  ,ACCT_ID       
  ,SWON_BY       
  ,SWON_BY_NM    
  ,SWON_LOCN_TYPE
  ,SWON_LOCN     
  ,DLR_CD        
  ,DLR_NM  
  ,BUSINESS_DATE
  ,EXECUTION_ID
  ,PROCESS_NAME
  ,DW_LAST_UPDATE_TIME
) 
SELECT CAST(TO_CHAR(A.DAY_ID,'YYYYMM') AS NUMERIC)  AS SWON_MNTH_ID
     ,A.DAY_ID AS SWON_DT
     ,A.SBSCRPN_ID
     ,A.SUBR_ID  
     ,CASE WHEN ACTVN > 0 THEN 'Sale' WHEN PORT_IN > 0 THEN 'Port In' WHEN PP2PO > 0 THEN 'Pre to Post' END AS SWON_TYPE
     ,CASE WHEN A.ACCT_CLASS_CD = 'S' THEN 'SME' 
           WHEN A.ACCT_CLASS_CD = 'C' THEN 'Corporate' 
      ELSE 'Individual' END ACCT_CLASS_NM     
     ,E.PRTNR_CD AS DTR_CD
     ,E.PRTNR_NM AS DTR_NM
     ,D.PRTNR_CD AS RTR_CD
     ,D.PRTNR_NM AS RTR_NM
     ,B.PP_ZONE_EN AS REGION_EN
     ,B.PO_ZONE_EN   AS ZONE_EN
     ,B.PO_CLSTR_NM  AS CLSTR_NM
     ,B.PROVINCE_EN
     ,CASE WHEN A.CHNL = 'Call center' THEN 'Call center'
            WHEN A.CHNL = 'SelfService' THEN 'SelfService'
            WHEN A.CHNL IN ('OnlineMedia','OnlineStore','Online') THEN 'Digital'            
            WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_TYPE = 'dtac center FOFO'  THEN 'FOFO'
            WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_TYPE = 'dtac hall' AND C.MAP_RTR_SUB_TYPE <> 'Postpaid VAN' THEN 'dtac Hall'
            WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_TYPE = 'dtac center COCO' THEN 'COCO'
            WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_TYPE = 'dtac express' THEN 'dtac Express'
     	    --##20210504
            --WHEN C.MAP_PRTNR_CHNL_TYPE = 'Retail'  AND C.MAP_RTR_SUB_TYPE = 'Blue shop' THEN 'Blue Shop'
     	    WHEN C.MAP_PRTNR_CHNL_TYPE = 'Retail'  AND ( UPPER(C.MAP_RTR_SUB_TYPE) LIKE '%BLUE SHOP%' OR UPPER(C.MAP_RTR_SUB_TYPE) in ('FIGHTBACK -  BLUE SHOP','FIGHTBACK -  SIM WHOLESALES','FIGHTBACK & WIN BACK -  BLUE SHOP','FIGHTBACK & WIN BACK -  SIM WHOLESALES','SIM WHOLESALES','WIN BACK -  BLUE SHOP')) THEN 'Blue Shop'     					
            WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_TYPE = 'dtac hall' AND C.MAP_RTR_SUB_TYPE = 'Postpaid VAN' THEN 'Postpaid VAN'

	    --##20211105 
	    WHEN C.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND C.MAP_RTR_TYPE = 'Van' AND C.MAP_RTR_SUB_TYPE = 'Van' THEN 'Postpaid VAN'
            WHEN C.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND C.MAP_PRTNR_CHNL_SUB_TYPE = 'Event' THEN 'Key Account'
            WHEN C.MAP_PRTNR_CHNL_TYPE = 'Partner' AND C.MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'Key Account'
            WHEN C.MAP_PRTNR_CHNL_TYPE = 'Partner' AND C.MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'Modern Trade'
            WHEN C.MAP_PRTNR_CHNL_TYPE = 'SME' THEN 'SME'
              
            WHEN SGMT_CD = 3000 AND COALESCE(CORP_M2M,0) = 0 THEN 'SME'
            WHEN SGMT_CD = 1000 AND COALESCE(CORP_M2M,0) = 0 THEN 'Corp'
            WHEN (SGMT_CD = 3000 OR SGMT_CD = 1000) AND COALESCE(CORP_M2M,0) = 1 THEN 'Corp M2M'
      ELSE 'Other' 
      END AS CHANNEL 
     ,CASE WHEN COALESCE(CORP_M2M,0) = 1 THEN 'Y' ELSE 'N' END AS M2M_FLG
     ,'N' AS DVC_BLOCK_FLG    
     ,F.ACCT_ID       
     ,F.SWON_BY       
     ,F.SWON_BY_NM    
     ,F.SWON_LOCN_TYPE
     ,F.SWON_LOCN     
     ,F.DLR_CD
     ,F.DLR_NM
	 ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
     ,${EXECUTION_ID} AS EXECUTION_ID
     ,'DASH_POSTPAID_GA_SURVIVAL' AS PROCESS_NAME
     ,CURRENT_TIMESTAMP(0) AS DW_LAST_UPDATE_TIME

FROM ${DB_AGG}.CLSTR_DAIL_NET_ADD A

LEFT OUTER JOIN TEMP_MAST_DMS_PRTNR_INFO_CHNL AS C 
ON A.RTR_ID = C.PRTNR_ID

LEFT OUTER JOIN TEMP_MAST_DMS_PRTNR_INFO AS D 
ON A.RTR_ID = D.PRTNR_ID

LEFT OUTER JOIN TEMP_MAST_DMS_PRTNR_INFO AS E 
ON A.DTR_ID = E.PRTNR_ID

LEFT OUTER JOIN TEMP_CLSTR_MAST B 
ON  A.PROVNC_CD =  B.PROVINCE_CD 
AND A.AMPHUR_CD = B.AMPHUR_CD 
AND A.TMBN_CD =   B.TUMBON_CD

LEFT OUTER JOIN ${DB_AGG}.SNP_SBSCRPN_POP AS F
ON  A.DAY_ID = F.DAY_ID 
AND A.SBSCRPN_ID = F.SBSCRPN_ID

WHERE COALESCE(ACTVN,0) + COALESCE(PORT_IN,0) + COALESCE(PP2PO,0) > 0
AND A.DAY_ID IN (SELECT RUN_DATE FROM VOL_TEMP_RUN_DATE)
AND A.ACCT_TYPE_CD = 1 /* Postpaid */

;

--================================================================================
--#DEVICE BLOCK FLG
--================================================================================
--================================================================================
CREATE LOCAL TEMP TABLE TMP_DVC  ON COMMIT PRESERVE ROWS AS 
( 
  SELECT A.SWON_DT
        ,A.SBSCRPN_ID
		
  FROM DTPVTA_DASH.TEMP_PO_SUBR_GA AS A
  
  INNER JOIN ${DB_AGG}.DIM_PKG_SPLMNTRY AS B
  ON A.SBSCRPN_ID = B.SBSCRPN_ID  
  
  INNER JOIN ${DB_AGG}.CVM_MASTER_DEVICE AS C
  ON  B.PKG_CD  = C.PKG_CD 
  AND UPPER(C.BLOCK_TYPE)  LIKE UPPER('%DEVICE%') 
  
  CROSS JOIN VOL_TEMP_RUN_DATE AS D
  WHERE 1=1
  AND TRIM(B.ACCT_TYPE_NM) = 'Postpaid'
  AND B.PKG_CLASS_CD = '30'
  AND A.SWON_DT BETWEEN D.RUN_DATE-6 AND D.RUN_DATE
  AND CAST(B.PKG_START_DT AS DATE) BETWEEN A.SWON_DT AND A.SWON_DT+6
  GROUP BY 1,2  
)
;

UPDATE DTPVTA_DASH.TEMP_PO_SUBR_GA 
SET   DVC_BLOCK_FLG = 'Y'
FROM  TMP_DVC AS A
WHERE DTPVTA_DASH.TEMP_PO_SUBR_GA.SBSCRPN_ID = A.SBSCRPN_ID
AND   DTPVTA_DASH.TEMP_PO_SUBR_GA.SWON_DT = A.SWON_DT
AND   DTPVTA_DASH.TEMP_PO_SUBR_GA.SWON_DT BETWEEN (SELECT MIN(RUN_DATE) - 6 FROM VOL_TEMP_RUN_DATE) AND (SELECT MAX(RUN_DATE) FROM VOL_TEMP_RUN_DATE)
;


--================================================================================
--#PACK FEE AS OF SWON_DATE
--================================================================================
CREATE LOCAL TEMP TABLE TMP_PACK_FEE  ON COMMIT PRESERVE ROWS AS 
( 
  SELECT A.SWON_DT
        ,A.SUBR_ID
        ,B.OFFER_ID
        ,SUM(ZEROIFNULL(C.PACK_FEE)) + SUM(ZEROIFNULL(B.DSCT_AMNT)) AS PACKFEE
        ,MAX(B.DSCT_AMNT) AS DSCT_AMNT
        ,MAX(C.PACK_FEE) AS PACK_FEE
		
  FROM DTPVTA_DASH.TEMP_PO_SUBR_GA AS A
  
  INNER JOIN ${DB_AGG}.CLSTR_DAIL_PACK_FEE AS B
  ON A.SUBR_ID = B.SUBR_ID
  AND A.SWON_DT = B.DAY_ID
  
  LEFT JOIN ${DB_AGG}.ODS_DEF_CLSTR_PACK_FEE AS C
  ON B.PKGP_CD = C.PKGP_CD
  AND B.DAY_ID BETWEEN C.REC_START_DT AND C.REC_END_DT  
  
  WHERE A.SWON_DT IN (SELECT RUN_DATE FROM VOL_TEMP_RUN_DATE)
  GROUP BY 1,2,3
)
;
     
 
UPDATE DTPVTA_DASH.TEMP_PO_SUBR_GA 
SET SUM_OF_PACK_FEE_SWON_DT = A.PACKFEE
    ,OFFER_ID = A.OFFER_ID
    ,DSCT_AMNT  = A.DSCT_AMNT
    ,PACK_FEE   = A.PACK_FEE
FROM  TMP_PACK_FEE AS A
WHERE DTPVTA_DASH.TEMP_PO_SUBR_GA.SUBR_ID = A.SUBR_ID
AND   DTPVTA_DASH.TEMP_PO_SUBR_GA.SWON_DT = A.SWON_DT
AND   DTPVTA_DASH.TEMP_PO_SUBR_GA.SWON_DT IN (SELECT RUN_DATE FROM VOL_TEMP_RUN_DATE)
;

--================================================================================
--#LESTED SUM OF PACK FEE 
--================================================================================

DELETE FROM DTPVTA_DASH.CVM_PO_GA_PACK_FEE 
WHERE DAY_ID IN (SELECT RUN_DATE FROM VOL_TEMP_RUN_DATE);

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 DAY_ID
,SUBR_ID
,SWON_DT
,SUM_OF_PACK_FEE
,OFFER_ID 
,PACK_FEE 
,DSCT_AMNT
,BUSINESS_DATE
--,EXECUTION_ID
--,PROCESS_NAME
--,DW_LAST_UPDATE_TIME
)
SELECT A.DAY_ID
      ,A.SUBR_ID
      ,A.SWTCH_ON_DT AS SWON_DT
      ,ZEROIFNULL(B.PACK_FEE) + ZEROIFNULL(A.DSCT_AMNT) AS SUM_OF_PACK_FEE
      ,A.OFFER_ID 
      ,B.PACK_FEE 
      ,A.DSCT_AMNT
	  ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
      --,${EXECUTION_ID} AS EXECUTION_ID
      --,'${PROCESS_NAME}' AS PROCESS_NAME
      --,CURRENT_TIMESTAMP(0) AS DW_LAST_UPDATE_TIME
	  
FROM ${DB_AGG}.CLSTR_DAIL_PACK_FEE AS A

LEFT JOIN ${DB_AGG}.ODS_DEF_CLSTR_PACK_FEE AS B
ON    A.PKGP_CD = B.PKGP_CD
AND   A.DAY_ID BETWEEN B.REC_START_DT AND B.REC_END_DT
WHERE A.DAY_ID IN (SELECT RUN_DATE FROM VOL_TEMP_RUN_DATE)
;
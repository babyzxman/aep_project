/*#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_REVN_REVN_DAIL_PP2PO_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Target Table    :  DTPVTA.DAIL_PP2PO
                      DTPVTA.DAIL_PP2PO_SUM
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
#  1.0       Kanokwan R.	     08-11-2021	     Initial Version 
########################################################################*/
-------------------------------------------------
----Create PP2PO SUBR CLUSTER---------
-------------------------------------------------
--- Step 1
CREATE LOCAL TEMPORARY TABLE TEMP_PO_SUBR_GA ON COMMIT PRESERVE ROWS AS (
SELECT  DISTINCT A.* 
       ,CASE WHEN Channel IN ('COCO')          THEN 'COCO'
       	     WHEN Channel IN ('dtac Hall')     THEN 'Dtac Hall'
       	     WHEN Channel IN ('FOFO')          THEN 'FOFO'
       	     WHEN Channel IN ('Call center')   THEN 'Call Center' 
       	     WHEN Channel IN ('Postpaid VAN')  THEN 'Postpaid Van'
       	     WHEN Channel IN ('On The Fly'  )  THEN 'On The Fly USSD' 
       	     WHEN Channel IN ('DTACAPP & WEB') THEN 'DTACAPP & WEB'
             ELSE 'Other' 
       END	as Channel2

FROM ( SELECT CAST(TO_CHAR(DAY_ID,'YYYYMM') AS INT) AS SWON_MNTH_ID
            ,A.DAY_ID AS SWON_DT
            ,'Postpaid' AS ACCT_TYPE            
            ,CASE WHEN ACTVN > 0 THEN 'Sale' WHEN PORT_IN > 0 THEN 'Port In' WHEN PP2PO > 0 THEN 'Pre to Post' END AS SWON_TYPE            
            ,DTR.PRTNR_CD AS DTR_CD
            ,DTR.PRTNR_NM AS DTR_NM            
            ,RTR.PRTNR_CD AS RTR_CD
            ,RTR.PRTNR_NM AS RTR_NM            
            ,CASE WHEN ACCT_CLASS_CD = 'I' THEN 'Individual' 
			      WHEN ACCT_CLASS_CD = 'C' THEN 'Corperate' 
				  WHEN ACCT_CLASS_CD = 'S' THEN 'SME' 
			 END AS ACCT_CLASS_NM
            ,CASE WHEN CHNL IN ('Call center',/*'OnlineMedia','OnlineStore',*/ 'SelfService') THEN CHNL
                 WHEN CHNL IN ('OnlineMedia','OnlineStore','Online') THEN 'DTACAPP & WEB'/*Digital*/
                 WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_TYPE = 'dtac center FOFO'  THEN 'FOFO'
                 WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_TYPE = 'dtac hall' AND C.MAP_RTR_SUB_TYPE <> 'Postpaid VAN' THEN 'dtac Hall'
                 WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_TYPE = 'dtac center COCO' THEN 'COCO'
                 WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_TYPE = 'dtac express' THEN 'dtac Express'
                 WHEN C.MAP_PRTNR_CHNL_TYPE = 'Retail'  AND C.MAP_RTR_SUB_TYPE = 'Blue Shop' THEN 'Blue Shop'
                 WHEN C.MAP_PRTNR_CHNL_TYPE = 'Branded' AND C.MAP_RTR_SUB_TYPE = 'Postpaid VAN' THEN 'Postpaid VAN'
                 WHEN C.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND C.MAP_RTR_TYPE = 'Van' AND C.MAP_RTR_SUB_TYPE = 'Van' THEN 'Postpaid VAN'	 --- Add condition 2021-11-08
                 WHEN C.MAP_PRTNR_CHNL_TYPE = 'Consumer Direct Sales' AND C.MAP_PRTNR_CHNL_SUB_TYPE = 'Event' THEN 'Key Account'
                 WHEN C.MAP_PRTNR_CHNL_TYPE = 'Partner' AND C.MAP_PRTNR_CHNL_SUB_TYPE = 'Telco Chain Stores  & IT Chain Stores' THEN 'Key Account'
                 WHEN C.MAP_PRTNR_CHNL_TYPE = 'Partner' AND C.MAP_PRTNR_CHNL_SUB_TYPE = 'Moderntrade'  THEN 'Modern Trade'
                 WHEN C.MAP_PRTNR_CHNL_TYPE = 'SME' THEN 'SME'
                 WHEN CAST(SGMT_CD AS INT) = '3000' THEN 'SME'
                 WHEN SGMT_CD = '1000' AND COALESCE(CORP_M2M,NULL) = 0  THEN 'Corp'
                 WHEN SGMT_CD = '1000' AND COALESCE(CORP_M2M,NULL) = 1 THEN 'Corp M2M'
                 ELSE 'Others' 
                 END AS CHANNEL             
            ,A.SUBR_ID
            ,A.OFFER_ID
            ,A.ACCT_CLASS_CD
            ,A.SWON_BY
            ,ROW_NUMBER () OVER (PARTITION BY CAST(TO_CHAR(DAY_ID,'YYYYMM') AS INT), A.DAY_ID,SUBR_ID ORDER BY RTR.PRTNR_NM  DESC ) AS RNK
			
        FROM ${DB_AGG}.CLSTR_DAIL_NET_ADD A
        LEFT OUTER JOIN ${DB_AGG}.CLSTR_DMS_PRTNR_MAPP_CHANNEL C
        ON A.RTR_ID= C.PRTNR_ID
        
        LEFT OUTER JOIN ${DB_AGG}.MAST_DMS_PRTNR_INFO DTR
        ON A.DTR_ID = DTR.PRTNR_ID
        LEFT OUTER JOIN ${DB_AGG}.MAST_DMS_PRTNR_INFO RTR
        ON A.RTR_ID = RTR.PRTNR_ID
        
        WHERE A.DAY_ID BETWEEN LAST_DAY(add_months('${DATE_DATE}'::DATE,-3))+1 AND LAST_DAY(add_months('${DATE_DATE}'::DATE,0)) 
        AND ACCT_TYPE_CD = 1 /* Postpaid */
        AND PP2PO + ACTVN + PORT_IN > 0
       ) A
WHERE SWON_TYPE = 'Pre to Post' 
AND
RNK = 1

);

--- Step 2
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_PO_SUBR_GA2;
CREATE TABLE ${DB_STAGE}.TEMP_PO_SUBR_GA2 AS (
SELECT GA.SWON_MNTH_ID
      ,GA.SWON_DT
      ,PROFL.FIRST_SWTCH_ON_DT
      ,GA.SUBR_ID
      ,GA.ACCT_CLASS_NM
      ,CASE
          WHEN CAST(SWON_DT as date) - CAST(PROFL.FIRST_SWTCH_ON_DT  as DATE)  <= 30 THEN '1) >0-1M'
          WHEN CAST(SWON_DT as date) - CAST(PROFL.FIRST_SWTCH_ON_DT  as DATE)  <= 60    THEN '2) >1-2M'    
          WHEN CAST(SWON_DT as date) - CAST(PROFL.FIRST_SWTCH_ON_DT  as DATE)  <= 90    THEN '3) >2-3M'
          WHEN CAST(SWON_DT as date) - CAST(PROFL.FIRST_SWTCH_ON_DT  as DATE)  <= 180   THEN '4) >3-6M'
          WHEN CAST(SWON_DT as date) - CAST(PROFL.FIRST_SWTCH_ON_DT  as DATE)  <= 1*365 THEN '5) >6-12M'
          WHEN CAST(SWON_DT as date) - CAST(PROFL.FIRST_SWTCH_ON_DT  as DATE)  <= 3*365 THEN '6) >1Y-3Y'
          WHEN CAST(SWON_DT as date) - CAST(PROFL.FIRST_SWTCH_ON_DT  as DATE)  <= 5*365 THEN '7) >3Y-5Y'
          ELSE '8) >5Y'
        END AS AOU_BAND
      ,Channel2 as Channel
      ,GA.RTR_CD
      ,GA.RTR_NM
      ,GA.swon_by
      ,OFFER.PKG_CD
      ,OFFER.PKG_NM
      ,CASE WHEN ZEROIFNULL(OFFER.PKG_FEE) > 0 THEN OFFER.PKG_FEE 
            WHEN ZEROIFNULL(PKG.FEE) > 0 THEN PKG.FEE
            WHEN ZEROIFNULL(MP.FEE_RATE) > 0 THEN MP.FEE_RATE 
       ELSE 0 END AS PKG_FEE
      ,PKG.DATA_TYPE
      ,PKG.PKG_MAX_SPEED
      ,CASE WHEN PKG.Package_CODE IS NULL THEN 'Other'
            WHEN PKG.VOICE_TYPE = 'Unlimited' AND CAST(PKG.VC_ANYNET_MIN AS INT) = 99999999 THEN 'ANYNET ULM'  
            WHEN PKG.VOICE_TYPE = 'Unlimited' AND CAST(PKG.VC_ONNET_MIN  AS INT) = 99999999 THEN 'ONNET ULM'  
            ELSE COALESCE(PKG.VOICE_TYPE,'Other') 			
	   END AS MAIN_VOICE_TYPE
      --,ZEROIFNULL(D.AVG3M_DOM_REVN_AMT) AS AVG3M_DOM_REVN_AMT -------> Can use next year on Feb'2020
	  
FROM TEMP_PO_SUBR_GA GA

LEFT JOIN ${DB_AGG}.DIM_OFFER OFFER
ON GA.OFFER_ID = OFFER.OFFER_ID 

INNER JOIN ${DB_AGG}.DIM_SUBR_PROFL PROFL
ON GA.SUBR_ID = PROFL.SUBR_ID 
--LEFT JOIN ${DB_AGG}.SNP_MNTH_SUBR_PROFL D
--on GA.subr_ID = D.SUBR_ID and CAST(TO_CHAR(add_MONTHS(SWON_DT,-1),'YYYYMM') AS INT) = D.mnth_ID  AND SUBR_PROFL_TYPE = 'EOM' 
LEFT JOIN ${DB_STAGE_CI}.CVM_PO_MAIN_MASTER PKG
ON OFFER.PKG_CD = PKG.PACKAGE_CODE

LEFT JOIN ${DB_AGG}.MAPP_PACK MP
ON GA.OFFER_ID = MP.OFFER_ID
) ;


--------------------------------------------------------------------
-----------------------Device bundle Block Check--------------------
--------------------------------------------------------------------
--- Step 3
CREATE LOCAL TEMPORARY  TABLE TGT_SUBR ON COMMIT PRESERVE ROWS AS (
SELECT SUBR_ID	,
       CURR_SBSCRPN_ID AS ROOT_SBSCRPN_ID,
       CURR_SBSCRPN_ID AS CURR_SBSCRPN_ID,
       ACCT_ID,
       MSISDN,
       SBSCRPN_START_DT AS ROOT_SWON_DT

FROM ${DB_AGG}.SBSCRPN_LOGIC
WHERE SWON_RSN = 'เปิดจาก Prepaid to Postpaid'
AND SBSCRPN_START_DT BETWEEN LAST_DAY(add_months('${DATE_DATE}'::DATE,-3))+1 AND LAST_DAY(add_months('${DATE_DATE}'::DATE,0)) 
) ;

--------------------------------------------------------------------
-----------------------Check Device Block--------------------
--------------------------------------------------------------------
--- Step 4
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_PP2PO_BLCK;
CREATE TABLE ${DB_STAGE}.TEMP_PP2PO_BLCK AS (
SELECT T1.* 

FROM ( SELECT A.ROOT_SBSCRPN_ID,
              A.SUBR_ID,
              A.MSISDN,
              A.ROOT_SWON_DT,
              SPLM.PKG_START_DT,
              SPLM.PKG_END_DT,
              SPLM.PKG_CD,  
              SPLM.PKG_NM,
              SPLM.EXPR_FLAG,
              SPLM.CREATE_DT,
              SPLM.CREATE_BY,
              ROW_NUMBER() OVER(PARTITION BY SPLM.SBSCRPN_ID ORDER BY SPLM.PKG_START_DT DESC) AS RNK
  
        FROM TGT_SUBR A
		
        INNER JOIN ${DB_AGG}.DIM_PKG_SPLMNTRY  SPLM 
		ON SPLM.SBSCRPN_ID = A.CURR_SBSCRPN_ID 
		
        LEFT JOIN ${DB_AGG}.CVM_MASTER_DEVICE DVMAS 
		ON SPLM.PKG_CD = DVMAS.PKG_CD 
		
        WHERE SPLM.ACCT_TYPE_NM = 'Postpaid'
        AND Upper(DVMAS.BLOCK_TYPE)  LIKE Upper('%DEVICE%') 
        AND SPLM.PKG_END_DT > SPLM.PKG_START_DT
        AND CAST(SPLM.PKG_START_DT AS DATE) BETWEEN CAST(A.ROOT_SWON_DT AS DATE) AND (CAST(A.ROOT_SWON_DT AS DATE)+30)
      ) T1
WHERE RNK = 1                 
) ;

--------------------------------------------------------------------
-----------------------Create Device Table--------------------
--------------------------------------------------------------------
--- Step 5
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_PP2PO_DVC_FINAL;
CREATE TABLE ${DB_STAGE}.TEMP_PP2PO_DVC_FINAL AS (
SELECT SUBR.*,
       CASE --when SUPPLE.SUBR_ID is not null and DVC_PCN.SUBR_ID is not null then '01) Device Bundle'
       	    WHEN SUPPLE.SUBR_ID IS NOT NULL /*and DVC_BUNDLE.SUBR_ID is not null*/ THEN '01) Device Bundle'
       	    ELSE '02) Non-Device Bundle'
       END AS Device_Bundle_Flag

FROM ( SELECT SUBR_ID,
	          CAST(ROOT_SWON_DT AS DATE) AS SBSCRPN_START_DT
	   FROM TGT_SUBR
	   GROUP BY 1,2
	 ) AS SUBR
LEFT JOIN ( SELECT SUBR_ID,
	        CAST(ROOT_SWON_DT AS DATE) AS SBSCRPN_START_DT
	        FROM ${DB_STAGE}.TEMP_PP2PO_BLCK
	        GROUP BY 1,2
		  ) AS SUPPLE 
ON SUBR.SUBR_ID = SUPPLE.SUBR_ID 
AND CAST(SUBR.SBSCRPN_START_DT AS DATE) = SUPPLE.SBSCRPN_START_DT
);


--- Step 6
CREATE LOCAL TEMPORARY  TABLE SHOP_ADDRESS ON COMMIT PRESERVE ROWS AS (
SELECT A.PRTNR_ID, RTR_CD, RTR_NM,PROVINCE_EN, ZONE_EN

FROM ${DB_AGG}.MAST_DMS_PRTNR_ADDR  AS a

INNER JOIN ${DB_AGG}.MAST_DMS_PRTNR_HRCY AS C
ON A.PRTNR_ID = C.PRTNR_ID

LEFT JOIN ( SELECT ZONE_EN, 
                   CLSTR_CD, 
                   PROVINCE_CD, 
                   AMPHUR_CD, 
                   TUMBON_CD,
                   CLSTR_NM, 
                   PROVINCE_EN, 
                   AMPHUR_EN
            FROM ${DB_AGG}.ODS_DEF_CLSTR_MAST_POPP
            WHERE CAST(REC_END_DT as date) = DATE'9999-12-31'
            AND ACCT_TYPE_CD = 1 
          ) AS b
ON a.PROVINCE_CD = b.PROVINCE_CD
AND SUBSTR(CAST(a.AMPHUR_CD AS VARCHAR(100)),3,4) = b.AMPHUR_CD
AND SUBSTR(CAST(a.TAMBON_CD AS VARCHAR(100)),5,6) = b.TUMBON_CD
WHERE ADDR_TYPE = 'Shop Address'
GROUP BY A.PRTNR_ID, RTR_CD, RTR_NM,PROVINCE_EN, ZONE_EN
);

--------------------------------------------------------------------
-----------------------Console Table--------------------------------
--------------------------------------------------------------------
--- Step 7
CREATE LOCAL TEMPORARY  TABLE TEMP_PO_SUBR_GA3 ON COMMIT PRESERVE ROWS AS ( 
SELECT T1.*
FROM ( SELECT GA2.*
       ,PP2PO.CRTD_DTTM
       ,CASE WHEN GA2.PKG_CD = PP2PO.OFFER_PCKCD_1 THEN 'In-Basket' 
             WHEN GA2.PKG_CD = PP2PO.OFFER_PCKCD_2 THEN 'In-Basket' 
             WHEN GA2.PKG_CD = PP2PO.OFFER_PCKCD_3 THEN 'In-Basket' 
        ELSE 'Out-Basket' END AS In_OUT_FLG
       ,DOM_REV_MNTH_AVG ---> AVG3M_ARPU_Before
       ,ROW_NUMBER () over (PARTITION BY GA2.SWON_DT,GA2.SUBR_ID ORDER BY PP2PO.CRTD_DTTM DESC) AS RNK
	   
       FROM ${DB_STAGE}.TEMP_PO_SUBR_GA2 GA2
       LEFT JOIN ${DB_AGG_MN}.MN_MODEL_PP2PO_RPA PP2PO
       on GA2.subr_ID = PP2PO.subr_ID and GA2.SWON_DT > CAST(PP2PO.CRTD_DTTM AS DATE)
       AND '${DATE_DATE}'::DATE+1 BETWEEN PP2PO.EFFECTIVE_DT AND PP2PO.EXPIRED_DT
     ) T1 
WHERE RNK  = 1
) ;

--- Step 8
CREATE LOCAL TEMPORARY  TABLE MTD_DAY ON COMMIT PRESERVE ROWS AS (
SELECT EXTRACT(DAY FROM  SWON_DT) AS DAY_ID

FROM TEMP_PO_SUBR_GA3 GA3
INNER JOIN ( SELECT 
             MAX(SWON_DT) AS MAX_DATE
             FROM TEMP_PO_SUBR_GA3 GA3
           ) DT
ON GA3.SWON_MNTH_ID = CAST(TO_CHAR(MAX_DATE,'YYYYMM') AS INT)
GROUP BY 1
);


--------------------------------------------------------------------
-----------------------Target Table--------------------------------
--------------------------------------------------------------------
/* -------------------------------------------------------------
 --INSERT INTO => DAIL_PP2PO
----------------------------------------------------------------*/
TRUNCATE TABLE ${DB_AGG}.DAIL_PP2PO ;

INSERT INTO ${DB_AGG}.DAIL_PP2PO (
MNTH_ID
,PP2PO_DT
,PP2PO_DAY_ID
,MTD_FLG
,FIRST_SWITCH_ON_DT
,SUBR_ID
,ACCT_CLASS_NM
,AOU_BAND
,DEVICE_BUNDLE_FLG
,PP2PO_CHNL
,RTR_CD
,RTR_NM
,ZONE_EN
,PROVINCE_EN
,SWON_BY
,IN_OUT_FLG
,PKG_CODE
,PKG_NAME
,DATA_TYPE
,PKG_MAX_SPEED
,MAIN_VOICE_TYPE
,NEW_FEE_VS_PP_AVG3M_ARPU_GROUP
,PKG_FEE
,AVG3M_ARPU
,ARPU2FEE

,BUSINESS_DATE
,EXECUTION_ID	
,PROCESS_NAME	
,DW_LAST_UPDATE_TIME
)
SELECT SWON_MNTH_ID  AS MNTH_ID               
      ,SWON_DT AS PP2PO_DT
      ,EXTRACT(DAY FROM GA3.SWON_DT) AS PP2PO_DAY_ID       
      ,CASE WHEN MTD.DAY_ID IS NOT NULL THEN 'Y' ELSE 'N' END AS MTD_FLG 	  
      ,FIRST_SWTCH_ON_DT AS FIRST_SWITCH_ON_DT           
      ,GA3.SUBR_ID                       	  
      ,ACCT_CLASS_NM              
      ,AOU_BAND
      ,COALESCE(Device_Bundle_Flag,'02) Non-Device Bundle') AS DEVICE_BUNDLE_FLG
      ,Channel AS PP2PO_CHNL                      
      ,GA3.RTR_CD                        
      ,GA3.RTR_NM
      ,ZONE_EN
      ,PROVINCE_EN
      ,SWON_BY
      ,In_OUT_FLG AS IN_OUT_FLG
      ,GA3.PKG_CD AS PKG_CODE                        
      ,GA3.PKG_NM AS PKG_NAME
      ,DATA_TYPE
      ,PKG_MAX_SPEED
      ,MAIN_VOICE_TYPE
      ,CASE WHEN PKG_FEE > ZEROIFNULL(DOM_REV_MNTH_AVG) THEN '01) Upsell'
      	    WHEN PKG_FEE = ZEROIFNULL(DOM_REV_MNTH_AVG) THEN '02) Maintain'
      	    WHEN PKG_FEE < ZEROIFNULL(DOM_REV_MNTH_AVG) THEN '03) Downsell'	
       END AS NEW_FEE_VS_PP_AVG3M_ARPU_GROUP	   
      ,PKG_FEE                       
      ,ZEROIFNULL(DOM_REV_MNTH_AVG) AS AVG3M_ARPU 
      ,PKG_FEE - ZEROIFNULL(DOM_REV_MNTH_AVG) AS ARPU2FEE
	  
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
      ,${EXECUTION_ID}::INT AS EXECUTION_ID	
      ,'REVN_DAIL_PP2PO' AS PROCESS_NAME	
      ,CURRENT_TIMESTAMP AS DW_LAST_UPDATE_TIME
     
FROM TEMP_PO_SUBR_GA3 GA3

LEFT JOIN ( Select SUBR_ID, CAST(SBSCRPN_START_DT AS Date) AS SBSCRPN_START_DT, Device_Bundle_Flag 
            FROM ${DB_STAGE}.TEMP_PP2PO_DVC_FINAL 
			GROUP BY 1,2,3
		  ) AS DEVICE
ON GA3.SUBR_ID = DEVICE.SUBR_ID 
AND GA3.SWON_DT = Device.SBSCRPN_START_DT

LEFT JOIN SHOP_ADDRESS SHOP
ON GA3.RTR_CD = SHOP.RTR_CD

LEFT JOIN MTD_DAY MTD
ON EXTRACT(DAY FROM GA3.SWON_DT) = MTD.DAY_ID

;

---  DAIL_PP2PO_SUM
/* -------------------------------------------------------------
 --Insert/Update => DAIL_PP2PO_SUM
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}(
MNTH_ID
,PP2PO_DT
,PP2PO_DAY_ID
,MTD_FLG
,ACCT_CLASS_NM
,AOU_BAND
,DEVICE_BUNDLE_FLG
,PP2PO_CHNL
,RTR_CD
,RTR_NM
,ZONE_EN
,PROVINCE_EN
,SWON_BY
,IN_OUT_FLG
,PKG_CODE
,PKG_NAME
,DATA_TYPE
,PKG_MAX_SPEED
,MAIN_VOICE_TYPE
,NSUBR
,PKG_FEE
,AVG3M_ARPU
,ARPU2FEE
,UPSELL_NSUB
,UPSELL_PP2PO_FEE_AMT
,UPSELL_AVG3M_REV_AMT
,UPSELL_ARPU2FEE_AMT
,MAINTAIN_NSUB
,MAINTAIN_PP2PO_FEE_AMT
,MAINTAIN_AVG3M_REV_AMT
,MAINTAIN_ARPU2FEE_AMT
,DOWNSELL_NSUB
,DOWNSELL_PP2PO_FEE_AMT
,DOWNSELL_AVG3M_REV_AMT
,DOWNSELL_ARPU2FEE_AMT
,BUSINESS_DATE

)
SELECT PP2PO.MNTH_ID
      ,PP2PO.PP2PO_DT
      ,PP2PO.PP2PO_DAY_ID     
      ,PP2PO.MTD_FLG
      ,PP2PO.ACCT_CLASS_NM
      ,PP2PO.AOU_BAND
      ,PP2PO.DEVICE_BUNDLE_FLG
      ,PP2PO.PP2PO_CHNL                       
      ,PP2PO.RTR_CD                        
      ,PP2PO.RTR_NM
      ,PP2PO.ZONE_EN
      ,PP2PO.PROVINCE_EN
      ,PP2PO.SWON_BY
      ,PP2PO.IN_OUT_FLG
      ,PP2PO.PKG_CODE
      ,PP2PO.PKG_NAME
      ,PP2PO.DATA_TYPE
      ,PP2PO.PKG_MAX_SPEED
      ,PP2PO.MAIN_VOICE_TYPE
      ,COUNT(PP2PO.SUBR_ID) AS NSUBR
      ,SUM(PP2PO.PKG_FEE) AS PKG_FEE
      ,SUM(PP2PO.AVG3M_ARPU) AS AVG3M_ARPU
      ,SUM(PP2PO.ARPU2FEE) AS ARPU2FEE
      ,SUM(CASE WHEN PP2PO.NEW_FEE_VS_PP_AVG3M_ARPU_GROUP = '01) Upsell'   THEN 1 ELSE 0 END) AS UPSELL_NSUB
      ,SUM(CASE WHEN PP2PO.NEW_FEE_VS_PP_AVG3M_ARPU_GROUP = '01) Upsell'   THEN PP2PO.PKG_FEE ELSE 0 END) AS UPSELL_PP2PO_FEE_AMT
      ,SUM(CASE WHEN PP2PO.NEW_FEE_VS_PP_AVG3M_ARPU_GROUP = '01) Upsell'   THEN PP2PO.AVG3M_ARPU ELSE 0 END) AS UPSELL_AVG3M_REV_AMT
      ,SUM(CASE WHEN PP2PO.NEW_FEE_VS_PP_AVG3M_ARPU_GROUP = '01) Upsell'   THEN PP2PO.ARPU2FEE ELSE 0 END) AS UPSELL_ARPU2FEE_AMT
      ,SUM(CASE WHEN PP2PO.NEW_FEE_VS_PP_AVG3M_ARPU_GROUP = '02) Maintain' THEN 1 ELSE 0 END) AS MAINTAIN_NSUB
      ,SUM(CASE WHEN PP2PO.NEW_FEE_VS_PP_AVG3M_ARPU_GROUP = '02) Maintain' THEN PP2PO.PKG_FEE ELSE 0 END) AS MAINTAIN_PP2PO_FEE_AMT
      ,SUM(CASE WHEN PP2PO.NEW_FEE_VS_PP_AVG3M_ARPU_GROUP = '02) Maintain' THEN PP2PO.AVG3M_ARPU ELSE 0 END) AS MAINTAIN_AVG3M_REV_AMT
      ,SUM(CASE WHEN PP2PO.NEW_FEE_VS_PP_AVG3M_ARPU_GROUP = '02) Maintain' THEN PP2PO.ARPU2FEE ELSE 0 END) AS MAINTAIN_ARPU2FEE_AMT
      ,SUM(CASE WHEN PP2PO.NEW_FEE_VS_PP_AVG3M_ARPU_GROUP = '03) Downsell' THEN 1 ELSE 0 END) AS DOWNSELL_NSUB
      ,SUM(CASE WHEN PP2PO.NEW_FEE_VS_PP_AVG3M_ARPU_GROUP = '03) Downsell' THEN PP2PO.PKG_FEE ELSE 0 END) AS DOWNSELL_PP2PO_FEE_AMT
      ,SUM(CASE WHEN PP2PO.NEW_FEE_VS_PP_AVG3M_ARPU_GROUP = '03) Downsell' THEN PP2PO.AVG3M_ARPU ELSE 0 END) AS DOWNSELL_AVG3M_REV_AMT
      ,SUM(CASE WHEN PP2PO.NEW_FEE_VS_PP_AVG3M_ARPU_GROUP = '03) Downsell' THEN PP2PO.ARPU2FEE ELSE 0 END) AS DOWNSELL_ARPU2FEE_AMT
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM ${DB_AGG}.DAIL_PP2PO PP2PO
GROUP BY PP2PO.MNTH_ID
        ,PP2PO.PP2PO_DT
		,PP2PO.PP2PO_DAY_ID
        ,PP2PO.MTD_FLG
        ,PP2PO.ACCT_CLASS_NM
        ,PP2PO.AOU_BAND
        ,PP2PO.DEVICE_BUNDLE_FLG
        ,PP2PO.PP2PO_CHNL                       
        ,PP2PO.RTR_CD                        
        ,PP2PO.RTR_NM
        ,PP2PO.ZONE_EN
        ,PP2PO.PROVINCE_EN
        ,PP2PO.SWON_BY
        ,PP2PO.IN_OUT_FLG
        ,PP2PO.PKG_CODE
        ,PP2PO.PKG_NAME
        ,PP2PO.DATA_TYPE
        ,PP2PO.PKG_MAX_SPEED
        ,PP2PO.MAIN_VOICE_TYPE
;
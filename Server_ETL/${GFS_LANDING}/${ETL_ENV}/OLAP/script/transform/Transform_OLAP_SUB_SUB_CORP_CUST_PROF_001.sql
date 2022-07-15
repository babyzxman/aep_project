/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_CORP_CUST_PROF_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SUB_CORP_CUST_PROF
#  Team            :  BI
#
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA.CORP_CUST_PROF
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
#  1.0        Kanokwan R.        29-01-2021       Initial Version
#  2.0        Surasak C.         07-06-2022       AEP: Vertica Optimization
#  ---------------------------------------------------------------------
########################################################################*/

/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_PARTY_NAME
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_PARTY_NAME ON COMMIT PRESERVE ROWS AS 
SELECT   SAD.ACCT_ID AS ACCT_ID
        ,SAD.ACCT_TITLE_NAME AS ACCT_TITLE_NAME
        ,${DB_BASE}.secureaccess('Unicode',SAD.ACCT_FIRST_NAME) AS ACCT_FIRST_NAME
        ,${DB_BASE}.secureaccess('Unicode',SAD.ACCT_LAST_NAME)  AS ACCT_LAST_NAME

FROM ${DB_COMMON}.SUB_D_PROFILE_ACCOUNT_DAILY SAD

WHERE SAD.DAY_ID      = '${DATE_DATE}'::DATE
AND   SAD.ACCT_CLASS_CD IN ('C', 'S')
;

SELECT RELEASE_JVM_MEMORY();

/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_PARTY_NAME_1
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_PARTY_NAME_1 ON COMMIT PRESERVE ROWS AS 
SELECT   PARTY_NM.ACCT_ID AS ACCT_ID
        ,COALESCE(TRIM(PARTY_NM.ACCT_TITLE_NAME)||' ','')||COALESCE(TRIM(PARTY_NM.ACCT_FIRST_NAME),'')||COALESCE(' '||TRIM(PARTY_NM.ACCT_LAST_NAME),'') AS PARTY_NM  

FROM TEMP_PARTY_NAME PARTY_NM
;

/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_PARTY_NAME_2
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_PARTY_NAME_2 ON COMMIT PRESERVE ROWS AS 
SELECT   PARTY_NM_1.ACCT_ID AS ACCT_ID
        ,${DB_BASE}.secureprotect('Unicode',PARTY_NM_1.PARTY_NM) AS PARTY_NM  

FROM TEMP_PARTY_NAME_1 PARTY_NM_1
;

SELECT RELEASE_JVM_MEMORY();

/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_CORP_CUST_SB_NAME
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_CORP_CUST_SB_NAME ON COMMIT PRESERVE ROWS AS 
SELECT  SSD.SBSCRPN_ID            	AS SBSCRPN_ID
       ,SSD.PARTY_ID              	AS PARTY_ID
       ,SSD.SBSCRPN_TITLE_NM   		AS SBSCRPN_TITLE_NM                
       ,${DB_BASE}.secureaccess('Unicode',SSD.SBSCRPN_FIRST_NM) AS SBSCRPN_FIRST_NM                   
       ,${DB_BASE}.secureaccess('Unicode',SSD.SBSCRPN_LAST_NM)  AS SBSCRPN_LAST_NM                       
		
FROM    ${DB_COMMON}.SUB_D_PROFILE_SUBSCRIPTION_DAILY SSD  

WHERE    SSD.DAY_ID = '${DATE_DATE}'::DATE
;

SELECT RELEASE_JVM_MEMORY();

/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_CORP_CUST_SB_NAME_1
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_CORP_CUST_SB_NAME_1 ON COMMIT PRESERVE ROWS AS
SELECT  SSD.SBSCRPN_ID            	AS SBSCRPN_ID
       ,SSD.PARTY_ID              	AS PARTY_ID
       ,COALESCE(TRIM(SSD.SBSCRPN_TITLE_NM)||' ','')||COALESCE(TRIM(SSD.SBSCRPN_FIRST_NM),'')||COALESCE(' '||TRIM(SSD.SBSCRPN_LAST_NM),'') AS SB_CUST_NM  	   
		
FROM   TEMP_CORP_CUST_SB_NAME SSD  
;

/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_CORP_CUST_SB_NAME_2
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_CORP_CUST_SB_NAME_2 ON COMMIT PRESERVE ROWS AS
SELECT  SSD.SBSCRPN_ID            	AS SBSCRPN_ID
       ,SSD.PARTY_ID              	AS PARTY_ID
       ,${DB_BASE}.secureprotect('Unicode',SSD.SB_CUST_NM) AS SB_CUST_NM                   
		
FROM   TEMP_CORP_CUST_SB_NAME_1 SSD
;

SELECT RELEASE_JVM_MEMORY();

select analyze_statistics('${DB_COMMON}.SUB_D_PROFILE_ACCOUNT_DAILY');
select analyze_statistics('TEMP_PARTY_NAME_2');
select analyze_statistics('${DB_ODS}.DIM_CBS_DC_COLLECT_GROUP');
/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_PROFILE_ACCOUNT
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_PROFILE_ACCOUNT ON COMMIT PRESERVE ROWS AS 
SELECT  SAD.ACCT_ID                  AS ACCT_ID               ---dong change
       ,SAD.PARTY_ID                   AS PARTY_ID                ---dong change
       ,SAD.ACCT_TYPE_NM              AS ACCT_TYPE_NM             
       ,SAD.ACCT_STAT_CD 	      AS ACCT_STAT_CD			
       ,SAD.ACCT_STAT_NM              AS ACCT_STAT_NM             
       ,SAD.BILL_DAY                  AS BILL_DAY             
       ,SAD.ADDR_LINE1                AS ACCT_ADDR_NM 
       ,SAD.ADDR_LINE2                AS ACCT_ADDR_NM2   
       ,SAD.AMPHUR_DESC               AS ACCT_AMPHUR_NM            
       ,SAD.PROVINCE_DESC             AS ACCT_PROVNC_NM            
       ,SAD.COUNTRY_DESC              AS ACCT_CNTRY_NM             
       ,SAD.POSTCODE_CD               AS ACCT_POST_CD                 
       ,SAD.DUNNING_GROUP             AS ACCT_ARRRS_PLAN_CD        
       ,DC_GROUP.GROUP_NAME           AS ACCT_ARRRS_PLAN_NM         
       ,SAD.ACCT_CR_LMT_AMT           AS ACCT_CR_LMT_AMT      
       ,SAD.ACCT_SGST_CR_LMT_AMT      AS ACCT_SG_CR_LMT_AMT   
       ,SAD.ACCT_ADTN_CR_LMT_AMT      AS ACCT_ADD_CR_LMT_AMT
       ,SAD.SEG_NM 		      AS ACCT_GRADE_NM                                        
       ,SAD.BILL_DAY      	      AS COPR_GRP_BILL_DAY                   
       ,SAD.COMP_CD       	      AS COMP_CD
       ,SAD.COMP_SHRT_NM  	      AS COMP_SHRT_NM
       ,SAD.GRUP_CODE                 AS GRUP_CODE
       ,SB_NAME_2.PARTY_NM            AS PARTY_NM     
	   
FROM (select ACCT_ID, PARTY_ID, ACCT_TYPE_NM, ACCT_STAT_CD, ACCT_STAT_NM, BILL_DAY, ADDR_LINE1, ADDR_LINE2, AMPHUR_DESC, PROVINCE_DESC, COUNTRY_DESC, POSTCODE_CD, DUNNING_GROUP,
             ACCT_CR_LMT_AMT, ACCT_SGST_CR_LMT_AMT, ACCT_ADTN_CR_LMT_AMT, SEG_NM, COMP_CD, COMP_SHRT_NM, GRUP_CODE 
	  from ${DB_COMMON}.SUB_D_PROFILE_ACCOUNT_DAILY where DAY_ID = '${DATE_DATE}'::DATE AND ACCT_CLASS_CD IN ('C', 'S')) SAD

LEFT JOIN TEMP_PARTY_NAME_2 SB_NAME_2
ON        SAD.ACCT_ID = SB_NAME_2.ACCT_ID

LEFT JOIN (SELECT GROUP_CODE, GROUP_NAME 
           FROM ${DB_ODS}.DIM_CBS_DC_COLLECT_GROUP 
           WHERE FILE_DATE = ( SELECT MAX(FILE_DATE) 
                               FROM ${DB_ODS}.DIM_CBS_DC_COLLECT_GROUP
                               WHERE FILE_DATE <= DATE '${DATE_DATE}'
		    	               AND COMP_CD='20') 
		     AND COMP_CD='20'
           ) AS DC_GROUP
ON  SAD.DUNNING_GROUP = DC_GROUP.GROUP_CODE 
ORDER BY ACCT_ID,PARTY_ID                                                        
SEGMENTED BY HASH(ACCT_ID,PARTY_ID) ALL NODES;                             


/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_PROFILE_CUSTOMER
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_PROFILE_CUSTOMER ON COMMIT PRESERVE ROWS AS
SELECT  DISTINCT SCD.CUST_IDFCN_TYPE_CD     
       ,SCD.CUST_IDFCN_NUM         
       ,SCD.HOME_TEL                      
       ,SCD.HOME_FAX 				     
       ,SCD.OFFC_TEL  				         
       ,SCD.OFFC_FAX  				         
       ,SCD.EMAIL    				     
       ,SCD.ADDR_LINE1  AS LEGAL_ADDR_NM   
       ,SCD.ADDR_LINE2  AS LEGAL_ADDR_NM2	   
       ,SCD.AMPHUR_DESC               
       ,SCD.PROVINCE_DESC             
       ,SCD.COUNTRY_DESC              
       ,SCD.POSTCODE_CD 
       ,cast(SCD.ORG_PARTY_ID as int) as ORG_PARTY_ID        ----dong change 
       ,SCD.PARTY_ID 

FROM ${DB_COMMON}.SUB_D_PROFILE_CUSTOMER_PARTY_DAILY SCD 
WHERE SCD.DAY_ID = '${DATE_DATE}'::DATE ;

/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_MKT_SEG
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_MKT_SEG ON COMMIT PRESERVE ROWS AS 
SELECT  MS.SEG_GRP_CD                 AS ACCT_GRADE_CD 	   
       ,MS.SEG_SRC_ID                 AS ACCT_GRADE_SRC_CD
       ,MS.SEG_DESC                   AS ACCT_GRADE_DESC  
	   ,MS.SEG_NM                     AS SEG_NM
	   ,MS.SEG_ID                     AS SEG_ID
	   
FROM ( SELECT  SEG_GRP_CD 
              ,SEG_SRC_ID 
			  ,SEG_DESC   
			  ,SEG_NM     	
              ,SEG_ID			  
              ,ROW_NUMBER() OVER(PARTITION BY SEG_NM ORDER BY SEG_DTTM ASC) AS RN
			 
       FROM  ${DB_AGG}.MKT_SEG
	   WHERE REC_END_DT = TIMESTAMP '9999-12-31 23:59:59'
       AND   SEG_GRP_CD = 3 -- ACCT_GRDE
     ) MS	 
WHERE RN = 1 ;

/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_CORP_CUST_PROF
----------------------------------------------------------------*/
select analyze_statistics('${DB_COMMON}.CORP_D_MAST_CORP_GROUP');
select analyze_statistics('TEMP_PROFILE_ACCOUNT');
select analyze_statistics('TEMP_PROFILE_CUSTOMER');
select analyze_statistics('TEMP_MKT_SEG');

CREATE LOCAL TEMPORARY TABLE TEMP_CORP_CUST_PROF ON COMMIT PRESERVE ROWS AS 
SELECT  MCG.CORP_GRP_CD          	  AS CORP_GRP_CD
       ,SAD.PARTY_ID                  AS PARTY_ID
       ,SAD.PARTY_NM                  AS PARTY_NM  
	   --,SAD.SB_CUST_NM                AS SB_CUST_NM   
       ,MCG.CORP_START_DTTM      	  AS CORP_START_DTTM               
       ,SAD.ACCT_ID                   AS ACCT_ID
       ,SAD.ACCT_TYPE_NM              AS ACCT_TYPE_NM             
       ,SAD.ACCT_STAT_CD 			  AS ACCT_STAT_CD			
       ,SAD.ACCT_STAT_NM              AS ACCT_STAT_NM             
       ,SAD.BILL_DAY                  AS BILL_DAY
       ,SCD.CUST_IDFCN_TYPE_CD        AS IDFCN_TYPE_CD
       ,SCD.CUST_IDFCN_NUM            AS IDFCN_NUM
       ,SCD.HOME_TEL                  AS HOME_PHONE_NM          
       ,SCD.HOME_FAX 				  AS HOME_FAX_NM          
       ,SCD.OFFC_TEL  				  AS OFFC_TEL_NM              
       ,SCD.OFFC_FAX  				  AS OFFC_FAX_NM              
       ,SCD.EMAIL    				  AS EMAIL_ADDR           
       ,SCD.LEGAL_ADDR_NM             AS LEGAL_ADDR_NM	 
       ,SCD.LEGAL_ADDR_NM2            AS LEGAL_ADDR_NM2	   
       ,SCD.AMPHUR_DESC               AS LEGAL_AMPHUR_NM            
       ,SCD.PROVINCE_DESC             AS LEGAL_PROVNC_NM            
       ,SCD.COUNTRY_DESC              AS LEGAL_CNTRY_NM             
       ,SCD.POSTCODE_CD               AS LEGAL_POST_CD              
       ,SAD.ACCT_ADDR_NM              AS ACCT_ADDR_NM
       ,SAD.ACCT_ADDR_NM2             AS ACCT_ADDR_NM2 	   
       ,SAD.ACCT_AMPHUR_NM            AS ACCT_AMPHUR_NM            
       ,SAD.ACCT_PROVNC_NM            AS ACCT_PROVNC_NM            
       ,SAD.ACCT_CNTRY_NM             AS ACCT_CNTRY_NM             
       ,SAD.ACCT_POST_CD              AS ACCT_POST_CD                 
       ,SAD.ACCT_ARRRS_PLAN_CD        AS ACCT_ARRRS_PLAN_CD        
       ,SAD.ACCT_ARRRS_PLAN_NM        AS ACCT_ARRRS_PLAN_NM         
       ,SAD.ACCT_CR_LMT_AMT           AS ACCT_CR_LMT_AMT     
       ,SAD.ACCT_SG_CR_LMT_AMT        AS ACCT_SG_CR_LMT_AMT  
       ,SAD.ACCT_ADD_CR_LMT_AMT       AS ACCT_ADD_CR_LMT_AMT 
       ,SAD.ACCT_GRADE_NM             AS ACCT_GRADE_NM                          
       ,SAD.COPR_GRP_BILL_DAY         AS COPR_GRP_BILL_DAY                   
       ,SAD.COMP_CD                   AS COMP_CD
       ,SAD.COMP_SHRT_NM	          AS COMP_SHRT_NM	  
	   ,MS.ACCT_GRADE_CD 	          AS ACCT_GRADE_CD 	   
       ,MS.ACCT_GRADE_SRC_CD          AS ACCT_GRADE_SRC_CD
       ,MS.ACCT_GRADE_DESC            AS ACCT_GRADE_DESC  
        
FROM    (select CORP_GRP_CD, CORP_START_DTTM from ${DB_COMMON}.CORP_D_MAST_CORP_GROUP where BUSINESS_DATE = '${DATE_DATE}'::DATE) MCG 

INNER JOIN TEMP_PROFILE_ACCOUNT SAD 
ON      MCG.CORP_GRP_CD =  SAD.GRUP_CODE

LEFT JOIN TEMP_PROFILE_CUSTOMER SCD 
ON      MCG.CORP_GRP_CD = SCD.ORG_PARTY_ID
AND     SAD.PARTY_ID    = SCD.PARTY_ID 

LEFT JOIN TEMP_MKT_SEG MS
ON      SAD.ACCT_GRADE_NM = MS.SEG_NM 
ORDER BY ACCT_ID,PARTY_ID 
SEGMENTED BY HASH(ACCT_ID,PARTY_ID) ALL NODES;   


/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_PROFILE_SUBSCRIPTION
----------------------------------------------------------------*/
--10m58s not see analyze,not clear jvm
--6m20s analyze,not clear jvm  
--13m34s analyze,clear jvm
---สรุปว่า ควรจะ analyze table ก่อนรันโดยอาจจะฝังโค้ดเข้าไป
select analyze_statistics('${DB_COMMON}.SUB_D_PROFILE_SUBSCRIPTION_DAILY');
select analyze_statistics('TEMP_CORP_CUST_SB_NAME_2');
select analyze_statistics('${DB_BASE}.DWR_CCB_CS_SUBR_PCN');
select analyze_statistics('dtpvto.dim_ccb_rd_bill_prdt');

CREATE LOCAL TEMPORARY TABLE TEMP_PROFILE_SUBSCRIPTION ON COMMIT PRESERVE ROWS AS 
SELECT  SSD.SBSCRPN_ID            	AS SBSCRPN_ID
       ,SSD.SWTCH_ON_DT          	AS SWTCH_ON_DT
       ,SSD.SWTCH_OFF_DT		    AS SWTCH_OFF_DT
       ,SSD.SBSCRPN_TITLE_NM   		AS SB_CUST_TITLE                
       ,SSD.SBSCRPN_FIRST_NM   		AS SB_CUST_FN                   
       ,SSD.SBSCRPN_LAST_NM    		AS SB_CUST_LN                   
       ,SSD.SBSCRPN_CLASS_CD        AS SBSCRPN_CLASS_CD         
       ,SSD.SBSCRPN_CLASS_NM     	AS SBSCRPN_CLASS_NM           
       ,SSD.SBSCRPN_STAT_CD       	AS SBSCRPN_STAT_TYPE_CD       
       ,SSD.SBSCRPN_STAT_NM       	AS SBSCRPN_STAT_TYPE_NM       
       ,SSD.SWTCH_ON_RSN_CD         AS SBSCRPN_STAT_RSN_CD
       ,SSD.SWTCH_ON_RSN_TYPE_CD    AS SBSCRPN_STAT_RSN_TYPE_CD
       ,SSD.MSISDN                  AS SUBR_NUMB
       ,SSD.CURR_PKG_ID             AS OFFER_ID              
       ,SSD.DLR_CD                  AS SB_DEAL_CD                                            
       ,SSD.IMEI             		AS IMEI_NUM
       ,SSD.IMEI_RNG         		AS IMEI_RNG                         
       ,SSD.SIM_SRL_NUM      		AS SIM_INSTC_ID                     
       ,SSD.IMSI_NUM              	AS IMSI_NUM                             
       ,SSD.PARTY_ID              	AS PARTY_ID
       ,SUBR.HRDW_NUMB              AS PCN_HNDST_ID
       ,SUBR.BLPD_CODE              AS PROD_ID
       ,MAPP.PROD_NM                AS PROD_NM
	   ,SB_NAME.SB_CUST_NM          AS SB_CUST_NM  
      
		
FROM    (select SBSCRPN_ID, SWTCH_ON_DT, SWTCH_OFF_DT,SBSCRPN_TITLE_NM, SBSCRPN_FIRST_NM, SBSCRPN_LAST_NM, SBSCRPN_CLASS_CD, SBSCRPN_CLASS_NM, SBSCRPN_STAT_CD, SBSCRPN_STAT_NM, 
         SWTCH_ON_RSN_CD, SWTCH_ON_RSN_TYPE_CD, MSISDN, CURR_PKG_ID, DLR_CD, IMEI, IMEI_RNG, SIM_SRL_NUM, IMSI_NUM, PARTY_ID 
		 from ${DB_COMMON}.SUB_D_PROFILE_SUBSCRIPTION_DAILY where DAY_ID = '${DATE_DATE}'::DATE) SSD  

LEFT JOIN TEMP_CORP_CUST_SB_NAME_2 SB_NAME
ON        SSD.SBSCRPN_ID  = SB_NAME.SBSCRPN_ID
AND       SSD.PARTY_ID    = SB_NAME.PARTY_ID

LEFT JOIN ${DB_BASE}.DWR_CCB_CS_SUBR_PCN SUBR
ON        SUBR.SBSCRPN_ID = SSD.SBSCRPN_ID

LEFT JOIN ${DB_AGG}.MAPP_BILL_PROD MAPP
ON        SUBR.BLPD_CODE = MAPP.PROD_ID 

ORDER BY PARTY_ID                                                        
SEGMENTED BY HASH(PARTY_ID) ALL NODES KSAFE 1;                            

/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_CORP_CUST_PROF_T1
----------------------------------------------------------------*/
select analyze_statistics('TEMP_CORP_CUST_PROF');
select analyze_statistics('TEMP_PROFILE_SUBSCRIPTION');

DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_CORP_CUST_PROF_T1;

CREATE TABLE ${DB_STAGE}.TEMP_CORP_CUST_PROF_T1 AS 
SELECT  CUST_PROF.*
       ,SSD.SBSCRPN_ID           AS SBSCRPN_ID
	   ,CASE WHEN CUST_PROF.CORP_START_DTTM < SSD.SWTCH_ON_DT THEN CUST_PROF.CORP_START_DTTM ELSE SSD.SWTCH_ON_DT END AS CREATED_DT 
       ,SSD.SWTCH_ON_DT 		 AS SWTCH_ON_DT
       ,SSD.SWTCH_OFF_DT 		 AS SWTCH_OFF_DT
       ,SSD.SB_CUST_TITLE 		 AS SB_CUST_TITLE                
       ,SSD.SB_CUST_FN 			 AS SB_CUST_FN                   
       ,SSD.SB_CUST_LN 			 AS SB_CUST_LN                     
       ,SSD.SBSCRPN_CLASS_CD 	 AS SBSCRPN_CLASS_CD         
       ,SSD.SBSCRPN_CLASS_NM 	 AS SBSCRPN_CLASS_NM           
       ,SSD.SBSCRPN_STAT_TYPE_CD AS SBSCRPN_STAT_TYPE_CD       
       ,SSD.SBSCRPN_STAT_TYPE_NM AS SBSCRPN_STAT_TYPE_NM       
       ,SSD.SBSCRPN_STAT_RSN_CD  AS SBSCRPN_STAT_RSN_CD
       ,SSD.SBSCRPN_STAT_RSN_TYPE_CD AS SBSCRPN_STAT_RSN_TYPE_CD
       ,SSD.SUBR_NUMB 			 AS SUBR_NUMB
       ,SSD.OFFER_ID 			 AS OFFER_ID              
       ,SSD.SB_DEAL_CD 			 AS SB_DEAL_CD                                            
       ,SSD.IMEI_NUM 			 AS IMEI_NUM
       ,SSD.IMEI_RNG 			 AS IMEI_RNG                         
       ,SSD.SIM_INSTC_ID 		 AS SIM_INSTC_ID                     
       ,SSD.IMSI_NUM 			 AS IMSI_NUM                             
       ,SSD.PCN_HNDST_ID         AS PCN_HNDST_ID
       ,SSD.PROD_ID              AS PROD_ID
       ,SSD.PROD_NM              AS PROD_NM 
	   ,SSD.SB_CUST_NM           AS SB_CUST_NM
		
FROM    TEMP_CORP_CUST_PROF CUST_PROF

LEFT JOIN TEMP_PROFILE_SUBSCRIPTION SSD 
ON      CUST_PROF.PARTY_ID = SSD.PARTY_ID 
ORDER BY ACCT_ID,PARTY_ID 
SEGMENTED BY HASH(ACCT_ID,PARTY_ID) ALL NODES;

DROP TABLE IF EXISTS TEMP_PARTY_NAME ;          
DROP TABLE IF EXISTS TEMP_PARTY_NAME_1 ;        
DROP TABLE IF EXISTS TEMP_PARTY_NAME_2 ;       
DROP TABLE IF EXISTS TEMP_CORP_CUST_SB_NAME ;  
DROP TABLE IF EXISTS TEMP_CORP_CUST_SB_NAME_1 ;
DROP TABLE IF EXISTS TEMP_CORP_CUST_SB_NAME_2 ;
DROP TABLE IF EXISTS TEMP_PROFILE_ACCOUNT ;
DROP TABLE IF EXISTS TEMP_PROFILE_CUSTOMER ;
DROP TABLE IF EXISTS TEMP_MKT_SEG ;
DROP TABLE IF EXISTS TEMP_CORP_CUST_PROF ;
DROP TABLE IF EXISTS TEMP_PROFILE_SUBSCRIPTION ;
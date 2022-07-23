/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_CORP_CUST_PROF_002.sql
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
#  2.0        Surasak C.         26-07-2022       AEP: Vertica Optimization
#  ---------------------------------------------------------------------
########################################################################*/

/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_CORP_CUST_PROF_T2
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_CORP_CUST_PROF_T2 ON COMMIT PRESERVE ROWS AS 
select * from 
(SELECT CUST_PROF_T1.*
      ,CCDM.SCND_TITL                AS SB_SEC_CUST_PREFX           -- Secondary Customer Title
      ,CCDM.SCND_FRST_NAME           AS SB_SEC_CUST_FN              -- Secondary Customer First name
      ,CCDM.SCND_LAST_NAME           AS SB_SEC_CUST_LN              -- Secondary Customer Last name
      ,CCDM.SCND_CUST_NUMB           AS ACCT_SEC_CUST_NUM  
	  --,CCDM.CUST_NUMB                AS ACCT_SEC_CUST_NUM                                                                             
      ,CCDM.SCND_LANG                AS SB_SEC_CUST_LANG_CD
      ,CASE WHEN CCDM.SCND_LANG  = 'T' THEN 'Thai' 
            WHEN CCDM.SCND_LANG  = 'E' THEN 'English' 
	        ELSE '' END AS SB_SEC_CUST_LANG_DESC		 	  
      ,COALESCE(CDAH.ADDR_LINE1,'') ||' '|| COALESCE(CDAH.ADDR_LINE2,'') AS ACCT_SEC_LEGAL_ADDR  
      ,CDAH.AMPR_NM                  AS ACCT_SEC_LEGAL_AMPHUR_NM
      ,CDAH.PVNC_NM                  AS ACCT_SEC_LEGAL_PROVNC_NM
      ,CDAH.CNTRY_NM                 AS ACCT_SEC_LEGAL_CNTRY_NM                                
      ,CDAH.PSTL_CD                  AS ACCT_SEC_LEGAL_POST_CD                                 
      ,COALESCE(ADAH.ADDR_LINE1,'') ||' '|| COALESCE(ADAH.ADDR_LINE2,'') AS ACCT_SEC_MAIL_ADDR   
      ,ADAH.AMPR_NM                  AS ACCT_SEC_MAIL_AMPHUR_NM
      ,ADAH.PVNC_NM                  AS ACCT_SEC_MAIL_PROVNC_NM
      ,ADAH.CNTRY_NM                 AS ACCT_SEC_MAIL_CNTRY_NM                                 
      ,ADAH.PSTL_CD                  AS ACCT_SEC_MAIL_POST_CD       
        
FROM    ${DB_STAGE}.TEMP_CORP_CUST_PROF_T1 CUST_PROF_T1 

LEFT JOIN ${DB_BASE}.DWR_CCB_CS_DUAL_MAST CCDM 
ON   CCDM.CUST_NUMB  = CUST_PROF_T1.ACCT_ID
AND  CCDM.SBSCRPN_ID = CUST_PROF_T1.SBSCRPN_ID

LEFT JOIN ${DB_BASE}.DWR_CUSTOMER_PARTY_DUAL_ADDR_HIST CDAH 
ON   CDAH.ACCT_ID = CUST_PROF_T1.ACCT_ID
AND  CDAH.RCRD_STRT_DT <= CAST('${DATE_DATE}'||' 23:59:59' AS TIMESTAMP(0))
AND  CDAH.RCRD_END_DT  >= CAST('${DATE_DATE}'||' 23:59:59' AS TIMESTAMP(0))

LEFT JOIN ${DB_BASE}.DWR_ACCT_DUAL_BILLING_ADDR_HIST ADAH  
ON   ADAH.ACCT_ID = CUST_PROF_T1.ACCT_ID
AND  ADAH.RCRD_STRT_DT <= CAST('${DATE_DATE}'||' 23:59:59' AS TIMESTAMP(0))
AND  ADAH.RCRD_END_DT  >= CAST('${DATE_DATE}'||' 23:59:59' AS TIMESTAMP(0))
)PROF_T2 
order by ACCT_ID, SUBR_NUMB 
segmented by hash(ACCT_ID, SUBR_NUMB) ALL NODES
;


/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_TS_SUBSCREDIT
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_TS_SUBSCREDIT ON COMMIT PRESERVE ROWS AS 
select * from 
SELECT  CAST(ACC.ACCOUNTCODE as int) AS CUST_NUMB                              
       ,NUM.SERVICENUMBER AS SUBR_NUMB
	   ,CAST(SUBCR.APPLYTIME  AS DATE) AS APPLYTIME 
       ,CAST(SUBCR.EXPIRETIME AS DATE) AS EXPIRETIME
       ,COALESCE(SUBCR.CREDITAMOUNT/10000,0) AS SBSCRPN_IR_CR_LMT_AMT	
       
																 
FROM  ${DB_BASE}.DWR_CBS_TS_SUBSCREDIT SUBCR


    -----------------------------------------------
        /*  Find  ACCOUNT_CODE AS CUST_NUMB */
	 
INNER JOIN ${DB_ODS}.DWO_CBS_BMP_CBE_SUBSCR  MACC  -- USERMAINACCT
ON  SUBCR.SUBSCRIBERKEY = MACC.SUBSCRIBERKEY
AND MACC.APPLYTIME <= '${DATE_DATE} 23:59:59'::TIMESTAMP
AND '${DATE_DATE} 23:59:59'::TIMESTAMP  < MACC.EXPIRETIME
AND MACC.FILE_DATE = '${NEXT_DATE_DATE}'
	
INNER JOIN  ${DB_ODS}.DWO_CBS_ACCOUNT ACC
ON  MACC.USERMAINACCT = ACC.ACCOUNTKEY
AND ACC.APPLYTIME <= '${DATE_DATE} 23:59:59'::TIMESTAMP
AND ACC.EXPIRETIME > '${DATE_DATE} 23:59:59'::TIMESTAMP
AND ACC.COMP_CD='20'
AND ACC.FILE_DATE = '${NEXT_DATE_DATE}'
    -----------------------------------------------
       /*  Find  SERVICENUMBER  AS SUBR_NUMB */	
	
INNER JOIN  ${DB_ODS}.DIM_CBS_NUMSERVICE NUM
ON  SUBCR.SUBSCRIBERKEY = NUM.SUBSCRIBERKEY
AND NUM.APPLYTIME <= '${DATE_DATE} 23:59:59'::TIMESTAMP
AND NUM.EXPIRETIME > '${DATE_DATE} 23:59:59'::TIMESTAMP
AND NUM.COMP_CD ='20'
AND NUM.FILE_DATE = '${NEXT_DATE_DATE}'

WHERE   SUBCR.CREDITTYPE = '3811'  
AND     SUBCR.RESERVE1 = '4001'
AND     SUBCR.APPLYTIME  <= CAST('${DATE_DATE}'||' 23:59:59' AS TIMESTAMP(0))
AND     SUBCR.EXPIRETIME >= CAST('${DATE_DATE}'||' 23:59:59' AS TIMESTAMP(0))

LIMIT 1 OVER (PARTITION BY NUM.SUBSCRIBERKEY ORDER BY NUM.APPLYTIME DESC))SUBSCREDIT 
order by CUST_NUMB, SUBR_NUMB 
segmented by hash(CUST_NUMB, SUBR_NUMB) ALL NODES;
;

/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_CORP_CUST_PROF_T3
----------------------------------------------------------------*/
create projection IF NOT EXISTS ${DB_BASE}.DWR_ACCT_DUNNING_GROUP_HIST_2 as 
select ACCT_ID, DUNNING_GROUP_CODE, RCRD_STRT_DT, RCRD_END_DT
from ${DB_BASE}.DWR_ACCT_DUNNING_GROUP_HIST 
order by ACCT_ID, DUNNING_GROUP_CODE 
segmented by hash(ACCT_ID, DUNNING_GROUP_CODE) ALL NODES;

select analyze_statistics('TEMP_CORP_CUST_PROF_T2');
select analyze_statistics('TEMP_TS_SUBSCREDIT');
select refresh('${DB_BASE}.DWR_ACCT_DUNNING_GROUP_HIST');
select analyze_statistics('${DB_BASE}.DWR_ACCT_DUNNING_GROUP_HIST');


CREATE LOCAL TEMPORARY TABLE TEMP_CORP_CUST_PROF_T3 ON COMMIT PRESERVE ROWS AS 
select * from  
(SELECT CUST_PROF_T2.*
	   ,SUBCR.SBSCRPN_IR_CR_LMT_AMT AS SBSCRPN_IR_CR_LMT_AMT
	   ,SUBCR.APPLYTIME AS SB_ADD_CR_LMT_START_DT
	   ,SUBCR.EXPIRETIME AS SB_ADD_CR_LMT_END_DT
	   ,CASE WHEN '${DATE_DATE}'::DATE BETWEEN ADGH.RCRD_STRT_DT AND ADGH.RCRD_END_DT THEN 'Active' 
	         ELSE 'Inactive' END AS ACCT_ARRRS_STAT_NM  
		
FROM    TEMP_CORP_CUST_PROF_T2 CUST_PROF_T2

LEFT JOIN TEMP_TS_SUBSCREDIT SUBCR 
ON        SUBCR.CUST_NUMB = CUST_PROF_T2.ACCT_ID
AND       SUBCR.SUBR_NUMB = CUST_PROF_T2.SUBR_NUMB

LEFT JOIN ${DB_BASE}.DWR_ACCT_DUNNING_GROUP_HIST ADGH 
ON        ADGH.ACCT_ID = CUST_PROF_T2.ACCT_ID
AND       ADGH.DUNNING_GROUP_CODE = CUST_PROF_T2.ACCT_ARRRS_PLAN_CD
AND       ADGH.RCRD_STRT_DT <= CAST('${DATE_DATE}'||' 23:59:59' AS TIMESTAMP(0))
AND       ADGH.RCRD_END_DT  >= CAST('${DATE_DATE}'||' 23:59:59' AS TIMESTAMP(0)))PROF_T3 
ORDER BY CORP_GRP_CD
SEGMENTED BY HASH(CORP_GRP_CD) ALL NODES;

DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_CORP_CUST_PROF_T1;
DROP TABLE IF EXISTS TEMP_CORP_CUST_PROF_T2 ;
DROP TABLE IF EXISTS TEMP_TS_SUBSCREDIT ;

-----------------------------------------------------------------------------------------
-- FOR POPULATING WTH_SRVC_FLG (Withholding Tax)
-----------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE ACCT_WTH_SRVC ON COMMIT PRESERVE ROWS AS 
SELECT   TRIM(SPLIT_PART(GROUPCUSTOMERCODE,'_',2)) AS GRP_CD
        ,MAX(CASE WHEN WHTSERVICEFLAG = '1' THEN 'Y' ELSE 'N' END ) AS  WTH_SRVC_FLG
	 
FROM  ${DB_BASE}.DWR_CBS_BLL_TS_GROUPCUSTOMER_HIST
WHERE SPLIT_PART(GROUPCUSTOMERCODE,'_',1)  = 'OGC' 
AND  DATE '${DATE_DATE}' BETWEEN APPLYTIME AND EXPIRETIME
AND  DATE '${DATE_DATE}' BETWEEN RCRD_STRT_DT AND RCRD_END_DT
AND  COMP_CD ='20'   --- DTN
GROUP BY 1;

/* -------------------------------------------------------------
 --TEMPORARY TABLE => TEMP_CORP_CUST_SB_LEASING
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_CORP_CUST_SB_LEASING ON COMMIT PRESERVE ROWS AS 
SELECT * 
FROM (  SELECT   CS_LEAS.LEAS_DESC   AS LEASING_DESC 
        	   ,CASE WHEN SUBR_PCN.LEAS_CODE = '501' THEN '729747'
                     WHEN SUBR_PCN.LEAS_CODE = '502' THEN '729748'
                     WHEN SUBR_PCN.LEAS_CODE = '503' THEN '729749'
        			 WHEN SUBR_PCN.LEAS_CODE = '504' THEN '729750'
        			 WHEN SUBR_PCN.LEAS_CODE = '505' THEN '729751'
        			 WHEN SUBR_PCN.LEAS_CODE = '506' THEN '5691804'
        			 WHEN SUBR_PCN.LEAS_CODE = '507' THEN '5695312'
                END AS LEASING_CD	   
               ,SUBR_PCN.CUST_NUMB  AS CUST_NUMB
        	   ,SUBR_PCN.SBSCRPN_ID AS SBSCRPN_ID
               ,CAST(SUBR_PCN.LEAS_STRT_DATE AS TIMESTAMP(0)) AS LEASING_START_DT
               ,CASE WHEN SUBR_PCN.LEAS_EXPR_DATE IS NULL 
                     THEN CAST ('9999-12-31 23:59:59' AS TIMESTAMP (0))
                     ELSE CAST(CAST(SUBR_PCN.LEAS_EXPR_DATE AS DATE)||' '||'23:59:59' AS TIMESTAMP(0)) 
                END AS LEASING_EXPR_DT
				--,SUBR_PCN.TITL         AS SB_SEC_CUST_PREFX
				--,SUBR_PCN.FRST_NAME    AS SB_SEC_CUST_FN   
				--,SUBR_PCN.LAST_NAME    AS SB_SEC_CUST_LN   
				        
        FROM ${DB_BASE}.DWR_CCB_CS_SUBR_PCN SUBR_PCN
        
        LEFT OUTER JOIN ${DB_ODS}.DIM_CCB_CS_LEAS CS_LEAS
        ON  SUBR_PCN.LEAS_CODE = CS_LEAS.LEAS_CODE
        AND CS_LEAS.FILE_DATE  = '${DATE_DATE}'::DATE
        
        WHERE SUBR_PCN.LEAS_CODE IS NOT NULL
        AND SUBR_PCN.LEAS_CODE IN ('501','502','503','504','505','506','507')
     ) AS LEAS
WHERE LEAS.LEASING_START_DT <= CAST('${DATE_DATE}'||' 23:59:59' AS TIMESTAMP(0))
AND   LEAS.LEASING_EXPR_DT  >= CAST('${DATE_DATE}'||' 23:59:59' AS TIMESTAMP(0))
;

/* -------------------------------------------------------------
 --Insert/Update => CORP_CUST_PROF
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
(CORP_GRP_CD
,PARTY_ID
,PARTY_NM
,CREATED_DT
,SBSCRPN_ID
,SWTCH_ON_DT
,SWTCH_OFF_DT
,SB_CUST_TITLE                                   
,SB_CUST_FN                                      
,SB_CUST_LN                                      
,SB_CUST_NM                                      
,SBSCRPN_CLASS_CD                                
,SBSCRPN_CLASS_NM                                
,SBSCRPN_STAT_TYPE_CD                            
,SBSCRPN_STAT_TYPE_NM                            
,SBSCRPN_STAT_RSN_CD
,SBSCRPN_STAT_RSN_TYPE_CD
,SBSCRPN_STAT_RSN_SRC_CD
,SB_ADD_CR_LMT_START_DT                          
,SB_ADD_CR_LMT_END_DT                            
,SB_LAST_INV_DT                                  
,SB_NEXT_INV_DT                                  
,PROD_ID
,PROD_NM
,ACCS_METH_ID
,SUBR_NUMB
,ACCT_ID
,COMP_CD
,COMP_SHRT_NM
,ACCT_TYPE_NM                                    
,ACCT_STAT_CD
,ACCT_STAT_NM                                    
,BILL_DAY
,IDFCN_TYPE_CD
,IDFCN_NUM
,HOME_PHONE_NM                                   
,HOME_FAX_NM                                     
,OFFC_TEL_NM                                     
,OFFC_FAX_NM                                     
,EMAIL_ADDR                                      
,LEGAL_ADDR_NM
,LEGAL_ADDR_NM2                                   
,LEGAL_AMPHUR_NM                                 
,LEGAL_PROVNC_NM                                 
,LEGAL_CNTRY_NM                                  
,LEGAL_POST_CD                                   
,ACCT_ADDR_NM
,ACCT_ADDR_NM2                                    
,ACCT_AMPHUR_NM                                  
,ACCT_PROVNC_NM                                  
,ACCT_CNTRY_NM                                   
,ACCT_POST_CD                                    
,SBSCRPN_IR_CR_LMT_AMT                           
,ACCT_ARRRS_PLAN_CD                              
,ACCT_ARRRS_PLAN_NM                              
,ACCT_ARRRS_STAT_NM                              
,ACCT_NEXT_COLLCT_EVENT_DT
,ACCT_CR_LMT_PLAN_CD
,ACCT_CR_LMT_PLAN_NM
,ACCT_CR_LMT_STAT_NM                             
,ACCT_CR_LMT_AMT                                 
,ACCT_SG_CR_LMT_AMT                              
,ACCT_ADD_CR_LMT_AMT                             
,ACCT_LST_AR_DT                                  
,ACCT_LST_AR_STAGE_CD                            
,ACCT_LST_AR_STAGE_NM                            
,ACCT_LST_CR_DT                                  
,ACCT_LST_CR_STAGE_CD                            
,ACCT_LST_CR_STAGE_NM                            
,ACCT_NEXT_INV_DT                                
,ACCT_NXT_CR_DT                                  
,ACCT_FUTURE_CR_DT                               
,NO_DAY_NXT_CR_DT
,NXT_CR_LMT_PLAN_STEP_NUM
,NXT_CR_LMT_PLAN_STEP_NM
,NXT_CR_LMT_STAT_CD
,NXT_CR_LMT_PLAN_CD
,ACCT_GRADE_CD                                   
,ACCT_GRADE_NM                                   
,ACCT_GRADE_SRC_CD
,ACCT_GRADE_DESC
,OFFER_ID                                        
,SB_DEAL_CD                                      
,ACCT_SEC_CUST_NUM                               
,SB_SEC_CUST_PREFX                               
,SB_SEC_CUST_FN                                  
,SB_SEC_CUST_LN                                  
,SB_SEC_CUST_LANG_CD                             
,SB_SEC_CUST_LANG_DESC                           
,ACCT_SEC_LEGAL_ADDR                             
,ACCT_SEC_LEGAL_CNTRY_NM                         
,ACCT_SEC_LEGAL_POST_CD                          
,ACCT_SEC_MAIL_ADDR                              
,ACCT_SEC_MAIL_CNTRY_NM                          
,ACCT_SEC_MAIL_POST_CD                           
,DEMOG_CD
,SB_E1_TYPE_CD                                   
,SB_E1_TYPE_DESC                                 
,AMPS_HNDST_ID
,PCN_HNDST_ID
,IMEI_NUM
,IMEI_RNG                                        
,SIM_INSTC_ID                                    
,IMSI_NUM                                        
,LEASING_CD                                      
,LEASING_DESC                                    
,LEASING_START_DT                                
,LEASING_EXPR_DT                                 
,COPR_GRP_BILL_DAY
,LEGAL_TMBN_NM
,ACCT_TMBN_NM  
,ACCT_SEC_LEGAL_TMBN_NM
,ACCT_SEC_LEGAL_AMPHUR_NM
,ACCT_SEC_LEGAL_PROVNC_NM    
,ACCT_SEC_MAIL_TMBN_NM
,ACCT_SEC_MAIL_AMPHUR_NM
,ACCT_SEC_MAIL_PROVNC_NM                  
,WTH_SRVC_FLG
,EDW_PROD_ID
,EDW_SIM_INSTC_ID
,EDW_SBSCRPN_STAT_RSN_CD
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
SELECT  CAST(CUST_PROF_T3.CORP_GRP_CD AS varchar(30)) AS CORP_GRP_CD
       ,CUST_PROF_T3.PARTY_ID                  AS PARTY_ID
       ,CUST_PROF_T3.PARTY_NM                  AS PARTY_NM
       ,CUST_PROF_T3.CREATED_DT      	       AS CREATED_DT
       ,CUST_PROF_T3.SBSCRPN_ID            	   AS SBSCRPN_ID
       ,CUST_PROF_T3.SWTCH_ON_DT               AS SWTCH_ON_DT
       ,CUST_PROF_T3.SWTCH_OFF_DT		       AS SWTCH_OFF_DT
------ Add Field Subscription Name -----
       ,CUST_PROF_T3.SB_CUST_TITLE 	           AS SB_CUST_TITLE                -- Customer Title
       ,CUST_PROF_T3.SB_CUST_FN       	       AS SB_CUST_FN                   -- Customer First Name
       ,CUST_PROF_T3.SB_CUST_LN       	       AS SB_CUST_LN                   -- Customer Last Name
       ,CUST_PROF_T3.SB_CUST_NM                AS SB_CUST_NM                   -- Customer Name
------ Add Field Subscription Type and Status -----
       ,CUST_PROF_T3.SBSCRPN_CLASS_CD          AS SBSCRPN_CLASS_CD             -- Subscriber Type Cd
       ,CUST_PROF_T3.SBSCRPN_CLASS_NM          AS SBSCRPN_CLASS_NM             -- Subscriber Type Name
       ,CUST_PROF_T3.SBSCRPN_STAT_TYPE_CD      AS SBSCRPN_STAT_TYPE_CD         -- Subscriber Status Code
       ,CUST_PROF_T3.SBSCRPN_STAT_TYPE_NM      AS SBSCRPN_STAT_TYPE_NM         -- Subscriber Status Name
       ,CUST_PROF_T3.SBSCRPN_STAT_RSN_CD       AS SBSCRPN_STAT_RSN_CD
       ,CUST_PROF_T3.SBSCRPN_STAT_RSN_TYPE_CD  AS SBSCRPN_STAT_RSN_TYPE_CD
       ,CUST_PROF_T3.SBSCRPN_STAT_RSN_CD       AS SBSCRPN_STAT_RSN_SRC_CD
------ Add Field Subscription Additional Credit Limit Date -----
       ,CUST_PROF_T3.SB_ADD_CR_LMT_START_DT    AS SB_ADD_CR_LMT_START_DT       -- Subscriber Additional Credit Limit Start Date
       ,CUST_PROF_T3.SB_ADD_CR_LMT_END_DT      AS SB_ADD_CR_LMT_END_DT         -- Subscriber Additional Credit Limit End Date
------ Add Field Subscription Invoice Date -----
       ,NULL                                   AS SB_LAST_INV_DT               -- Last invoice date
       ,NULL                                   AS SB_NEXT_INV_DT               -- Next invoice date
       ,CUST_PROF_T3.PROD_ID                   AS PROD_ID
       ,CUST_PROF_T3.PROD_NM                   AS PROD_NM
       ,CUST_PROF_T3.SUBR_NUMB                 AS ACCS_METH_ID
       ,CUST_PROF_T3.SUBR_NUMB                 AS SUBR_NUMB
       ,CUST_PROF_T3.ACCT_ID                   AS ACCT_ID
       ,CUST_PROF_T3.COMP_CD 		           AS COMP_CD                      -- Corporate Group Bill Day
       ,CUST_PROF_T3.COMP_SHRT_NM 		       AS COMP_SHRT_NM                 -- Corporate Group Bill Day
       ,CUST_PROF_T3.ACCT_TYPE_NM              AS ACCT_TYPE_NM                 -- Add join for ACCT_TYPE_NAME
       ,CUST_PROF_T3.ACCT_STAT_CD	           AS ACCT_STAT_CD			      
       ,CUST_PROF_T3.ACCT_STAT_NM              AS ACCT_STAT_NM                 -- Account Status Name
       ,CUST_PROF_T3.BILL_DAY                  AS BILL_DAY
       ,CUST_PROF_T3.IDFCN_TYPE_CD             AS IDFCN_TYPE_CD
       ,CUST_PROF_T3.IDFCN_NUM                 AS IDFCN_NUM
------ Add Field Account Profile ------
       ,CUST_PROF_T3.HOME_PHONE_NM             AS HOME_PHONE_NM               -- Customer Home Telephone Number
       ,CUST_PROF_T3.HOME_FAX_NM   		       AS HOME_FAX_NM                 -- Customer Home Fax Number
       ,CUST_PROF_T3.OFFC_TEL_NM   	           AS OFFC_TEL_NM                 -- Customer Office Telephone Number
       ,CUST_PROF_T3.OFFC_FAX_NM   	           AS OFFC_FAX_NM                 -- Customer Office Fax Number
       ,CUST_PROF_T3.EMAIL_ADDR    	           AS EMAIL_ADDR                  -- Customer E-Mail Address
       ,CUST_PROF_T3.LEGAL_ADDR_NM 		       AS LEGAL_ADDR_NM               -- Customer Legal Address Name
       ,CUST_PROF_T3.LEGAL_ADDR_NM2 		   AS LEGAL_ADDR_NM2 	          -- Customer Legal Address Name
       ,CUST_PROF_T3.LEGAL_AMPHUR_NM           AS LEGAL_AMPHUR_NM             -- Customer Legal Amphure Name
       ,CUST_PROF_T3.LEGAL_PROVNC_NM           AS LEGAL_PROVNC_NM             -- Customer Legal Province Name
       ,CUST_PROF_T3.LEGAL_CNTRY_NM            AS LEGAL_CNTRY_NM              -- Customer Legal Country Name
       ,CUST_PROF_T3.LEGAL_POST_CD             AS LEGAL_POST_CD               -- Customer Legal Post Code
       ,CUST_PROF_T3.ACCT_ADDR_NM              AS ACCT_ADDR_NM                -- Account Address Name
       ,CUST_PROF_T3.ACCT_ADDR_NM2             AS ACCT_ADDR_NM2 	          -- Account Address Name
       ,CUST_PROF_T3.ACCT_AMPHUR_NM            AS ACCT_AMPHUR_NM              -- Account Amphure Name
       ,CUST_PROF_T3.ACCT_PROVNC_NM            AS ACCT_PROVNC_NM              -- Account Province Name
       ,CUST_PROF_T3.ACCT_CNTRY_NM             AS ACCT_CNTRY_NM               -- Account Country Name
       ,CUST_PROF_T3.ACCT_POST_CD              AS ACCT_POST_CD                -- Account Post Code
       ,CUST_PROF_T3.SBSCRPN_IR_CR_LMT_AMT     AS SBSCRPN_IR_CR_LMT_AMT       -- Subscriber IR Credit Limit Amount
------ Add Field Arrear Plan and Credit Limit ------
       ,CUST_PROF_T3.ACCT_ARRRS_PLAN_CD        AS ACCT_ARRRS_PLAN_CD          -- Arrears Plan for Account
       ,CUST_PROF_T3.ACCT_ARRRS_PLAN_NM        AS ACCT_ARRRS_PLAN_NM          -- Account Arrears Plan Name
       ,CUST_PROF_T3.ACCT_ARRRS_STAT_NM        AS ACCT_ARRRS_STAT_NM          -- Account Arrear Status
       ,NULL                                   AS ACCT_NEXT_COLLCT_EVENT_DT
------ Account Arrears Action Next Process Date
       ,NULL                                   AS ACCT_CR_LMT_PLAN_CD
       ,NULL                                   AS ACCT_CR_LMT_PLAN_NM
       ,NULL                                   AS ACCT_CR_LMT_STAT_NM         -- Credit Limit Status
       ,CUST_PROF_T3.ACCT_CR_LMT_AMT           AS ACCT_CR_LMT_AMT             -- Credit Limit Amount
       ,CUST_PROF_T3.ACCT_SG_CR_LMT_AMT        AS ACCT_SG_CR_LMT_AMT          -- Suggest Credit Limit Amount
       ,CUST_PROF_T3.ACCT_ADD_CR_LMT_AMT       AS ACCT_ADD_CR_LMT_AMT         -- Additional Credit Limit Amount
       ,NULL                                   AS ACCT_LST_AR_DT              -- Account Last Arrears Date
       ,NULL                                   AS ACCT_LST_AR_STAGE_CD        -- Account Last Arrears Stage Cd
       ,NULL                                   AS ACCT_LST_AR_STAGE_NM        -- Account Last Arrears Stage name
       ,NULL                                   AS ACCT_LST_CR_DT              -- Account Last Credit Limit Date
       ,NULL                                   AS ACCT_LST_CR_STAGE_CD        -- Account Last Credit Limit Stage Cd
       ,NULL                                   AS ACCT_LST_CR_STAGE_NM        -- Account Last Credit Limit Stage name
       ,NULL                                   AS ACCT_NEXT_INV_DT            -- Next Invoice Date for Account
       ,NULL                                   AS ACCT_NXT_CR_DT              -- Next Credit Limit Date
       ,NULL                                   AS ACCT_FUTURE_CR_DT           -- Future Credit Limit Date
       ,NULL                                   AS NO_DAY_NXT_CR_DT
       ,NULL                                   AS NXT_CR_LMT_PLAN_STEP_NUM
       ,NULL                                   AS NXT_CR_LMT_PLAN_STEP_NM
       ,NULL                                   AS NXT_CR_LMT_STAT_CD
       ,NULL                                   AS NXT_CR_LMT_PLAN_CD
       ,CUST_PROF_T3.ACCT_GRADE_CD             AS ACCT_GRADE_CD               -- Account Grade Code
       ,CUST_PROF_T3.ACCT_GRADE_NM    	       AS ACCT_GRADE_NM               -- Account Grade Name
       ,CUST_PROF_T3.ACCT_GRADE_SRC_CD         AS ACCT_GRADE_SRC_CD
       ,CUST_PROF_T3.ACCT_GRADE_DESC           AS ACCT_GRADE_DESC
       ,CUST_PROF_T3.OFFER_ID                  AS OFFER_ID                    -- Current Main Package Code
       ,CUST_PROF_T3.SB_DEAL_CD                AS SB_DEAL_CD                  -- DEALER CD By Subscriber
------ Add Field Dual Bill Information ------
       ,CUST_PROF_T3.ACCT_SEC_CUST_NUM         AS ACCT_SEC_CUST_NUM           -- Secondary Customer Number
       ,CUST_PROF_T3.SB_SEC_CUST_PREFX         AS SB_SEC_CUST_PREFX           -- Secondary Customer Title
       ,CUST_PROF_T3.SB_SEC_CUST_FN            AS SB_SEC_CUST_FN              -- Secondary Customer First name
       ,CUST_PROF_T3.SB_SEC_CUST_LN            AS SB_SEC_CUST_LN              -- Secondary Customer Last name
       ,CUST_PROF_T3.SB_SEC_CUST_LANG_CD       AS SB_SEC_CUST_LANG_CD         -- Secondary Customer Language Cd
       ,CUST_PROF_T3.SB_SEC_CUST_LANG_DESC     AS SB_SEC_CUST_LANG_DESC       -- Secondary Customer Language Name
       ,CUST_PROF_T3.ACCT_SEC_LEGAL_ADDR       AS ACCT_SEC_LEGAL_ADDR         -- Secondary Legal Address
       ,CUST_PROF_T3.ACCT_SEC_LEGAL_CNTRY_NM   AS ACCT_SEC_LEGAL_CNTRY_NM     -- Secondary Legal Country Name
       ,CUST_PROF_T3.ACCT_SEC_LEGAL_POST_CD    AS ACCT_SEC_LEGAL_POST_CD      -- Secondary Legal Post Code
       ,CUST_PROF_T3.ACCT_SEC_MAIL_ADDR        AS ACCT_SEC_MAIL_ADDR          -- Secondary Mail Address
       ,CUST_PROF_T3.ACCT_SEC_MAIL_CNTRY_NM    AS ACCT_SEC_MAIL_CNTRY_NM      -- Secondary Mail Country Name
       ,CUST_PROF_T3.ACCT_SEC_MAIL_POST_CD     AS ACCT_SEC_MAIL_POST_CD       -- Secondary Mail Post Code
------ Add Field E1 ------            
       ,NULL                                   AS DEMOG_CD
       ,NULL                                   AS SB_E1_TYPE_CD               -- Subscriber E1 Type
       ,NULL                                   AS SB_E1_TYPE_DESC             -- Subscriber E1 Type Description
------ Add Field Handset                                
       ,NULL                                   AS AMPS_HNDST_ID               -- Don't have in AEP
       ,CUST_PROF_T3.PCN_HNDST_ID              AS PCN_HNDST_ID
------ Add Field SIM Number -----     
       ,CUST_PROF_T3.IMEI_NUM      		       AS IMEI_NUM
       ,CUST_PROF_T3.IMEI_RNG          		   AS IMEI_RNG                    -- IMEI Range Code
       ,CUST_PROF_T3.SIM_INSTC_ID      		   AS SIM_INSTC_ID                -- Sim Card Number
       ,CUST_PROF_T3.IMSI_NUM                  AS IMSI_NUM                    -- Sim Card IMSI Number
------ Add Field Leasing -----
       ,LEASING.LEASING_CD                     AS LEASING_CD                  -- Subscriber Leasing Code
       ,LEASING.LEASING_DESC                   AS LEASING_DESC                -- Subscriber Leasing Desc
       ,LEASING.LEASING_START_DT               AS LEASING_START_DT            -- Subscriber Leasing Start Date
       ,LEASING.LEASING_EXPR_DT                AS LEASING_EXPR_DT             -- Subscriber Leasing Expiry Date
       ,CUST_PROF_T3.COPR_GRP_BILL_DAY 		   AS COPR_GRP_BILL_DAY           -- Corporate Group Bill Day
       ,NULL                                   AS LEGAL_TMBN_NM
       ,NULL                                   AS ACCT_TMBN_NM
       ,NULL                                   AS ACCT_SEC_LEGAL_TMBN_NM
       ,CUST_PROF_T3.ACCT_SEC_LEGAL_AMPHUR_NM  AS ACCT_SEC_LEGAL_AMPHUR_NM
       ,CUST_PROF_T3.ACCT_SEC_LEGAL_PROVNC_NM  AS ACCT_SEC_LEGAL_PROVNC_NM
       ,NULL                                   AS ACCT_SEC_MAIL_TMBN_NM
       ,CUST_PROF_T3.ACCT_SEC_MAIL_AMPHUR_NM   AS ACCT_SEC_MAIL_AMPHUR_NM
       ,CUST_PROF_T3.ACCT_SEC_MAIL_PROVNC_NM   AS ACCT_SEC_MAIL_PROVNC_NM
-----   Add Field Withholding Tax Service Flag ---
       ,COALESCE(AWS.WTH_SRVC_FLG,'N')         AS WTH_SRVC_FLG
       ,NULL                                   AS EDW_PROD_ID
       ,NULL                                   AS EDW_SIM_INSTC_ID
       ,NULL                                   AS EDW_SBSCRPN_STAT_RSN_CD
------ Process Details ------
       ,CAST('${DATE_DATE}'||' '||'00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
       ,'9999-12-31 23:59:59' AS REC_END_DT
       ,0    AS REC_DELETED_FLAG
       ,0    AS CTL_ID
       ,NULL AS INS_PROC_NAME
       ,NULL AS INS_TXF_BATCHID
       ,NULL AS UPD_PROC_NAME
       ,NULL AS UPD_TXF_BATCHID
       ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
	  
FROM  TEMP_CORP_CUST_PROF_T3  CUST_PROF_T3

LEFT JOIN ACCT_WTH_SRVC AWS
ON   CUST_PROF_T3.CORP_GRP_CD = AWS.GRP_CD

LEFT JOIN TEMP_CORP_CUST_SB_LEASING LEASING
ON   CUST_PROF_T3.ACCT_ID     = LEASING.CUST_NUMB 
AND  CUST_PROF_T3.SBSCRPN_ID  = LEASING.SBSCRPN_ID
;

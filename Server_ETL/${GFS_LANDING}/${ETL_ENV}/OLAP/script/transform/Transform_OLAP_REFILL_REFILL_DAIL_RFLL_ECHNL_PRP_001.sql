 /*#######################################################################
#  Script          :  Transform_OLAP_REFILL_REFILL_DAIL_RFLL_ECHNL_PRP_001.sql 
#  Project         :  DTAC - AEP
#  Process name    :  REFILL_DAIL_RFLL_ECHNL_PRP.sql
#  Team            :  BI
#  Developer       :  Apicharn L.
#  SA              :  Wilai P.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  DTPVTA.DAIL_RFLL_ECHNL_PRP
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
#  1.0       Apicharn.L            2020-10-08      Initial Version
#  2.0       Kanokwan R            2022-06-28      Add column APPLCN_CD
#  ---------------------------------------------------------------------
########################################################################*/ 

--STEP 1 CREATE TABLE--
CREATE TABLE IF NOT EXISTS ${DB_AGG}.DAIL_RFLL_ECHNL_PRP
(
    PRP_CHNL_DT date NOT NULL,
    PARTY_ID int,
    ACCT_ID int,
    SBSCRPN_ID int,
    ACCS_METH_ID varchar(30),
    ACCS_METH_VAL varchar(30),
	APPLCN_CD varchar(40),
    PRICE_SELL numeric(18,4),
    PRICE_LOAD numeric(18,4),
    DAY_LOAD int,
    RFLL_CHNL_ID varchar(255),
    RFLL_CHNL_NM varchar(180),
    RFLL_CHNL_DESC varchar(450),
    BANK_PARTY_ID varchar(50),
    BANK_PARTY_NM varchar(150),
    BRNC_PARTY_ID varchar(50),
    BRNC_PARTY_NM varchar(150),
    COMP_CD varchar(2),
    COMP_SHRT_NM varchar(150),
    CHNL_CNT int,
    CHNL_AMT numeric(18,4),
    CHNL_AMT_IN_MAIN numeric(18,4),
    CHNL_AMT_IN_BONS numeric(18,4),
    EDW_ACCS_METH_ID int,
    EDW_RFLL_CHNL_ID int,
    EDW_BANK_PARTY_ID int,
    EDW_BRNC_PARTY_ID int,
    BUSINESS_DATE date,
    EXECUTION_ID int,
    PROCESS_NAME varchar(600),
    DW_LAST_UPDATE_TIME timestamp(0)
);

 --STEP 2 DELETE BEFORE INSERT DATA TO TABLE--
SELECT DROP_PARTITIONS ('${DB_AGG}.DAIL_RFLL_ECHNL_PRP','${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE);

 --STEP 3 INSERT DATA TO TABLE--
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} 
(
 PRP_CHNL_DT,
 PARTY_ID,
 ACCT_ID,
 SBSCRPN_ID,
 ACCS_METH_ID,
 ACCS_METH_VAL,
 APPLCN_CD,
 PRICE_SELL,
 PRICE_LOAD,
 DAY_LOAD,
 RFLL_CHNL_ID,
 RFLL_CHNL_NM,
 RFLL_CHNL_DESC,
 BANK_PARTY_ID,
 BANK_PARTY_NM,
 BRNC_PARTY_ID,
 BRNC_PARTY_NM,
 COMP_CD,
 COMP_SHRT_NM,
 CHNL_CNT,
 CHNL_AMT,
 CHNL_AMT_IN_MAIN,
 CHNL_AMT_IN_BONS,
 BUSINESS_DATE
)
SELECT   
		 ACT.RECHRG_DT  PRP_CHNL_DT 
         ,ACT.PRMRY_ACCT_ID  PARTY_ID
	     ,CAST(ACT.ACCT_ID AS INTEGER)  ACCT_ID                      
	     ,ACT.SBSCRPN_ID SBSCRPN_ID                    
	     ,ACT.MSISDN  ACCS_METH_ID                  
	     ,ACT.MSISDN  ACCS_METH_VAL    
         ,ACT.APPLCN_CD APPLCN_CD			 
	     ,ACT.RECHRG_PRICE_SELL  PRICE_SELL                    
	     ,ACT.RECHRG_PRICE_LOAD  PRICE_LOAD                    
	     ,ACT.VLDY_DAY_ADD  DAY_LOAD                      
	     ,CAST(COALESCE(CHNL.PMT_ID,ACT.TRADE_CHNL_ID) AS VARCHAR(255)) AS  RFLL_CHNL_ID                  
	     ,CHNL.PMT_NM  RFLL_CHNL_NM                  
	     ,CHNL.PMT_DESC   RFLL_CHNL_DSC            
	     ,CHNL.PRTNR_ID AS  BANK_PARTY_ID 
	     ,CHNL.PRTNR_NM  BANK_PARTY_NM 
	     ,NULL AS BRNC_PARTY_ID
	     ,NULL AS BRNC_PARTY_NM
	     ,ACT.COMP_CD
	     ,CO_TYPE.CO_TYPE_SHRT_NM
             ,SUM(NO_OF_TXN)  CHNL_CNT 
	     ,SUM(CASE WHEN USG_SRVC_TYPE = '3906' AND RECHRG_EXTRA_PRICE > 0 THEN RECHRG_PRICE_SELL + RECHRG_PRICE_LOAD + RECHRG_EXTRA_PRICE
                       ELSE  ACT.RECHRG_PRICE_SELL * NO_OF_TXN END )  CHNL_AMT
	     ,SUM(RECHRG_IN_MAIN_AMT )  CHNL_AMT_IN_MAIN 
	     ,SUM(RECHRG_IN_BONUS_AMT )  CHNL_AMT_IN_BONS 
	     ,'${DATE_DATE}' :: DATE AS BUSINESS_DATE
 
FROM ${DB_COMMON}.REFILL_A_RECHARGE_DAILY  ACT
LEFT JOIN ${DB_COMMON}.REFILL_D_RECHARGE_CHANNEL CHNL
ON ACT.TRADE_CHNL_ID = CHNL.TRADE_CHNL_ID 
LEFT JOIN ${DB_AGG}.DIM_CO_TYPE CO_TYPE
ON CO_TYPE.CO_TYPE_CD = ACT.COMP_CD
WHERE ACT.DAY_ID = to_timestamp('${DATE_DATE}', 'yyyy-MM-dd')
AND ACT.USG_SRVC_TYPE  IN ('1707', '3906') /* 1707: E-Channel, 3906: Adjustment - Normal */
 AND ACT.SBSCRPN_TYPE = 'Prepaid'
GROUP BY ACT.RECHRG_DT 
         ,ACT.PRMRY_ACCT_ID 
	     ,CAST(ACT.ACCT_ID AS INTEGER)                   
	     ,ACT.SBSCRPN_ID                 
	     ,ACT.MSISDN               
	     ,ACT.MSISDN                
	     ,ACT.APPLCN_CD	
	     ,ACT.RECHRG_PRICE_SELL                  
	     ,ACT.RECHRG_PRICE_LOAD                  
	     ,ACT.VLDY_DAY_ADD                       
	     ,CAST(COALESCE(CHNL.PMT_ID,ACT.TRADE_CHNL_ID) AS VARCHAR(255)) 
	     ,CHNL.PMT_NM          
	     ,CHNL.PMT_DESC            
	     ,CHNL.PRTNR_ID
	     ,CHNL.PRTNR_NM 
	     ,ACT.COMP_CD
	     ,CO_TYPE.CO_TYPE_SHRT_NM
		 ,'${DATE_DATE}' :: DATE

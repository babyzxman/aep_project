/*#######################################################################
#  Script          :  Transform_OLAP_REFILL_REFILL_MNTH_RFLL_ECHNL_PRP_001.sql 
#  Project         :  DTAC - AEP
#  Process name    :  REFILL_MNTH_RFLL_ECHNL_PRP.sql
#  Team            :  BI
#  Developer       :  Apicharn L.
#  SA              :  Wilai P.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  ${DB_AGG}.MNTH_RFLL_ECHNL_PRP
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
#  ---------------------------------------------------------------------
########################################################################*/ 

--STEP 1 CREATE TABLE--
CREATE TABLE IF NOT EXISTS ${DB_AGG}.MNTH_RFLL_ECHNL_PRP
(
    PRP_CHNL_MNTH int NOT NULL,
    PARTY_ID int,
    ACCT_ID int,
    SBSCRPN_ID int,
    ACCS_METH_ID varchar(30),
    ACCS_METH_VAL varchar(30),
    PRICE_SELL numeric(18,4),
    PRICE_LOAD numeric(18,4),
    DAY_LOAD int,
    RFLL_CHNL_ID varchar(255),
    RFLL_CHNL_NM varchar(60),
    RFLL_CHNL_DESC varchar(150),
    BANK_PARTY_ID varchar(50),
    BANK_PARTY_NM varchar(50),
    BRNC_PARTY_ID varchar(50),
    BRNC_PARTY_NM varchar(50),
    COMP_CD varchar(2),
    COMP_SHRT_NM varchar(50),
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
 --STEP 2 DELETE BEFORE INSERT DATA--

SELECT DROP_PARTITIONS ('${DB_AGG}.MNTH_RFLL_ECHNL_PRP',${MONTH_ID},${MONTH_ID});

 --STEP 3 INSERT DATA TO TABLE--
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
 PRP_CHNL_MNTH,
 PARTY_ID,
 ACCT_ID,
 SBSCRPN_ID,
 ACCS_METH_ID,
 ACCS_METH_VAL,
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
SELECT	${MONTH_ID} AS PRP_CHNL_MNTH
            ,PARTY_ID 
            ,ACCT_ID 
            ,SBSCRPN_ID
            ,ACCS_METH_ID 
            ,ACCS_METH_VAL
            ,PRICE_SELL 
            ,PRICE_LOAD 
            ,DAY_LOAD
            ,RFLL_CHNL_ID 
            ,RFLL_CHNL_NM 
            ,RFLL_CHNL_DESC
            ,BANK_PARTY_ID
            ,BANK_PARTY_NM
            ,BRNC_PARTY_ID
            ,BRNC_PARTY_NM
	    	,COMP_CD
	    	,COMP_SHRT_NM
            ,SUM(ZEROIFNULL(CHNL_CNT)) AS CHNL_CNT
            ,SUM(ZEROIFNULL(CHNL_AMT)) AS CHNL_AMT
            ,SUM(ZEROIFNULL(CHNL_AMT_IN_MAIN)) AS CHNL_AMT_IN_MAIN
            ,SUM(ZEROIFNULL(CHNL_AMT_IN_BONS)) CHNL_AMT_IN_BONS
	    ,'${DATE_DATE}' :: DATE AS BUSINESS_DATE
FROM		${DB_AGG}.DAIL_RFLL_ECHNL_PRP
WHERE PRP_CHNL_DT BETWEEN '${MONTH_FDATE}' AND '${MONTH_LDATE}'
GROUP BY 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17 ,18,23;

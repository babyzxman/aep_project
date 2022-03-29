/*#######################################################################
#  Script          :  Transform_OLAP_MINING_MINING_BS_DEBT_MNTH_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  MINING_BS_DEBT_MNTH
#  Team            :  BI
#  Developer       :  Sasipin S. 
#  SA              :  
#  Description     :  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA_MN.BS_DEBT_MNTH
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  DTPVTT
#      ${DB_ODS}      =  DTPVTO
#      ${DB_AGG}      =  DTPVTA
#      ${DB_TRG}      =  
#      ${DB_COMMON}   =  DTPVTC
#      ${DB_BASE}     =  DTPVTB
#      ${DB_AGG_MN}   =  DTPVTA_MN
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0		Sasipin S.	  2021-02-21  	 Initial Version
#  ---------------------------------------------------------------------
########################################################################*/
	
/************************    NORMAL PROCESS   ************************/

/*------------------------------------------------------------------------------------------
*--------------------------------TEMP_CNF_PROCESS_BS_MNTH-----------------------------------
*-----------------------------------------------------------------------------------------*/
DROP TABLE IF EXISTS TEMP_CNF_PROCESS_BS_MNTH;
CREATE LOCAL TEMPORARY TABLE TEMP_CNF_PROCESS_BS_MNTH ON COMMIT PRESERVE ROWS AS
--DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_CNF_PROCESS_BS_MNTH_1;
--CREATE TABLE ${DB_STAGE}.TEMP_CNF_PROCESS_BS_MNTH_1 AS
SELECT
     TABLE_NAME ,PROCESS_NAME
    ,MAX(KEY_MNTH)                              AS KEY_MNTH
    ,MAX(NO_OF_DAYS)            AS NO_OF_DAYS
        ,MIN(PERIOD_START_DATE)         AS PERIOD_START_DATE
        ,MAX(PERIOD_END_DATE)           AS PERIOD_END_DATE
        ,MIN(PERIOD_START_DTTM)         AS PERIOD_START_DTTM
        ,MAX(PERIOD_END_DTTM)       AS PERIOD_END_DTTM
        ,MIN(CAR_START_DATE)        AS CAR_START_DATE
        ,MAX(CAR_END_DATE)          AS CAR_END_DATE
        ,MAX(CAR_PREPARE_DATE)      AS CAR_PREPARE_DATE
FROM (
SELECT  PCS.TABLE_NAME,
        PCS.PROCESS_NAME,
        (((date_part('year'::varchar(4), (PCS.PROCESS_END_DATE)::timestamp))::int * 100) + (date_part('month'::varchar(5), (PCS.PROCESS_END_DATE)::timestamp))::int) AS KEY_MNTH,
        (PCS.PROCESS_END_DATE - last_day(add_months(PCS.PROCESS_END_DATE, (-1)))) AS NO_OF_DAYS,
        PCS.PROCESS_START_DATE                                  AS PERIOD_START_DATE,
        PCS.PROCESS_END_DATE                                    AS PERIOD_END_DATE,
        (PCS.PROCESS_START_DATE)::timestamp(6)  AS PERIOD_START_DTTM,
        (((PCS.PROCESS_END_DATE)::timestamp(6) + '1'::interval day) + '-0.000001'::interval second) AS PERIOD_END_DTTM,
        PCS.PROCESS_START_DATE AS CAR_START_DATE,
        PCS.PROCESS_END_DATE AS CAR_END_DATE,
        (PCS.PROCESS_END_DATE + 1) AS CAR_PREPARE_DATE
 FROM ( SELECT  CNF.TABLE_NAME,
                        PID.PROCESS_NAME,
                        CASE WHEN (CNF.NUM_MNTH_PREPARE = 99) THEN '1900-01-01'::date
                                     ELSE (last_day(add_months(PID.BUSINESS_DATE, ((-1) * CNF.NUM_MNTH_PREPARE))) + 1) END AS PROCESS_START_DATE,
                        PID.BUSINESS_DATE AS PROCESS_END_DATE
                FROM  ${DB_AGG_MN}.CNF_TABLE_PROCESS_MNTH CNF

                JOIN (  SELECT 'BS_DEBT_MNTH'::varchar(30)                              AS TABLE_NAME,
                                case when '${DATE_DATE}'::DATE < last_day(max(BSTM.START_DATE)+ interval '1 day') then '${DATE_DATE}'::DATE
                                else last_day(max(BSTM.START_DATE)+ interval '1 day') END       AS BUSINESS_DATE,
                                        --max(BS_DEBT_MNTH.START_DATE)                          AS BUSINESS_DATE,
                                        BSTM.PROCESS_NAME
                                FROM   ${DB_AGG_MN}.BS_DEBT_MNTH BSTM
                                GROUP BY 1,BSTM.PROCESS_NAME
                                )PID
                ON    CNF.TABLE_NAME = PID.TABLE_NAME
        WHERE CNF.TABLE_TYPE = 'BS'
       )PCS
 )TMP_CNF
 GROUP BY 1,2;




/*------------------------------------------------------------------------------------------
*--------------------------------${DB_STAGE}.BILL_T_INVOICE-----------------------------------
*-----------------------------------------------------------------------------------------*/ 
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_BILL_T_INVOICE ;
CREATE TABLE ${DB_STAGE}.TEMP_BILL_T_INVOICE AS
SELECT 
	INV_ID
	,SBSCRPN_ID
	,INV_ACCT_ID
	,INV_STRT_DATE
	,INV_END_DATE
	,OUTSTND_BAL_AMT
	,INV_DUE_DATE
	,INV_DTTM
FROM ${DB_COMMON}.BILL_T_INVOICE

INNER JOIN TEMP_CNF_PROCESS_BS_MNTH AS CNF 
	ON 1 = 1 

WHERE INV_DTTM BETWEEN CNF.PERIOD_START_DTTM AND CNF.PERIOD_END_DTTM 
AND INV_RSN_TYPE_CD = 'BLL'  ; 
 
/*------------------------------------------------------------------------------------------
*--------------------------------TEMP_BS_DEBT_MNTH_SUB_1-----------------------------------
*-----------------------------------------------------------------------------------------*/
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_BS_DEBT_MNTH_SUB_1;
CREATE TABLE ${DB_STAGE}.TEMP_BS_DEBT_MNTH_SUB_1 AS
(
SELECT
	A.INV_ID AS BILL_STMT_ID
	,B.PMT_ID AS PMT_ID
	,MAX(A.SBSCRPN_ID) AS SBSCRPN_ID
	,MAX(A.INV_ACCT_ID) AS ACCT_ID
	,MAX(A.INV_STRT_DATE) AS BILL_PRD_START_DT
	,MAX(A.INV_END_DATE) AS BILL_PRD_END_DT
	,MAX(A.OUTSTND_BAL_AMT) AS BILL_STMT_OUTSTND_BAL_AMT
	,SUM(B.ALLC_AMT) AS AR_INV_PMT_AMT
	,MAX(A.INV_DUE_DATE) AS INV_DUE_DT
	,MAX(C.PMT_DTTM) AS PMT_DTM
	,MAX(A.INV_DTTM) AS INV_DTTM
	,MAX(B.INV_ID) AS AR_INV_ID
FROM ${DB_STAGE}.TEMP_BILL_T_INVOICE AS A

INNER JOIN ${DB_COMMON}.PMT_T_PAYMENT_ALLOC_DAILY AS B
ON A.INV_ID = B.INV_ID 

INNER JOIN ${DB_COMMON}.PMT_T_PAYMENT_POSPAID_DAILY AS C
ON B.PMT_ID = C.PMT_ID
AND C.PMT_STAT_CD = 'N'
AND C.PMT_CLASS_DESC = 'Postpaid Payment'

GROUP BY 1,2
);


/*------------------------------------------------------------------------------------------
*-------------------------------- INSERT INTO not in  ALLOC_DAILY   -----------------------------------
*-----------------------------------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.TEMP_BS_DEBT_MNTH_SUB_1
SELECT
	A.INV_ID AS BILL_STMT_ID
	,NULL AS PMT_ID
	,MAX(A.SBSCRPN_ID) AS SBSCRPN_ID
	,MAX(A.INV_ACCT_ID) AS ACCT_ID
	,MAX(A.INV_STRT_DATE) AS BILL_PRD_START_DT
	,MAX(A.INV_END_DATE) AS BILL_PRD_END_DT
	,MAX(A.OUTSTND_BAL_AMT) AS BILL_STMT_OUTSTND_BAL_AMT
	,NULL AS AR_INV_PMT_AMT
	,MAX(A.INV_DUE_DATE) AS INV_DUE_DT
	,NULL AS PMT_DTM
	,MAX(A.INV_DTTM) AS INV_DTTM
	,NULL AS AR_INV_ID
FROM ${DB_STAGE}.TEMP_BILL_T_INVOICE AS A

LEFT JOIN ${DB_COMMON}.PMT_T_PAYMENT_ALLOC_DAILY AS B
ON A.INV_ID = B.INV_ID 

WHERE B.INV_ID IS NULL

GROUP BY 1,2 ;

/*------------------------------------------------------------------------------------------
*--------------------------------TEMP_BS_DEBT_MNTH_SUB-----------------------------------
*-----------------------------------------------------------------------------------------*/
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_BS_DEBT_MNTH_SUB;		
CREATE TABLE ${DB_STAGE}.TEMP_BS_DEBT_MNTH_SUB AS
(
 SELECT 
	 TMP_DEBT.SBSCRPN_ID			AS SBSCRPN_ID
	,TMP_DEBT.ACCT_ID			AS ACCT_ID
	,TMP_DEBT.BILL_STMT_ID 			AS BILL_STMT_ID
	,MAX(TMP_DEBT.BILL_PRD_START_DT) 	AS BILL_PRD_START_DT
	,MAX(TMP_DEBT.BILL_PRD_END_DT) 		AS BILL_PRD_END_DT
	,CASE WHEN COUNT(DISTINCT CASE WHEN (ZEROIFNULL(TMP_DEBT.BILL_STMT_OUTSTND_BAL_AMT) = 0) AND ((TMP_DEBT.AR_INV_PMT_AMT * -1) > 50) 
		THEN TMP_DEBT.PMT_ID 
		ELSE NULL END) > 1 THEN 1 ELSE 0 END                 
		AS PMT_PRTL_BLL_CNT 
	,CASE WHEN ( MAX(ZEROIFNULL(TMP_DEBT.BILL_STMT_OUTSTND_BAL_AMT)) = 0) AND (MAX(TMP_DEBT.INV_DUE_DT) >= MAX(TMP_DEBT.PMT_DTM)) 
		THEN 1 ELSE 0 END 
		AS PMT_ON_TIME_BLL_CNT 
	,1 AS BLL_CNT
	,CASE WHEN  MIN(TMP_DEBT.PMT_DTM) >= MAX(CAST(TMP_DEBT.INV_DTTM AS DATE)) 
		THEN MIN(CAST(TMP_DEBT.PMT_DTM AS DATE)) - MAX(CAST(TMP_DEBT.INV_DTTM AS DATE)) 
	      WHEN  MIN(TMP_DEBT.PMT_DTM) IS NULL  
		THEN NULL ELSE 0 END 
	   	AS BLL_PAID_AFT_ISSU_DAY_CNT
	,CASE WHEN ( MAX(TMP_DEBT.INV_DUE_DT) < MIN(TMP_DEBT.PMT_DTM)) AND (MIN(TMP_DEBT.PMT_DTM) >= MAX(CAST(TMP_DEBT.INV_DTTM AS DATE))) 
	        THEN MIN(CAST(TMP_DEBT.PMT_DTM AS DATE)) - MAX(CAST(TMP_DEBT.INV_DUE_DT AS DATE)) 
	      WHEN MIN(TMP_DEBT.PMT_DTM) IS NULL  
		THEN NULL ELSE 0 END 
		AS BLL_PAID_AFT_DUE_DAY_CNT 
	,CASE WHEN MAX(TMP_DEBT.AR_INV_ID) IS NULL  THEN 1 ELSE 0 END AS BLL_UNPAID_CNT
	,CASE WHEN ( MAX(ZEROIFNULL(TMP_DEBT.BILL_STMT_OUTSTND_BAL_AMT)) > 0) AND (MIN(TMP_DEBT.INV_DUE_DT) <= CAR_PREPARE_DATE) 
	        THEN MIN(TMP_DEBT.INV_DUE_DT) ELSE NULL END                                 
		AS BLL_UNPAID_FST_DT 
	,MAX(ZEROIFNULL(TMP_DEBT.BILL_STMT_OUTSTND_BAL_AMT))	AS CURR_OUTSTND_BAL_AMT
	,CASE WHEN ( MAX(ZEROIFNULL(TMP_DEBT.BILL_STMT_OUTSTND_BAL_AMT)) > 0) AND (MIN(TMP_DEBT.INV_DUE_DT) <= CAR_PREPARE_DATE )
	      	THEN   MAX(ZEROIFNULL(TMP_DEBT.BILL_STMT_OUTSTND_BAL_AMT)) ELSE NULL END      
		AS DEBT_OUTSTND_BAL_AMT
FROM ${DB_STAGE}.TEMP_BS_DEBT_MNTH_SUB_1 AS TMP_DEBT

INNER JOIN TEMP_CNF_PROCESS_BS_MNTH CNF
ON (TMP_DEBT.INV_DTTM BETWEEN PERIOD_START_DTTM AND PERIOD_END_DTTM) 

GROUP BY 1, 2, 3 ,CNF.CAR_PREPARE_DATE
);


/*----------------------------------------------------------------------------------*/
/*-------------------------- CREATE TABLE TEMP_DEBT --------------------------------*/
/*----------------------------------------------------------------------------------*/
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_DEBT;		
CREATE TABLE ${DB_STAGE}.TEMP_DEBT AS
SELECT 
	SL.SUBR_ID AS SUBR_ID
	,VDB.PMT_PRTL_BLL_CNT AS PMT_PRTL_BLL_CNT
	,VDB.PMT_ON_TIME_BLL_CNT AS PMT_ON_TIME_BLL_CNT
	,VDB.BLL_CNT AS BLL_CNT
	,VDB.BLL_PAID_AFT_ISSU_DAY_CNT AS BLL_PAID_AFT_ISSU_DAY_CNT
	,VDB.BLL_PAID_AFT_DUE_DAY_CNT AS BLL_PAID_AFT_DUE_DAY_CNT
	,VDB.BLL_UNPAID_CNT AS BLL_UNPAID_CNT
	,VDB.BLL_UNPAID_FST_DT AS BLL_UNPAID_FST_DT
	,VDB.CURR_OUTSTND_BAL_AMT AS CURR_OUTSTND_BAL_AMT
	,VDB.DEBT_OUTSTND_BAL_AMT AS DEBT_OUTSTND_BAL_AMT
FROM ${DB_AGG}.SBSCRPN_LOGIC AS SL

INNER JOIN ${DB_STAGE}.TEMP_BS_DEBT_MNTH_SUB AS VDB
ON   SL.CURR_SBSCRPN_ID = VDB.SBSCRPN_ID
AND  VDB.SBSCRPN_ID IS NOT NULL

	UNION ALL   

SELECT 
	SL.SUBR_ID AS SUBR_ID
	,VDB.PMT_PRTL_BLL_CNT AS PMT_PRTL_BLL_CNT
	,VDB.PMT_ON_TIME_BLL_CNT AS PMT_ON_TIME_BLL_CNT
	,VDB.BLL_CNT AS BLL_CNT
	,VDB.BLL_PAID_AFT_ISSU_DAY_CNT AS BLL_PAID_AFT_ISSU_DAY_CNT
	,VDB.BLL_PAID_AFT_DUE_DAY_CNT AS BLL_PAID_AFT_DUE_DAY_CNT
	,VDB.BLL_UNPAID_CNT AS BLL_UNPAID_CNT
	,VDB.BLL_UNPAID_FST_DT AS BLL_UNPAID_FST_DT
	,VDB.CURR_OUTSTND_BAL_AMT AS CURR_OUTSTND_BAL_AMT
	,VDB.DEBT_OUTSTND_BAL_AMT AS DEBT_OUTSTND_BAL_AMT
FROM ${DB_AGG}.SBSCRPN_LOGIC AS  SL

INNER JOIN ${DB_STAGE}.TEMP_BS_DEBT_MNTH_SUB AS VDB
ON  SL.ACCT_ID = VDB.ACCT_ID
AND VDB.SBSCRPN_ID IS NULL  
AND VDB.BILL_PRD_START_DT <= SL.SBSCRPN_END_DT
AND VDB.BILL_PRD_END_DT   >= SL.SBSCRPN_START_DT;


/*----------------------------------------------------------------------------------*/
/*-------------------------- CREATE TABLE TEMP_DBMS --------------------------------*/
/*----------------------------------------------------------------------------------*/
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_DBMS;		
CREATE TABLE ${DB_STAGE}.TEMP_DBMS AS
SELECT 
	DEBT.SUBR_ID				AS SUBR_ID
	,SUM(DEBT.PMT_PRTL_BLL_CNT) 		AS PMT_PRTL_BLL_CNT
	,SUM(DEBT.PMT_ON_TIME_BLL_CNT) 		AS PMT_ON_TIME_BLL_CNT
	,SUM(DEBT.BLL_CNT) 			AS BLL_CNT
	,SUM(DEBT.BLL_PAID_AFT_ISSU_DAY_CNT) 	AS BLL_PAID_AFT_ISSU_DAY_CNT
	,SUM(DEBT.BLL_PAID_AFT_DUE_DAY_CNT) 	AS BLL_PAID_AFT_DUE_DAY_CNT
	,SUM(DEBT.BLL_UNPAID_CNT) 		AS BLL_UNPAID_CNT
	,MIN(DEBT.BLL_UNPAID_FST_DT) 		AS BLL_UNPAID_FST_DT
	,SUM(DEBT.CURR_OUTSTND_BAL_AMT) 	AS CURR_OUTSTND_BAL_AMT
	,SUM(DEBT.DEBT_OUTSTND_BAL_AMT) 	AS DEBT_OUTSTND_BAL_AMT
FROM ${DB_STAGE}.TEMP_DEBT AS DEBT
GROUP BY 1;

/*----------------------------------------------------------------------------------------------*/
/*                        ------------ Target Table  -------------                              */
/*----------------------------------------------------------------------------------------------*/	

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
	ROOT_SBSCRPN_ID,
	CURR_SBSCRPN_ID,
	KEY_MNTH,
	FULL_MNTH_FLG,
	PMT_PRTL_BLL_CNT,
	PMT_ON_TIME_BLL_CNT,
	BLL_CNT,
	BLL_PAID_AFT_ISSU_DAY_CNT,
	BLL_PAID_AFT_DUE_DAY_CNT,
	BLL_UNPAID_CNT,
	BLL_UNPAID_FST_DT,
	CURR_OUTSTND_BAL_AMT,
	DEBT_OUTSTND_BAL_AMT,
	START_DATE,
	END_DATE,
	RECORD_DELETED_FLAG,
	CTL_ID,
	PROCESS_ID,
	UPDATE_PROCESS_NAME,
	UPDATE_PROCESS_ID,
	START_TS,
	END_TS,
	BUSINESS_DATE)
SELECT 
	BCM.ROOT_SBSCRPN_ID 						AS ROOT_SBSCRPN_ID
	,BCM.CURR_SBSCRPN_ID 						AS CURR_SBSCRPN_ID
	,BCM.KEY_MNTH 							AS KEY_MNTH
	,BCM.FULL_MNTH_FLG 						AS FULL_MNTH_FLG
	,CAST(ZEROIFNULL(BDMS.PMT_PRTL_BLL_CNT) AS INTEGER) 		AS PMT_PRTL_BLL_CNT
	,CAST(ZEROIFNULL(BDMS.PMT_ON_TIME_BLL_CNT) AS INTEGER) 		AS PMT_ON_TIME_BLL_CNT
	,CAST(ZEROIFNULL(BDMS.BLL_CNT) AS INTEGER) 			AS BLL_CNT
	,CAST(BDMS.BLL_PAID_AFT_ISSU_DAY_CNT AS INTEGER) 		AS BLL_PAID_AFT_ISSU_DAY_CNT
	,CAST(BDMS.BLL_PAID_AFT_DUE_DAY_CNT AS INTEGER) 		AS BLL_PAID_AFT_DUE_DAY_CNT
	,CAST(ZEROIFNULL(BDMS.BLL_UNPAID_CNT) AS INTEGER) 		AS BLL_UNPAID_CNT
	,CAST(BDMS.BLL_UNPAID_FST_DT AS DATE) 				AS BLL_UNPAID_FST_DT
	,CAST(ZEROIFNULL(BDMS.CURR_OUTSTND_BAL_AMT) AS DECIMAL(18,4)) 	AS CURR_OUTSTND_BAL_AMT
	,CAST(ZEROIFNULL(BDMS.DEBT_OUTSTND_BAL_AMT) AS DECIMAL(18,4)) 	AS DEBT_OUTSTND_BAL_AMT
	,'${DATE_DATE}'::date  as start_dtae
	,'9999-12-31'::date  as end_date
	,'0' as RECORD_DELETED_FLAG
	,'0' as CTL_ID
	, NULL AS PROCESS_ID
	, NULL AS UPDATE_PROCESS_NAME
	, NULL AS UPDATE_PROCESS_ID
	,CAST('${DATE_DATE}'::DATE || ' 00:00:00' AS TIMESTAMP)	AS START_TS
	,CAST('9999-12-31 23:59:59' AS TIMESTAMP) AS END_TS
	,'${DATE_DATE}'::date  as BUSINESS_DATE

FROM ${DB_AGG_MN}.BS_CUST_MNTH AS BCM
 
INNER JOIN  ${DB_STAGE}.TEMP_DBMS AS BDMS
ON BCM.ROOT_SBSCRPN_ID = BDMS.SUBR_ID
  
INNER JOIN  TEMP_CNF_PROCESS_BS_MNTH AS CNF
ON 1=1 

WHERE BCM.ACCT_TYPE_CD = 1
AND   BCM.KEY_MNTH = CNF.KEY_MNTH;


/*---------------------------------------------------------------------------------------------------------
------------------------------------drop partition : 12 months ago ----------------------------------------
---------------------------------------------------------------------------------------------------------*/
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_BILL_T_INVOICE ;
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_BS_DEBT_MNTH_SUB_1 ;
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_BS_DEBT_MNTH_SUB ;
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_DEBT ;
DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_DBMS ;

SELECT DROP_PARTITIONS('${DB_AGG_MN}.BS_DEBT_MNTH', left(replace(cast('${DATE_DATE}' as char(8)),'-',''), 6), left(replace(cast('${DATE_DATE}' as char(8)),'-',''),6) ,'true');











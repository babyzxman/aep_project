/* #######################################################################
#  Script        :  Transform_OLAP_IFIN_IFIN_SOS_A_RETURN_DAILY_002.sql
#  Project       :  DTAC - AEP
#  Process name  :  IFIN_SOS_A_RETURN_DAILY
#  Team          :  BI
#  Developer     :  Puvadee.I 
#  SA            :  Kosin Yodped
#  Description   :  Sos Return - Charge Back
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to Impala for Preparing T3
#  Target Table  :  DTPHTT.FINANCE_A_RETURN_DAILY_SOS
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  IMPALA
#      ${DB_STAGE}    =  DTPHTT
#      ${DB_ODS}      =  DTPHTO
#      ${DB_AGG}      =  DTPHTA
#      ${DB_TRG}      =  DTPHTC
#      ${DB_COMMON}   =  DTPHTC
#      ${DB_BASE}     =  DTPHTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Puvade I.        2020-10-07         Initial Version
#  1.1       Varaporn L.      2025-07-21         Phoenix Migration - Revised on DWO_CBS_CDR_RETURN part
#  1.2       Varaporn L.      2025-09-16         Adjust logic for local time
#  ---------------------------------------------------------------------
######################################################################## */ 
SET MEM_LIMIT=10gb;

REFRESH ${DB_ODS}.DWO_PHX_CBS_CDR_LOAN;

REFRESH ${DB_STAGE}.FINANCE_A_RETURN_DAILY_SOS;

/*#######################################################################################
	Prepaid SOS Charge Back 
#######################################################################################*/
--INSERT INTO TABLE ${DB_STAGE}.FINANCE_A_RETURN_DAILY_SOS
REFRESH ${DB_STAGE}.${RTG_TABLE_NAME};
INSERT INTO TABLE ${DB_STAGE}.${RTG_TABLE_NAME}
--PARTITION (DAY_ID = '${DATE_DATE}')
SELECT  
	FROM_TIMESTAMP(RTN.ENTRY_DATE + interval 7 hour, 'yyyyMMddHHmmss') AS RETURN_TMSTMP
	,CAST(CONCAT(SUBSTR(CAST(RTN.ENTRY_DATE + interval 7 hour AS STRING), 1, 4), 
       SUBSTR(CAST(RTN.ENTRY_DATE + interval 7 hour AS STRING), 6, 2), 
       '99') AS STRING) AS BLLNG_CYCL_ID
	,CAST(COALESCE(RTN.ACCT_ID_01, RTN.ACCT_ID_02, RTN.ACCT_ID_03, RTN.ACCT_ID_04,RTN.ACCT_ID_05, RTN.ACCT_ID_06, 
		RTN.ACCT_ID_07, RTN.ACCT_ID_08,RTN.ACCT_ID_09, RTN.ACCT_ID_10 ) AS STRING) AS BLLNG_ACCT_ID
	,CAST(RTN.ACCOUNT_KEY AS STRING) AS ACCT_ID
	,CAST(RTN.PRI_IDENTITY AS STRING) AS MSISDN 
	,'Prepaid' AS SUBR_TYPE
	,CASE WHEN OPER_TYPE = 'R' THEN '1650'
		  WHEN OPER_TYPE = 'T' THEN '1650'
		  END AS USG_SRVC_TYPE_CD  
	,CONCAT('02',PKG.PACK_CODE) AS BLLNG_PRMRY_OFFRNG_ID 
	,'' AS CBS_OFFER_ID 
	,'' AS SRVC_PROD_CD
	,'Loan-Money' AS RETURN_TYPE_DESC 
	,CASE 
		WHEN RTN.OPER_TYPE = 'R' THEN 'Recharge'
		WHEN RTN.OPER_TYPE = 'T' THEN 'Transfer'
		WHEN RTN.OPER_TYPE = 'F' THEN 'Forcible loan payment'
	END AS RETURN_MODE
	,CASE WHEN (RTN.LOAN_AMT + RTN.LOAN_POUNDAGE) = 0 THEN 'Full' ELSE 'Partial' END  AS RETURN_PAY_TYPE_DESC 
	,CAST(RTN.LOAN_OCCUR_DATE + interval 7 hour AS STRING) AS ORGNL_ACTION_TMSTMP
	,CAST(SUM(RTN.INIT_LOAN_AMT/10000.0000) AS DECIMAL(38,4)) AS ORGNL_DEBT_AMT
	,CAST(SUM(RTN.INIT_LOAN_POUNDAGE/10000.0000) AS DECIMAL(38,4)) AS ORGNL_FEE_AMT
	,CAST(SUM((RTN.LOAN_AMT + RTN.LOAN_POUNDAGE)/10000.0000) AS DECIMAL(38,4)) AS BAL_DEBT_AMT
	,CAST(COUNT(*) AS INT) AS NO_OF_TXN 
	,CAST(SUM(RTN.REPAY_AMT/10000.0000) AS DECIMAL(38,4)) AS RETURN_AMT 
	,CAST(SUM(RTN.REPAY_POUNDAGE/10000.0000) AS DECIMAL(38,4)) AS RETURN_FEE_AMT 
 	,CAST(SUM((RTN.REPAY_AMT + RTN.REPAY_POUNDAGE)/10000.0000) AS DECIMAL(38,4)) AS RETUEN_MAIN_POCKT_AMT
	,CAST(SUM(0000.0000) AS DECIMAL(38,4)) AS RETUEN_LOAN_POCKT_AMT
	,RTN.COMP_CD AS COMP_CD
	,'${DATE_DATE}' AS DAY_ID
FROM ${DB_ODS}.DWO_PHX_CBS_CDR_LOAN AS RTN

LEFT JOIN (select PACK_CODE,OFFR_ID ,FILE_DATE
		   from (select PACK_CODE ,OFFR_ID ,FILE_DATE,ROW_NUMBER() OVER (PARTITION BY OFFR_ID ORDER BY EFFC_DATE DESC,EXPR_DATE DESC) RN
				 from ${DB_BASE}.DIM_CCB_CS_PKPL_PCN 
				) PKG 
		   WHERE RN = 1) AS PKG					
ON RTN.PRI_OFFERING = (PKG.OFFR_ID )

WHERE RTN.FILE_DATE = '${DATE_DATE}' 
AND OPER_TYPE NOT IN ('L','V')
GROUP BY 1,2,3,4,5,6,7,8,9,10,11,12,13,14,23 ; 

REFRESH ${DB_STAGE}.${RTG_TABLE_NAME};


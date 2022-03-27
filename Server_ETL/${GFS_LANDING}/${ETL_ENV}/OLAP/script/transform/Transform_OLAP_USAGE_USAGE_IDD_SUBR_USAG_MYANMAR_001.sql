/*#######################################################################
#  Script               :  Transform_OLAP_USAGE_USAGE_IDD_SUBR_USAG_MYANMAR_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  IDD_SUBR_USAG_MYANMAR
#  Team                 :  BI
#  Developer            :  Ugrite H.
#  SA                   :  Ugrite H.
#  Description          :  USAGE_IDD_SUBR_USAG_MYANMAR
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPVTA.IDD_SUBR_USAG_MYANMAR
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
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0     Ugrite H.            2021-05-19         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

CREATE LOCAL TEMPORARY TABLE IDD_SUBR_USAG_MYANMAR ON COMMIT PRESERVE ROWS AS
(
SELECT A.*, DTPVTB.secureaccess('Alphanumeric', A.MSISDN_B) as BNO
FROM ${DB_STAGE}.IDD_SUBR_USAG_MYANMAR AS A
);

DELETE /*+ direct */ FROM DTPVTA.IDD_SUBR_USAG_MYANMAR
WHERE BUSINESS_DATE='${DATE_DATE}';

--# Insert to target --------------
INSERT INTO DTPVTA.IDD_SUBR_USAG_MYANMAR
(
	MNTH_ID,
	START_DATE,
	SUBR_TYPE,
	CUST_SEGMENT,
	OPR_NM,
	USG_SRVC_PROD_SRC_NM,
	NSUBR,
	SUM_OF_ACTL_DUR,
	SUM_OF_CHRG_DUR,
	SUM_OF_MOU,
	USAG_REVN_AMNT,
    BUSINESS_DATE,
	EXECUTION_ID,
	PROCESS_NAME
)
SELECT cast(replace(A.START_DATE,'-','')::varchar(6) as int) AS MNTH_ID
, cast(A.START_DATE as date) start_date
, A.SUBR_TYPE
, A.CUST_SEGMENT
, CASE 
    WHEN REGEXP_LIKE(BNO,'9583470|9581470|9575470|9574470|9571470|9570470|9567470') THEN 'MYTEL FIXED'
	WHEN REGEXP_LIKE(BNO,'9567439') THEN 'OOREDOO MOBILE'
	WHEN REGEXP_LIKE(BNO,'9563470|9559470|9558470|9557480|9554470|9552470|9545470|9543470|9542480|952470') THEN 'MYTEL FIXED'
	WHEN REGEXP_LIKE(BNO,'952439')  THEN 'OOREDOO MOBILE'
	WHEN REGEXP_LIKE(BNO,'951470')  THEN 'MYTEL FIXED'
	WHEN REGEXP_LIKE(BNO,'951439|95998|95997|95996|95995') THEN 'OOREDOO MOBILE'
	WHEN REGEXP_LIKE(BNO,'95979|95978|95977|95976|95975|95974') THEN 'TELENOR MOBILE'
	WHEN REGEXP_LIKE(BNO,'95969|95968|95967|95966|95965') THEN 'MYTEL MOBILE'
	WHEN REGEXP_LIKE(BNO,'959') THEN 'MPT MOBILE'
	WHEN REGEXP_LIKE(BNO,'95')  THEN 'MPT FIXED'
  END AS OPR_NM
, A.USG_SRVC_PROD_SRC_NM                   
, Count(DISTINCT A.SBSCRPN_ID) AS NSUBR
, Sum(A.ACTL_DUR) AS SUM_OF_ACTL_DUR
, Sum(A.CHRG_DUR) AS SUM_OF_CHRG_DUR
, Sum(A.MOU) AS SUM_OF_MOU
, Sum(A.USG_REV) AS USAG_REVN_AMNT
, CAST('${DATE_DATE}' AS DATE) AS BUSINESS_DATE
, CAST('${EXECUTION_ID}' AS BIGINT)       AS EXECUTION_ID
, CAST('${PROCESS_NAME}' AS VARCHAR(600)) AS PROCESS_NAME
FROM IDD_SUBR_USAG_MYANMAR AS A
GROUP BY 1, 2, 3, 4, 5, 6
;

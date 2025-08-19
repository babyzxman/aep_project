/***********************************************************************
#######################################################################
#
#  Project         :  True-Phoenix
#  Process name    :  Transform_OLAP_SCD2_SCD2_DWR_PREPAID_STATUS_HIST_001.sql
#  Team            :  Inteltion
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTB.DWR_PREPAID_STATUS_HIST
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
#  1.0  	 Krailas s.            28-08-2020      Initial Version
#  1.1  	 Rujipas P.            30-07-2025      Phoenix Migration 
#  1.2  	 Nantana S.            10-08-2025      Fixed duplicate sub active in both 3.3 and R24
#  ---------------------------------------------------------------------
########################################################################
***********************************************************************/
truncate table  ${DB_STAGE}.${RTG_TABLE_NAME};

/* -------------------------------------------------------------
 --CREATE TABLE TEMP > ACCOUNT_DYN_1
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE ACCOUNT_DYN_1 ON COMMIT PRESERVE ROWS AS
SELECT ACC_DYN.ACCOUNTKEY
,ACC_DYN.DISABLEENDDATE
,ACC_DYN.SUSPENDENDDATE
,ACC_DYN.ACTIVESTOP
,ACC_DYN.APPLYTIME AS SBSCRPN_IN_STAT_DT
,ACC_DYN.file_name AS file_name
FROM ${DB_ODS}.DIM_CBS_CBE_ACCOUNT_DYN ACC_DYN
INNER JOIN ${DB_ODS}.DWO_CBS_ACCOUNT ACC
        ON ACC_DYN.ACCOUNTKEY = ACC.ACCOUNTKEY
        AND ('${DATE_DATE}||23:59:59' BETWEEN ACC.APPLYTIME AND ACC.EXPIRETIME)
        AND ACC.expiretime = '2037-01-01||00:00:00'
        AND ACC.FILE_DATE  = '${NEXT_DATE_DATE}'::DATE -- changed
WHERE  '${DATE_DATE}||23:59:59' BETWEEN ACC_DYN.APPLYTIME AND ACC_DYN.EXPIRETIME
AND    ACC_DYN.FILE_DATE = '${NEXT_DATE_DATE}'::DATE -- changed 
AND ACC.ACCOUNTCODE NOT IN(
	SELECT 
	THIRD_PARTY_ACCOUNT_ID 
	FROM ${DB_ODS}.DWO_PHX_CBS_BC_ACCT 
	WHERE FILE_DATE = '${NEXT_DATE_DATE}'::DATE -- EXCLUDE MIGRATED PREPAID -- CHANGED 'ON' TO 'WHERE'
);

/* -------------------------------------------------------------
 --CREATE TABLE TEMP > ACCOUNT_DYN_2
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE ACCOUNT_DYN_2 ON COMMIT PRESERVE ROWS AS
SELECT ACCOUNT_DYN_1.*
       ,SUB_DYN.ACTIVEFLAG
       ,SUB_DYN.APPLYTIME  AS SUB_DYN_APPLY_TIME
       ,NUMS.SERVICENUMBER AS SUBR_NUMB
       ,NUMS.APPLYTIME     AS NUMS_APPLY_TIME
       ,NUMS.EXPIRETIME    AS NUMS_EXPIRE_TIME
       ,LASTUPDDATE
   
FROM ACCOUNT_DYN_1
INNER JOIN ${DB_ODS}.DWO_CBS_BMP_CBE_SUBSCR SUB
        ON ACCOUNT_DYN_1.ACCOUNTKEY = SUB.USERMAINACCT
        AND ('${DATE_DATE}||23:59:59' BETWEEN SUB.APPLYTIME AND SUB.EXPIRETIME)
        AND SUB.USERTYPE = 0
        AND SUB.FILE_DATE = '${NEXT_DATE_DATE}'::DATE -- changed

INNER JOIN ${DB_ODS}.DWO_CBS_SUBSCRIBER_DYN SUB_DYN
        ON SUB.SUBSCRIBERKEY  = SUB_DYN.SUBSCRIBERKEY
        AND ('${DATE_DATE}||23:59:59' BETWEEN  SUB_DYN.APPLYTIME AND SUB_DYN.EXPIRETIME )
        AND SUB_DYN.FILE_DATE = '${NEXT_DATE_DATE}'::DATE -- changed

INNER JOIN ${DB_ODS}.DIM_CBS_NUMSERVICE NUMS
        ON SUB.SUBSCRIBERKEY = NUMS.SUBSCRIBERKEY
        AND ('${DATE_DATE}||23:59:59' BETWEEN  NUMS.APPLYTIME AND NUMS.EXPIRETIME )
        AND NUMS.FILE_DATE = '${NEXT_DATE_DATE}'::DATE; -- changed;

/* -------------------------------------------------------------
 --CREATE TABLE TEMP > ACCOUNT_DYN_3
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE ACCOUNT_DYN_3 ON COMMIT PRESERVE ROWS AS
SELECT ACCOUNT_DYN_2.SUBR_NUMB
        ,CASE   WHEN  ACCOUNT_DYN_2.ACTIVEFLAG = 0  THEN '1'  -- Idle
                WHEN  '${DATE_DATE}||23:59:59' > ACCOUNT_DYN_2.DISABLEENDDATE  THEN '6'  -- pool
                WHEN  '${DATE_DATE}||23:59:59' > ACCOUNT_DYN_2.SUSPENDENDDATE   AND  '${DATE_DATE}||23:59:59' <= ACCOUNT_DYN_2.DISABLEENDDATE THEN '5' -- disable
                WHEN  '${DATE_DATE}||23:59:59' > ACCOUNT_DYN_2.ACTIVESTOP       AND  '${DATE_DATE}||23:59:59' <= ACCOUNT_DYN_2.SUSPENDENDDATE THEN '4' -- suspend
                WHEN  '${DATE_DATE}||23:59:59' <= ACCOUNT_DYN_2.ACTIVESTOP      AND  ACCOUNT_DYN_2.ACTIVEFLAG = 1  THEN '2'  --- Active
                END AS SBSCRPN_IN_STAT_CD
        ,ACCOUNT_DYN_2.SBSCRPN_IN_STAT_DT
        ,ACCOUNT_DYN_2.file_name AS file_name
        ,'${NEXT_DATE_DATE}'::DATE          AS file_date 
        ,'${DATE_DATE}'::DATE          AS rcrd_strt_dt
    ,ROW_NUMBER () OVER(PARTITION BY ACCOUNT_DYN_2.SUBR_NUMB ORDER BY ACCOUNT_DYN_2.NUMS_EXPIRE_TIME DESC,ACCOUNT_DYN_2.NUMS_APPLY_TIME DESC,ACCOUNT_DYN_2.LASTUPDDATE DESC) AS R_NUM
FROM   ACCOUNT_DYN_2 ;

/* -------------------------------------------------------------
 --CREATE TABLE TEMP > ACCOUNT_DYN_4
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE ACCOUNT_DYN_4  ON COMMIT PRESERVE ROWS AS
SELECT SUBR_NUMB AS SUBR_NUMB
        ,SBSCRPN_IN_STAT_CD AS SBSCRPN_IN_STAT_CD
        ,CASE WHEN SBSCRPN_IN_STAT_CD  = 1  THEN  'Idle'
                                         WHEN SBSCRPN_IN_STAT_CD  = 2  THEN  'Active'
                                         WHEN SBSCRPN_IN_STAT_CD  = 3  THEN  'Active (NCE)'
                                         WHEN SBSCRPN_IN_STAT_CD  = 4  THEN  'Suspend'
                                         WHEN SBSCRPN_IN_STAT_CD  = 5  THEN  'Disable'
                                         WHEN SBSCRPN_IN_STAT_CD  = 6  THEN  'Pool'
        END AS SBSCRPN_IN_STAT_NM
        ,SBSCRPN_IN_STAT_DT AS SBSCRPN_IN_STAT_DT
        ,file_name AS file_name
        ,file_date AS file_date
        ,rcrd_strt_dt AS rcrd_strt_dt

FROM ACCOUNT_DYN_3
WHERE R_NUM = 1;


/* -------------------------------------------------------------
 --CREATE TABLE TEMP > ACCOUNT_PHX_1
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE ACCOUNT_PHX_1 ON COMMIT PRESERVE ROWS AS
SELECT  CASE WHEN SUB.SUBSCRIBER_STATUS = '3' THEN '4' -- Suspend
			 WHEN SUB.SUBSCRIBER_STATUS = '4' THEN '5' -- Disable
			 WHEN SUB.SUBSCRIBER_STATUS = '8' THEN '6' -- Pool
			 WHEN SUB.SUBSCRIBER_STATUS = '9' THEN '11' -- Closed
			 ELSE SUB.SUBSCRIBER_STATUS END AS SBSCRPN_IN_STAT_CD
        ,SUB.STATUS_CHANGE_TIME + INTERVAL '7 hours'  AS SBSCRPN_IN_STAT_DT
        ,NUMS.IDENTITY_NUMBER AS SUBR_NUMB
        ,NUMS.EFFECTIVE_DATE + INTERVAL '7 hours' AS NUMS_APPLY_TIME
        ,CASE WHEN YEAR(NUMS.EXPIRATION_DATE) = 2037 THEN NUMS.EXPIRATION_DATE ELSE NUMS.EXPIRATION_DATE + INTERVAL '7 hours' END AS NUMS_EXPIRE_TIME
        ,SUB.LAST_MODIFICATION_TIME + INTERVAL '7 hours' AS LASTUPDDATE
		,SUB.FILE_NAME AS FILE_NAME
   
FROM ${DB_ODS}.DWO_PHX_CBS_BC_SUBSCRIBER SUB
		
INNER JOIN ${DB_ODS}.DIM_PHX_CBS_BC_SUB_DFT_ACCT DFT
		ON SUB.SUBSCRIBER_ID = DFT.SUBSCRIBER_ID
        AND ('${DATE_DATE}||23:59:59' BETWEEN DFT.EFFECTIVE_DATE + INTERVAL '7 hours' AND DFT.EXPIRATION_DATE + INTERVAL '7 hours')
		AND DFT.EXPIRATION_DATE = '2037-01-01||00:00:00'
        AND DFT.PAYMENT_MODE = '0'
        AND DFT.FILE_DATE = '${NEXT_DATE_DATE}'::DATE

INNER JOIN ${DB_ODS}.DIM_PHX_CBS_BC_SUB_IDEN NUMS
        ON SUB.SUBSCRIBER_ID = NUMS.SUBSCRIBER_ID
        AND ('${DATE_DATE}||23:59:59' BETWEEN  NUMS.EFFECTIVE_DATE + INTERVAL '7 hours' AND NUMS.EXPIRATION_DATE + INTERVAL '7 hours')
		AND NUMS.IDENTITY_TYPE = '1'
        AND NUMS.FILE_DATE = '${NEXT_DATE_DATE}'::DATE

WHERE  '${DATE_DATE}||23:59:59' BETWEEN SUB.EFFECTIVE_DATE + INTERVAL '7 hours' AND SUB.EXPIRATION_DATE + INTERVAL '7 hours'
AND    SUB.FILE_DATE = '${NEXT_DATE_DATE}'::DATE;

/* -------------------------------------------------------------
 --CREATE TABLE TEMP > ACCOUNT_PHX_2
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE ACCOUNT_PHX_2 ON COMMIT PRESERVE ROWS AS
SELECT  ACCOUNT_PHX_1.SUBR_NUMB
		,ACCOUNT_PHX_1.SBSCRPN_IN_STAT_CD
        ,ACCOUNT_PHX_1.SBSCRPN_IN_STAT_DT
        ,ACCOUNT_PHX_1.FILE_NAME AS FILE_NAME
        ,'${NEXT_DATE_DATE}'::DATE  AS FILE_DATE
        ,'${DATE_DATE}'::DATE  AS RCRD_STRT_DT
    ,ROW_NUMBER () OVER(PARTITION BY ACCOUNT_PHX_1.SUBR_NUMB ORDER BY ACCOUNT_PHX_1.NUMS_EXPIRE_TIME DESC,ACCOUNT_PHX_1.NUMS_APPLY_TIME DESC,ACCOUNT_PHX_1.LASTUPDDATE DESC) AS R_NUM
FROM   ACCOUNT_PHX_1 ;

/* -------------------------------------------------------------
 --CREATE TABLE TEMP > ACCOUNT_PHX_3
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE ACCOUNT_PHX_3  ON COMMIT PRESERVE ROWS AS
SELECT SUBR_NUMB AS SUBR_NUMB
        ,SBSCRPN_IN_STAT_CD AS SBSCRPN_IN_STAT_CD
        ,CASE WHEN SBSCRPN_IN_STAT_CD  = '1'  THEN  'Idle'
              WHEN SBSCRPN_IN_STAT_CD  = '2'  THEN  'Active'
              WHEN SBSCRPN_IN_STAT_CD  = '3'  THEN  'Active (NCE)'
              WHEN SBSCRPN_IN_STAT_CD  = '4'  THEN  'Suspend'
              WHEN SBSCRPN_IN_STAT_CD  = '5'  THEN  'Disable'
              WHEN SBSCRPN_IN_STAT_CD  = '6'  THEN  'Pool'
			  WHEN SBSCRPN_IN_STAT_CD  = '11' THEN  'Close'
              END AS SBSCRPN_IN_STAT_NM
        ,SBSCRPN_IN_STAT_DT AS SBSCRPN_IN_STAT_DT
        ,FILE_NAME AS FILE_NAME
        ,FILE_DATE AS FILE_DATE
        ,RCRD_STRT_DT AS RCRD_STRT_DT

FROM ACCOUNT_PHX_2
WHERE R_NUM = 1;

/*---------------------------------------------------------*/
/*---------------SUBSCRIBER_EXT_TEMP_1---------------------*/
/*---------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE SUBSCRIBER_EXT_TEMP_1 ON COMMIT PRESERVE ROWS AS
SELECT
         EXT.SUBSCRIBERKEY
        ,EXT.COMP_CD
        ,CASE   WHEN EXT.USERSTATE = 0 THEN 1   --Idle
                        WHEN EXT.USERSTATE = 1 THEN 2   --Active
                        WHEN EXT.USERSTATE = 2 THEN 4   --Suspend
                        WHEN EXT.USERSTATE = 3 THEN 7   --Disable
                        WHEN EXT.USERSTATE = 4 THEN 8   --Pool
                        END  AS SBSCRPN_IN_STAT_CD
        ,EXT.FILE_NAME
        ,EXT.APPLYTIME
        ,EXT.EXPIRETIME
FROM ${DB_BASE}.DWR_CBS_BLL_OCS_SUBSCRIBER_EXT AS EXT
INNER JOIN ${DB_ODS}.DWO_CBS_BMP_CBE_SUBSCR   AS SUBSCR
        ON EXT.SUBSCRIBERKEY = SUBSCR.SUBSCRIBERKEY
        AND SUBSCR.USERTYPE = 1
        AND CAST(('${DATE_DATE}||23:59:59') AS TIMESTAMP(6)) BETWEEN SUBSCR.APPLYTIME AND SUBSCR.EXPIRETIME
        AND EXT.COMP_CD = SUBSCR.COMP_CD
        AND SUBSCR.FILE_DATE = '${NEXT_DATE_DATE}'::DATE -- changed
WHERE (1=1)
AND EXT.APPLYTIME  <= CAST(('${DATE_DATE}||23:59:59') AS TIMESTAMP(6))
AND EXT.EXPIRETIME  > CAST(('${DATE_DATE}||23:59:59') AS TIMESTAMP(6))
AND (EXT.CREDATE::DATE >= '${DATE_DATE}'::DATE OR EXT.LASTUPDDATE::DATE >= '${DATE_DATE}'::DATE)
AND EXT.BUSINESS_DATE in ('${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE - (interval '1 day'));

/*---------------------------------------------------------*/
/*---------------SUBSCRIBER_EXT_TEMP_2---------------------*/
/*---------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE SUBSCRIBER_EXT_TEMP_2 ON COMMIT PRESERVE ROWS AS
SELECT
        TRIM(NUMSERVICE.SERVICENUMBER) AS SUBR_NUMB
        ,cast(SUBSCRIBER_EXT_TEMP_1.SBSCRPN_IN_STAT_CD as varchar) as SBSCRPN_IN_STAT_CD
        ,CASE WHEN SUBSCRIBER_EXT_TEMP_1.SBSCRPN_IN_STAT_CD = '1' THEN 'Idle'
                        WHEN SUBSCRIBER_EXT_TEMP_1.SBSCRPN_IN_STAT_CD = '2' THEN 'Active'
                        WHEN SUBSCRIBER_EXT_TEMP_1.SBSCRPN_IN_STAT_CD = '4' THEN 'Suspend'
                        WHEN SUBSCRIBER_EXT_TEMP_1.SBSCRPN_IN_STAT_CD = '7' THEN 'Disable'
                        WHEN SUBSCRIBER_EXT_TEMP_1.SBSCRPN_IN_STAT_CD = '8' THEN 'Pool'
                        END AS SBSCRPN_IN_STAT_NM
        ,TO_DATE('10000101000000','YYYYMMDDhhmiss') AS SBSCRPN_IN_STAT_DT
        ------,TO_DATE('99991231235959','YYYYMMDDhhmiss') AS ACCS_METH_STAT_END_DT
        ,SUBSCRIBER_EXT_TEMP_1.FILE_NAME
        ,'${NEXT_DATE_DATE}'::DATE         AS FILE_DATE -- changed
        ,'${DATE_DATE}'::DATE         AS rcrd_strt_dt
        ,ROW_NUMBER () OVER(PARTITION BY NUMSERVICE.SERVICENUMBER ORDER BY SUBSCRIBER_EXT_TEMP_1.FILE_NAME,SUBSCRIBER_EXT_TEMP_1.EXPIRETIME DESC,SUBSCRIBER_EXT_TEMP_1.APPLYTIME DESC) AS R_NUM
FROM SUBSCRIBER_EXT_TEMP_1
JOIN ${DB_ODS}.DIM_CBS_NUMSERVICE AS NUMSERVICE
        ON SUBSCRIBER_EXT_TEMP_1.SUBSCRIBERKEY =  NUMSERVICE.SUBSCRIBERKEY
        AND CAST(('${DATE_DATE}||23:59:59') AS TIMESTAMP(6)) BETWEEN NUMSERVICE.APPLYTIME AND NUMSERVICE.EXPIRETIME
        AND SUBSCRIBER_EXT_TEMP_1.COMP_CD = NUMSERVICE.COMP_CD
        AND NUMSERVICE.file_date = '${NEXT_DATE_DATE}'::DATE; -- changed;
       
/*---------------------------------------------------------*/
/*---------------SUBSCRIBER_EXT_TEMP_3---------------------*/
/*---------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE SUBSCRIBER_EXT_TEMP_3 ON COMMIT PRESERVE ROWS AS
SELECT
        SUBR_NUMB
        ,SBSCRPN_IN_STAT_CD
        ,SBSCRPN_IN_STAT_NM
        ,SBSCRPN_IN_STAT_DT
        ,FILE_NAME
        ,FILE_DATE
        ,RCRD_STRT_DT
FROM SUBSCRIBER_EXT_TEMP_2
WHERE R_NUM = 1;

/* -------------------------------------------------------------
 --Insert/Update => DWR_PREPAID_STATUS_HIST
----------------------------------------------------------------*/
TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};
 /*---- INSERT Migrated Prepaid -------*/
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME}
(
	SUBR_NUMB,
	SBSCRPN_IN_STAT_CD,
	SBSCRPN_IN_STAT_NM,
	SBSCRPN_IN_STAT_DT,
	FILE_NAME,
	FILE_DATE,
	RCRD_STRT_DT
)
SELECT * FROM ACCOUNT_PHX_3; -- MIGRATED PREPAID

 /*---- INSERT Non Migrated Prepaid -------*/
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME}
(
	SUBR_NUMB,
	SBSCRPN_IN_STAT_CD,
	SBSCRPN_IN_STAT_NM,
	SBSCRPN_IN_STAT_DT,
	FILE_NAME,
	FILE_DATE,
	RCRD_STRT_DT
)
SELECT * FROM ACCOUNT_DYN_4 
WHERE SUBR_NUMB NOT IN(SELECT SUBR_NUMB FROM ${DB_STAGE}.${RTG_TABLE_NAME}); -- NON MIGRATED PREPAID


UPDATE ${DB_STAGE}.${RTG_TABLE_NAME}
SET 
	SBSCRPN_IN_STAT_CD = EXT.SBSCRPN_IN_STAT_CD,
	SBSCRPN_IN_STAT_NM = EXT.SBSCRPN_IN_STAT_NM,
	SBSCRPN_IN_STAT_DT = EXT.SBSCRPN_IN_STAT_DT,
	FILE_NAME = EXT.FILE_NAME,
	FILE_DATE = EXT.FILE_DATE,
	RCRD_STRT_DT = EXT.RCRD_STRT_DT
FROM SUBSCRIBER_EXT_TEMP_3 AS EXT
WHERE ${DB_STAGE}.${RTG_TABLE_NAME}.SUBR_NUMB = EXT.SUBR_NUMB
AND ${DB_STAGE}.${RTG_TABLE_NAME}.SBSCRPN_IN_STAT_CD <> EXT.SBSCRPN_IN_STAT_CD;


INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME}
(
	SUBR_NUMB,
	SBSCRPN_IN_STAT_CD,
	SBSCRPN_IN_STAT_NM,
	SBSCRPN_IN_STAT_DT,
	FILE_NAME,
	FILE_DATE,
	RCRD_STRT_DT
)
SELECT TMP3.SUBR_NUMB
        ,TMP3.SBSCRPN_IN_STAT_CD
        ,TMP3.SBSCRPN_IN_STAT_NM
        ,TMP3.SBSCRPN_IN_STAT_DT
        ,TMP3.FILE_NAME
        ,TMP3.FILE_DATE
        ,TMP3.RCRD_STRT_DT 
FROM SUBSCRIBER_EXT_TEMP_3 TMP3
LEFT JOIN ACCOUNT_DYN_4 TMP4
ON  TMP3.SUBR_NUMB = TMP4.SUBR_NUMB
LEFT JOIN ACCOUNT_PHX_3 TMP5
ON  TMP3.SUBR_NUMB = TMP5.SUBR_NUMB
WHERE TMP4.SUBR_NUMB IS NULL AND TMP5.SUBR_NUMB IS NULL;

/*#######################################################################
#  Script          :  Transform_OLAP_SCD2_DWR_ACCT_STATUS_HIST_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DWR_CCB_STATUS_HIST.sql
#  Team            :  BI
#  Developer       :  Kanokwan R. 
#  SA              :  Piyawan Chanchotiyan
#  Description     :  Account Status History
#  ---------------------------------------------------------------------
#  Purpose         :  SQL Script 
#  Target Table    :  DTPVTB.DWR_ACCT_STATUS_HIST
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
#  1.0       Sasipin S.         2020-09-16       Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

/* -------------------------------------------------------------
 CREATE TABLE TEMP > TEMP_DWR_ACCT_STATUS_HIST_T1
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_DWR_ACCT_STATUS_HIST_T1 ON COMMIT PRESERVE ROWS AS 
SELECT CS_CUST.CUST_NUMB AS ACCT_ID 
      ,CS_CUST.CUST_STTS AS ACCT_STTUS_CD
      ,CASE WHEN PREV.ACCT_ID IS NULL THEN CS_CUST.CRTD_DTTM 
            ELSE CS_CUST.LAST_CHNG_DTTM 
       END AS RCRD_STRT_DT
      ,CS_CUST.FILE_NAME AS FILE_NAME
      ,CS_CUST.FILE_DATE AS FILE_DATE

FROM ${DB_ODS}.DWO_CCB_CS_CUST CS_CUST
		
LEFT JOIN  ( SELECT ACCT_ID 
                   ,ACCT_STTUS_CD
                   ,ROW_NUMBER() OVER(PARTITION BY ACCT_ID ORDER BY RCRD_END_DT DESC) AS ROW_ACCT_ID
						  
             FROM ${DB_BASE}.DWR_ACCT_STATUS_HIST
             WHERE RCRD_END_DT = '9999-12-31 23:59:59'
           ) PREV
ON CS_CUST.CUST_NUMB = PREV.ACCT_ID 
AND PREV.ACCT_STTUS_CD <> CS_CUST.CUST_STTS
AND ROW_ACCT_ID = 1

WHERE CS_CUST.FILE_DATE='${DATE_DATE}'::DATE
GROUP by 1,2,3,4,5 ;

/* create table DTPVTB.DWR_ACCT_STATUS_HIST
( ACCT_ID INTEGER NOT NULL
,ACCT_STTUS_CD VARCHAR(10) NOT NULL 
,FILE_NAME	VARCHAR(600)
,FILE_DATE	DATE
,EXECUTION_ID INTEGER
,PROCESS_NAME VARCHAR(600)
,RCRD_STRT_DT TIMESTAMP NOT NULL 
,RCRD_END_DT TIMESTAMP NULL
);*/

/* -------------------------------------------------------------
 --Insert/Update => DWR_ACCT_STATUS_HIST
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
ACCT_ID 
,ACCT_STTUS_CD
,FILE_NAME
,FILE_DATE
,RCRD_STRT_DT
)
SELECT ACCT_ID 
      ,ACCT_STTUS_CD
      ,FILE_NAME
      ,FILE_DATE
      ,RCRD_STRT_DT
	  
FROM TEMP_DWR_ACCT_STATUS_HIST_T1 ;

/*#######################################################################
#  Script          :  Transform_OLAP_SCD2_SCD2_DWR_ACCT_BILL_DAY_HIST_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  DWR_ACCT_BILL_DAY_HIST.sql
#  Team            :  BI
#  Developer       :  Kanokwan R. 
#  SA              :  Piyawan Chanchotiyan
#  Description     :  Account Bill History
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTB.DWR_ACCT_BILL_DAY_HIST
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
#  1.0        Kanokwan R.        15-10-2020      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

/* -------------------------------------------------------------
 CREATE TABLE TEMP > TEMP_DWR_ACCT_BILL_DAY_HIST_T1
----------------------------------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_DWR_ACCT_BILL_DAY_HIST_T1 ON COMMIT PRESERVE ROWS AS 
SELECT CSBI.CUST_NUMB AS ACCT_ID 
      ,CSBI.BLDY AS BILL_DAY_ID
	  ,CASE WHEN CSBI.BLDY BETWEEN 1 AND 4 THEN '1'
           WHEN CSBI.BLDY BETWEEN 5 AND 8 THEN '2'
           WHEN CSBI.BLDY BETWEEN 9 AND 12 THEN '3'
           WHEN CSBI.BLDY BETWEEN 13 AND 16 THEN '4'
           WHEN CSBI.BLDY BETWEEN 17 AND 20 THEN '5'
           WHEN CSBI.BLDY BETWEEN 21 AND 24 THEN '6'
           WHEN CSBI.BLDY BETWEEN 25 AND 28 THEN '7'
       END AS BILL_CYCLE
      ,CASE WHEN PREV.ACCT_ID  IS NULL
            THEN CSC.CRTD_DTTM   /*For new account*/
            ELSE CSBI.LAST_CHNG_DTTM
       END AS RCRD_STRT_DT
      ,CSBI.FILE_NAME AS FILE_NAME
      ,CSBI.FILE_DATE AS FILE_DATE

FROM ${DB_ODS}.DWO_CCB_CS_CSBI CSBI
		
LEFT JOIN ${DB_BASE}.DWR_CCB_CS_CUST CSC
ON CSBI.CUST_NUMB = CSC.CUST_NUMB

LEFT JOIN  ( SELECT ACCT_ID 
                   ,BILL_DAY_ID
                   ,ROW_NUMBER() OVER(PARTITION BY ACCT_ID ORDER BY RCRD_END_DT DESC) AS ROW_ACCT_ID
             FROM  ${DB_BASE}.DWR_ACCT_BILL_DAY_HIST
             WHERE RCRD_END_DT = '9999-12-31 23:59:59'
           ) PREV
ON CSBI.CUST_NUMB = PREV.ACCT_ID

WHERE CSBI.FILE_DATE='${DATE_DATE}'::DATE
 ;

/* -------------------------------------------------------------
 --Insert/Update => DWR_ACCT_BILL_DAY_HIST
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
ACCT_ID
,BILL_DAY_ID
,BILL_CYCLE
,FILE_NAME
,FILE_DATE
,RCRD_STRT_DT
)
SELECT ACCT_ID
      ,BILL_DAY_ID
      ,BILL_CYCLE	  
      ,FILE_NAME
      ,FILE_DATE
      ,RCRD_STRT_DT
	  
FROM TEMP_DWR_ACCT_BILL_DAY_HIST_T1 
GROUP BY 1,2,3,4,5,6;

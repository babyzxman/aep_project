/*#######################################################################
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SCD2_SCD2_DWR_ACCT_CREDIT_LIMIT_HIST_001.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load SCD2
#
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DEVDB}    =  DTDVTT    ** TO READ FROM T2 TABLE              **
#      ${STGDB}    =  DTDVTT    ** STAGING WORK DB                    **
#      ${TEMPDB}   =  DTDVTT    ** TO CREATE TEMP TABLE               **
#      ${LOGDB}    =  DTDVTL    ** TO INSERT LOG TABLE                **
#      ${TGTDB}    =  DTDVTA    ** TO DELETE/INSERT/UPDATE T3         **
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Naruebej H.            2020-08-31      Initial Version
#  1.1       Watcharin KO.         2022-12-19       Cahnge condition FOR CHNAGE RECORD
########################################################################*/
truncate table ${DB_STAGE}.${RTG_TABLE_NAME};

CREATE LOCAL TEMPORARY TABLE TEMP_ACCT_CREDIT_LIMIT_HIST ON COMMIT PRESERVE ROWS AS
SELECT	distinct 
	 CAST(ACC.ACCOUNTCODE AS INT) AS ACCT_ID
        ,cast(case when ODS.CREDITTYPE = '3300' then '15' 
                   when ODS.CREDITTYPE = '3100' then '14' 
                   else '99' end as integer )  as ACCT_LMT_TYPE_CD
        ,ODS.CREDITTYPE
        ,ODS.CREDITAMOUNT/10000  as ACCT_CR_LMT_AMT
	,ODS.APPLYTIME::date
	,ODS.EXPIRETIME::date
        ,ODS.FILE_NAME
        ,ODS.FILE_DATE
        ,'${DATE_DATE} 00:00:00'::TIMESTAMP AS RCRD_STRT_DT

---FROM  ${DB_ODS}.DWO_CBS_OFFER_CREDIT AS ODS
FROM ${DB_BASE}.DWR_CBS_OFFER_CREDIT AS ODS 

INNER JOIN ${DB_BASE}.DWR_CBS_ACCOUNT AS ACC
ON ODS.ACCOUNTKEY = ACC.ACCOUNTKEY
AND  ACC.COMP_CD = '20'
AND  '${DATE_DATE} 23:59:59'::TIMESTAMP >=  ACC.APPLYTIME
AND  '${DATE_DATE} 23:59:59'::TIMESTAMP <   ACC.EXPIRETIME 

WHERE ODS.FILE_DATE = '${NEXT_DATE_DATE}'::DATE
AND  '${DATE_DATE} 23:59:59'::TIMESTAMP >=  ODS.APPLYTIME
AND  '${DATE_DATE} 23:59:59'::TIMESTAMP <   ODS.EXPIRETIME;


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	ACCT_ID
	,ACCT_LMT_TYPE_CD
	,CREDITTYPE
	,ACCT_CR_LMT_AMT
	,ACCT_CR_LMT_START_DT
	,ACCT_CR_LMT_END_DT
	,FILE_NAME 
	,FILE_DATE 
	,RCRD_STRT_DT
)
SELECT DISTINCT 
	TEMP.ACCT_ID
	,TEMP.ACCT_LMT_TYPE_CD
	,TEMP.CREDITTYPE
	,TEMP.ACCT_CR_LMT_AMT
	,TEMP.APPLYTIME AS ACCT_CR_LMT_START_DT
	,TEMP.EXPIRETIME AS ACCT_CR_LMT_END_DT
	,TEMP.FILE_NAME 
	,TEMP.FILE_DATE
	,TEMP.RCRD_STRT_DT
FROM TEMP_ACCT_CREDIT_LIMIT_HIST AS TEMP
LEFT JOIN ${DB_BASE}.DWR_ACCT_CREDIT_LIMIT_HIST AS HIST
	ON TEMP.ACCT_ID = HIST.ACCT_ID
	AND TEMP.ACCT_LMT_TYPE_CD = HIST.ACCT_LMT_TYPE_CD
	AND HIST.RCRD_END_DT::DATE = '9999-12-31'::DATE 

--WHERE (HIST.ACCT_ID IS NULL OR HIST.ACCT_LMT_TYPE_CD IS NULL)        ------------FOR NEW RECORD 
--OR (HIST.ACCT_CR_LMT_AMT <> TEMP.ACCT_CR_LMT_AMT
--AND  HIST.ACCT_CR_LMT_START_DT <= TEMP.APPLYTIME
---- OR HIST.ACCT_CR_LMT_END_DT < TEMP.EXPIRETIME
--)  
--OR (HIST.ACCT_CR_LMT_AMT = TEMP.ACCT_CR_LMT_AMT 
--AND  HIST.ACCT_CR_LMT_START_DT < TEMP.APPLYTIME )           ------------FOR CHNAGE RECORD
--;

WHERE (HIST.ACCT_ID IS NULL OR HIST.ACCT_LMT_TYPE_CD IS NULL) /* FOR NEW RECORD */

   OR (HIST.ACCT_CR_LMT_AMT      <> TEMP.ACCT_CR_LMT_AMT) /* FOR CHNAGE RECORD */
   OR (HIST.ACCT_CR_LMT_START_DT <> TEMP.APPLYTIME)
   OR (HIST.ACCT_CR_LMT_END_DT   <> TEMP.EXPIRETIME)

;

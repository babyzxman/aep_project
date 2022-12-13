/*#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SUB_SUB_SUBR_CONSENT_NONTELCO_STAT_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3.
#  Target Table    :  DTPVTA.SUBR_CONSENT_NONTELCO_STAT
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
#  1.0       Kanokwan R.           19-05-2022      Initial Version
#  2.0       Kanokwan R.           06-07-2022      change condition CONSENT_NONTELCO_FLG
#  3.0       Kanokwan R.           11-07-2022      Add condition column CONSENT_NONTELCO_FLG from CONSENT_NONTELCO_STAT = 'DECLINE' to CONSENT_NONTELCO_STAT IN ('DECLINE','WITHDRAW')
#  4.0       Kanokwan R.           07-11-2022      Drop column CONSENT_NONTELCO_FLG
#                                                  Add column CONSENT_NONTELCO_DTAC_FLG,CONSENT_NONTELCO_AFFILIATE_FLG 
########################################################################*/

/* --------------------------------
-- TEMP_SUBR_CONSENT_NONTELCO_STAT
-----------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_SUBR_CONSENT_NONTELCO_STAT ON COMMIT PRESERVE ROWS AS 
SELECT SUBR.MSISDN 
      ,SUBR.CURR_SBSCRPN_ID  AS SBSCRPN_ID
      ,SUBR.SUBR_ID  
      /*,CASE WHEN SUBR.ACCT_TYPE_CD = 1 THEN   -- Postpaid
            CASE WHEN SUBR.CONSENT_NONTELCO_STAT IN ('DECLINE','WITHDRAW') THEN 'N' ELSE 'Y' END 
            WHEN SUBR.ACCT_TYPE_CD = 0 THEN   -- Prepaid
                 CASE WHEN EXTRACT(YEAR FROM CURRENT_DATE) - EXTRACT(YEAR FROM COALESCE(CUST.DATE_OF_BRTH, DATE'1990-01-01')) < 10 THEN 'N'
                      ELSE CASE WHEN SUBR.CONSENT_NONTELCO_STAT IN ('DECLINE','WITHDRAW') THEN 'N' ELSE 'Y' END 
                  END 
       END AS CONSENT_NONTELCO_FLG */
	   
	-- for decrypt Affliate data
      ,CASE WHEN SUBR.ACCT_TYPE_CD = 1 THEN   -- Postpaid
                  CASE WHEN SUBR.CONSENT_NONTELCO_DTAC_STAT = 'DECLINE' THEN 'N' ELSE 'Y' END
            WHEN SUBR.ACCT_TYPE_CD = 0 THEN   -- Prepaid									
                  CASE WHEN EXTRACT(YEAR FROM CURRENT_DATE) - EXTRACT(YEAR FROM COALESCE(CUST.DATE_OF_BRTH, DATE'1990-01-01')) < 10 THEN 'N'
                       ELSE CASE WHEN  SUBR.CONSENT_NONTELCO_DTAC_STAT = 'DECLINE'  THEN 'N' ELSE 'Y' END
                  END
       END AS CONSENT_NONTELCO_DTAC_FLG
      ,CASE WHEN SUBR.ACCT_TYPE_CD = 1 THEN   -- Postpaid
                  CASE WHEN SUBR.CONSENT_NONTELCO_AFFILIATE_STAT = 'DECLINE'  THEN 'N' ELSE 'Y' END
            WHEN SUBR.ACCT_TYPE_CD = 0 THEN   -- Prepaid
                       CASE WHEN EXTRACT(YEAR FROM CURRENT_DATE) - EXTRACT(YEAR FROM COALESCE(CUST.DATE_OF_BRTH, DATE'1990-01-01')) < 10 THEN 'N'
                            ELSE CASE WHEN SUBR.CONSENT_NONTELCO_AFFILIATE_STAT = 'DECLINE'  THEN 'N' ELSE 'Y' END
                       END
       END AS CONSENT_NONTELCO_AFFILIATE_FLG	   
	   
FROM ${DB_AGG}.SNP_DAIL_SUBR_PROFL SUBR
INNER JOIN ${DB_BASE}.DWR_CCB_CS_CUST CUST
ON SUBR.ACCT_ID = CUST.CUST_NUMB
WHERE DT = DATE '${DATE_DATE}'
LIMIT 1 OVER (PARTITION BY MSISDN ORDER BY SWTCH_ON_DT DESC) ;

/* -------------------------------------------------------------
 --Insert/Update => DTPVTA.SUBR_CONSENT_NONTELCO_STAT
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
  MSISDN 
 ,SBSCRPN_ID
 ,SUBR_ID
 ,CONSENT_NONTELCO_DTAC_FLG
 ,CONSENT_NONTELCO_AFFILIATE_FLG
 ,BUSINESS_DATE
)
SELECT   MSISDN 
        ,SBSCRPN_ID
        ,SUBR_ID 
        ,CONSENT_NONTELCO_DTAC_FLG
        ,CONSENT_NONTELCO_AFFILIATE_FLG
        ,'${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM TEMP_SUBR_CONSENT_NONTELCO_STAT
;

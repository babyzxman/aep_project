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
########################################################################*/

/* --------------------------------
-- TEMP_SUBR_CONSENT_NONTELCO_STAT
-----------------------------------*/

CREATE LOCAL TEMPORARY TABLE TEMP_SUBR_CONSENT_NONTELCO_STAT ON COMMIT PRESERVE ROWS AS 
SELECT MSISDN 
      ,CURR_SBSCRPN_ID  AS SBSCRPN_ID
      ,SUBR_ID  
      ,CONSENT_NONTELCO_FLG   
	  
FROM ${DB_AGG}.SNP_DAIL_SUBR_PROFL
WHERE DT = DATE '${DATE_DATE}'
LIMIT 1 OVER (PARTITION BY MSISDN ORDER BY SWTCH_ON_DT DESC) ;

/* -------------------------------------------------------------
 --Insert/Update => DTPVTA.SUBR_CONSENT_NONTELCO_STAT
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME} (
  MSISDN 
 ,SBSCRPN_ID
 ,SUBR_ID  
 ,CONSENT_NONTELCO_FLG  
 ,BUSINESS_DATE
)
SELECT   MSISDN 
        ,SBSCRPN_ID
        ,SUBR_ID  
        ,CONSENT_NONTELCO_FLG  
        ,'${DATE_DATE}'::DATE AS BUSINESS_DATE

FROM TEMP_SUBR_CONSENT_NONTELCO_STAT
;

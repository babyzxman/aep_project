/*#######################################################################
#  Project       :  DTAC - AEP
#  Script        :  Transform_OLAP_IC_IC_MKS_ABNORMAL_MSISDN_DAILY_001.sql
#  Team          :  BI
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  DTPVTC.IC_MKS_ABNORMAL_MSISDN_DAILY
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
#  1.0       Kanokwan R.           2023-05-22         Initial Version
#  2.0       Naruebej H.           2024-05-15         dash_fb_mktshare_locn Project
#  ---------------------------------------------------------------------
########################################################################*/

/* -------------------------------------------------------------
 --Insert/Update => DTPVTC.IC_MKS_ABNORMAL_MSISDN_DAILY
----------------------------------------------------------------*/
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(      DAY_ID
      ,MSISDN
      ,NO_SUBR
      ,BUSINESS_DATE
)
SELECT '${DATE_DATE}'::DATE AS DAY_ID
      ,ORIG_MSISDN AS MSISDN
      ,COUNT(DISTINCT TERM_MSISDN) AS NO_SUBR
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM  (SELECT MSISDN AS ORIG_MSISDN
             ,CONTACT_MSISDN AS TERM_MSISDN
       FROM  ${DB_COMMON}.IC_MKS_SUBR_USG_DAILY
       WHERE DAY_ID = '${DATE_DATE}'
       AND   ZEROIFNULL(VC_OUTG_NCALL) + ZEROIFNULL(VC_OUTG_DURN_SEC) > 0   -- Outgoing

       UNION
       SELECT CONTACT_MSISDN AS ORIG_MSISDN
             ,MSISDN AS TERM_MSISDN
       FROM  ${DB_COMMON}.IC_MKS_SUBR_USG_DAILY
       WHERE DAY_ID = '${DATE_DATE}'
       AND   ZEROIFNULL(VC_INCM_NCALL) + ZEROIFNULL(VC_INCM_DURN_SEC) > 0   -- Incoming
     ) A
GROUP BY 2
HAVING COUNT(DISTINCT TERM_MSISDN) > 100
;

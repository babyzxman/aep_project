/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_CDR_MTCDR_VOICE_MNTH_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  IUSAGE_CDR_MTCDR_VOICE_MNTH
#  Team                 :  BI
#  Developer            :  Aman M.
#  SA                   :  Ugrite H.
#  Description          :  IUSAGE_CDR_MTCDR_VOICE_MNTH
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3
#  Target Table         :  DTPHTA.CDR_MTCDR_VOICE_MNTH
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
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0        Aman M.                2021-03-11              Initial Version
#  2.0        Watcharin KO.          2021-09-15              Aggregate MOU
#  ---------------------------------------------------------------------
########################################################################*/

INSERT INTO ${DB_AGG}.CDR_MTCDR_VOICE_MNTH
(
     MNTH_ID
    ,SUBR_ID
    ,MOU
    ,NCALL
    ,BUSINESS_DATE
    ,EXECUTION_ID
    ,PROCESS_NAME
)
SELECT
     CAST('${MONTH_ID}' AS BIGINT) AS MNTH_ID
    ,SL.SUBR_ID AS SUBR_ID
    ,CAST(SUM(CAST(USG.DURATION AS DECIMAL(18, 4)) / 60.0000) AS DECIMAL(38, 6)) AS MOU
    ,COUNT(*) AS NCALL
    ,CAST('${DATE_DATE}' AS VARCHAR(10))     AS BUSINESS_DATE 
    ,CAST('${EXECUTION_ID}' AS BIGINT)       AS EXECUTION_ID
    ,CAST('${PROCESS_NAME}' AS VARCHAR(600)) AS PROCESS_NAME
FROM ${DB_ODS}.DWO_MD_MTCDR_VOICE AS USG
INNER JOIN DTPV2HTB.SUB_D_SBSCRPN_LOGIC AS SL
ON    USG.BNUMBER = SL.MSISDN
AND   USG.STARTTIME BETWEEN SL.SBSCRPN_START_DT AND SL.SBSCRPN_END_DT
WHERE USG.STARTTIME BETWEEN '${MONTH_FDATE} 00:00:00' AND '${MONTH_LDATE} 23:59:59'
AND   USG.FILE_DATE BETWEEN '${MONTH_FDATE}' AND '${MONTH_LDATE}'
AND   USG.EVENTTYPE IN ('MT','MTC')
AND   USG.DURATION > 0
GROUP BY SUBR_ID;


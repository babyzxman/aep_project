/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_DAIL_NBTC_REIDEN_RPT_001.sql
#  Project         :  NBTC Over 6 sim
#  Process name    :  SUB_DAIL_NBTC_REIDEN_RPT
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  ${DB_AGG}.DAIL_NBTC_REIDEN_RPT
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
#  1.0       Watcharin Ko.         29-01-2021      Initial Version
#  
#######################################################################*/

DROP TABLE IF EXISTS TEMP_DAIL_NBTC_REIDEN_RPT;
CREATE LOCAL TEMPORARY TABLE TEMP_DAIL_NBTC_REIDEN_RPT ON COMMIT PRESERVE ROWS AS (
SELECT 
    DATE'${DATE_DATE}' AS DAY_ID
   ,ACCT_TYPE_NM
   ,ME_BAND
   ,ME_GRP_BAND
   ,CASE WHEN REGS_DTTM ::DATE <= DATE'${DATE_DATE}' OR REGS_TRNS_DTTM ::DATE <= DATE'${DATE_DATE}' THEN REGS_STAT_CD ELSE 'N'  END AS REGS_STAT_CD
   ,CASE WHEN REGS_DTTM ::DATE <= DATE'${DATE_DATE}' OR REGS_TRNS_DTTM ::DATE <= DATE'${DATE_DATE}' THEN REGS_ERR_CD            END AS REGS_ERR_CD
   ,CASE WHEN REGS_DTTM ::DATE <= DATE'${DATE_DATE}' OR REGS_TRNS_DTTM ::DATE <= DATE'${DATE_DATE}' THEN REGS_CHNL              END AS REGS_CHNL
   ,CASE WHEN SSPND_RESN_DTTM ::DATE <= DATE'${DATE_DATE}' AND SBSCRPN_STAT_CD = 'S'                THEN 'Suspend'              END AS SSPND_STAT_NM
   ,COUNT(DISTINCT MSISDN) AS NO_OF_ME
FROM ${DB_AGG}.DIM_SUBR_NBTC_REIDEN
GROUP BY 1,2,3,4,5,6,7,8
) ORDER BY 2,4,3,5 SEGMENTED BY HASH(DAY_ID,ACCT_TYPE_NM,ME_BAND) ALL NODES;

TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME};

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
( 
    DAY_ID
   ,ACCT_TYPE_NM
   ,ME_BAND
   ,ME_GRP_BAND
   ,REGS_STAT_CD
   ,REGS_ERR_CD
   ,REGS_CHNL
   ,SSPND_STAT_NM
   ,NO_OF_ME
   ,BUSINESS_DATE
)
SELECT 
    DAY_ID
   ,ACCT_TYPE_NM
   ,ME_BAND
   ,ME_GRP_BAND
   ,REGS_STAT_CD
   ,REGS_ERR_CD
   ,REGS_CHNL
   ,SSPND_STAT_NM
   ,NO_OF_ME
   ,DATE'${DATE_DATE}' AS BUSINESS_DATE
FROM TEMP_DAIL_NBTC_REIDEN_RPT ;

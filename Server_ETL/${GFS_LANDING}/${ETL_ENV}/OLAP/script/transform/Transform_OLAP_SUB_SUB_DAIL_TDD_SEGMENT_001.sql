/*#######################################################################
#  Script               :  Transform_OLAP_SUB_SUB_DAIL_TDD_SEGMENT_001.sql
#  Project              :  DTAC - AEP
#  Process name         :  SUB_DAIL_TDD_SEGMENT
#  Team                 :  BI
#  Developer            :  Watcharin Ko.
#  SA                   :  Watcharin Ko.
#  Description          :  
#  --------------------------------------------------------------------
#  Purpose              :  
#  Target Table         :  ANALYTICS.DNA_WEB 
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
#  Version   Changed By              Date                Descriptions
#  ---------------------------------------------------------------------
#  1.0       Watcharin Ko.           2021-11-29          Initial Version
#  2.0       Nathawut K.             2025-04-21          Edit source Old :: DNA_APP,DNA_WEB  
#                                                                    New :: BS_USG_CSITE_WEEK
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS ${DB_STAGE}.TEMP_TDD_SEGMENT;

CREATE TABLE ${DB_STAGE}.TEMP_TDD_SEGMENT AS (
SELECT ROOT_SBSCRPN_ID AS SUBR_ID, MIN(START_DATE) AS FRST_DATE_ID
FROM DTPVTA_MN.BS_USG_CSITE_WEEK
WHERE NTWK_SITE_ID LIKE '%-L07'
AND START_DATE >= date((date'${DATE_DATE}' - INTERVAL '1' month)+1)
AND START_DATE <= date'${DATE_DATE}'
GROUP BY 1
)SEGMENTED BY HASH(SUBR_ID) ALL NODES;
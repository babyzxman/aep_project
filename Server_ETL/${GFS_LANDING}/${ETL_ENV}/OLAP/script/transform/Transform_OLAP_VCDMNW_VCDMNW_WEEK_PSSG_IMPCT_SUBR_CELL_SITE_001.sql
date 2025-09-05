/*#######################################################################
#  Script          :  Transform_OLAP_VCDMNW_VCDMNW_WEEK_PSSG_IMPCT_SUBR_CELL_SITE_001.sql
#  Project         :  BNIC Dashboard – DTAC Passing impact sub
#  Process name    :  VCDMNW_WEEK_PSSG_IMPCT_SUBR_CELL_SITE
#  Developer       :  Naruebej H.
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  EDMACS.WEEK_PSSG_IMPCT_SUBR_CELL_SITE
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_TRG}      =  EDMACS
#      ${DB_ODS}      =  EDWOACS
#      ${DB_STAGETMP} =  EDMTMP
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0       Naruebej H.          2025-07-09      Initial Version
#  ---------------------------------------------------------------------
########################################################################*/   

SELECT DROP_PARTITIONS('${DB_AGG}.WEEK_PSSG_IMPCT_SUBR_CELL_SITE','${DATE_DATE}'::date,'${DATE_DATE}'::date,TRUE);

INSERT INTO ${DB_AGG}.WEEK_PSSG_IMPCT_SUBR_CELL_SITE
(
PERIOD_ID,
WEEK_ID,
HOUR_ID,
CELL_SITE_NM,
DATA_LEVEL,
PASSING_IMPACT_SUB,
BUSINESS_DATE,
PROCESS_NAME,
EXECUTION_ID,
DW_LAST_UPDATE_TIME,
VC_PROCESS_NAME,
VC_PAR_KEY,
VC_SYN_DATE
)
SELECT PERIOD_ID,
    WEEK_ID,
    HOUR_ID,
    CELL_SITE_NM,
    DATA_LEVEL,
    PASSING_IMPACT_SUB,
    BUSINESS_DATE,
    PROCESS_NAME,
    EXECUTION_ID,
    DW_LAST_UPDATE_TIME,
    '${PROCESS_NAME}' VC_PROCESS_NAME,
    '${DATE_DATE}'::date VC_PAR_KEY,
    CURRENT_TIMESTAMP(0) VC_SYN_DATE
FROM ${DB_ODS}.DTN_WEEK_PSSG_IMPCT_SUBR_CELL_SITE
WHERE VC_PAR_KEY = '${DATE_DATE}'::date
;


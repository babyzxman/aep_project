/*-------------------------------------------------------------
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_IC_MNTH_IC_LATEST_CALL_001.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         : SQL Script to load semantic table *MNTH_IC_LATEST_CALL*
#
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#        DB_RUNNING="VERTICA";
#        DB_STAGE="DTPVTT";
#        DB_FROMH="DTPH2VTT";
#        DB_ODS="DTPVTO";
#        DB_AGG="DTPVTA";
#        DB_TRG="DTPVTC";
#        DB_COMMON="DTPVTC";
#        DB_BASE="DTPHTB";
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0  Nathawoot K.               2022-05-05    Initial Version
########################################################################*/

/*insert to ready to target DTPVTT.MNTH_IC_LATEST_CALL_IC*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
	MNTH_ID
    ,DAY_ID
    ,MSISDN
    ,OPTR
    ,FIRST_ACTIVE_DT
    ,LAST_ACTIVE_DT
    ,DTAC_AIS_FIRST_ACTIVE_DT
    ,DTAC_AIS_LAST_ACTIVE_DT
    ,DTAC_TM_FIRST_ACTIVE_DT
    ,DTAC_TM_LAST_ACTIVE_DT
    ,BUSINESS_DATE
)
SELECT cast(TO_CHAR(DAY_ID::DATE,'YYYYMM')as int) AS MNTH_ID
    ,DAY_ID
    ,MSISDN
    ,OPTR
    ,FIRST_ACTIVE_DT
    ,LAST_ACTIVE_DT
    ,DTAC_AIS_FIRST_ACTIVE_DT
    ,DTAC_AIS_LAST_ACTIVE_DT
    ,DTAC_TM_FIRST_ACTIVE_DT
    ,DTAC_TM_LAST_ACTIVE_DT
    ,DATE'${DATE_DATE}' AS BUSINESS_DATE
FROM ${DB_AGG}.dail_ic_latest_call
WHERE DAY_ID = DATE'${DATE_DATE}'

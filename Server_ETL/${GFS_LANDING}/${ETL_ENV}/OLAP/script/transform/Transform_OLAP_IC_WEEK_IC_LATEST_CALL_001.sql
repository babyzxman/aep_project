/*------------------------------------------------------------
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_IC_IC_DAIL_IC_LATEST_CALL_001.sql
#  Team            :  BI
#  --------------------------------------------------------------------
#  Purpose         : SQL Script to load semantic table *DAIL_IC_LATEST_CALL* 
#
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#	 DB_RUNNING="VERTICA";
#	 DB_STAGE="DTPVTT";
#	 DB_FROMH="DTPH2VTT";
#	 DB_ODS="DTPVTO";
#	 DB_AGG="DTPVTA";
#	 DB_TRG="DTPVTC";
#	 DB_COMMON="DTPVTC";
#	 DB_BASE="DTPHTB";
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0  Owat             22-09-2020    Initial Version

########################################################################
-------------------------------------------------------------*/
/* -------------------------------------------------------------
 --STEP 1 Insert data to table => IC_USAGE_DAILY
----------------------------------------------------------------*/

INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
    MSISDN
    ,OPTR
    ,FIRST_ACTIVE_DT
    ,LAST_ACTIVE_DT
    ,DTAC_AIS_FIRST_ACTIVE_DT
    ,DTAC_AIS_LAST_ACTIVE_DT
    ,DTAC_TM_FIRST_ACTIVE_DT
    ,DTAC_TM_LAST_ACTIVE_DT
    ,REC_START_DT
    ,REC_END_DT
    ,REC_DELETED_FLAG
    ,CTL_ID
    ,INS_PROC_NAME
    ,INS_TXF_BATCHID
    ,UPD_PROC_NAME
    ,UPD_TXF_BATCHID
    ,BUSINESS_DATE
)
SELECT
    COALESCE(PREV.MSISDN,CURR.MSISDN)
    ,COALESCE(PREV.OPTR,CURR.OPTR)
    ,COALESCE(PREV.FIRST_ACTIVE_DT,CURR.FIRST_ACTIVE_DT)
    ,COALESCE(CURR.LAST_ACTIVE_DT,PREV.LAST_ACTIVE_DT)
    ,COALESCE(PREV.DTAC_AIS_FIRST_ACTIVE_DT,CURR.DTAC_AIS_FIRST_ACTIVE_DT)
    ,COALESCE(CURR.DTAC_AIS_LAST_ACTIVE_DT,PREV.DTAC_AIS_LAST_ACTIVE_DT)
    ,COALESCE(PREV.DTAC_AIS_FIRST_ACTIVE_DT,CURR.DTAC_AIS_FIRST_ACTIVE_DT)
    ,COALESCE(CURR.DTAC_TM_LAST_ACTIVE_DT, PREV.DTAC_TM_LAST_ACTIVE_DT)
    ,'${DATE_DATE} 00:00:00'
    ,'9999-12-31 23:59:59'
    ,0
    ,0
    ,NULL
    ,NULL
    ,NULL
    ,NULL
    ,DATE '${DATE_DATE}'
FROM  ${DB_TRG}.WEEK_IC_LATEST_CALL AS PREV 
FULL JOIN 
DTPH2VTT.WEEK_LATEST_IC_CALLER 
AS CURR
ON CURR.MSISDN = PREV.MSISDN
AND CURR.OPTR = PREV.OPTR
;

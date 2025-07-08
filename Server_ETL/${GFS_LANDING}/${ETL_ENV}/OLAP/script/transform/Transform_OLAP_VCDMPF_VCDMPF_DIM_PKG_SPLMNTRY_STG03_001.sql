/*#######################################################################
#  Script          :  Transform_OLAP_VCDMPF_VCDMPF_DIM_PKG_SPLMNTRY_STG03_001.sql
#  Project         :  DTAC - VCDM
#  Process name    :  VDCM_PF_DIM_PKG_SPLMNTRY
#  Team            :  BI
#  Developer       :  Naruebej H.
#  SA              :  -
#  Description     :  -
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain daily 
#  Target Table    :  ${DB_AGG}.DIM_PKG_SPLMNTRY
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  VERTICA
#      ${DB_STAGE}    =  EDWTMP
#      ${DB_ODS}      =  EDWOACS
#      ${DB_AGG}      =  EDMACS
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By            Date            Descriptions
#  ---------------------------------------------------------------------
#  1.0		Naruebej H.	       2025-06-18	   INITIAL VERSION
#  ---------------------------------------------------------------------
########################################################################*/
/* CHECK DATA READY OR NOT */
SELECT CASE WHEN NO_ROWS > 1000 THEN 'Data ready'
            ELSE THROW_ERROR('FAIL: NO DATA IN DIM_PKG_SPLMNTRY_FULL Staging, Please check VC2VCDM process') END AS VALIDATE_DATA
FROM (SELECT COUNT(*)/1000000 AS NO_ROWS
      FROM ${DB_STAGE}.DTN_DIM_PKG_SPLMNTRY_FULL
     ) A
;

TRUNCATE TABLE ${DB_AGG}.DIM_PKG_SPLMNTRY;

INSERT INTO ${DB_AGG}.DIM_PKG_SPLMNTRY (
    PARTY_ID
   ,ACCT_ID
   ,SBSCRPN_ID
   ,SEQN
   ,PKG_ID
   ,PKG_START_DT
   ,PKG_END_DT
   ,PKG_CD
   ,PKG_SNRO_ID
   ,PKG_NM
   ,EXPR_FLAG
   ,CREATE_DT
   ,CREATE_BY
   ,CREATE_BY_NM
   ,LAST_CHNGD_BY
   ,LAST_CHNGD_BY_NM
   ,PKG_CLASS_CD
   ,PKG_CLASS_NM
   ,PKG_STAT_RSN_CD
   ,PKG_STAT_RSN_NM
   ,ACCT_TYPE_NM
   ,PKG_GRP_CD
   ,PKG_GRP_NM
   ,OFFER_STAT_TYPE_CD
   ,OFFER_STAT_TYPE_NM
   ,CYCLE_START_DTTM
   ,CYCLE_END_DTTM
   ,SUSPEND_FLAG
   ,SUSPEND_DT
   ,UNSUSPEND_DT
   ,SUBR_ID
   ,REG_CHNL_ID
   ,TRMTN_CHNL_CD
   ,BUSINESS_DATE
   ,EXECUTION_ID
   ,PROCESS_NAME
   ,DW_LAST_UPDATE_TIME
)
SELECT
    RTG.PARTY_ID
   ,RTG.ACCT_ID
   ,RTG.SBSCRPN_ID
   ,RTG.SEQN
   ,RTG.PKG_ID
   ,RTG.PKG_START_DT
   ,RTG.PKG_END_DT
   ,RTG.PKG_CD
   ,RTG.PKG_SNRO_ID
   ,RTG.PKG_NM
   ,RTG.EXPR_FLAG
   ,RTG.CREATE_DT
   ,RTG.CREATE_BY
   ,RTG.CREATE_BY_NM
   ,RTG.LAST_CHNGD_BY
   ,RTG.LAST_CHNGD_BY_NM
   ,RTG.PKG_CLASS_CD
   ,RTG.PKG_CLASS_NM
   ,RTG.PKG_STAT_RSN_CD
   ,RTG.PKG_STAT_RSN_NM
   ,RTG.ACCT_TYPE_NM
   ,RTG.PKG_GRP_CD
   ,RTG.PKG_GRP_NM
   ,RTG.OFFER_STAT_TYPE_CD
   ,RTG.OFFER_STAT_TYPE_NM
   ,RTG.CYCLE_START_DTTM
   ,RTG.CYCLE_END_DTTM
   ,RTG.SUSPEND_FLAG
   ,RTG.SUSPEND_DT
   ,RTG.UNSUSPEND_DT
   ,RTG.SUBR_ID
   ,RTG.REG_CHNL_ID
   ,RTG.TRMTN_CHNL_CD
   ,RTG.BUSINESS_DATE
   ,${EXECUTION_ID}::INT AS EXECUTION_ID
   ,'${PROCESS_NAME}'    AS PROCESS_NAME
   ,NOW()::TIMESTAMP(0) AS DW_LAST_UPDATE_TIME
FROM ${DB_STAGE}.DTN_DIM_PKG_SPLMNTRY_FULL RTG
;

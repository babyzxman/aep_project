/*#######################################################################
#  Script        :  Transform_OLAP_CMPGN_CMPGN_CONTACT_CAT_001.sql
#  Project       :  DTAC - AEP
#  Process name  :   
#  Team          :  BI
#  Developer     :  Maytavee J.
#  SA            :  
#  Description   :   
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  DTPVTA.CONTACT_CAT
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
#  Version   Changed By       Date               Descriptions
#  ---------------------------------------------------------------------
#  1.0       Maytavee.J     	  2020-11-18         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

CREATE LOCAL TEMPORARY TABLE CONTACT_CAT_TMP
ON COMMIT PRESERVE ROWS
AS
SELECT 
       SRVC_CATG                           AS  CONTACT_CAT_CD
      ,NULL                                AS  CONTACT_CAT_NM
      ,SRVC_CATG_DESC                      AS  CONTACT_CAT_DESC
      ,NULL                                AS  ACCT_TYPE
      ,LAST_CHNG_DTTM                      AS  REC_START_DT
      ,'9999-12-31 23:59:59'::TIMESTAMP(0) AS  REC_END_DT
FROM  ${DB_ODS}.DIM_CCB_CS_SRVC_CATG
WHERE FILE_DATE = '${DATE_DATE}'::DATE ;

---------------------------------------------------------------------------------------------------------
-- INSERT TO TEMP OUTPUT TABLE
---------------------------------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(  
       CONTACT_CAT_CD
      ,CONTACT_CAT_NM
      ,CONTACT_CAT_DESC
      ,ACCT_TYPE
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
       TMP.CONTACT_CAT_CD
      ,TMP.CONTACT_CAT_NM
      ,TMP.CONTACT_CAT_DESC
      ,CAST(TMP.ACCT_TYPE AS INTEGER) AS ACCT_TYPE
      ,TMP.REC_START_DT
      ,TMP.REC_END_DT
      ,0 AS REC_DELETED_FLAG
      ,'0' AS CTL_ID
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM CONTACT_CAT_TMP AS TMP
;



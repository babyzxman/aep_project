/*#######################################################################
#  Script        :  Transform_OLAP_CMPGN_CMPGN_DIM_CMT_USRRESPONSETYPE_001.sql
#  Project       :  DTAC - AEP
#  Process name  :   
#  Team          :  BI
#  Developer     :  Maytavee J.
#  SA            :  
#  Description   :   
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  DTPVTA.DIM_CMT_USRRESPONSETYPE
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

CREATE LOCAL TEMPORARY TABLE TMP_DIM_CMT_USRRESPONSETYPE
ON COMMIT PRESERVE ROWS
AS
SELECT TRIM(RESPTYPE.NAME) AS RESPONSETYPEID
      ,TRIM(RESPTYPE.NAME) AS NAME
      ,TRIM(RESPTYPE.DESCRIPTION) AS DESCRIPTION
FROM  ${DB_ODS}.DIM_CMT_USRRESPONSETYPE AS RESPTYPE
WHERE FILE_DATE = '${DATE_DATE}'::DATE ; 

---------------------------------------------------------------------------------------------------------
-- INSERT TO TEMP OUTPUT TABLE
---------------------------------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(  
       RESPONSETYPEID
      ,NAME
      ,DESCRIPTION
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
SELECT RESPONSETYPEID
      ,NAME
      ,DESCRIPTION 
      ,'${DATE_DATE} 00:00:00'::TIMESTAMP(0) AS REC_START_DT
      ,'9999-12-31 23:59:59' AS REC_END_DT
      ,0 AS REC_DELETED_FLAG
      ,'0' AS CTL_ID
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM  TMP_DIM_CMT_USRRESPONSETYPE ; 


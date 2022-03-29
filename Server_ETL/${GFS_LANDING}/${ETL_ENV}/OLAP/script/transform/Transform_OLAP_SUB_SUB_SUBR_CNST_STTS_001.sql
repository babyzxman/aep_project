/*
#######################################################################
#
#  Project         :  DTAC - AEP
#  Process name    :  Transform_OLAP_SUB_SUB_SUBR_CNST_STTS_001.sql
#  Team            :  BI
#  
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 To maintain transaction partner product detail.
#  Target Table    :  DTPVTC.SUBR_CNST_STTS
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
#  1.0  	 Krailas s.            28-08-2020    Initial Version

########################################################################
*/
/* -------------------------------------------------------------
 CREATE TABLE TEMP > VOL_DAIL_SUBR_CNST_TEMP
----------------------------------------------------------------*/

CREATE LOCAL TEMPORARY TABLE VOL_DAIL_SUBR_CNST_TEMP
ON COMMIT PRESERVE ROWS AS 
SELECT 
      SBSCRPN_ID
     ,SUBR_ID
     ,CNST_CHNL
     ,CNST_VERSION
     ,CAST(CASE WHEN UNCNST_DATE IS NULL THEN 'Consent' ELSE 'Un-consent' END AS VARCHAR(20)) AS CNST_STTS
     ,CNST_ACCEPT_TYPE_CD
     ,CNST_ACCEPT_TYPE_DESC
     ,ROW_NUMBER() OVER(PARTITION BY SBSCRPN_ID ORDER BY CNST_ACCEPT_TYPE_CD DESC, CNST_VERSION DESC, CNST_DATE DESC) AS ROW_NUM
FROM  ${DB_COMMON}.SUB_A_SUBR_CNST_DAILY
WHERE CAST(LAST_CHNG_DTTM AS DATE) = '${DATE_DATE}'::DATE ;


/* ------------------------------------------------------
  Delete Before Insert 
--------------------------------------------------------*/ 

DELETE FROM ${DB_AGG}.SUBR_CNST_STTS
WHERE REC_START_DT = '${DATE_DATE}'::DATE ;

/* ------------------------------------------------------
   Update Old Record 
--------------------------------------------------------*/

UPDATE ${DB_AGG}.SUBR_CNST_STTS 

SET    CNST_CHNL             = VOL.CNST_CHNL
      ,CNST_VERSION          = VOL.CNST_VERSION
      ,CNST_STTS             = VOL.CNST_STTS
      ,CNST_ACCEPT_TYPE_CD   = VOL.CNST_ACCEPT_TYPE_CD
      ,CNST_ACCEPT_TYPE_DESC = VOL.CNST_ACCEPT_TYPE_DESC
FROM   VOL_DAIL_SUBR_CNST_TEMP AS VOL	  
WHERE ${DB_AGG}.SUBR_CNST_STTS.SBSCRPN_ID = VOL.SBSCRPN_ID AND VOL.ROW_NUM = '1';

/* ------------------------------------------------------
Insert New Record
--------------------------------------------------------*/

INSERT INTO ${DB_AGG}.SUBR_CNST_STTS (
      SBSCRPN_ID
     ,SUBR_ID
     ,CNST_CHNL
     ,CNST_STTS
     ,CNST_VERSION
     ,CNST_ACCEPT_TYPE_CD
     ,CNST_ACCEPT_TYPE_DESC
     ,REC_START_DT
     ,REC_END_DT
     ,REC_DELETED_FLAG
     ,CTL_ID
     ,INS_PROC_NAME
     ,INS_TXF_BATCHID
     ,UPD_PROC_NAME
     ,UPD_TXF_BATCHID
     ,BUSINESS_DATE
     ,EXECUTION_ID
     ,PROCESS_NAME
     ,DW_LAST_UPDATE_TIME
)
SELECT 
      SRC.SBSCRPN_ID
     ,SRC.SUBR_ID
     ,SRC.CNST_CHNL
     ,SRC.CNST_STTS
     ,SRC.CNST_VERSION
     ,SRC.CNST_ACCEPT_TYPE_CD
     ,SRC.CNST_ACCEPT_TYPE_DESC
     ,('${DATE_DATE}'||' '||' 00:00:00')::TIMESTAMP AS REC_START_DT
     ,'9999-12-31 23:59:59'  AS REC_END_DT
     ,'0'  AS REC_DELETED_FLAG
     ,NULL   AS CTL_ID
     ,NULL   AS INS_PROC_NAME
     ,NULL   AS INS_TXF_BATCHID
     ,NULL   AS UPD_PROC_NAME
     ,NULL   AS UPD_TXF_BATCHID
     ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
     ,${EXECUTION_ID} AS EXECUTION_ID
     ,'SUB_SUBR_CNST_STTS' AS PROCESS_NAME
     ,cast(now() AS timestamp) AS  DW_LAST_UPDATE_TIME
FROM VOL_DAIL_SUBR_CNST_TEMP AS SRC
LEFT JOIN ${DB_AGG}.SUBR_CNST_STTS AS TGT
  ON SRC.SBSCRPN_ID = TGT.SBSCRPN_ID
WHERE TGT.SBSCRPN_ID IS NULL AND SRC.ROW_NUM = '1';
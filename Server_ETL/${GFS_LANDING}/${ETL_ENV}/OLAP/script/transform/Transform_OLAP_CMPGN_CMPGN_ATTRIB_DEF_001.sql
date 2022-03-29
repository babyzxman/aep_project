/*#######################################################################
# Script                :  Transform_OLAP_CMPGN_CMPGN_ATTRIB_DEF_001.sql
# Project               :  DTAC - AEP
# Process name          :  CMPGN_ATTRIB_DEF
# Team                  :  BI
# Developer             :  Watcharin Ko.
# SA                    :  Porntip Soponchai <PorntipS@dtac.co.th>
# Description           :  Master AttributeDef
# --------------------------------------------------------------------
# Purpose               :  SQL Script for load semantic table ATTRIB_DEF
# Target Table          :  ${DB_AGG}.ATTRIB_DEF
# ---------------------------------------------------------------------
# DATABASE VARIABLES AND SUBSTITUTE VALUES
#          VERTICA      =  ${DB_RUNNING}
#          PROCESS NAME =  ${JOB_NAME}
#          BUSINESSDATE =  ${DATE_DATE}
#          DTPVTT       =  ${DB_STAGE}
#          DTPVTO       =  ${DB_ODS}
#          DTPVTA       =  ${DB_AGG}
#          DTPVTC       =  ${DB_TRG}
#          DTPVTC       =  ${DB_COMMON}
#          DTPVTB       =  ${DB_BASE}
# ---------------------------------------------------------------------
# Change History:
# Version   Changed By              Date               Descriptions
# ---------------------------------------------------------------------
# 1.0       Watcharin Ko.           2020-12-09         Initial Version
# ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS VOL_ATTRIBUTEDEF  ;

CREATE LOCAL TEMP TABLE VOL_ATTRIBUTEDEF ON COMMIT PRESERVE ROWS AS
SELECT 
       ATTRIBUTEID AS ATTRIB_ID
      ,ATTRIBUTEID AS ATTRIB_CD
      ,NAME AS ATTRIB_NM
      ,DISPLAYNAME AS ATTRIB_DSPLY_NMM
      ,DESCRIPTION AS ATTRIB_DESC
FROM  ${DB_ODS}.DIM_CMT_ATTRIBUTEDEF
WHERE FILE_DATE = DATE'${DATE_DATE}';

--INSERT INTO DTPVTC.ATTRIB_DEF
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
      ATTRIB_ID
     ,ATTRIB_CD
     ,ATTRIB_NM
     ,ATTRIB_DSPLY_NMM
     ,ATTRIB_DESC
     ,REC_START_DT
     ,REC_END_DT
     ,REC_DELETED_FLAG
     ,CTL_ID
     ,INS_PROC_NAME
     ,INS_TXF_BATCHID
     ,UPD_PROC_NAME
     ,UPD_TXF_BATCHID
     ,EDW_ATTRIB_ID
     ,BUSINESS_DATE
)
SELECT 
      SRC.ATTRIB_ID AS ATTRIB_ID
     ,SRC.ATTRIB_CD AS ATTRIB_CD
     ,SRC.ATTRIB_NM AS ATTRIB_NM
     ,SRC.ATTRIB_DSPLY_NMM AS ATTRIB_DSPLY_NMM
     ,SRC.ATTRIB_DESC AS ATTRIB_DESC
     ,'${DATE_DATE} 00:00:00'::TIMESTAMP(0) AS REC_START_DT
     ,'9999-12-31 23:59:59' AS REC_END_DT
     ,0 AS REC_DELETED_FLAG
     ,'0' AS CTL_ID
     ,NULL AS INS_PROC_NAME
     ,NULL AS INS_TXF_BATCHID
     ,NULL AS UPD_PROC_NAME
     ,NULL AS UPD_TXF_BATCHID
     ,TGT.EDW_ATTRIB_ID AS EDW_ATTRIB_ID
     ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM VOL_ATTRIBUTEDEF AS SRC
LEFT JOIN ${DB_AGG}.ATTRIB_DEF AS TGT
ON SRC.ATTRIB_ID = TGT.ATTRIB_ID
;


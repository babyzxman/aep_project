/*#######################################################################
#  Script          :  Transform_OLAP_SUB_SUB_DAIL_PP_REVN_PACK_001.sql
#  Project         :  DTAC - AEP
#  Process name    :  SUB_DAIL_PP_REVN_PACK.sql
#  Team            :  BI
#  Developer       :  .
#  SA              :  
#  Description     :  Subscription Profile Daily
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTC.DAIL_PP_REVN_PACK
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
#  1.0		.	           18-01-2021	   Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS ${DB_STAGE}.VOL_DPRS ;

CREATE TABLE ${DB_STAGE}.VOL_DPRS AS
(
SELECT DPRS.DAY_ID
,DPRS.PACK_CODE
,DPRS.SBSCRPN_ID
,DPRS.CANCEL_PACK_FLAG
,SUM(DPRS.REVN_AMT) AS REVN_AMT
,SUM(DPRS.NO_REVN_DAY) AS NO_REVN_DAY
FROM ${DB_AGG}.DAIL_PP_REVN_SBSCRPN DPRS 
WHERE DPRS.DAY_ID = DATE '${DATE_DATE}' 
AND DPRS.NO_REVN_DAY > 0
AND DPRS.REVN_AMT > 0
AND SIM_SPCL_TYPE_CD IS NULL
GROUP BY DPRS.DAY_ID,DPRS.PACK_CODE,DPRS.SBSCRPN_ID,DPRS.CANCEL_PACK_FLAG
) ;


--INSERT INTO DTPVTC.DAIL_PP_REVN_PACK
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
  DAY_ID
  ,PACK_CODE
  ,NO_TRX_OF_ACTV_PACK
  ,TOTL_REVN_AMT_OF_ACTV_PACK
  ,NO_DAY_OF_EXPR_PACK
  ,TOTL_REVN_AMT_OF_EXPR_PACK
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
SELECT DPR.DAY_ID
      ,DPR.PACK_CODE
      ,COUNT(CASE WHEN CANCEL_PACK_FLAG = 'N' THEN SBSCRPN_ID END) AS NO_TRX_OF_ACTV_PACK
      ,SUM(CASE WHEN CANCEL_PACK_FLAG = 'N' THEN REVN_AMT ELSE 0.00  END) AS TOTL_REVN_AMT_OF_ACTV_PACK
	  ,SUM(CASE WHEN CANCEL_PACK_FLAG = 'Y' THEN NO_REVN_DAY ELSE 0  END) NO_DAY_OF_EXPR_PACK
      ,SUM(CASE WHEN CANCEL_PACK_FLAG = 'Y' THEN REVN_AMT ELSE 0.00  END) AS TOTL_REVN_AMT_OF_EXPR_PACK
	  ,CAST('${DATE_DATE}'|| ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
      ,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS REC_END_DT
      ,'0' AS REC_DELETED_FLAG
      ,'0' AS CTL_ID
      ,'SUB_DAIL_PP_REVN_SBSCRPN' AS INS_PROC_NAME
      ,CAST(NULL AS INT)  AS INS_TXF_BATCHID
	  ,'' AS UPD_PROC_NAME
	  ,CAST(NULL AS INT) AS UPD_TXF_BATCHID
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
      
FROM ${DB_STAGE}.VOL_DPRS DPR
GROUP BY 1,2 ;


DROP TABLE IF EXISTS ${DB_STAGE}.VOL_DPRS ;
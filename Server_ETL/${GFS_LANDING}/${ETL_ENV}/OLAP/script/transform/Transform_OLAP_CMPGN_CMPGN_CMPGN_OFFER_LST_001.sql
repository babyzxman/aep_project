/*#######################################################################
#  Script        :  Transform_OLAP_CMPGN_CMPGN_CMPGN_OFFER_LST_001.sql
#  Project       :  DTAC - AEP
#  Process name  :   
#  Team          :  BI
#  Developer     :  Maytavee J.
#  SA            :  
#  Description   :   
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script to load T3 
#  Target Table  :  DTPVTA.CMPGN_OFFER_LST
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
#  1.0       Maytavee.J     	  2020-11-13         Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS TEMP_OFFER_LIST  ;

CREATE LOCAL TEMPORARY TABLE IF NOT EXISTS TEMP_OFFER_LIST
ON COMMIT PRESERVE ROWS
AS
SELECT OFFERLIST.OFFERLISTID  AS CMPGN_OFFER_LST_ID
      ,OFFERLIST.OFFERLISTID  AS CMPGN_OFFER_LST_CD
      ,TRIM(OFFERLIST.NAME) AS CMPGN_OFFER_LST_NM
      ,OFFERLIST.RETIRED AS CMPGN_OFFER_LST_RTRD_FLG
      ,OFFERLIST.CREATEDATE AS CMPGN_OFFER_LST_CRTD_DTTM
      ,USM_CRTD.EMPLOYEEID AS CMPGN_OFFER_LST_CRTD_BY
      ,OFFERLIST.UPDATEDATE AS CMPGN_OFFER_LST_UPTD_DTTM
      ,USM_UPD.EMPLOYEEID AS CMPGN_OFFER_LST_UPTD_BY 
      ,OFFERLIST.FILE_DATE AS FILE_DATE
	   
FROM  ${DB_ODS}.DIM_CMT_CAMPAIGNOFFERLIST AS OFFERLIST
LEFT  JOIN ${DB_ODS}.DIM_CMT_CAMPAIGN_USM_USER USM_CRTD
ON    OFFERLIST.CREATEBY = USM_CRTD.USERID
AND   USM_CRTD.FILE_DATE = '${DATE_DATE}'::DATE 
LEFT  JOIN ${DB_ODS}.DIM_CMT_CAMPAIGN_USM_USER USM_UPD
ON    OFFERLIST.UPDATEBY = USM_UPD.USERID
AND   USM_UPD.FILE_DATE = '${DATE_DATE}'::DATE 
WHERE OFFERLIST.FILE_DATE = '${DATE_DATE}'::DATE ;

---------------------------------------------------------------------------------------------------------
-- INSERT TO TEMP OUTPUT TABLE
---------------------------------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
       CMPGN_OFFER_LST_ID
      ,CMPGN_OFFER_LST_CD
      ,CMPGN_OFFER_LST_NM
      ,CMPGN_OFFER_LST_RTRD_FLG
      ,CMPGN_OFFER_LST_CRTD_DTTM
      ,CMPGN_OFFER_LST_CRTD_BY
      ,CMPGN_OFFER_LST_UPTD_DTTM
      ,CMPGN_OFFER_LST_UPTD_BY
      ,REC_START_DT
      ,REC_END_DT
      ,REC_DELETED_FLAG
      ,CTL_ID
      ,INS_PROC_NAME
      ,INS_TXF_BATCHID
      ,UPD_PROC_NAME
      ,UPD_TXF_BATCHID
      ,EDW_CMPGN_OFFER_LST_ID
      ,EDW_CMPGN_OFFER_LST_CD
      ,BUSINESS_DATE	
)
SELECT TEMP.CMPGN_OFFER_LST_ID
      ,TEMP.CMPGN_OFFER_LST_CD
      ,TEMP.CMPGN_OFFER_LST_NM
      ,TEMP.CMPGN_OFFER_LST_RTRD_FLG
      ,TEMP.CMPGN_OFFER_LST_CRTD_DTTM
      ,TEMP.CMPGN_OFFER_LST_CRTD_BY
      ,TEMP.CMPGN_OFFER_LST_UPTD_DTTM
      ,TEMP.CMPGN_OFFER_LST_UPTD_BY
      ,'${DATE_DATE} 00:00:00'::TIMESTAMP(0) AS REC_START_DT
      ,'9999-12-31 23:59:59' AS REC_END_DT
      ,0 AS REC_DELETED_FLAG
      ,'0' AS CTL_ID
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
      ,TGT.EDW_CMPGN_OFFER_LST_ID AS EDW_CMPGN_OFFER_LST_ID
      ,TGT.EDW_CMPGN_OFFER_LST_CD AS EDW_CMPGN_OFFER_LST_CD
      ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
FROM TEMP_OFFER_LIST AS TEMP 
LEFT JOIN ${DB_AGG}.CMPGN_OFFER_LST AS TGT
ON TEMP.CMPGN_OFFER_LST_ID = TGT.CMPGN_OFFER_LST_ID
AND TEMP.CMPGN_OFFER_LST_CD = TGT.CMPGN_OFFER_LST_CD
;






/* #######################################################################
#  Script        :  Transform_OLAP_FIN_FIN_MNTH_VAS_REG_SUMM_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  FIN_MNTH_VAS_REG_SUMM 
#  Team          :  BI
#  Developer     :  Puvadee
#  SA            :  Kosin Yodped
#  Description   :  Transaction Finance
#  --------------------------------------------------------------------
#  Purpose       :  Summary Daily VAS Registration.
#  Target Table  :  DTPVTA.MNTH_VAS_REG_SUMM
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
#  1.0       Puvade I.        2020-12-10         Initial Version
#  2.0       Sunisa N.        2021-05-19         Flexy Project : Add column PKG_SNRO_ID
#  ---------------------------------------------------------------------
######################################################################## */ 

-----------------------------------------------------------------------------------------
-- CREATE TEMP TABLE. -- Summary Daily VAS Registration
-----------------------------------------------------------------------------------------
CREATE LOCAL TEMPORARY TABLE VOL_VAS_SUMM ON COMMIT PRESERVE ROWS AS 
(
	SELECT 
		  ${MONTH_ID} AS MNTH_ID,
		   OFFER_ID,
		   EVENT_STAT_TYPE_NM,
		   PRP_RFLL_INSTC_ID,
		   SERV_TYPE,
		   CO_TYPE_CD,
		   PKG_PROD_ID,
                   PKG_SNRO_ID,
		   SUM(REVN_AMNT) AS REVN_AMNT,
		   COUNT(IFNULL(SBSCRPN_ID,1)) AS N_SUBR
	FROM ${DB_AGG}.DAIL_VAS_REG
	WHERE MNTH_ID = '${MONTH_ID}'
	AND EVENT_STAT_TYPE_NM = 'S'
	GROUP BY 1,2,3,4,5,6,7,8
) ;


SELECT DROP_PARTITIONS('${DB_AGG}.MNTH_VAS_REG_SUMM','${MONTH_ID}','${MONTH_ID}','true');
SELECT PARTITION_TABLE('${DB_AGG}.MNTH_VAS_REG_SUMM');


-----------------------------------------------------------------------------------------
-- INSERT DATA
-----------------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
      MNTH_ID
     ,OFFER_ID
     ,EVENT_STAT_TYPE_NM
     ,PRP_RFLL_INSTC_ID
     ,SERV_TYPE
     ,REVN_AMNT
     ,CO_TYPE_CD
     ,PKG_PROD_ID
     ,PKG_SNRO_ID
     ,N_SUBR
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
      MNTH_ID
     ,OFFER_ID
     ,EVENT_STAT_TYPE_NM
     ,PRP_RFLL_INSTC_ID
     ,SERV_TYPE
     ,REVN_AMNT
     ,CO_TYPE_CD
     ,PKG_PROD_ID
     ,PKG_SNRO_ID
     ,N_SUBR
     ,CAST('${MONTH_LDATE}' AS TIMESTAMP(6)) AS REC_START_DT
     ,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS REC_END_DT
     ,0 AS REC_DELETED_FLAG
     ,NULL AS CTL_ID
     ,NULL AS INS_PROC_NAME
     ,NULL AS INS_TXF_BATCHID
     ,NULL AS UPD_PROC_NAME
     ,NULL AS UPD_TXF_BATCHID
     ,DATE '${MONTH_LDATE}' AS BUSINESS_DATE
FROM VOL_VAS_SUMM;


/* #######################################################################
#  Script        :  Transform_OLAP_FIN_FIN_MNTH_VAS_REG_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  FIN_MNTH_VAS_REG
#  Team          :  BI
#  Developer     :  Puvadee
#  SA            :  Kosin Yodped
#  Description   :  Monthly Vas Subsription
#  --------------------------------------------------------------------
#  Purpose       :  Monthly VAS Registration.
#  Target Table  :  DTPVTA.MNTH_VAS_REG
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

CREATE LOCAL TEMPORARY TABLE TMP_MNTH_VAS_REG ON COMMIT PRESERVE ROWS AS (
SELECT     
    ${MONTH_ID} AS MNTH_ID,
    OFFER_ID AS OFFER_ID,
    EVENT_STAT_TYPE_NM,
    PRP_RFLL_INSTC_ID,
    SERV_TYPE,
    CHNL_ID,
    AIRTM_CD_PROD_ID,
    CO_TYPE_CD,  -- Harmony, 2013-06-22
    PKG_PROD_ID,
    PKG_SNRO_ID,
    FEE_RATE,
    SUM(REVN_AMNT) AS REVN_AMNT,
    SUM(CNT_SUBR) AS N_SUBR,
    COUNT(DISTINCT IFNULL(SBSCRPN_ID,1)) AS UNQ_SUBR
FROM    ${DB_AGG}.DAIL_VAS_REG
WHERE     MNTH_ID = '${MONTH_ID}'
AND EVENT_STAT_TYPE_NM = 'S'
GROUP BY 1,2,3,4,5,6,7,8,9,10,11
) ;


SELECT DROP_PARTITIONS('${DB_AGG}.MNTH_VAS_REG','${MONTH_ID}','${MONTH_ID}','true');
SELECT PARTITION_TABLE('${DB_AGG}.MNTH_VAS_REG');


INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
      MNTH_ID
     ,OFFER_ID
     ,EVENT_STAT_TYPE_NM
     ,PRP_RFLL_INSTC_ID
     ,SERV_TYPE
     ,CHNL_ID
     ,AIRTM_CD_PROD_ID
     ,REVN_AMNT
     ,N_SUBR
     ,UNQ_SUBR
     ,CO_TYPE_CD 
     ,PKG_PROD_ID
     ,PKG_SNRO_ID
     ,FEE_RATE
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
     ,CHNL_ID
     ,AIRTM_CD_PROD_ID
     ,REVN_AMNT
     ,N_SUBR
     ,UNQ_SUBR
     ,CO_TYPE_CD
     ,PKG_PROD_ID
     ,PKG_SNRO_ID
     ,FEE_RATE
     ,CAST('${MONTH_LDATE}' AS TIMESTAMP(6)) AS REC_START_DT
     ,CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS REC_END_DT
     ,0 AS REC_DELETED_FLAG
     ,NULL AS CTL_ID
     ,NULL AS INS_PROC_NAME
     ,NULL AS INS_TXF_BATCHID
     ,NULL AS UPD_PROC_NAME
     ,NULL AS UPD_TXF_BATCHID
     ,DATE '${MONTH_LDATE}' AS BUSINESS_DATE
FROM TMP_MNTH_VAS_REG;


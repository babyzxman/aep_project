/*#######################################################################
#  
#  Project         :  DTAC - AEP
#  Process name    :  SUB_CORP_CUST_PROF_SB_HNDST.sql
#  Team            :  BI
#
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3 
#  Target Table    :  DTPVTA.CORP_CUST_PROF_SB_HNDST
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
#  1.0        Piyawan C.        09-02-2021       Initial Version
#  ---------------------------------------------------------------------
########################################################################*/

DROP TABLE IF EXISTS TEMP_DEVICE_HIST;
/* -------------------------------------
 --------- TEMP_DEVICE_HIST  ----------
----------------------------------------*/
CREATE LOCAL TEMPORARY TABLE TEMP_DEVICE_HIST ON COMMIT PRESERVE ROWS AS
SELECT  SUBR.*
        ,CUST_PROF.COMP_CD
        ,CUST_PROF.COMP_SHRT_NM
        ,HRDW_NUMB AS IMEI_NUM
        -- ,ROW_NUMBER () Over (PARTITION BY  dsdh.SBSCRPN_ID ORDER BY dsdh.rcrd_strt_dt DESC) AS R_NUM
		
FROM  ${DB_AGG}.CORP_CUST_PROF CUST_PROF 
INNER JOIN ${DB_BASE}.DWR_CCB_CS_SUBR_PCN  SUBR
ON    CUST_PROF .SBSCRPN_ID = SUBR.SBSCRPN_ID;


TRUNCATE TABLE ${DB_AGG}.CORP_CUST_PROF_SB_HNDST;
/* -------------------------------------------------------------
 --Target table => CORP_CUST_PROF_SB_HNDST
----------------------------------------------------------------*/
INSERT INTO  ${DB_STAGE}.${RTG_TABLE_NAME} 
( SBSCRPN_ID
 ,COMP_CD
 ,COMP_SHRT_NM
 ,HNDST_ID
 ,SBSCRPN_HNDST_STAT_TYPE_CD
 ,SBSCRPN_HNDST_STAT_TYPE_NM
 ,SBSCRPN_HNDST_STAT_TYPE_DESC
 ,EQUIP_BRAND_CD
 ,EQUIP_BRAND_NM
 ,HNDST_MODEL_CD
 ,HNDST_MODEL_NM
 ,HNDST_HW_MODEL_TYPE_CD
 ,HNDST_HW_MODEL_TYPE_DESC
 ,EDW_HNDST_ID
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
SELECT DSDH.SBSCRPN_ID AS SBSCRPN_ID
       ,DSDH.COMP_CD   AS COMP_CD
       ,DSDH.COMP_SHRT_NM AS COMP_SHRT_NM
       ,DSDH.IMEI_NUM   AS HNDST_ID
        --,HS.HRDW_NUMB  AS HNDST_ID
       ,HS.HRDW_STTS    AS HNDST_STAT_CD
       ,STTS.LONG_DESC  AS HNDST_STAT_NM
       ,NULL          AS HNDST_STAT_DESC
       ,HS.BRND_CODE  AS EQUIP_BRAND_CD -- HANDSET MODEL BRAND CODE
       ,BR.LONG_DESC  AS EQUIP_BRAND_NM    -- HANDSET MODEL BRAND NAME
       ,ML.MODL_CODE  AS HNDST_MODEL_CD -- HANDSET MODEL CODE
       ,ML.LONG_DESC  AS HNDST_MODEL_NM -- HANDSET MODEL NAME
       ,HT.HRDW_TYPE  AS HNDST_HW_MODEL_TYPE_CD
       ,HT.LONG_DESC  AS HNDST_HW_MODEL_TYPE_DESC
       ,NULL          AS EDW_HNDST_ID
        -- HANDSET MODEL HARDWARE TYPE DESC
       ,CAST('${DATE_DATE}'||' '||'00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
       ,'9999-12-31 23:59:59' AS REC_END_DT
       ,0    AS REC_DELETED_FLAG
       ,0    AS CTL_ID
       ,NULL AS INS_PROC_NAME
       ,NULL AS INS_TXF_BATCHID
       ,NULL AS UPD_PROC_NAME
       ,NULL AS UPD_TXF_BATCHID
       ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
 
FROM TEMP_DEVICE_HIST  DSDH

JOIN ( SELECT * 
       FROM ${DB_ODS}.DWO_CCB_RD_HRDW_PCN 
       WHERE FILE_DATE = (SELECT MAX(FILE_DATE) FROM  ${DB_ODS}.DWO_CCB_RD_HRDW_PCN)
      ) AS HS
ON   DSDH.IMEI_NUM = HS.HRDW_NUMB

LEFT JOIN ( SELECT * 
            FROM ${DB_ODS}.DIM_CCB_RD_HRDW_STTS 
            WHERE FILE_DATE = (SELECT MAX(FILE_DATE) FROM ${DB_ODS}.DIM_CCB_RD_HRDW_STTS)
           ) AS STTS
ON   HS.HRDW_STTS   = STTS.HRDW_STTS  
AND  STTS.LAST_CHNG_DTTM <= CAST('${DATE_DATE}'||' '||'23:59:59' AS TIMESTAMP(6))
 
LEFT JOIN ( SELECT * 
            FROM ${DB_ODS}.DIM_CCB_RD_BRND 
            WHERE FILE_DATE = (SELECT MAX(FILE_DATE) FROM ${DB_ODS}.DIM_CCB_RD_BRND)
           ) AS BR
ON HS.BRND_CODE = BR.BRND_CODE 

LEFT JOIN ( SELECT * 
            FROM ${DB_ODS}.DIM_CCB_RD_MODL 
            WHERE FILE_DATE = (SELECT MAX(FILE_DATE) FROM ${DB_ODS}.DIM_CCB_RD_MODL)
           ) AS ML
ON  BR.BRND_CODE = ML.BRND_CODE 
AND HS.modl_code = ML.modl_code

LEFT JOIN ( SELECT * 
            FROM ${DB_ODS}.DIM_CCB_RD_HRDW_TYPE 
            WHERE FILE_DATE =(SELECT MAX(FILE_DATE) FROM ${DB_ODS}.DIM_CCB_RD_HRDW_TYPE)
           ) AS HT
ON HT.HRDW_TYPE = ML.HRDW_TYPE
;
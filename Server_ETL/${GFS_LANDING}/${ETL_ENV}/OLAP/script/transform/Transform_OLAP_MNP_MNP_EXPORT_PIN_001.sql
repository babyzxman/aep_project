
/* #######################################################################
#  Script        :  Transform_OLAP_MNP_MNP_EXPORT_PIN_001.sql
#  Project       :  DTAC - AEP
#  Process name  :  MNP_MNP_EXPORT_PIN
#  Team          :  BI
#  Developer     :  NARUEBEJ H.
#  SA            :  NARUEBEJ H.
#  Description   :      SQL Script for 
#  --------------------------------------------------------------------
#  Purpose       :  SQL Script for 
#  Target Table  :  DTPVTA.MNP_EXPORT_PIN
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
#  1.0       NARUEBEJ H.     2022-09-05         Initial Version
#  ---------------------------------------------------------------------
######################################################################## */


CREATE LOCAL TEMP TABLE TMP_MNP_EXPORT_PIN
ON COMMIT PRESERVE ROWS
AS (
SELECT
	 PIN_REQ_ID
    ,CUST_NUMB
    ,MSISDN
    ,TELP_TYPE
    ,REQ_ID_NUMB
    ,COMP_CODE
    ,PIN_NUMB
    ,LAST_PIN_STATUS
    ,REJC_DESC
    ,PIN_REQ_BY
    ,TO_TIMESTAMP(FRST_PIN_REQ_DATE,'DD/MM/YYYY HH:MI:SS') AS FRST_PIN_REQ_DATE
    ,PIN_REQ_CHNL
    ,TO_TIMESTAMP(PIN_EXPR_DATE,'DD/MM/YYYY HH:MI:SS') AS PIN_EXPR_DATE
    ,TO_TIMESTAMP(PIN_VALD_EXPR_DATE,'DD/MM/YYYY HH:MI:SS') AS PIN_VALD_EXPR_DATE
    ,RETN_STTS
    ,CNCL_BY
    ,TO_TIMESTAMP(PIN_CNCL_DATE,'DD/MM/YYYY HH:MI:SS') AS PIN_CNCL_DATE
    ,TO_TIMESTAMP(PIN_REJC_DATE,'DD/MM/YYYY HH:MI:SS') AS PIN_REJC_DATE
    ,GRUP_CODE
    ,SGMT_CODE
    ,OSTD_FLAG
    ,PENT_FLAG
    ,IMEI_NUMB
    ,REQ_SCEN_ID
    ,PORT_OUT_TRNS_ID
    ,TO_TIMESTAMP(LAST_CHNG_DATE,'DD/MM/YYYY HH:MI:SS') AS LAST_CHNG_DATE
    ,TRNS_ID
    ,SBSCRPN_ID
FROM ${DB_ODS}.DWO_MNP_EXPORT_PIN AS MEPIN
WHERE MEPIN.FILE_DATE = '${DATE_DATE}'::DATE
)
SEGMENTED BY HASH(PIN_REQ_ID,SBSCRPN_ID) ALL NODES;

CREATE LOCAL TEMP TABLE TMP_MNP_EXPORT_PIN_AGGSTTS
ON COMMIT PRESERVE ROWS
AS (
SELECT
     CAST(TO_CHAR(FRST_PIN_REQ_DATE,'YYYYMM') AS INT) AS MNTH_ID
	,PIN_REQ_ID AS PIN_RQST_ID
    ,CUST_NUMB
    ,MSISDN
    ,TELP_TYPE
    ,REQ_ID_NUMB
    ,COMP_CODE
    ,PIN_NUMB
    ,FIRST_VALUE(LAST_PIN_STATUS) OVER(PARTITION BY TRNS_ID,PIN_REQ_ID,SBSCRPN_ID ORDER BY FRST_PIN_REQ_DATE ASC) FRST_PIN_STATUS --- CHOOSE FIRST STATUS OF EACH DAY
    ,FIRST_VALUE(REJC_DESC) OVER(PARTITION BY TRNS_ID,PIN_REQ_ID,SBSCRPN_ID ORDER BY FRST_PIN_REQ_DATE ASC) FRST_REJC_DESC        --- CHOOSE FIRST DESC OF EACH DAY
    ,LAST_PIN_STATUS
    ,REJC_DESC
    ,PIN_REQ_BY
    ,FRST_PIN_REQ_DATE
    ,PIN_REQ_CHNL
    ,PIN_EXPR_DATE
    ,PIN_VALD_EXPR_DATE
    ,RETN_STTS
    ,CNCL_BY
    ,PIN_CNCL_DATE
    ,PIN_REJC_DATE
    ,GRUP_CODE
    ,SGMT_CODE
    ,OSTD_FLAG
    ,PENT_FLAG
    ,IMEI_NUMB
    ,REQ_SCEN_ID
    ,PORT_OUT_TRNS_ID
    ,LAST_CHNG_DATE
    ,TRNS_ID
    ,SBSCRPN_ID
FROM TMP_MNP_EXPORT_PIN
LIMIT 1 OVER(PARTITION BY TRNS_ID,PIN_REQ_ID,SBSCRPN_ID ORDER BY LAST_CHNG_DATE DESC)  --- CHOOSE ONLY LATEST UPDATE 
)
SEGMENTED BY HASH(TRNS_ID,PIN_RQST_ID,SBSCRPN_ID) ALL NODES;



--- Drop partition by current business date

SELECT DROP_PARTITIONS ('${DB_AGG}.MNP_EXPORT_PIN', '${DATE_DATE}'::DATE, '${DATE_DATE}'::DATE );

-- update last pin record
UPDATE ${DB_AGG}.MNP_EXPORT_PIN AS TGT
    SET MNTH_ID             = SRC.MNTH_ID
    ,TEL_TYPE               = SRC.TELP_TYPE 
    ,ID_NUMB                = SRC.REQ_ID_NUMB 
    ,COMP_CD                = SRC.COMP_CODE 
    ,PIN_CD                 = SRC.PIN_NUMB 
    ,PIN_STTS               = SRC.LAST_PIN_STATUS 
    ,RQST_BY                = SRC.PIN_REQ_BY 
    ,PIN_RQST_DTTM          = SRC.FRST_PIN_REQ_DATE 
    ,PIN_RQST_CHNL          = SRC.PIN_REQ_CHNL 
    ,PIN_EXPR_DTTM          = SRC.PIN_EXPR_DATE 
    ,PIN_VALIDATE_EXPR_DTTM = SRC.PIN_VALD_EXPR_DATE 
    ,RETENTION_STTS         = SRC.RETN_STTS 
    ,CNCL_BY                = SRC.CNCL_BY 
    ,PIN_CNCL_DTTM          = SRC.PIN_CNCL_DATE 
    ,REJECT_DESC            = SRC.REJC_DESC 
    ,PIN_REJECT_DTTM        = SRC.PIN_REJC_DATE 
    ,GRUP_CD                = SRC.GRUP_CODE 
    ,SEGMENT                = SRC.SGMT_CODE 
    ,OUTSTANDING_FLAG       = SRC.OSTD_FLAG 
    ,PENALTY_FLAG           = SRC.PENT_FLAG 
    ,IMEI_NUMB              = SRC.IMEI_NUMB 
    ,SCNR_ID                = SRC.REQ_SCEN_ID 
    ,PORT_OUT_RQST_ID       = SRC.PORT_OUT_TRNS_ID 
    ,LAST_CHNG_DATE         = SRC.LAST_CHNG_DATE
    ,TRNS_ID                = SRC.TRNS_ID 
    ,UPD_PROC_NAME          = '${PROCESS_NAME}'
    ,UPD_TXF_BATCHID        = ${EXECUTION_ID}
FROM TMP_MNP_EXPORT_PIN_AGGSTTS AS SRC
WHERE SRC.TRNS_ID     = TGT.TRNS_ID
  AND SRC.PIN_RQST_ID = TGT.PIN_RQST_ID
  AND SRC.SBSCRPN_ID  = TGT.SBSCRPN_ID
  AND TGT.BUSINESS_DATE >= date'${DATE_DATE}' - 1
 ;
  
/* -------------------------------------------------------------
--TRUNCATE => DTPVTT.DWR_CCB_CS_BRBN_CNTC_SCD1
----------------------------------------------------------------*/
--TRUNCATE TABLE ${DB_STAGE}.${RTG_TABLE_NAME} ;

/* -------------------------------------------------------------
--Insert/Update => DWR_CCB_CS_BRBN_CNTC
----------------------------------------------------------------*/

INSERT INTO ${DB_AGG}.MNP_EXPORT_PIN 
(
     MNTH_ID
    ,PIN_RQST_ID
    ,CUST_NUMB
    ,SUBR_NUMB
    ,TEL_TYPE
    ,ID_NUMB
    ,COMP_CD
    ,PIN_CD
    ,PIN_STTS
    ,RQST_BY
    ,PIN_RQST_DTTM
    ,PIN_RQST_CHNL
    ,PIN_EXPR_DTTM
    ,PIN_VALIDATE_EXPR_DTTM
    ,RETENTION_STTS
    ,CNCL_BY
    ,PIN_CNCL_DTTM
    ,REJECT_DESC
    ,PIN_REJECT_DTTM
    ,GRUP_CD
    ,SEGMENT
    ,OUTSTANDING_FLAG
    ,PENALTY_FLAG
    ,IMEI_NUMB
    ,SCNR_ID
    ,PORT_OUT_RQST_ID
    ,LAST_CHNG_DATE
    ,TRNS_ID
    ,FRST_PIN_STATUS
    ,FRST_PIN_REJC_DESC
    ,SBSCRPN_ID
	,BUSINESS_DATE
	,INS_PROC_NAME
    ,INS_TXF_BATCHID
)
SELECT
	    MEPIN.MNTH_ID
       ,MEPIN.PIN_RQST_ID
       ,MEPIN.CUST_NUMB
       ,MEPIN.MSISDN
       ,MEPIN.TELP_TYPE 
       ,MEPIN.REQ_ID_NUMB 
       ,MEPIN.COMP_CODE 
       ,MEPIN.PIN_NUMB 
       ,MEPIN.LAST_PIN_STATUS 
       ,MEPIN.PIN_REQ_BY 
       ,MEPIN.FRST_PIN_REQ_DATE 
       ,MEPIN.PIN_REQ_CHNL 
       ,MEPIN.PIN_EXPR_DATE 
       ,MEPIN.PIN_VALD_EXPR_DATE 
       ,MEPIN.RETN_STTS 
       ,MEPIN.CNCL_BY 
       ,MEPIN.PIN_CNCL_DATE 
       ,MEPIN.REJC_DESC 
       ,MEPIN.PIN_REJC_DATE 
       ,MEPIN.GRUP_CODE 
       ,MEPIN.SGMT_CODE 
       ,MEPIN.OSTD_FLAG 
       ,MEPIN.PENT_FLAG 
       ,MEPIN.IMEI_NUMB 
       ,MEPIN.REQ_SCEN_ID 
       ,MEPIN.PORT_OUT_TRNS_ID 
       ,MEPIN.LAST_CHNG_DATE
       ,MEPIN.TRNS_ID 
       ,MEPIN.FRST_PIN_STATUS
       ,MEPIN.FRST_REJC_DESC
       ,MEPIN.SBSCRPN_ID
	   ,'${DATE_DATE}'::DATE AS BUSINESS_DATE
       ,'${PROCESS_NAME}'
       ,${EXECUTION_ID}
FROM TMP_MNP_EXPORT_PIN_AGGSTTS AS MEPIN
LEFT JOIN ${DB_AGG}.MNP_EXPORT_PIN AS REPIN
	ON MEPIN.TRNS_ID    = REPIN.TRNS_ID
  AND MEPIN.PIN_RQST_ID = REPIN.PIN_RQST_ID
  AND MEPIN.SBSCRPN_ID  = REPIN.SBSCRPN_ID
WHERE REPIN.TRNS_ID IS NULL;



/*#######################################################################
# Script                :  Transform_OLAP_MNP_OB_MNP_PORT_IN_D_001.sql
# Project               :  DTAC - AEP
# Process name          :  MNP_OB_MNP_PORT_IN_D
# Team                  :  BI
# Developer             :  Watcharin Ko.
# SA                    :  Porntip Soponchai <PorntipS@dtac.co.th>
# Description           :  
# --------------------------------------------------------------------
# Purpose               :  SQL Script to load T3
# Target Table          :  ${DB_AGG}.OB_MNP_PORT_IN_D
# ---------------------------------------------------------------------
# DATABASE VARIABLES AND SUBSTITUTE VALUES
#          VERTICA      =  ${DB_RUNNING}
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
# 1.0       Watcharin Ko.           2020-10-14         Initial Version
# ---------------------------------------------------------------------
########################################################################*/

CREATE LOCAL TEMPORARY TABLE VOL_TEMP1 ON COMMIT PRESERVE ROWS AS
SELECT
       SC_USER.USER_CODE
      ,SC_USER.USER_CHNL AS CHNL_ID
      ,SC_USER.USER_CHNL AS CHNL_CD
      ,SC_USER_CHNL.USER_CHNL_DESC AS CHNL_NM
      ,SC_USER.LOCN_CODE
      ,LOCN.LOCN_NAME
FROM  ${DB_ODS}.DIM_CCB_SC_USER AS SC_USER
LEFT  JOIN ${DB_ODS}.DIM_CCB_SC_USER_CHNL AS SC_USER_CHNL
ON    SC_USER.USER_CHNL=SC_USER_CHNL.USER_CHNL
AND   SC_USER.FILE_DATE= SC_USER_CHNL.FILE_DATE
LEFT  JOIN ${DB_ODS}.DIM_CCB_PY_LOCN  AS LOCN
ON    SC_USER.LOCN_CODE = LOCN.LOCN_CODE
AND   SC_USER.FILE_DATE= LOCN.FILE_DATE
WHERE SC_USER.FILE_DATE= DATE '${DATE_DATE}' ;

CREATE LOCAL TEMPORARY TABLE VOL_MNP_TBL_PAYMENT_DETAIL ON COMMIT PRESERVE ROWS AS
SELECT 
      A.MNP_PY_STATUS,
      A.CRM_ORDER_ID,
      A.SUBR_NUMB
FROM 
(
SELECT
      A.MNP_PY_STATUS,
      A.CRM_ORDER_ID,
      A.SUBR_NUMB,
      RANK() OVER (PARTITION BY A.CRM_ORDER_ID,A.SUBR_NUMB ORDER BY A.CRTD_DTTM DESC ) AS SEQ_RANK
FROM  ${DB_BASE}.DWR_MNP_TBL_PAYMENT_DETAIL AS A
) A
WHERE SEQ_RANK = 1
;

CREATE LOCAL TEMPORARY TABLE VOL_CCB_CS_PKPL_PCN ON COMMIT PRESERVE ROWS AS
SELECT 
      A.PACK_CODE,
      A.PACK_DESC,
      A.PACK_TYPE,
      MAX(A.EFFC_DATE) AS OFFER_START_DT, 
      MAX(A.EXPR_DATE)AS OFFER_END_DT
FROM  ${DB_BASE}.DWR_CCB_CS_PKPL_PCN AS A 
GROUP BY A.PACK_CODE,A.PACK_DESC,A.PACK_TYPE ;

CREATE LOCAL TEMP TABLE IF NOT EXISTS VOL_NEW_PORT_IN ON COMMIT PRESERVE ROWS AS
SELECT 
      A.CRM_ORDER_ID,
      A.PORT_ID,
      B.PORT_TYPE,
      A.MNP_SEND_DTTM,
      A.PORT_DTTM,
      B.MNP_ORDER_ID_STTS,
      A.SUBR_NUMB,
      A.ORGN_OPTR_CODE,
      B.DONOR_OPTR_CODE,
      B.TELP_TYPE,
      A.SUBR_STTS,
      A.SIM_CARD_NUMB,
      C.DEAL_NUMB,
      C.DEAL_NAME,
      A.AREA_CODE,
      C.CARD_IMSI_GROUP,
      CAST(NULL AS INT) AS HLR,
      I.CHNL_NM, 
      I.LOCN_NAME AS LOCN_NM, 
      A.CRTD_BY,
      B.TITL_NAME,
      B.DONR_NAME_1,
      B.DONR_NAME_2,
      B.DONR_ID_NUMB,
      B.DONR_ID_TYPE,
      B.BRTH_DATE,
      E.MAIL_ADDR_1,
      E.MAIL_ADDR_2,
      E.MAIL_PRVN_CODE,
      E.MAIL_PSCD_CODE,
      E.HOME_NUMB,
      E.HOME_FAX,
      E.OFFI_NUMB,
      E.OFFI_FAX,
      A.PKGP_GRUP,
      H.PACK_DESC AS OFFER_NM,
      K.PACK_TYPE AS ADDI_TYPE,
      CAST(CASE WHEN J.ADDI_PKGP_CODE LIKE '21230%' THEN 'Additional VAS Pocket' 
                WHEN K.PACK_TYPE = '20'             THEN 'Additional'
                WHEN K.PACK_TYPE = '30'             THEN 'Supplementary'
           END AS VARCHAR(21)) AS ADDI_PKGP_TYPE_CD,
      J.ADDI_PKGP_CODE AS ADDI_PKGP_CD,
      K.PACK_DESC AS  ADDI_PKGP_NM,
      B.CUST_TYPE,
      C.IMSI,
      CASE WHEN B.TELP_TYPE = 'TEL' THEN A.ACTL_CUST_NO END ACCT_POST_PAID,
      CASE WHEN B.TELP_TYPE = 'PRE' THEN A.ACTL_CUST_NO END ACCT_PRE_PAID,
      CAST(NULL AS DATE) AS RCPT_DATE,
      CAST(NULL AS VARCHAR(20))   AS RCPT_NUMB,
      CAST(NULL AS DECIMAL(12,2)) AS RCPT_VLUE,
      CAST(NULL AS VARCHAR(12))   AS RECEIPT_USER,
      CAST(NULL AS DECIMAL(12,2)) AS RCPT_WHTX,
      F.MNP_PY_STATUS,
      A.MNUL_FLAG,
      A.CMPT_MNUL_DTTM,
      A.CMPT_MNUL_BY,
      CAST('3G' AS VARCHAR(2)) AS SRC
FROM  ${DB_BASE}.DWR_MNP_TBL_ORDER_MSISDN AS A
INNER JOIN ${DB_BASE}.DWR_MNP_TBL_PORTIN_ORDER AS B
ON    A.CRM_ORDER_ID   = B.CRM_ORDER_ID
LEFT  JOIN ${DB_BASE}.DWR_MNP_TBL_MSISDN_SIM AS C
ON    A.CRM_ORDER_ID   = C.CRM_ORDER_ID
AND   A.SUBR_NUMB      = C.SUBR_NUMB
AND   A.SIM_CARD_NUMB  = C.SIM_CARD_NUMB
LEFT  JOIN ${DB_BASE}.DWR_MNP_TBL_ORDER_ADDRESS AS E
ON    A.CRM_ORDER_ID   = E.CRM_ORDER_ID
LEFT  JOIN VOL_MNP_TBL_PAYMENT_DETAIL AS F
ON    A.CRM_ORDER_ID   = F.CRM_ORDER_ID
AND   A.SUBR_NUMB      = F.SUBR_NUMB
LEFT  JOIN VOL_CCB_CS_PKPL_PCN AS H
ON    A.PKGP_GRUP      =  H.PACK_CODE
LEFT  JOIN VOL_TEMP1 AS I
ON    A.CRTD_BY        = I.USER_CODE
LEFT  JOIN ${DB_BASE}.DWR_MNP_TBL_ORDER_PACKAGE AS J
ON    A.CRM_ORDER_ID   = J.CRM_ORDER_ID
AND   A.SUBR_NUMB      = J.SUBR_NUMB
LEFT  JOIN VOL_CCB_CS_PKPL_PCN AS K
 ON   J.ADDI_PKGP_CODE = K.PACK_CODE
WHERE A.REQ_TYPE = 'I'
AND (CAST(A.CRTD_DTTM  AS DATE)      = DATE '${DATE_DATE}' 
OR  (CAST(A.RETN_VALD_DTTM AS DATE)  = DATE '${DATE_DATE}' 
OR   CAST(A.VAL2_VALID_DTTM AS DATE) = DATE '${DATE_DATE}' 
OR   CAST(A.VAL1_VALID_DTTM AS DATE) = DATE '${DATE_DATE}' 
OR   CAST(A.PORT_DTTM AS DATE)       = DATE '${DATE_DATE}' 
OR   CAST(A.RETN_DTTM AS DATE)       = DATE '${DATE_DATE}' 
OR   CAST(A.PKGP_REQS_DTTM AS DATE)  = DATE '${DATE_DATE}' 
OR   CAST(A.VAL2_DTTM AS DATE)       = DATE '${DATE_DATE}' 
OR   CAST(A.CLH_RESP_DTTM AS DATE)   = DATE '${DATE_DATE}' 
OR   CAST(A.MNP_SEND_DTTM AS DATE)   = DATE '${DATE_DATE}' 
OR   CAST(A.CMPT_MNUL_DTTM AS DATE)  = DATE '${DATE_DATE}' 
OR   CAST(A.CANC_DTTM AS DATE)       = DATE '${DATE_DATE}' 
OR   CAST(A.MNP_RESP_DTTM AS DATE)   = DATE '${DATE_DATE}' 
OR   CAST(A.DONR_VALD_DTTM AS DATE)  = DATE '${DATE_DATE}' 
OR   CAST(A.UPDT_DTTM AS DATE)       = DATE '${DATE_DATE}' 
OR   CAST(A.CLH_CONF_DTTM AS DATE)   = DATE '${DATE_DATE}' 
OR   CAST(A.VAL1_DTTM AS DATE)       = DATE '${DATE_DATE}' )) ;

---------------------------------------------------------------------------------------------------------
-- INSERT TO TEMP OUTPUT TABLE
---------------------------------------------------------------------------------------------------------
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
       DAY_ID
      ,CRM_ORDER_ID
      ,PORT_ID
      ,PORT_TYPE
      ,MNP_SEND_DTTM
      ,PORT_DTTM
      ,MNP_ORDER_ID_STTS
      ,SUBR_NUMB
      ,ORGN_OPTR_CODE
      ,DONOR_OPTR_CODE
      ,TELP_TYPE
      ,SUBR_STTS
      ,DTR_CHNL_NM
      ,RTR_CHNL_NM
      ,RTR_CD
      ,RTR_NM
      ,RTR_ZONE
      ,RTR_PROVNC_ID
      ,DEAL_NUMB
      ,DEAL_NAME
      ,AREA_CODE
      ,CARD_IMSI_GROUP
      ,HLR
      ,CHNL_NM
      ,LOCN_NM
      ,CRTD_BY
      ,TITL_NAME
      ,DONR_NAME_1
      ,DONR_NAME_2
      ,DONR_ID_NUMB
      ,DONR_ID_TYPE
      ,BRTH_DATE
      ,MAIL_ADDR_1
      ,MAIL_ADDR_2
      ,MAIL_PRVN_CODE
      ,MAIL_PSCD_CODE
      ,HOME_NUMB
      ,HOME_FAX
      ,OFFI_NUMB
      ,OFFI_FAX
      ,PKGP_GRUP
      ,OFFER_NM
      ,ADDI_PKGP_TYPE_CD
      ,ADDI_PKGP_CD
      ,ADDI_PKGP_NM
      ,CUST_TYPE
      ,SIM_CARD_NUMB
      ,IMSI
      ,ACCT_POST_PAID
      ,ACCT_PRE_PAID
      ,RCPT_DATE
      ,RCPT_NUMB
      ,RCPT_VLUE
      ,RECEIPT_USER
      ,RCPT_WHTX
      ,MNP_PY_STATUS
      ,MNUL_FLAG
      ,CMPT_MNUL_DTTM
      ,CMPT_MNUL_BY
      ,REC_START_DT
      ,REC_END_DT
      ,INS_PROC_NAME
      ,INS_TXF_BATCHID
      ,CTL_ID
      ,REC_DELETED_FLAG
      ,UPD_PROC_NAME
      ,UPD_TXF_BATCHID
      ,BUSINESS_DATE
)
SELECT 
       DATE '${DATE_DATE}' AS DAY_ID
      ,CRM_ORDER_ID
      ,PORT_ID
      ,PORT_TYPE
      ,MNP_SEND_DTTM
      ,PORT_DTTM
      ,MNP_ORDER_ID_STTS
      ,SUBR_NUMB
      ,ORGN_OPTR_CODE
      ,DONOR_OPTR_CODE
      ,CASE WHEN TELP_TYPE = 'TEL' THEN 'Postpaid' WHEN TELP_TYPE = 'PRE' THEN 'Prepaid' END AS TELP_TYPE
      ,SUBR_STTS
      ,NULL AS DTR_CHNL_NM
      ,NULL AS RTR_CHNL_NM
      ,NULL AS RTR_CD
      ,NULL AS RTR_NM
      ,NULL AS RTR_ZONE
      ,NULL AS RTR_PROVNC_ID
      ,DEAL_NUMB
      ,DEAL_NAME
      ,AREA_CODE
      ,CARD_IMSI_GROUP
      ,HLR
      ,CHNL_NM
      ,LOCN_NM
      ,CRTD_BY
      ,TITL_NAME
      ,DONR_NAME_1
      ,DONR_NAME_2
      ,DONR_ID_NUMB
      ,DONR_ID_TYPE
      ,BRTH_DATE
      ,MAIL_ADDR_1
      ,MAIL_ADDR_2
      ,MAIL_PRVN_CODE
      ,MAIL_PSCD_CODE
      ,HOME_NUMB
      ,HOME_FAX
      ,OFFI_NUMB
      ,OFFI_FAX
      ,PKGP_GRUP
      ,OFFER_NM
      ,ADDI_PKGP_TYPE_CD
      ,ADDI_PKGP_CD
      ,ADDI_PKGP_NM
      ,CUST_TYPE
      ,SIM_CARD_NUMB
      ,IMSI
      ,ACCT_POST_PAID
      ,ACCT_PRE_PAID
      ,RCPT_DATE
      ,RCPT_NUMB
      ,RCPT_VLUE
      ,RECEIPT_USER
      ,RCPT_WHTX
      ,MNP_PY_STATUS
      ,MNUL_FLAG
      ,CMPT_MNUL_DTTM
      ,CMPT_MNUL_BY
      ,CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS REC_START_DT
      ,'9999-12-31 23:59:59'                               AS REC_END_DT
      ,NULL AS INS_PROC_NAME
      ,NULL AS INS_TXF_BATCHID
      ,NULL AS CTL_ID
      ,0 AS REC_DELETED_FLAG
      ,NULL AS UPD_PROC_NAME
      ,NULL AS UPD_TXF_BATCHID
      ,DATE '${DATE_DATE}'                                 AS BUSINESS_DATE
FROM  VOL_NEW_PORT_IN ;


/*#######################################################################
#  Script               :  Transform_OLAP_IUSAGE_IUSAGE_DAIL_IR_OUTBOUND_USG_004.sql
#  Project              :  DTAC - AEP
#  Process name         :  IUSAGE_DAIL_IR_OUTBOUND_USG
#  Team                 :  BI
#  Developer            :  Aman M.
#  SA                   :  Ugrite Hita
#  Description          :  USAGE DAILY
#  --------------------------------------------------------------------
#  Purpose              :  SQL Script to load T3 .
#  Target Table         :  DTPHTA.DAIL_IR_OUTBOUND_USG
#  ---------------------------------------------------------------------
#  DATABASE VARIABLES AND SUBSTITUTE VALUES
#      ${DB_RUNNING}  =  IMPALA
#      ${DB_STAGE}    =  DTPHTT
#      ${DB_ODS}      =  DTPHTO
#      ${DB_AGG}      =  DTPHTA
#      ${DB_TRG}      =  DTPHTC
#      ${DB_COMMON}   =  DTPHTC
#      ${DB_BASE}     =  DTPHTB
#  ---------------------------------------------------------------------
#  Change History:
#  Version   Changed By              Date                    Descriptions
#  ---------------------------------------------------------------------
#  1.0     Aman M.            2020-12-03         Initial Version
#  2.0     Gun  T.            2021-03-15         Combine TAP, PREPAID, POSTPAID.
#  3.0     Nattawut K.        2023-10-09         Add column IMSI_NUM
#  ---------------------------------------------------------------------
########################################################################*/
TRUNCATE ${DB_STAGE}.${RTG_TABLE_NAME};

-- TAP. : dail_ir_outbound_usg_iusage
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
     NTWK_ACTY_START_DT
    ,SBSCRPN_ID
    ,NTWK_ACTY_DIRCTN_CD
    ,USG_SRVC_PROD_ID
    ,SRVC_TYPE_CD
    ,ACCT_TYPE_CD
    ,ACCT_CLASS_CD
    ,OFFER_ID
    ,ADD_OFFER_ID
    ,ADD_PROD_ID
    ,SRVC_PROD_ID
    ,ORIGNG_NTWK_CD
    ,ORIGNG_CNTRY_ID
    ,TRMNG_CNTRY_ID
    ,TRMNG_CONTINENT_ZONE_ID
    ,CALL_DEST
    ,R2M_IND
    ,HAPP_GO_INTR_IND
    ,PREP_CAML_IND
    ,INFO_SRC
    ,NCALL
    ,ACTL_DUR_SEC
    ,ACTL_DUR_MIN
    ,CHRG_DUR_SEC
    ,CHRG_DUR_MIN
    ,ACTL_VOL
    ,CHRG_VOL
    ,ACTL_AMNT
    ,SDR_AMNT
    ,BASE_AMNT
    ,CO_TYPE_CD
    ,RAT_TYPE_CD
    ,REC_END_DT
    ,REC_DELETED_FLAG
    ,CTL_ID
    ,INS_PROC_NAME
    ,INS_TXF_BATCHID
    ,UPD_PROC_NAME
    ,UPD_TXF_BATCHID
    ,DW_LAST_UPDATE_TIME
    ,PROCESS_NAME
    ,EXECUTION_ID
    ,REC_START_DT
	,IMSI_NUM
)
SELECT
     CAST(NTWK_ACTY_START_DT AS VARCHAR(10)) AS NTWK_ACTY_START_DT
    ,SBSCRPN_ID
    ,CAST(NTWK_ACTY_DIRCTN_CD AS INT) AS NTWK_ACTY_DIRCTN_CD
    ,USG_SRVC_PROD_ID
    ,CAST(SRVC_TYPE_CD AS integer) as SRVC_TYPE_CD
    ,cast(ACCT_TYPE_CD as integer) as ACCT_TYPE_CD
    ,ACCT_CLASS_CD
    ,CAST(OFFER_ID AS VARCHAR(10)) AS OFFER_ID
    ,CAST(ADD_OFFER_ID AS VARCHAR(8)) AS ADD_OFFER_ID
    ,ADD_PROD_ID
    ,SRVC_PROD_ID
    ,CAST(ORIGNG_NTWK_CD AS VARCHAR(255)) AS ORIGNG_NTWK_CD
    ,ORIGNG_CNTRY_ID
    ,TRMNG_CNTRY_ID
    ,CAST(TRMNG_CONTINENT_ZONE_ID AS INT) AS TRMNG_CONTINENT_ZONE_ID
    ,cast(CALL_DEST as integer)  as CALL_DEST
    ,CAST(R2M_IND AS INT) AS R2M_IND
    ,HAPP_GO_INTR_IND
    ,CAST(PREP_CAML_IND AS INT) AS PREP_CAML_IND
    ,INFO_SRC
    ,CAST(NCALL                   AS INT           ) AS NCALL
    ,CAST(ACTL_DUR_SEC            AS DECIMAL(18,4) ) AS ACTL_DUR_SEC
    ,CAST(ACTL_DUR_MIN            AS DECIMAL(18,4) ) AS ACTL_DUR_MIN
    ,CAST(CHRG_DUR_SEC            AS DECIMAL(18,4) ) AS CHRG_DUR_SEC
    ,CAST(CHRG_DUR_MIN            AS DECIMAL(18,4) ) AS CHRG_DUR_MIN
    ,CAST(ACTL_VOL                AS DECIMAL(18,4) ) AS ACTL_VOL
    ,CAST(CHRG_VOL                AS DECIMAL(18,4) ) AS CHRG_VOL
    ,CAST(ACTL_AMNT               AS DECIMAL(18,4) ) AS ACTL_AMNT
    ,CAST(SDR_AMNT                AS DECIMAL(18,6) ) AS SDR_AMNT
    ,CAST(BASE_AMNT               AS DECIMAL(18,6) ) AS BASE_AMNT
    ,CAST(CO_TYPE_CD              AS VARCHAR(2))     AS CO_TYPE_CD
    ,CAST(NULL                    AS INT           ) AS RAT_TYPE_CD
    ,CAST('9999-12-31 23:59:59'   AS TIMESTAMP     ) AS REC_END_DT
    ,CAST(0                       AS INT           ) AS REC_DELETED_FLAG
    ,CAST(NULL                    AS VARCHAR(10)   ) AS CTL_ID
    ,CAST(NULL                    AS VARCHAR(30)   ) AS INS_PROC_NAME
    ,CAST(NULL                    AS INT           ) AS INS_TXF_BATCHID
    ,CAST(NULL                    AS VARCHAR(30)   ) AS UPD_PROC_NAME
    ,CAST(NULL                    AS INT           ) AS UPD_TXF_BATCHID
    ,CAST(NOW()                   AS TIMESTAMP     ) AS DW_LAST_UPDATE_TIME
    ,CAST('${PROCESS_NAME}'       AS VARCHAR(300)  ) AS PROCESS_NAME
    ,CAST(${EXECUTION_ID}         AS BIGINT        ) AS EXECUTION_ID
    ,CAST('${DATE_DATE}'          AS VARCHAR(10)   ) AS REC_START_DT
    ,CAST(IMSI_NUM                AS  VARCHAR(50)  ) AS IMSI_NUM
FROM  DTPHTT.VOL_DAIL_IR_OUTB_USG_TAP;

-- PREPAID.
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
     NTWK_ACTY_START_DT
    ,SBSCRPN_ID
    ,NTWK_ACTY_DIRCTN_CD
    ,USG_SRVC_PROD_ID
    ,SRVC_TYPE_CD
    ,ACCT_TYPE_CD
    ,ACCT_CLASS_CD
    ,OFFER_ID
    ,ADD_OFFER_ID
    ,ADD_PROD_ID
    ,SRVC_PROD_ID
    ,ORIGNG_NTWK_CD
    ,ORIGNG_CNTRY_ID
    ,TRMNG_CNTRY_ID
    ,TRMNG_CONTINENT_ZONE_ID
    ,CALL_DEST
    ,R2M_IND
    ,HAPP_GO_INTR_IND
    ,PREP_CAML_IND
    ,INFO_SRC
    ,NCALL
    ,ACTL_DUR_SEC
    ,ACTL_DUR_MIN
    ,CHRG_DUR_SEC
    ,CHRG_DUR_MIN
    ,ACTL_VOL
    ,CHRG_VOL
    ,ACTL_AMNT
    ,SDR_AMNT
    ,BASE_AMNT
    ,CO_TYPE_CD
    ,RAT_TYPE_CD
    ,REC_END_DT
    ,REC_DELETED_FLAG
    ,CTL_ID
    ,INS_PROC_NAME
    ,INS_TXF_BATCHID
    ,UPD_PROC_NAME
    ,UPD_TXF_BATCHID
    ,DW_LAST_UPDATE_TIME
    ,PROCESS_NAME
    ,EXECUTION_ID
    ,REC_START_DT
	,IMSI_NUM
)
SELECT
     CAST(NTWK_ACTY_START_DT AS VARCHAR(10)) AS NTWK_ACTY_START_DT
    ,SBSCRPN_ID
    ,CAST(NTWK_ACTY_DIRCTN_CD AS INT) AS NTWK_ACTY_DIRCTN_CD
    ,USG_SRVC_PROD_ID
    ,CAST(SRVC_TYPE_CD AS integer) as SRVC_TYPE_CD
    ,cast(ACCT_TYPE_CD as integer) as ACCT_TYPE_CD
    ,ACCT_CLASS_CD
    ,CAST(OFFER_ID AS VARCHAR(10)) AS OFFER_ID
    ,CAST(ADD_OFFER_ID AS VARCHAR(8)) AS ADD_OFFER_ID
    ,ADD_PROD_ID
    ,SRVC_PROD_ID
    ,CAST(ORIGNG_NTWK_CD AS VARCHAR(255)) AS ORIGNG_NTWK_CD
    ,ORIGNG_CNTRY_ID
    ,TRMNG_CNTRY_ID
    ,CAST(TRMNG_CONTINENT_ZONE_ID AS INT) AS TRMNG_CONTINENT_ZONE_ID
    ,cast(CALL_DEST as integer)  as CALL_DEST
    ,CAST(R2M_IND AS INT) AS R2M_IND
    ,HAPP_GO_INTR_IND
    ,CAST(PREP_CAML_IND AS INT) AS PREP_CAML_IND
    ,INFO_SRC
    ,CAST(NCALL                   AS INT           ) AS NCALL
    ,CAST(ACTL_DUR_SEC            AS DECIMAL(18,4) ) AS ACTL_DUR_SEC
    ,CAST(ACTL_DUR_MIN            AS DECIMAL(18,4) ) AS ACTL_DUR_MIN
    ,CAST(CHRG_DUR_SEC            AS DECIMAL(18,4) ) AS CHRG_DUR_SEC
    ,CAST(CHRG_DUR_MIN            AS DECIMAL(18,4) ) AS CHRG_DUR_MIN
    ,CAST(ACTL_VOL                AS DECIMAL(18,4) ) AS ACTL_VOL
    ,CAST(CHRG_VOL                AS DECIMAL(18,4) ) AS CHRG_VOL
    ,CAST(ACTL_AMNT               AS DECIMAL(18,4) ) AS ACTL_AMNT
    ,CAST(SDR_AMNT                AS DECIMAL(18,6) ) AS SDR_AMNT
    ,CAST(BASE_AMNT               AS DECIMAL(18,6) ) AS BASE_AMNT
    ,CAST(CO_TYPE_CD              AS VARCHAR(2))     AS CO_TYPE_CD
    ,CAST(NULL                    AS INT           ) AS RAT_TYPE_CD
    ,CAST('9999-12-31 23:59:59'   AS TIMESTAMP     ) AS REC_END_DT
    ,CAST(0                       AS INT           ) AS REC_DELETED_FLAG
    ,CAST(NULL                    AS VARCHAR(10)   ) AS CTL_ID
    ,CAST(NULL                    AS VARCHAR(30)   ) AS INS_PROC_NAME
    ,CAST(NULL                    AS INT           ) AS INS_TXF_BATCHID
    ,CAST(NULL                    AS VARCHAR(30)   ) AS UPD_PROC_NAME
    ,CAST(NULL                    AS INT           ) AS UPD_TXF_BATCHID
    ,CAST(NOW()                   AS TIMESTAMP     ) AS DW_LAST_UPDATE_TIME
    ,CAST('${PROCESS_NAME}'       AS VARCHAR(300)  ) AS PROCESS_NAME
    ,CAST(${EXECUTION_ID}         AS BIGINT        ) AS EXECUTION_ID
    ,CAST('${DATE_DATE}'          AS VARCHAR(10)   ) AS REC_START_DT
    ,CAST(IMSI_NUM                AS  VARCHAR(50)  ) AS IMSI_NUM
FROM  DTPHTT.VOL_DAIL_IR_OUTB_USG_PRP;

-- POSTPAID.
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
     NTWK_ACTY_START_DT
    ,SBSCRPN_ID
    ,NTWK_ACTY_DIRCTN_CD
    ,USG_SRVC_PROD_ID
    ,SRVC_TYPE_CD
    ,ACCT_TYPE_CD
    ,ACCT_CLASS_CD
    ,OFFER_ID
    ,ADD_OFFER_ID
    ,ADD_PROD_ID
    ,SRVC_PROD_ID
    ,ORIGNG_NTWK_CD
    ,ORIGNG_CNTRY_ID
    ,TRMNG_CNTRY_ID
    ,TRMNG_CONTINENT_ZONE_ID
    ,CALL_DEST
    ,R2M_IND
    ,HAPP_GO_INTR_IND
    ,PREP_CAML_IND
    ,INFO_SRC
    ,NCALL
    ,ACTL_DUR_SEC
    ,ACTL_DUR_MIN
    ,CHRG_DUR_SEC
    ,CHRG_DUR_MIN
    ,ACTL_VOL
    ,CHRG_VOL
    ,ACTL_AMNT
    ,SDR_AMNT
    ,BASE_AMNT
    ,CO_TYPE_CD
    ,RAT_TYPE_CD
    ,REC_END_DT
    ,REC_DELETED_FLAG
    ,CTL_ID
    ,INS_PROC_NAME
    ,INS_TXF_BATCHID
    ,UPD_PROC_NAME
    ,UPD_TXF_BATCHID
    ,DW_LAST_UPDATE_TIME
    ,PROCESS_NAME
    ,EXECUTION_ID
    ,REC_START_DT
	,IMSI_NUM
)
SELECT
     CAST(NTWK_ACTY_START_DT AS VARCHAR(10)) AS NTWK_ACTY_START_DT
    ,SBSCRPN_ID
    ,CAST(NTWK_ACTY_DIRCTN_CD AS INT) AS NTWK_ACTY_DIRCTN_CD
    ,USG_SRVC_PROD_ID
    ,CAST(SRVC_TYPE_CD AS integer) as SRVC_TYPE_CD
    ,cast(ACCT_TYPE_CD as integer) as ACCT_TYPE_CD
    ,ACCT_CLASS_CD
    ,CAST(OFFER_ID AS VARCHAR(10)) AS OFFER_ID
    ,CAST(ADD_OFFER_ID AS VARCHAR(8)) AS ADD_OFFER_ID
    ,ADD_PROD_ID
    ,SRVC_PROD_ID
    ,CAST(ORIGNG_NTWK_CD AS VARCHAR(255)) AS ORIGNG_NTWK_CD
    ,ORIGNG_CNTRY_ID
    ,TRMNG_CNTRY_ID
    ,CAST(TRMNG_CONTINENT_ZONE_ID AS INT) AS TRMNG_CONTINENT_ZONE_ID
    ,cast(CALL_DEST as integer)  as CALL_DEST
    ,CAST(R2M_IND AS INT) AS R2M_IND
    ,HAPP_GO_INTR_IND
    ,CAST(PREP_CAML_IND AS INT) AS PREP_CAML_IND
    ,INFO_SRC
    ,CAST(NCALL                   AS INT           ) AS NCALL
    ,CAST(ACTL_DUR_SEC            AS DECIMAL(18,4) ) AS ACTL_DUR_SEC
    ,CAST(ACTL_DUR_MIN            AS DECIMAL(18,4) ) AS ACTL_DUR_MIN
    ,CAST(CHRG_DUR_SEC            AS DECIMAL(18,4) ) AS CHRG_DUR_SEC
    ,CAST(CHRG_DUR_MIN            AS DECIMAL(18,4) ) AS CHRG_DUR_MIN
    ,CAST(ACTL_VOL                AS DECIMAL(18,4) ) AS ACTL_VOL
    ,CAST(CHRG_VOL                AS DECIMAL(18,4) ) AS CHRG_VOL
    ,CAST(ACTL_AMNT               AS DECIMAL(18,4) ) AS ACTL_AMNT
    ,CAST(SDR_AMNT                AS DECIMAL(18,6) ) AS SDR_AMNT
    ,CAST(BASE_AMNT               AS DECIMAL(18,6) ) AS BASE_AMNT
    ,CAST(CO_TYPE_CD              AS VARCHAR(2))     AS CO_TYPE_CD
    ,CAST(NULL                    AS INT           ) AS RAT_TYPE_CD
    ,CAST('9999-12-31 23:59:59'   AS TIMESTAMP     ) AS REC_END_DT
    ,CAST(0                       AS INT           ) AS REC_DELETED_FLAG
    ,CAST(NULL                    AS VARCHAR(10)   ) AS CTL_ID
    ,CAST(NULL                    AS VARCHAR(30)   ) AS INS_PROC_NAME
    ,CAST(NULL                    AS INT           ) AS INS_TXF_BATCHID
    ,CAST(NULL                    AS VARCHAR(30)   ) AS UPD_PROC_NAME
    ,CAST(NULL                    AS INT           ) AS UPD_TXF_BATCHID
    ,CAST(NOW()                   AS TIMESTAMP     ) AS DW_LAST_UPDATE_TIME
    ,CAST('${PROCESS_NAME}'       AS VARCHAR(300)  ) AS PROCESS_NAME
    ,CAST(${EXECUTION_ID}         AS BIGINT        ) AS EXECUTION_ID
    ,CAST('${DATE_DATE}'          AS VARCHAR(10)   ) AS REC_START_DT
    ,CAST(IMSI_NUM                AS  VARCHAR(50)  ) AS IMSI_NUM
FROM  DTPHTT.VOL_DAIL_IR_OUTB_USG_POP;

REFRESH ${DB_STAGE}.${RTG_TABLE_NAME};


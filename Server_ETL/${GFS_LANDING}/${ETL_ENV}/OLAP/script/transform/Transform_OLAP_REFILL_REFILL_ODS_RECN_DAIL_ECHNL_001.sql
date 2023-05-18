/*#######################################################################
#  Script          :  Transform_OLAP_REFILL_REFILL_ODS_RECN_DAIL_ECHNL_001.sql 
#  Project         :  DTAC - AEP
#  Process name    :  ODS_RECN_DAIL_ECHNL.sql
#  Team            :  BI
#  Developer       :  Apicharn L.
#  SA              :  Pui Wilai
#  --------------------------------------------------------------------
#  Purpose         :  SQL Script to load T3
#  Target Table    :  ${DB_AGG}.ODS_RECN_DAIL_ECHNL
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
#  1.0       Apicharn.L            2020-10-08      Initial Version
#  2.0       Krailas S. 		   2023-02-20	   Add New Partner - Counterservice ( PRTN_ID = 'CTS' )
#  ---------------------------------------------------------------------
########################################################################*/ 


--STEP 1 CREATE TABLE--

CREATE TABLE IF NOT EXISTS ${DB_AGG}.ODS_RECN_DAIL_ECHNL
(
     AS_OF_DT date,
    RECN_GW varchar(100),
    RECN_PY varchar(100),
    RECN_RC varchar(100),
    BANK_CD varchar(10),
    BANK_NAME varchar(150),
    BANK_BRNC_CD varchar(5),
    BANK_BRNC_NAME varchar(300),
    CHNL_CD varchar(5),
    CHNL_NAME varchar(150),
    TRNS_TYPE varchar(1),
    TRNS_ID varchar(32),
    TRNS_DT date,
    REFILL_DTTM timestamp(6),
    BILL_AMNT numeric(12,4),
    MAIN_AMNT numeric(10,2),
    BONS_AMNT numeric(10,2),
    TTL_AMNT numeric(12,4),
    DURN_AMNT int,
    MOBILE_NUM varchar(50),
    SUBR_NUMB varchar(30),
    CHCK_PY_FLAG varchar(1),
    CHCK_RC_FLAG varchar(1),
    REFN_NUMB_BK varchar(32),
    REFN_NUMB_GW varchar(32),
    REFN_NUMB_PY varchar(32),
    REFN_NUMB_RC varchar(32),
    BANK_REFN_NUMB varchar(32),
    VOCH_NUMB varchar(20),
    CRTD_DTTM timestamp(6),
    TRNS_TYPE_CODE varchar(4),
    CHNL_CD_MANUAL varchar(5),
    SEQ int,
    REC_START_DT timestamp(6),
    REC_END_DT timestamp(6),
    REC_DELETED_FLAG int,
    CTL_ID varchar(10),
    INS_PROC_NAME varchar(30),
    INS_TXF_BATCHID int,
    UPD_PROC_NAME varchar(30),
    UPD_TXF_BATCHID int,
    BUSINESS_DATE date,
    EXECUTION_ID int,
    PROCESS_NAME varchar(600),
    DW_LAST_UPDATE_TIME timestamp(0));

CREATE LOCAL TEMPORARY TABLE T_RECN_MO ON COMMIT PRESERVE ROWS	 
AS
(
SELECT  GW.AS_OF_DT AS_OF_DT,
        CAST(GW.RECN_BK AS VARCHAR(100)) RECN_GW,
        CAST(GW.RECN_PY AS VARCHAR(100)) RECN_PY,
        CAST(GW.RECN_RC AS VARCHAR(100)) RECN_RC,
        GW.BANK_CODE BANK_CD,
        GW.BANK_NAME BANK_NAME,
        GW.BANK_BRNC_CODE BANK_BRNC_CD,
        GW.BANK_BRNC_NAME BANK_BRNC_NAME,
        CAST(GW.PMNT_CHNL AS VARCHAR(4)) CHNL_CD,
        GW.CHNL_NAME CHNL_NAME,
        CASE WHEN GW.RECN_BK IS NOT NULL AND BK.RECN_GW IS NOT NULL THEN 'M'
             WHEN GW.RECN_BK IS NOT NULL THEN 'O'
        END	TRNS_TYPE,
        CAST(GW.TRNS_ID AS VARCHAR(32)) TRNS_ID,
        CAST(GW.TRNS_DATE AS DATE ) TRNS_DT,
        CAST(GW.PMPT_DTTM AS TIMESTAMP(0)) REFILL_DTTM,
        CAST(GW.PAID_AMNT AS DECIMAL(12,2)) BILL_AMNT,
        GW.MAIN_AMNT MAIN_AMNT,
        GW.BONS_AMNT BONS_AMNT,
        GW.TOTL_AMNT TTL_AMNT,
        GW.DURN_AMNT DURN_AMNT,
        CAST(GW.SUBR_NUMB AS VARCHAR(11)) MOBILE_NUM,
        CAST(GW.SUBR_NUMB AS VARCHAR(11)) SUBR_NUMB,
        CAST('' AS CHAR(1)) CHCK_PY_FLAG,
        CAST('' AS CHAR(1)) CHCK_RC_FLAG,
        CAST('' AS VARCHAR(32)) REFN_NUMB_BK,
        CAST(GW.BANK_REFN_NUMB AS VARCHAR(32)) REFN_NUMB_GW,
        CAST('' AS CHAR(1)) REFN_NUMB_PY,
        CAST('' AS CHAR(1)) REFN_NUMB_RC,
        GW.BANK_REFN_NUMB BANK_REFN_NUMB,
        CAST(GW.VOCH_NUMB AS VARCHAR(20)) VOCH_NUMB,
        CAST(CURRENT_TIMESTAMP(0) AS TIMESTAMP(0)) CRTD_DTTM,
        GW.TRNS_TYPE_CODE TRNS_TYPE_CODE,
        GW.SEQ
FROM    ${DB_AGG} .ODS_RECN_GW_GATEWAY GW
        LEFT JOIN ${DB_AGG}.ODS_RECN_GW_BANK BK
            ON  GW.AS_OF_DT = BK.AS_OF_DT
            AND GW.BANK_CODE = BK.BANK_CD
            AND TRIM(GW.RECN_BK) = TRIM(BK.RECN_GW)
            AND GW.SEQ = BK.SEQ
WHERE   GW.AS_OF_DT =  '${DATE_DATE}'
AND  GW.BANK_CODE IN  ('074' /*Tesco*/ , '918' /*PaySbuy*/, 'HCD' /*HCD*/ , '075'  /* BIG-C */ , 'CTS'  /* Counterservice */)
)
SEGMENTED BY hash(AS_OF_DT,RECN_GW) ALL NODES;

CREATE LOCAL TEMPORARY TABLE T_RECN_U ON COMMIT PRESERVE ROWS	 
AS
(
SELECT  BK.AS_OF_DT AS_OF_DT,
        CAST(BK.RECN_GW AS VARCHAR(100)) RECN_GW,
        CAST(BK.RECN_PY AS VARCHAR(100)) RECN_PY,
        CAST(BK.RECN_RC AS VARCHAR(100)) RECN_RC,
        BK.BANK_CD BANK_CD,
        CAST(BK.BANK_NAME AS CHAR(50)) BANK_NAME,
        LPAD(TO_CHAR(BK.BANK_BRNC_CD),5,'0') BANK_BRNC_CD,
        CAST(BK.BANK_BRNC_NAME AS VARCHAR(40)) BANK_BRNC_NAME,
        CAST(BK.CHNL_CD AS VARCHAR(4)) CHNL_CD,
        CAST(BK.CHNL_NAME AS CHAR(50)) CHNL_NAME,
        'U'	AS TRNS_TYPE,
        CAST(BK.TRNS_ID AS VARCHAR(32)) TRNS_ID,
        BK.TRNS_DT TRNS_DT,
        BK.REFILL_DTTM REFILL_DTTM,
        CAST(BK.BILL_AMNT AS DECIMAL(12,2)) BILL_AMNT,
        CAST(BK.MAIN_AMNT AS DECIMAL(10,2)) MAIN_AMNT,
        CAST(BK.BONS_AMNT AS DECIMAL(10,2)) BONS_AMNT,
        CAST(BK.TTL_AMNT AS DECIMAL(10,2)) TTL_AMNT,
        CAST(BK.DURN_AMNT AS INTEGER) DURN_AMNT,
        CAST(BK.MOBILE_NUM AS VARCHAR(20)) MOBILE_NUM,
        CAST(BK.SUBR_NUMB AS VARCHAR(32)) SUBR_NUMB,
        CAST('' AS CHAR(1)) CHCK_PY_FLAG,
        CAST('' AS CHAR(1)) CHCK_RC_FLAG,
        CAST(BK.REFN_NUMB_BK AS VARCHAR(32)) REFN_NUMB_BK,
        CAST('' AS VARCHAR(32)) REFN_NUMB_GW,
        CAST('' AS CHAR(1)) REFN_NUMB_PY,
        CAST('' AS CHAR(1)) REFN_NUMB_RC,
        CAST(BK.REFN_NUMB_BK AS VARCHAR(32)) BANK_REFN_NUMB,
        CAST('' AS VARCHAR(20)) VOCH_NUMB,
        CAST(CURRENT_TIMESTAMP(0) AS TIMESTAMP(0)) CRTD_DTTM,
        BK.TRNS_TYPE_CODE TRNS_TYPE_CODE,
        BK.SEQ
FROM    ${DB_AGG}.ODS_RECN_GW_BANK BK
        LEFT JOIN  ${DB_AGG}.ODS_RECN_GW_GATEWAY GW
            ON  GW.AS_OF_DT = BK.AS_OF_DT
            AND GW.BANK_CODE = BK.BANK_CD
            AND TRIM(GW.RECN_BK) = TRIM(BK.RECN_GW)
            AND GW.SEQ = BK.SEQ
WHERE   BK.AS_OF_DT =  '${DATE_DATE}'
AND  BK.BANK_CD IN  ('074' /*Tesco*/ , '918' /*PaySbuy*/, 'HCD' /*HCD*/, '075'  /* BIG-C */ , 'CTS'  /* Counterservice */)
AND GW.RECN_BK IS NULL
) SEGMENTED BY hash(AS_OF_DT,RECN_GW) ALL NODES;

CREATE LOCAL TEMPORARY TABLE T_RECN_PY_MO ON COMMIT PRESERVE ROWS
AS (
SELECT  MO.AS_OF_DT,
        MO.RECN_GW,
        MO.RECN_PY,
        MO.RECN_RC,
        MO.BANK_CD,
        MO.BANK_NAME,
        MO.BANK_BRNC_CD,
        MO.BANK_BRNC_NAME,
        MO.CHNL_CD,
        MO.CHNL_NAME,
        MO.TRNS_TYPE,
        MO.TRNS_ID,
        MO.TRNS_DT,
        MO.REFILL_DTTM,
        MO.BILL_AMNT,
        MO.MAIN_AMNT,
        MO.BONS_AMNT,
        MO.TTL_AMNT,
        MO.DURN_AMNT,
        MO.MOBILE_NUM,
        MO.SUBR_NUMB,
        CASE WHEN PY_MO.REFN_NUMB IS NOT NULL THEN 'S' ELSE 'F' END AS CHCK_PY_FLAG,
        MO.CHCK_RC_FLAG,
        MO.REFN_NUMB_BK,
        MO.REFN_NUMB_GW,
        CASE WHEN PY_MO.REFN_NUMB IS NOT NULL THEN PY_MO.REFN_NUMB ELSE NULL END AS REFN_NUMB_PY,
        MO.REFN_NUMB_RC,
        MO.BANK_REFN_NUMB,
        MO.VOCH_NUMB,
        MO.CRTD_DTTM,
        MO.TRNS_TYPE_CODE,
        MO.SEQ
FROM    T_RECN_MO MO
        LEFT JOIN ${DB_AGG}.ODS_RECN_GW_PY PY_MO
            ON  PY_MO.AS_OF_DT = '${DATE_DATE}'
        AND MO.RECN_PY  = PY_MO.RECN_PY_MO
 ) SEGMENTED BY hash(AS_OF_DT,RECN_GW) ALL NODES;

CREATE LOCAL TEMPORARY TABLE T_RECN_PY_U ON COMMIT PRESERVE ROWS
AS (
SELECT  UU.AS_OF_DT,
        UU.RECN_GW,
        UU.RECN_PY,
        UU.RECN_RC,
        UU.BANK_CD,
        UU.BANK_NAME,
        UU.BANK_BRNC_CD,
        UU.BANK_BRNC_NAME,
        UU.CHNL_CD,
        UU.CHNL_NAME,
        UU.TRNS_TYPE,
        UU.TRNS_ID,
        UU.TRNS_DT,
        UU.REFILL_DTTM,
        UU.BILL_AMNT,
        UU.MAIN_AMNT,
        UU.BONS_AMNT,
        UU.TTL_AMNT,
        UU.DURN_AMNT,
        UU.MOBILE_NUM,
        UU.SUBR_NUMB,
        CASE	WHEN PY_U.REFN_NUMB IS NOT NULL THEN 'S' ELSE 'F'  END	AS CHCK_PY_FLAG,
        UU.CHCK_RC_FLAG,
        UU.REFN_NUMB_BK,
        UU.REFN_NUMB_GW,
        CASE	WHEN PY_U.REFN_NUMB IS NOT NULL THEN PY_U.REFN_NUMB ELSE NULL END AS REFN_NUMB_PY,
        UU.REFN_NUMB_RC,
        UU.BANK_REFN_NUMB,
        UU.VOCH_NUMB,
        UU.CRTD_DTTM,
        UU.TRNS_TYPE_CODE,
        UU.SEQ
FROM    T_RECN_U UU
        LEFT JOIN ${DB_AGG}.ODS_RECN_GW_PY PY_U
            ON  PY_U.AS_OF_DT = '${DATE_DATE}'
            AND UU.RECN_PY = PY_U.RECN_PY_U
            AND UU.SEQ = PY_U.SEQ_U
) SEGMENTED BY hash(AS_OF_DT,RECN_GW) ALL NODES;

CREATE LOCAL TEMPORARY TABLE T_RECN_PY ON COMMIT PRESERVE ROWS
AS
(
SELECT * FROM T_RECN_PY_MO
UNION ALL
SELECT * FROM T_RECN_PY_U
) SEGMENTED BY hash(AS_OF_DT,RECN_GW) ALL NODES;

CREATE LOCAL TEMPORARY TABLE T_RECN_RC ON COMMIT PRESERVE ROWS
AS
(
SELECT  PY.AS_OF_DT,
        PY.RECN_GW,
        PY.RECN_PY,
        PY.RECN_RC,
        PY.BANK_CD,
        PY.BANK_NAME,
        PY.BANK_BRNC_CD,
        PY.BANK_BRNC_NAME,
        PY.CHNL_CD,
        PY.CHNL_NAME,
        PY.TRNS_TYPE,
        PY.TRNS_ID,
        PY.TRNS_DT,
        PY.REFILL_DTTM,
        PY.BILL_AMNT,
        PY.MAIN_AMNT,
        PY.BONS_AMNT,
        PY.TTL_AMNT,
        PY.DURN_AMNT,
        PY.MOBILE_NUM,
        PY.SUBR_NUMB,
        PY.CHCK_PY_FLAG,
        CASE WHEN RC.REFN_NUMB IS NOT NULL THEN 'Y' ELSE 'N' END CHCK_RC_FLAG,
        PY.REFN_NUMB_BK,
        PY.REFN_NUMB_GW,
        PY.REFN_NUMB_PY,
        CASE WHEN RC.REFN_NUMB IS NOT NULL THEN RC.REFN_NUMB ELSE NULL END REFN_NUMB_RC,
        PY.BANK_REFN_NUMB,
        PY.VOCH_NUMB,
        PY.CRTD_DTTM,
        PY.TRNS_TYPE_CODE,
        PY.SEQ
FROM    T_RECN_PY PY
        LEFT JOIN ${DB_AGG}.ODS_RECN_GW_RC RC
            ON  RC.AS_OF_DT = '${DATE_DATE}'
            AND PY.RECN_RC = RC.RECN_RC
            AND PY.SEQ = RC.SEQ
) SEGMENTED BY hash(AS_OF_DT,RECN_GW) ALL NODES;


SELECT DROP_PARTITIONS ('${DB_AGG}.ODS_RECN_DAIL_ECHNL','${DATE_DATE}'::DATE,'${DATE_DATE}'::DATE);
		
INSERT INTO ${DB_STAGE}.${RTG_TABLE_NAME}
(
    AS_OF_DT,
    RECN_GW,
    RECN_PY,
    RECN_RC,
    BANK_CD,
    BANK_NAME,
    BANK_BRNC_CD,
    BANK_BRNC_NAME,
    CHNL_CD,
    CHNL_NAME,
    TRNS_TYPE,
    TRNS_ID,
    TRNS_DT,
    REFILL_DTTM,
    BILL_AMNT,
    MAIN_AMNT,
    BONS_AMNT,
    TTL_AMNT,
    DURN_AMNT,
    MOBILE_NUM,
    SUBR_NUMB,
    CHCK_PY_FLAG,
    CHCK_RC_FLAG,
    REFN_NUMB_BK,
    REFN_NUMB_GW,
    REFN_NUMB_PY,
    REFN_NUMB_RC,
    BANK_REFN_NUMB,
    VOCH_NUMB,
    CRTD_DTTM,
    TRNS_TYPE_CODE,
    CHNL_CD_MANUAL,
    SEQ,
	BUSINESS_DATE,
    REC_START_DT,
    REC_END_DT,
    REC_DELETED_FLAG,
    CTL_ID,
    INS_PROC_NAME,
    INS_TXF_BATCHID,
    UPD_PROC_NAME,
    UPD_TXF_BATCHID
)
SELECT  CAST(AS_OF_DT AS DATE ) AS_OF_DT,
        CASE WHEN RECN_GW IS NULL THEN '#' ELSE RECN_GW END RECN_GW,
        CASE WHEN RECN_PY IS NULL THEN '#' ELSE RECN_PY END RECN_PY,
        CASE WHEN RECN_RC IS NULL THEN '#' ELSE RECN_RC END RECN_RC,
        BANK_CD,
        BANK_NAME,
        BANK_BRNC_CD,
        BANK_BRNC_NAME,
        CHNL_CD,
        CHNL_NAME,
        TRNS_TYPE,
        TRNS_ID,
        CAST(TRNS_DT AS DATE ) TRNS_DT,
        CAST(REFILL_DTTM AS TIMESTAMP(6)) REFILL_DTTM,
        BILL_AMNT,
        MAIN_AMNT,
        BONS_AMNT,
        TTL_AMNT,
        DURN_AMNT,
        MOBILE_NUM,
        SUBR_NUMB,
        CHCK_PY_FLAG,
        CHCK_RC_FLAG,
        REFN_NUMB_BK,
        REFN_NUMB_GW,
        REFN_NUMB_PY,
        REFN_NUMB_RC,
        BANK_REFN_NUMB,
        VOCH_NUMB,
        CRTD_DTTM,
        TRNS_TYPE_CODE::VARCHAR(4),
        'N/A' AS CHNL_CD_MANUAL,
         SEQ,
        '${DATE_DATE}' :: DATE AS BUSINESS_DATE,
         CAST('${DATE_DATE}' || ' 00:00:00' AS TIMESTAMP(6)) AS START_DATE   ,
         CAST('9999-12-31 23:59:59' AS TIMESTAMP(6)) AS END_DATE,
         0 AS RECORD_DELETED_FLAG,
         0 AS CTL_ID ,    
         NULL AS INS_PROCESS_NAME,
         NULL AS PROCESS_ID   , 
         NULL AS UPDATE_PROCESS_NAME,
         NULL AS UPDATE_PROCESS_ID  
FROM    T_RECN_RC;

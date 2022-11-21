
CREATE TABLE DTPVTA.CMP_OUTB_BY_OFFER
(
    MNTH_ID int,
    CONTACT_DT date NOT NULL,
    CMPGN_CD varchar(96),
    CMPGN_NM varchar(512),
    EVENT_TRIGGER_NM varchar(192),
    CMPGN_CELL_NM varchar(1536),
    SEL_OFFER_CAT varchar(32),
    OFFER_GROUP varchar(14),
    PACK_CODE varchar(192),
    CMPGN_OFFER_NM varchar(390),
    PRICE numeric(18,2),
    CNT_ALL int,
    CNT_RESP int,
    CNT_RESP_SUCCESS int,
    TOTAL_AMOUNT numeric(18,2),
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
    DW_LAST_UPDATE_TIME timestamp(0),
    CMP_SYSTEM varchar(10),
    TRANS_TYPE varchar(20),
    CMPGN_PROD_TYPE varchar(50),
    CMPGN_GRP_NM varchar(512)
)
PARTITION BY (CMP_OUTB_BY_OFFER.CONTACT_DT) GROUP BY (CASE WHEN ("datediff"('year', CMP_OUTB_BY_OFFER.CONTACT_DT, ((now())::timestamptz)::date) >= 21) THEN (date_trunc('year', CMP_OUTB_BY_OFFER.CONTACT_DT))::date WHEN ("datediff"('month', CMP_OUTB_BY_OFFER.CONTACT_DT, ((now())::timestamptz)::date) >= 25) THEN (date_trunc('month', CMP_OUTB_BY_OFFER.CONTACT_DT))::date ELSE CMP_OUTB_BY_OFFER.CONTACT_DT END);


ALTER TABLE DTPVTA.CMP_OUTB_BY_OFFER
ADD COLUMN MESSAGE_PATTERN_ID INT;

ALTER TABLE DTPVTA.CMP_OUTB_BY_OFFER
ADD COLUMN MESSAGE_PATTERN_NAME VARCHAR(255);

DROP TABLE DTPVTT.CMP_OUTB_BY_OFFER
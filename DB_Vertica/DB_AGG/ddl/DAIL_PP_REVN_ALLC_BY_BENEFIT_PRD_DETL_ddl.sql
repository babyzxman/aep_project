
CREATE TABLE ${DB_AGG}.DAIL_PP_REVN_ALLC_BY_BENEFIT_PRD_DETL
(
    DAY_ID date not null,
    ALLC_MNTH_ID varchar(106),
    RPT_ALLC_DAY_ID date,
    PKG_CD varchar(8),
    PKG_NM varchar(150),
    SERV_TYPE varchar(1016),
    BENEFIT_PRD_AMT int,
    BENEFIT_PRD_UNIT varchar(20),
    PKG_FEE_INCL_VAT numeric(18,4),
    PKG_FEE_EXCL_VAT numeric(18,4),
    NSUBR int,
    NTRNS int,
    REVN_AMT numeric(20,4),
    ALLC_REVN_AMT_INCL_VAT numeric(20,4),
    VAT_AMT numeric(20,4),
    BUSINESS_DATE date,
    EXECUTION_ID int,
    PROCESS_NAME varchar(600),
    DW_LAST_UPDATE_TIME timestamp(0)
) PARTITION BY (DAY_ID);



CREATE TABLE ${DB_BASE}.DWR_CUSTOMER_PARTY_DUAL_ADDR_HIST
(
    PARTY_ID int,
    ACCT_ID int,
    ADDR_LINE1 varchar(320),
    ADDR_LINE2 varchar(320),
    ADDR_LINE3 varchar(8),
    TMBN_CD varchar(8),
    TMBN_NM varchar(160),
    AMPR_CD varchar(80),
    AMPR_NM varchar(160),
    PVNC_CD varchar(8),
    PVNC_NM varchar(160),
    PSTL_CD varchar(32),
    PSTL_CD_SQNC int,
    CNTRY_CD varchar(32),
    CNTRY_NM varchar(120),
    REGN_CD varchar(8),
    REGN_NM varchar(20),
    MBL_NMBR varchar(48),
    ACCT_CTGRY varchar(8),
    ADDR_TYP varchar(20),
    FILE_NAME varchar(600),
    FILE_DATE date,
    EXECUTION_ID int,
    PROCESS_NAME varchar(600),
    RCRD_STRT_DT timestamp(0),
    RCRD_END_DT timestamp(0)
);

 
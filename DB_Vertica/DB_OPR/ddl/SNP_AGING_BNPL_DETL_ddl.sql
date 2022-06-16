CREATE TABLE ${DB_OPR}.SNP_AGING_BNPL_DETL
(
    MNTH_ID int NOT NULL,
    BILL_CYCLE_ID varchar(10),
    INVOICE_NO varchar(336),
    CUST_NUMB int,
    MSISDN varchar(30),
    TRANS_TYPE varchar(28),
    CUST_GRP varchar(6),
    BNPL_COLOR varchar(10),
    TOTAL_OPEN_AMT numeric(38,2),
    IN_DUE numeric(38,2),
    OVERDUE_1 numeric(38,2),
    OVERDUE_31 numeric(38,2),
    OVERDUE_61 numeric(38,2),
    OVERDUE_91 numeric(38,2),
    OVERDUE_121 numeric(38,2),
    OVERDUE_151 numeric(38,2),
    OVERDUE_181 numeric(38,2),
    OVERDUE_211 numeric(38,2),
    OVERDUE_241 numeric(38,2),
    OVERDUE_271 numeric(38,2),
    OVERDUE_301 numeric(38,2),
    OVERDUE_331 numeric(38,2),
    OVERDUE_365 numeric(38,2),
    COMP_CD varchar(2),
    BUSINESS_DATE date NOT NULL,
    EXECUTION_ID int,
    PROCESS_NAME varchar(600),
    DW_LAST_UPDATE_TIME timestamp(0)
)
PARTITION BY (SNP_AGING_BNPL_DETL.MNTH_ID);
 
CREATE TABLE ${DB_AGG_DASH}.MTD_PERF_PP_REVN
(
    MNTH_ID_TXT varchar(20),
    MTD_MNTH_ID int,
    MTD_DATE date,
    ACCT_TYPE varchar(10),

    SIM_TYPE varchar(15),
    SUBR_TYPE varchar(25),
    REGION_NM varchar(100),
    GA_CHNL varchar(15),
    REVN_AMNT_AFTER_SHARING numeric(38,4),
    VC_USG_REVN_AMNT numeric(38,4),
    DATA_USG_REVN_AMNT numeric(38,4),
    FEE_REVN_AMNT numeric(38,4),
    CPA_DOB_REVN_AMNT numeric(38,4),
    IRIDD_USG_REVN_AMNT numeric(38,4),
    TOURIST_SIM_REVN_AMNT numeric(38,4),
    OTHER_SIM_REVN_AMNT numeric(38,4),
    REVN_FEE_JAIDEE_AMNT numeric(38,4),
    REVN_FEE_VC_AMNT numeric(38,4),
    REVN_FEE_DATA_AMNT numeric(38,4),
    OTHER_REVN numeric(38,4),
    SMS_USG_REVN numeric(38,4),
    MMS_USG_REVN numeric(38,4),
    OTH_REVN numeric(38,4),
    EXPR_BLNC_REVN numeric(38,4),
    PRELOAD_BONS_REVN numeric(38,4),
    BONS_IN_MAIN_REVN numeric(38,4),
    OTHER_SIM_REVN_AMNT_PROJECT300 numeric(38,4),
    OTHER_SIM_REVN_AMNT_OTHER numeric(38,4),
    REVN_TOPPING_SMS_AMNT numeric(38,4),
    REVN_TOPPING_IDD_AMNT numeric(38,4),
    REVN_TOPPING_IR_AMNT numeric(38,4),
    REVN_TOPPING_OTHR_AMNT numeric(38,4),

    BUSINESS_DATE date NOT NULL,
    EXECUTION_ID int,
    PROCESS_NAME varchar(600),
    DW_LAST_UPDATE_TIME timestamp
)
PARTITION BY (MTD_PERF_PP_REVN.BUSINESS_DATE);


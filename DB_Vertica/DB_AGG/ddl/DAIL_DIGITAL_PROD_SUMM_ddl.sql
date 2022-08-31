CREATE TABLE ${DB_AGG}.DAIL_DIGITAL_PROD_SUMM
( 
    DAY_ID date NOT NULL,
    CUST_GRP varchar(20),
    CUST_SEGMENT varchar(20),
    MOST_USED_PROVNC varchar(50),
    PROD_REG_AOU_BAND varchar(50),
	USER_GRADE varchar(25),
    USER_GRP varchar(20),
    USER_TYPE varchar(20),
    DIGITAL_PROD varchar(50),
    DIGITAL_MWB_GRP varchar(50),
    DIGITAL_PROD_GRP varchar(50),
    DIGITAL_PROD_CAT varchar(50),
    DIGITAL_PRTNR_NM varchar(255),
    GAME_NM varchar(255),
    PMT_METH varchar(20),
    BUCKET_SIZE varchar(255),
    TTL_CHRG_TXN_CNT int,
    CHRG_SUCCESS_TXN_CNT int,
    CHRG_FAIL_TXN_CNT int,
    GROSS_REVN_AMT numeric(38,4),
    NET_REVN_AMT numeric(38,4),
    DISC_AMT numeric(38,4),
    BONUS_AMT numeric(38,4),
    SRVC_FEE_AMT numeric(38,4),
    T2P_SHRE_AMT numeric(38,4),
    RFND_TXN_CNT int,
    RFND_MAIN_AMT numeric(38,4),
    RFND_BONUS_AMT numeric(38,4),
    RETURN_TXN_CNT int,
    RETURN_AMT numeric(38,4),
    BUSINESS_DATE date NOT NULL,
    PROCESS_NAME varchar(600),
    EXECUTION_ID int,
    DW_LAST_UPDATE_TIME timestamp
)
PARTITION BY (DAIL_DIGITAL_PROD_SUMM.DAY_ID) 
GROUP BY (CASE WHEN ("DATEDIFF"('MONTH', DAIL_DIGITAL_PROD_SUMM.DAY_ID, ((NOW())::TIMESTAMPTZ(6))::DATE) >= 25) 
			   THEN (DATE_TRUNC('MONTH', DAIL_DIGITAL_PROD_SUMM.DAY_ID))::DATE 
			   ELSE DAIL_DIGITAL_PROD_SUMM.DAY_ID 
		  END);
--Initial[20220330]
CREATE TABLE ${DB_STAGE}.temp_ic_caller_dail (
	io_type string,
	sbscrpn_id DECIMAL(20,0),
	msisdn string,
	valid_msisdn_flag string,
	orig_optr_cd string,
	term_optr_cd string,
	net_acty_dur_tm DECIMAL(38,4),
	no_of_call DECIMAL(20,0),
	sum_of_mou  DECIMAL(20,0),
	call_dt TIMESTAMP,
	day_id string
)
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|' LINES TERMINATED BY '\n'
WITH SERDEPROPERTIES ('field.delim'='|', 'line.delim'='\n', 'serialization.format'='|')
STORED AS PARQUET;

--CR22005[20220330] : Add column incmng_outgng_ind
CREATE TABLE ${DB_STAGE}.temp_ic_caller_dail (
	io_type string,
	sbscrpn_id DECIMAL(20,0),
	msisdn string,
	valid_msisdn_flag string,
	orig_optr_cd string,
	term_optr_cd string,
    incmng_outgng_ind string,
	net_acty_dur_tm DECIMAL(38,4),
	no_of_call DECIMAL(20,0),
	sum_of_mou  DECIMAL(20,0),
	call_dt TIMESTAMP,
	day_id string
)
ROW FORMAT DELIMITED FIELDS TERMINATED BY '|' LINES TERMINATED BY '\n'
WITH SERDEPROPERTIES ('field.delim'='|', 'line.delim'='\n', 'serialization.format'='|')
STORED AS PARQUET;

